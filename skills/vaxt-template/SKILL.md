---
name: vaxt-template
description: >-
  Architecture rules for vaxt-template projects built on com.valcub:vaxt.
  Use when adding or refactoring business modules, database mappers, vertical slices,
  domain models, or tests in a vaxt-template codebase.
---

# Vaxt Template Architecture Skill

Follow these rules whenever you add or modify code in a `vaxt-template` project. For `com.valcub:vaxt` library primitives (`Result`, `@EnableVaxtRedisson`, `VaxtMessageResolver`, security, pagination), also activate the `vaxt` skill.

## Hard guardrails

### 1. Require DDL before writing persistence code (DDL-First)

- Before writing any SQL, MyBatis `@Mapper`, entity, DO, or repository query, check whether the user or repository has provided the exact `CREATE TABLE ...` DDL.
- If the DDL is missing, stop and ask the user for it. Never guess table names, column names, types, or indexes.
- Never generate `db/migration/*.sql` (Flyway or Liquibase) under `src/main/resources/`.

### 2. Route every module by domain complexity

- **Track A (Core complex domain)**: Multi-state transitions, cross-entity invariants, optimistic locking, or domain events. Follow `modules/order/`.
- **Track B (Simple CRUD supporting domain)**: Flat CRUD with basic validation and pagination. Follow `modules/tag/`.

See [Dual-track routing](./references/dual-track-routing.md) for package layout and slice templates.

### 3. Mirror domain and slice tests

- For Track A domains, write zero-Spring, zero-Mock unit tests under `src/test/java/com/valcub/modules/<domain>/domain/` calling the `Decider` directly.
- Add `MockMvc` slice tests for new endpoints and ensure `ArchitectureGuardTest` passes.

## Engineering rules

1. **Zero Lombok**: Never use `@Data`, `@Builder`, `@RequiredArgsConstructor`, or other Lombok annotations. Use Java 21 `record` types and explicit constructor injection.
2. **Explicit `ApiResponse<T>`**: Every `@RestController` public method must return `ApiResponse<T>`.
3. **Module isolation**: Never import across `modules/<domainA>/` and `modules/<domainB>/`. Communicate via `shared/events/` or extract pure policies into `shared/domain/`.
4. **Extension placement**: Use `shared/{kernel,port}/` for project-wide contracts and `integrations/{log,persistence,security,mq,external}/` for adapters. Enable Redisson via `@EnableVaxtRedisson` on `VaxtTemplateApplication`.

See [Architecture guardrails](./references/architecture-guardrails.md) for details.

## Verification

Run the full Maven test suite (including `ArchitectureGuardTest`) after every change:

```bash
./mvnw clean test
```
