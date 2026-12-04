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
- If a MyBatis mapper uses XML, place `*Mapper.xml` in the same `repository/` package next to `*Mapper.java` (not under `src/main/resources/`). `pom.xml` copies `src/main/java/**/*.xml` and `mybatis.mapper-locations` scans `classpath*:com/valcub/**/repository/*.xml`.

## Slice DTOs, `shared/`, and `modules/auth/` conventions

- Define `public record Request(...)` and `public record Response(...)` as nested records inside each `@RestController` slice class (for example `CreateOrder`, `PayOrder`, `Login`) with a single `handle(...)` endpoint method. Do not create a separate `dto/` package.
- Put cross-domain value objects in `shared/vo/` (such as `Money`, `Email`), pure cross-domain rules in `shared/domain/`, and integration events in `shared/events/`.
- In `modules/auth/`, only implement application-specific `Login`, `GetProfile`, and `UserCredentialsProvider`. Do not reimplement `/auth/captcha`, `/auth/refresh`, or `/auth/logout` provided by `vaxt`.
