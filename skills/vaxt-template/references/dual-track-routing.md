# Dual-Track Routing

## Track A: Core complex domain (`modules/order/` pattern)

Use when the domain has state transitions, invariants, optimistic locking, or events:

- `domain/model/`: Java 21 `sealed interface` implementing `VersionedAggregate`, with each state as a `record`.
- `domain/event/`: `sealed interface` implementing `DomainEvent`.
- `domain/error/`: `enum` implementing `DomainError` (`BIZ_{DOMAIN}_{REASON}`).
- `domain/rule/`: Pure `Decider` functions (`(State, Command, ...) -> Result<CommandOutcome<State, Event>, DomainError>`) with zero Spring, Web, IO, or ORM imports.
- `commands/` and `queries/`: One `@RestController` class per slice using sandwich orchestration (load state -> run `Decider` -> save state + `EventPublisher.publishAll(...)` -> `result.fold(ApiResponse::ok, ApiResponse::fail)`).
- `subscribers/` and `jobs/`: Optional cross-module event listeners and scheduled jobs.

## Track B: Simple CRUD supporting domain (`modules/tag/` pattern)

Use when the domain has no state machine:

- Flat structure: `domain/` (`record` models + `DomainError` enum), `repository/` (MyBatis `@Mapper` + repository), `commands/`, and `queries/`.
- Exempt from `Decider`; command slices call the repository directly and return `ApiResponse<T>`.
- Use `PageQuery` and `PageResult` (`LIMIT/OFFSET` in SQL + `PageResult.map(...)`) for paginated list queries.
