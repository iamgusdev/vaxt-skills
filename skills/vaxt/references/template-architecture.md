# Template Architecture (`vaxt-template`)

## Dual-track routing

### Track A: Core complex domain

Use when the domain has state transitions, invariants, optimistic concurrency, or domain events:

- `domain/model/`: Immutable Java 21 `record` (or `sealed interface` for explicit lifecycle states). Implement `VersionedAggregate` when the aggregate carries a real version counter.
- `domain/event/`: `sealed interface` implementing `DomainEvent`.
- `domain/error/`: `enum` implementing `DomainError` (`BIZ_{DOMAIN}_{REASON}`).
- `domain/rule/`: Pure `Decider` functions (`(State, Command, ...) -> Result<CommandOutcome<State, Event>, DomainError>`) with zero framework, IO, or ORM imports. Guard null/blank inputs inside the decider and preserve existing flags when optional update fields are `null`.
- `commands/` and `queries/`: `@RestController` slices using sandwich orchestration (`@Transactional`, `@PreAuthorize`, lock/load state -> run `Decider` -> persist + `EventPublisher.publishAll(...)` -> `result.fold(ApiResponse::ok, ApiResponse::fail)`).
- `subscribers/` and `jobs/`: Optional `@Transactional` cross-module event listeners scoped strictly to the module's own rows, and scheduled jobs.

### Track B: Simple CRUD supporting domain

Use when the domain has no state machine:

- Flat structure: `domain/` (`record` models + `DomainError` enum), `repository/` (MyBatis `@Mapper` + XML + repository), `commands/`, and `queries/`.
- Command slices call the repository directly and return `ApiResponse<T>`.
- When a Track B domain needs concurrency or snapshots (as in `modules/dictionary/`), combine the flat layout with per-row `revision` checks, UUID catalog/tree version locks, transactional draft saves, and versioned Redis caching (`ObjectProvider<RedissonClient>` fallback in H2 tests).

## Slice DTOs and `shared/` packages

- Define `public record Request(...)` and `public record Response(...)` as nested records inside single-endpoint `@RestController` slices with a `handle(...)` method. Keep Jakarta Validation (`@NotBlank`, `@Min`, `@Valid`) and Jackson annotations on slice `Request`/`Response` records.
- Grouped controllers fit tightly cohesive resource families, and strict `JsonNode` parsers (such as `DictionaryRequest`) fit endpoints that enforce strict JSON types.
- Place cross-domain value objects in `shared/vo/`, pure cross-domain tree helpers (`DirectoryTree`, `TreeNode`) in `shared/domain/`, shared authenticated read endpoints (`GetDictionaryOptions`) in `shared/queries/`, and integration events in `shared/events/`.
- Declare fine-grained cross-module read ports in `shared/port/` (`OrganizationReadPort`, `MenuReadPort`, `UserReadPort` including PII-free `UserIdentity` exact-match lookups, `AccessRevisionPort`, `DictionaryReadPort`, `DictionaryOptionsQuery`), implemented in `integrations/persistence/` or inside the owning module's `repository/` package. Return `List.of()` for empty ID sets and expose explicit `listAll()` where full lists are required.

## ArchUnit and test runner (`ArchitectureGuardTest`, `pom.xml`)

- `domain/` packages stay pure Java: zero dependencies on Spring, Jakarta Servlet/Validation, Jackson, MyBatis, Redisson, Redis, `java.sql`, or outer packages (`repository`, `commands`, `queries`, `integrations`, `infra`).
- `modules/<domainA>/` stays isolated from `modules/<domainB>/`.
- Every `@RestController` public method explicitly returns `com.valcub.vaxt.model.ApiResponse`.
- Configure `maven-dependency-plugin` (`properties` goal) and `maven-surefire-plugin` with `<argLine>-javaagent:${net.bytebuddy:byte-buddy-agent:jar} -XX:+EnableDynamicAgentLoading</argLine>` so Mockito inline mocks run cleanly on Java 21–25.
