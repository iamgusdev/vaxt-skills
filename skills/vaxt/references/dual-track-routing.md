# Dual-Track Routing

## Track A: Core complex domain (`modules/organization/`, `modules/menu/`, `modules/role/`, `modules/position/` pattern)

Use when the domain has state transitions, invariants, optimistic concurrency, or events:

- `domain/model/`: Java 21 immutable `record` (or `sealed interface` when modeling explicit lifecycle states). Implement `VersionedAggregate` only when the aggregate carries a real version counter.
- `domain/event/`: `sealed interface` implementing `DomainEvent`.
- `domain/error/`: `enum` implementing `DomainError` (`BIZ_{DOMAIN}_{REASON}`).
- `domain/rule/`: Pure `Decider` functions (`(State, Command, ...) -> Result<CommandOutcome<State, Event>, DomainError>`) with zero Spring, Web, IO, or ORM imports. Guard null/blank inputs inside the decider and preserve existing flags when optional update fields are `null`.
- `commands/` and `queries/`: One `@RestController` class per slice using sandwich orchestration (`@Transactional`, `@PreAuthorize("hasAuthority('<resource>:<action>')")`, lock/load state via `AccessRevisionPort.lockRevision()` for tree mutations -> run `Decider` -> save state with row-count check & `DuplicateKeyException` mapping + `EventPublisher.publishAll(...)` -> `result.fold(ApiResponse::ok, ApiResponse::fail)`).
- `subscribers/` and `jobs/`: Optional cross-module event listeners (annotated `@Transactional` and scoped strictly to this module's rows, e.g., `kind = 'ROLE'` vs `'POSITION'`) and scheduled jobs.

## Track B: Simple CRUD supporting domain (`modules/user/` pattern)

Use when the domain has no state machine:

- Flat structure: `domain/` (`record` models + `DomainError` enum), `repository/` (MyBatis `@Mapper` + XML + repository), `commands/`, and `queries/`.
- Exempt from `Decider`; command slices call the repository directly and return `ApiResponse<T>`.
- Use `PageQuery` and `PageResult` (`LIMIT/OFFSET` in SQL + `PageResult.map(...)`) for paginated list queries.
- Place all MyBatis SQL statements in co-located `*Mapper.xml` files in the same package as `*Mapper.java` (never put `@Select`/`@Insert`/`@Update`/`@Delete` SQL annotations in Java Mapper interfaces). `pom.xml` copies `src/main/java/**/*.xml` and `mybatis.mapper-locations` scans `classpath*:com/valcub/**/*.xml`.

## Slice DTOs, `shared/`, and `modules/auth/` conventions

- Define `public record Request(...)` and `public record Response(...)` as nested records inside each `@RestController` slice class (for example `CreateMenu`, `CreateUser`, `Login`) with a single `handle(...)` endpoint method. Do not create a separate `dto/` package.
- Put cross-domain value objects in `shared/vo/`, pure cross-domain rules in `shared/domain/`, and integration events in `shared/events/`.
- **Cross-module read-only decoupling**: Never import across `modules/<domainA>/` and `modules/<domainB>/`. For cross-module existence checks or reusable directory lookups, declare fine-grained read ports under `shared/port/` (e.g., `OrganizationReadPort`, `MenuReadPort`, `UserReadPort`) implemented by MyBatis adapters in `integrations/persistence/` rather than one monolithic port. For complex read-only list projections, `queries/` mappers may project read DTOs directly via co-located `*Mapper.xml`.
- In `modules/auth/`, only implement application-specific `Login`, `GetCurrentSession` (`/auth/me`), and `DatabaseUserCredentialsProvider`. Do not reimplement `/auth/captcha`, `/auth/refresh`, or `/auth/logout` provided by `vaxt`.
