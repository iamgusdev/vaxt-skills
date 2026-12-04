---
name: vaxt
description: >-
  Guides development on top of com.valcub:vaxt (Java 21 and Spring Boot 3.4.3).
  Use when implementing controllers, Result-based domain logic, JWT/captcha security,
  VaxtMessageResolver i18n, @EnableVaxtRedisson distributed locks or rate limiters,
  pagination, or overriding vaxt port beans.
---

# Vaxt Foundation Skill

Use this skill when building or modifying a Spring Boot service that depends on `com.valcub:vaxt`.

## Core rules

1. Return `ApiResponse<T>` explicitly from every `@RestController` method. Do not add response-wrapping advice.
2. Keep `com.valcub.vaxt.kernel` usage pure in domain code. Use `Result<T, E>` (`Result.ok`, `Result.err`, `fold`), `DomainError`, `DomainEvent`, `CommandOutcome<S, E>`, and `VersionedAggregate`.
3. Never use Lombok. Model DTOs, commands, queries, and events as Java 21 `record` types, and use explicit constructor injection.
4. Set `vaxt.security.jwt-secret` to at least 32 UTF-8 bytes. Application startup fails fast with `IllegalStateException` if it is missing or shorter.
5. Annotate public endpoints with `@PublicAccess` or add paths to `vaxt.security.public-paths`. Inject `CurrentUser` (or a custom subclass) and `RequestContext` directly in controller parameters; use `VaxtContext` only outside controllers (such as AOP aspects or ORM audit handlers).

## Common workflows

### Return business success or expected failure

- Map `Result<CommandOutcome<S, E>, DomainError>` in the controller with `result.fold(..., ApiResponse::fail)`.
- Throw `BizException` (or a subclass) only for exceptional business aborts outside a `Decider`. `GlobalExceptionHandler` maps both `Result.Err` and `BizException` to HTTP `200` with `ApiResponse.fail(...)`.

### Paginate queries

- Accept `PageQuery` (`page=1`, `size=20`, capped at `200`) and use `offset()` in queries.
- Return `PageResult<T>`, and convert domain/entity items to response VOs with `pageResult.map(mapperFn)`.

### Enable Redisson and Redis stores

- Add `org.redisson:redisson-spring-boot-starter` and annotate the `@SpringBootApplication` class with `@EnableVaxtRedisson`.
- `VaxtRedissonConfiguration` registers `@Primary` Redis-backed `CaptchaStore` and `TokenRevocationStore`, configures `JsonJacksonCodec` and JSON `RedisTemplate<String, Object>`, and exposes `DistributedLockHelper` and `DistributedRateLimiter`.

### Customize i18n messages

- Override any `ResponseCode` or `AuthError` key (for example `BIZ_AUTH_INVALID_CREDENTIALS`) in `src/main/resources/messages.properties` or `messages_zh_CN.properties`, or register a custom `@Bean VaxtMessageResolver`.

## References

Read the matching reference file only when you need detailed signatures or extension examples:

- [Kernel, responses, and pagination](./references/kernel-and-errors.md)
- [Security, i18n, and Redisson](./references/security-and-redisson.md)
- [Port overrides and CurrentUser subclassing](./references/customization-ports.md)

## Verification

Run the project test suite after changes:

```bash
./mvnw clean test
```
