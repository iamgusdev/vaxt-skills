# Port Overrides and Context

## Core ports (`com.valcub.vaxt.port`)

All default beans use `@ConditionalOnMissingBean`. Register a `@Bean` (with `@Primary` if multiple candidates exist) to replace:

- `IdGenerator` (default `HutoolSnowflakeIdGenerator`)
- `ClockProvider` (default `SystemClockProvider`)
- `EventPublisher` (default `SpringEventPublisher`)
- `TokenProvider` (default `DefaultJwtTokenProvider`)
- `TokenRevocationStore` (default `InMemoryTokenRevocationStore`, or Redis via `@EnableVaxtRedisson`)
- `CaptchaStore` (default `InMemoryCaptchaStore`, or Redis via `@EnableVaxtRedisson`)
- `CaptchaProvider` (default `PikoCaptchaProvider`)
- `UserCredentialsProvider` (must be implemented by the application)
- `Authenticator` (default `DefaultAuthenticator`)

## Subclassing `CurrentUser`

`CurrentUser` is non-final. Subclass it to add tenant or org fields and inject the subclass directly into controller methods via `VaxtArgumentResolver`, or read it via `VaxtContext.currentUser(AppUser.class)`.

## Audit events (`com.valcub.vaxt.event`)

Listen to `LoginSucceededEvent`, `LoginFailedEvent`, and `LogoutEvent` with `@EventListener` (for example in `integrations/log/`).
