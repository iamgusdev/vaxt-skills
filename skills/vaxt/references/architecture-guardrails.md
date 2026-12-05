# Architecture Guardrails

## ArchUnit rules (`ArchitectureGuardTest`)

- `domain/` packages must not depend on any of these packages:
  - Frameworks and serialization: `org.springframework..`, `jakarta.servlet..`, `jakarta.validation..`, `com.fasterxml.jackson..`
  - Persistence and Redis: `org.apache.ibatis..`, `org.mybatis..`, `org.redisson..`, `org.springframework.data.redis..`, `java.sql..`
  - Outer layers: `..repository..`, `..commands..`, `..queries..`, `..integrations..`, `..infra..`
- Keep Jakarta Validation (`@NotBlank`, `@Min`, `@Valid`) and Jackson annotations on slice `Request`/`Response` records, never inside `domain/`.
- `modules/<domainA>/` must not depend directly on `modules/<domainB>/`.
- `@RestController` public methods must explicitly return `com.valcub.vaxt.model.ApiResponse`.

## Environment, secrets, and test runner

- Store local overrides in `.env` (copied from `.env.example`, excluded in `.gitignore`).
- `application.yml` imports `.env` via `spring.config.import: optional:file:.env[.properties]`.
- Never commit `.env` or hardcode `vaxt.security.jwt-secret`.
- Configure `maven-dependency-plugin` (`properties` goal) and `maven-surefire-plugin` with `<argLine>-javaagent:${net.bytebuddy:byte-buddy-agent:jar} -XX:+EnableDynamicAgentLoading</argLine>` in `pom.xml` so Mockito inline mock maker works reliably on Java 21–25.
