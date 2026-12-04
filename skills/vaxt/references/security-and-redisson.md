# Security, i18n, and Redisson

## Built-in auth endpoints

- `GET /auth/captcha`: Generates a `Piko` SVG captcha bound to `clientIp + User-Agent` when `vaxt.security.captcha.bind-client=true`.
- `POST /auth/refresh`: Renews Access and Refresh tokens from `VAXT_REFRESH_TOKEN` cookie or request body.
- `POST /auth/logout`: Revokes Access and Refresh tokens in `TokenRevocationStore`, clears auth cookies, and publishes `LogoutEvent`.
- `POST /auth/login`: Permitted by default (`vaxt.security.login-endpoint`); implement using `Authenticator` and `VaxtTokenCookieWriter`.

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
