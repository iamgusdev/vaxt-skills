---
name: vaxt
description: Guides Java 21 and Spring Boot 3.4.3 development on com.valcub:vaxt and vaxt-template projects. Use when implementing business modules, vertical slices, domain models, MyBatis mappers, Result-based logic, JWT/captcha security, VaxtMessageResolver i18n, @EnableVaxtRedisson, pagination, or tests.
---

# Vaxt Development Skill

Follow these guardrails and patterns whenever building or modifying a Spring Boot service on `com.valcub:vaxt` or `vaxt-template`.

## Hard guardrails

1. **Require DDL before persistence code (DDL-First)**: Never write SQL, MyBatis `@Mapper`, entity, or repository queries until exact `CREATE TABLE ...` DDL is provided. Stop and ask if missing; never guess tables or columns, and never create `db/migration/*.sql` under `src/main/resources/`.
2. **Route modules by domain complexity (Dual-Track)**:
   - **Track A (Core complex domain)**: Multi-state transitions, invariants, optimistic locking, or events (`modules/organization/`, `modules/menu/`, `modules/role/`, `modules/position/`). Use `sealed interface` (`VersionedAggregate`), `DomainEvent`, `DomainError`, pure `Decider`, and sandwich orchestration in `commands/`.
   - **Track B (Simple CRUD supporting domain)**: Flat CRUD without state machines (`modules/user/`). Use flat `domain/` (`record` + `DomainError`) and `repository/`, exempt from `Decider`.
   - See [Dual-track routing](./references/dual-track-routing.md) for exact package layout and slice templates.
3. **Mirror tests**: Write zero-Spring, zero-Mock unit tests under `src/test/java/com/valcub/modules/<domain>/domain/` for Track A `Decider`s, add `MockMvc` slice tests, and ensure `ArchitectureGuardTest` passes.

## Engineering and foundation rules

1. **Zero Lombok**: Use Java 21 `record` types and explicit constructor injection.
2. **Explicit `ApiResponse<T>`**: Every `@RestController` public method must explicitly return `ApiResponse<T>` (`result.fold(..., ApiResponse::fail)`). Do not add response-wrapping advice; both `Result.Err` and `BizException` map to HTTP `200`.
3. **MyBatis XML placement**: Put all SQL in co-located `*Mapper.xml` files next to `*Mapper.java` (never `@Select`/`@Insert`/`@Update`/`@Delete` on interfaces). `mybatis.mapper-locations` scans `classpath*:com/valcub/**/*.xml`, and `@MapperScan` covers `com.valcub.modules` and `com.valcub.integrations.persistence`.
4. **Module isolation and cross-module reads**: Never import across `modules/<domainA>/` and `modules/<domainB>/`, and never write/delete another module's tables in SQL. Use `shared/events/` + `subscribers/` for cross-module writes, and fine-grained read ports in `shared/port/` (`OrganizationReadPort`, `MenuReadPort`, `UserReadPort`) implemented in `integrations/persistence/` for cross-module reads.
5. **Security and context**: Set `vaxt.security.jwt-secret` to at least 32 UTF-8 bytes without hardcoded fallback defaults. Annotate public endpoints with `@PublicAccess`; inject `CurrentUser` and `RequestContext` in controllers (`VaxtContext` outside controllers). Implement `UserCredentialsProvider` (`DatabaseUserCredentialsProvider`), `Login`, and `/auth/me` (`GetCurrentSession`); reuse `/auth/captcha`, `/auth/refresh`, and `/auth/logout` from `vaxt`.
6. **Pagination, Redisson, and i18n**: Use `PageQuery` (`page=1`, `size=20`, max `200`) and `PageResult<T>.map(...)`. Enable Redis/Redisson stores and `DistributedLockHelper`/`DistributedRateLimiter` via `@EnableVaxtRedisson`. Override `ResponseCode`/`AuthError` keys in `messages*.properties` or via `@Bean VaxtMessageResolver`.

## References

Read only the matching reference when detailed signatures or templates are needed:

- [Dual-track routing and cross-module reads](./references/dual-track-routing.md)
- [Architecture guardrails](./references/architecture-guardrails.md)
- [Kernel, responses, and pagination](./references/kernel-and-errors.md)
- [Security, i18n, and Redisson](./references/security-and-redisson.md)
- [Port overrides and CurrentUser subclassing](./references/customization-ports.md)

## Verification

Run the full Maven test suite (including `ArchitectureGuardTest`) after changes:

```bash
./mvnw clean test
```
