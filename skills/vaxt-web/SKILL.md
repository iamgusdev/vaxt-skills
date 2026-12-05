---
name: vaxt-web
description: Guides Vue 3, TypeScript, Vite, and antdv-next frontend development on vaxt-web for vaxt / vaxt-template backends. Use when adding pages, services, composables, auth/session handling, pagination, or running CI checks in vaxt-web.
---

# Vaxt Web Development Skill

Follow these guardrails whenever building or modifying `vaxt-web`.

## Hard guardrails

1. **Strict `vaxt` backend contracts (no shims)**:
   - `readHttpResponse` accepts only `body.success === true && body.code === 'OK'` and returns `body.data` directly. Never add `code === 'SUCCESS'` fallbacks or implicit `{ id }` unwrapping; type write endpoints explicitly as `Promise<{ id: string }>` or `Promise<void>`.
   - Pagination uses `page`, `size`, `items`, `total` (`PageRequest` / `PageResult` via `getPage`). Never introduce `pageNum`, `pageSize`, or `pages` mapping.
   - Auth targets `VaxtAuthController` directly: `/auth/captcha` returns JSON `{ data: { captchaId, content } }`, `/auth/login` and `/auth/refresh` return `{ token, expiresIn }`, and refresh/logout rely on `same-origin` HttpOnly cookies serialized under `vaxt:refresh`. Never invent `refreshSessionId` or `X-Refresh-Session`.
   - Backend resource endpoints and permission codes carry **no** `/system` or `system:` prefix: call `/users`, `/menus`, `/organizations`, `/roles`, `/positions` and check `${area}:${operation}` (e.g., `users:query`, `menus:create`).
2. **Decouple directories from menu hierarchy**:
   - Keep `src/pages/` flat (`index.vue`, `login.vue`, `menus.vue`, `organizations.vue`, `positions.vue`, `roles.vue`, `users.vue`), placing large single-page components under `src/pages/_components/` (excluded by `!../pages/**/_*/**` in `src/router/index.ts`, which resolves dynamic routes via `resolvePageComponent(path)`).
   - Never create `pages/system/`, `components/system/`, `composables/system/`, or `types/system/` mirrors. Place files by role: `src/assets/`, `src/components/` (flat `PascalCase` shared components), `src/composables/`, `src/layouts/`, `src/services/`, `src/stores/`, `src/types/`, `src/utils/`.
3. **Explicit imports and minimal dependencies**:
   - Import every `antdv-next` and local component explicitly. Never re-enable `unplugin-vue-components` auto-imports or add `element-plus`.
   - Control UI permission visibility with `v-if="allowed(...)"` or `hasPermission(...)` from `useSessionProfile()`. Do not add a `v-permission` directive.
4. **Track tests and pass the full CI gate**:
   - Keep all `*.test.ts` files tracked in Git (never ignore them in `.gitignore`) and avoid chained type assertions (`as unknown as T`) so `eslint` (`antislop: true`, `pnpm: true`) passes.

## References

- [Contracts, layout, and component patterns](./references/contracts-and-layout.md)

## Verification

Run the full CI gate after every change:

```bash
pnpm run ci
```

This runs `eslint .`, `vue-tsc --noEmit`, `knip`, `vitest run`, and `vue-tsc -b && vite build`.
