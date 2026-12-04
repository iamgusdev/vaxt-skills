# Architecture Guardrails

## ArchUnit rules (`ArchitectureGuardTest`)

- `domain/` packages must have zero dependencies on Spring, Web, IO, or ORM frameworks.
- `modules/<domainA>/` must not depend directly on `modules/<domainB>/`.
- `@RestController` public methods must explicitly return `com.valcub.vaxt.model.ApiResponse`.

## Environment and secrets

- Store local overrides in `.env` (copied from `.env.example`, excluded in `.gitignore`).
- `application.yml` imports `.env` via `spring.config.import: optional:file:.env[.properties]`.
- Never commit `.env` or hardcode `vaxt.security.jwt-secret`.
