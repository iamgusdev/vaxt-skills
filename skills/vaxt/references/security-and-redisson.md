# Security, i18n, and Redisson

## Built-in auth endpoints

- `GET /auth/captcha`: Generates a `Piko` SVG captcha bound to `clientIp + User-Agent` when `vaxt.security.captcha.bind-client=true`.
- `POST /auth/refresh`: Renews Access and Refresh tokens from `VAXT_REFRESH_TOKEN` cookie or request body.
- `POST /auth/logout`: Revokes Access and Refresh tokens in `TokenRevocationStore`, clears auth cookies, and publishes `LogoutEvent`.
- `POST /auth/login`: Permitted by default (`vaxt.security.login-endpoint`). Implement the login slice by injecting `Authenticator` and `VaxtTokenCookieWriter`:

```java
return authenticator.authenticate(req.username(), req.password(), req.captchaId(), req.captchaCode())
        .fold(
                result -> ApiResponse.ok(cookieWriter.applyAndWriteCookies(response, result)),
                ApiResponse::fail
        );
```

## `HttpOnly` cookie-first defaults

When `vaxt.security.return-token-in-body=false`, tokens and epoch-second expirations are written to `VAXT_TOKEN`, `VAXT_TOKEN_EXPIRES_AT`, `VAXT_REFRESH_TOKEN`, and `VAXT_REFRESH_EXPIRES_AT`. `JwtAuthenticationFilter` checks `Authorization: Bearer <token>` first and falls back to `VAXT_TOKEN`.

## Permission-based authorization (`@PreAuthorize`)

`VaxtSecurityAutoConfiguration` enables `@EnableMethodSecurity`, and `JwtAuthenticationFilter` registers every entry in `CurrentUser.roles()` as a `GrantedAuthority`.

- Protect every non-public controller endpoint with `@PreAuthorize("hasAuthority('<resource>:<action>')")` (for example `users:query`, `menus:create`, `roles:update`, `positions:delete`, `organizations:query`).
- Do **not** authorize by role name (`hasRole('ADMIN')`) or hardcode `"ADMIN"` / `"admin"` bypasses in controllers or `GetCurrentSession`. Grant permissions explicitly via `sys_group_member -> sys_group_menu -> sys_menu.permission`.
- Mount endpoints directly at `/<resource>` (`/users`, `/menus`, `/organizations`, `/roles`, `/positions`) without a `/system` prefix.

## Actor ID, session revocation, and login guards

- **Canonical string user ID**: Store `sys_user.id` in `CurrentUser.extra()` under `ActorId.SYS_USER_ID_KEY` (`"sysUserId"`) and resolve it via `ActorId.resolve(user)` in all slices instead of `String.valueOf(user.userId())`.
- **Session version enforcement**: Store `sys_user_session_version.version` in `CurrentUser.extra()` under `ActorId.SESSION_VERSION_KEY` (`"sessionVersion"`) at login, bump it atomically via `AccessRevisionPort.revokeUserSessions(...)` on password change, deactivation, or group reassignment, and enforce it via `SessionVersionInterceptor` (throwing `CredentialsExpiredException` -> HTTP `401`).
- **Disabled accounts & BCrypt 72-byte limit**: Return `Optional.of(new AuthUser(currentUser, passwordHash, dbUser.enabled(), false))` in `DatabaseUserCredentialsProvider` so `DefaultAuthenticator` emits `BIZ_AUTH_ACCOUNT_DISABLED`; reject passwords exceeding 72 UTF-8 bytes in `Login` before calling `authenticator.authenticate(...)`.
- **`GET /auth/me`**: Reject missing or disabled users with `CredentialsExpiredException` (HTTP `401`), and return only menus granted through `sys_group_menu` (plus their ancestor directory nodes).

## Internationalization (`VaxtMessageResolver`)

Built-in English (`vaxt/messages.properties`) and Simplified Chinese (`vaxt/messages_zh_CN.properties`) bundles resolve from `Accept-Language` with English fallback. Lookup order: application `MessageSource` -> `vaxt` built-in bundle -> fallback text.

## Redisson (`@EnableVaxtRedisson`)

- Configures `JsonJacksonCodec` on `RedissonClient` and JSON serialization on `RedisTemplate<String, Object>`.
- Registers `@Primary` Redis `CaptchaStore` (`vaxt:captcha:*`) and `TokenRevocationStore` (`vaxt:revoked:*`).
- Exposes `DistributedLockHelper` (`RLock`) and `DistributedRateLimiter` (`RRateLimiter`).

### Distributed lock and rate limiter signatures

Inject via `ObjectProvider<DistributedLockHelper>` (or `ObjectProvider<DistributedRateLimiter>`) when slices must also run in H2 tests without Redis:

- `DistributedLockHelper.executeWithLock(String lockKey, long waitMillis, long leaseMillis, Supplier<T> action, Supplier<T> onLockFailed)` (typically return `ApiResponse.fail(ResponseCode.REQ_TOO_MANY_REQUESTS, ...)` in `onLockFailed`).
- `DistributedRateLimiter.tryAcquire(String key, long permits, Duration interval)` and `tryAcquire(String key, long permits, Duration interval, long requestedPermits)`.
