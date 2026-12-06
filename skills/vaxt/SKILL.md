---
name: vaxt
description: Guides Java 21 and Spring Boot 3.4.3 development on com.valcub:vaxt and vaxt-template projects. Use when implementing business modules, vertical slices, domain models, MyBatis mappers, Result-based logic, JWT/captcha security, VaxtMessageResolver i18n, @EnableVaxtRedisson, pagination, or tests.
---

# Vaxt

Follow these core rules whenever building or modifying a Spring Boot service on `com.valcub:vaxt` or `vaxt-template`. Read only the matching reference for the task at hand.

## Core rules

1. **DDL-first persistence**: Require exact `CREATE TABLE ...` DDL before writing SQL, MyBatis mappers, entities, or repository queries. Stop and ask when DDL is missing, and place all MyBatis SQL in co-located `*Mapper.xml` files next to `*Mapper.java`.
2. **Dual-track module design**: Route domains with state transitions, invariants, optimistic concurrency, or domain events to Track A (`domain/model`, `domain/event`, `domain/error`, pure `Decider`, sandwich `commands/`), and flat CRUD domains to Track B (flat `domain/`, `repository/`, `commands/`, `queries/`).
3. **Pure Java 21 and explicit `ApiResponse<T>`**: Use Java 21 `record` types and explicit constructor injection, and return `ApiResponse<T>` directly from every `@RestController` public method (`result.fold(..., ApiResponse::fail)`).
4. **Module isolation**: Keep each `modules/<domain>/` self-contained. Communicate across modules only through `shared/port/` read ports, `shared/events/` integration events, and `shared/domain/` pure helpers.
5. **Permission-based auth and resource-root routes**: Mount resource endpoints at `/<resource>`, protect them with `@PreAuthorize("hasAuthority('<resource>:<action>')")` (or `@PreAuthorize("isAuthenticated()")` for shared signed-in reads), read actor IDs directly from `CurrentUser.userId()` (`String`, or `VaxtContext.currentUserId()` outside controllers), and reuse `/auth/captcha`, `/auth/refresh`, and `/auth/logout` from `vaxt`.
6. **Mirror tests**: Write zero-Spring unit tests for Track A `Decider`s, `MockMvc` slice tests (including 401/403 checks), and keep `ArchitectureGuardTest` passing.

## References

- Using `com.valcub:vaxt` APIs (kernel, `ApiResponse`, pagination, i18n, Redisson, ports) -> [Vaxt library reference](./references/vaxt-library.md)
- Structuring modules, slices, `shared/` ports, ArchUnit, or tests -> [Template architecture](./references/template-architecture.md)
- Writing MyBatis XML, SQL queries, batch writes, or concurrency locks -> [Persistence and SQL](./references/persistence-and-sql.md)
- Implementing auth, `@PreAuthorize`, session revocation, or `/auth/me` -> [Security and auth](./references/security-and-auth.md)

## Verification

Run `mvn test` after changes and confirm unit tests, `MockMvc` slice tests, and `ArchitectureGuardTest` pass.
