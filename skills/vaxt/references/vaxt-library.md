# Vaxt Library Reference (`com.valcub:vaxt`)

## Kernel types (`com.valcub.vaxt.kernel`)

- `Result<T, E>`: Sealed interface with `Result.Ok<T, E>` and `Result.Err<T, E>`. Supports `isOk()`, `isErr()`, `map(...)`, `flatMap(...)`, `mapErr(...)`, and `fold(onOk, onErr)`.
- `DomainError`: Interface with `code()`, `message()`, and optional `detail()`.
- `DomainEvent`: Marker interface for domain and integration events.
- `CommandOutcome<S, E>`: `record CommandOutcome<S, E>(S newState, List<E> events)`.
- `VersionedAggregate`: Contract exposing `long version()` for optimistic locking.
- `BizException`: Non-final runtime exception mapped to HTTP `200` by `GlobalExceptionHandler`.

## Two-layer HTTP status model (`ApiResponse<T>`)

| HTTP Status | Trigger | Code |
| :--- | :--- | :--- |
| `200` | Completed request, business `Result.Err`, or `BizException` | `OK` / `BIZ_*` |
| `400` | Validation error, malformed JSON, unsupported method/media | `REQ_INVALID_PARAM` |
| `401` | Unauthenticated, invalid/expired/revoked token, or failed `/auth/refresh` (`vaxt` 1.0.1+) | `AUTH_UNAUTHENTICATED` / `BIZ_AUTH_*` |
| `403` | Access denied | `AUTH_FORBIDDEN` |
| `404` | Endpoint not found (`NoResourceFoundException`) | `SYS_NOT_FOUND` |
| `429` | Rate limit or lock contention (explicit `ResponseCode` usage) | `REQ_TOO_MANY_REQUESTS` |
| `500` | Unhandled server error (logged with `traceId`) | `SYS_INTERNAL_ERROR` |

## Pagination (`com.valcub.vaxt.model`)

- `PageQuery(int page, int size)`: Defaults to `page=1`, `size=20`, max `200`, with `offset()`.
- `PageResult<T>(List<T> items, long total, int page, int size)`: Provides `PageResult.of(...)`, `PageResult.empty(...)`, `totalPages()`, `hasNext()`, and `map(Function)`.

## Internationalization (`VaxtMessageResolver`)

Built-in English (`vaxt/messages.properties`) and Simplified Chinese (`vaxt/messages_zh_CN.properties`) bundles resolve from `Accept-Language` with English fallback. Lookup order: application `MessageSource` -> `vaxt` built-in bundle -> fallback text. Override `ResponseCode`/`AuthError` keys in `messages*.properties` or via `@Bean VaxtMessageResolver`.

## Redisson (`@EnableVaxtRedisson`)

- Configures `JsonJacksonCodec` on `RedissonClient` and JSON serialization on `RedisTemplate<String, Object>`.
- Registers `@Primary` Redis `CaptchaStore` (`vaxt:captcha:*`) and `TokenRevocationStore` (`vaxt:revoked:*`).
- Exposes `DistributedLockHelper` (`RLock`) and `DistributedRateLimiter` (`RRateLimiter`).
- Inject via `ObjectProvider<DistributedLockHelper>` or `ObjectProvider<DistributedRateLimiter>` when slices also run in H2 tests without Redis:
  - `DistributedLockHelper.executeWithLock(String lockKey, long waitMillis, long leaseMillis, Supplier<T> action, Supplier<T> onLockFailed)` (typically returning `ApiResponse.fail(ResponseCode.REQ_TOO_MANY_REQUESTS, ...)` in `onLockFailed`).
  - `DistributedRateLimiter.tryAcquire(String key, long permits, Duration interval)` and `tryAcquire(String key, long permits, Duration interval, long requestedPermits)`.

## Core ports and extension points (`com.valcub.vaxt.port`, `com.valcub.vaxt.event`)

Default beans use `@ConditionalOnMissingBean`. Register a `@Bean` (with `@Primary` when multiple candidates exist) to replace:

- `IdGenerator` (default `HutoolSnowflakeIdGenerator`)
- `ClockProvider` (default `SystemClockProvider`)
- `EventPublisher` (default `SpringEventPublisher`)
- `TokenProvider` (default `DefaultJwtTokenProvider`)
- `TokenRevocationStore` (default `InMemoryTokenRevocationStore`, or Redis via `@EnableVaxtRedisson`)
- `CaptchaStore` (default `InMemoryCaptchaStore`, or Redis via `@EnableVaxtRedisson`)
- `CaptchaProvider` (default `PikoCaptchaProvider`)
- `UserCredentialsProvider` (implemented by the application)
- `Authenticator` (default `DefaultAuthenticator`)

`CurrentUser` is non-final: subclass it to add tenant or org fields, then inject the subclass in controllers via `VaxtArgumentResolver` or read it via `VaxtContext.currentUser(AppUser.class)`. Listen to `LoginSucceededEvent`, `LoginFailedEvent`, and `LogoutEvent` with `@EventListener` for audit logging.
