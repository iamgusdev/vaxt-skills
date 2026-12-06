# Security and Auth

## Built-in `vaxt` auth endpoints

- `GET /auth/captcha`: Generates a `Piko` SVG captcha bound to `clientIp + User-Agent` when `vaxt.security.captcha.bind-client=true`.
- `POST /auth/refresh`: Renews Access and Refresh tokens from `VAXT_REFRESH_TOKEN` cookie or request body. On refresh failure (`vaxt` 1.0.1+), `VaxtAuthController` returns HTTP `401`, clears auth cookies, and returns `ApiResponse.fail(error)`.
- `POST /auth/logout`: Revokes Access and Refresh tokens in `TokenRevocationStore`, clears auth cookies, and publishes `LogoutEvent`.
- `POST /auth/login`: Permitted by default (`vaxt.security.login-endpoint`). Implement the application `Login` slice by injecting `Authenticator` and `VaxtTokenCookieWriter`:

```java
return authenticator.authenticate(req.username(), req.password(), req.captchaId(), req.captchaCode())
        .fold(
                result -> ApiResponse.ok(cookieWriter.applyAndWriteCookies(response, result)),
                ApiResponse::fail
        );
```

## `HttpOnly` cookie defaults and secrets

- When `vaxt.security.return-token-in-body=false`, tokens and epoch-second expirations are written to `VAXT_TOKEN`, `VAXT_TOKEN_EXPIRES_AT`, `VAXT_REFRESH_TOKEN`, and `VAXT_REFRESH_EXPIRES_AT`. `JwtAuthenticationFilter` checks `Authorization: Bearer <token>` first and falls back to `VAXT_TOKEN`.
- Store local secrets in `.env` (copied from `.env.example`, ignored by Git; imported via `spring.config.import: optional:file:.env[.properties]`). Provide `vaxt.security.jwt-secret` with at least 32 UTF-8 bytes from environment or config.

## Permission-based authorization (`@PreAuthorize`)

`VaxtSecurityAutoConfiguration` enables `@EnableMethodSecurity`, and `JwtAuthenticationFilter` registers every entry in `CurrentUser.roles()` as a `GrantedAuthority`.

- Annotate public endpoints with `@PublicAccess`.
- Protect resource endpoints at `/<resource>` with `@PreAuthorize("hasAuthority('<resource>:<action>')")` (for example `users:query`, `menus:create`).
- Protect shared signed-in read endpoints with `@PreAuthorize("isAuthenticated()")` (for example `GET /dictionary-options`), and multi-action transactional endpoints with composite `hasAnyAuthority(...)` payload checks (for example `PUT /dictionaries/{code}/draft`).
- Grant permissions explicitly through `sys_group_member -> sys_group_menu -> sys_menu.permission`.

## Actor identity, session revocation, and `/auth/me`

- Inject `CurrentUser` and `RequestContext` in controllers (`VaxtContext` outside controllers). Pass `sys_user.id` directly as `CurrentUser.userId()` (`String`), and read it via `user.userId()` or `VaxtContext.currentUserId()`.
- Store `sys_user_session_version.version` in `CurrentUser.extra()` under `AccessRevisionPort.SESSION_VERSION_KEY` (`"sessionVersion"`) at login, bump it atomically via `AccessRevisionPort.revokeUserSessions(...)` on password change, deactivation, or group reassignment, and enforce it with `SessionVersionInterceptor` (`CredentialsExpiredException` -> HTTP `401`).
- In `DatabaseUserCredentialsProvider`, return `Optional.of(new AuthUser(currentUser, passwordHash, dbUser.enabled(), false))` so `DefaultAuthenticator` emits `BIZ_AUTH_ACCOUNT_DISABLED`. Reject passwords exceeding 72 UTF-8 bytes in `Login` before calling `authenticator.authenticate(...)`.
- In `GET /auth/me` (`GetCurrentSession`), reject missing or disabled users with `CredentialsExpiredException` (HTTP `401`), and return only menus granted through `sys_group_menu` plus their ancestor directory nodes.
