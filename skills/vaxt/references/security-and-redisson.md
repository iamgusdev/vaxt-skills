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

## Dual authority registration

Each role string in `CurrentUser.roles()` is registered as both `ROLE_<item>` and `<item>`, supporting both `hasRole('ADMIN')` and `hasAuthority('order:write')`.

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
