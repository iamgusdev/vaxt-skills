# Kernel, Responses, and Pagination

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
| `200` | Completed request, `Result.Err`, or `BizException` | `OK` / `BIZ_*` |
| `400` | Validation error, malformed JSON, unsupported method/media | `REQ_INVALID_PARAM` |
| `401` | Unauthenticated or invalid/expired/revoked token | `AUTH_UNAUTHENTICATED` |
| `403` | Access denied | `AUTH_FORBIDDEN` |
| `404` | Endpoint not found (`NoResourceFoundException`) | `SYS_NOT_FOUND` |
| `429` | Rate limit or lock contention (explicit `ResponseCode` usage) | `REQ_TOO_MANY_REQUESTS` |
| `500` | Unhandled server error (logged with `traceId`) | `SYS_INTERNAL_ERROR` |

## Pagination (`com.valcub.vaxt.model`)

- `PageQuery(int page, int size)`: Defaults to `page=1`, `size=20`, max `200`, with `offset()`.
- `PageResult<T>(List<T> items, long total, int page, int size)`: Provides `PageResult.of(...)`, `PageResult.empty(...)`, `totalPages()`, `hasNext()`, and `map(Function)`.
