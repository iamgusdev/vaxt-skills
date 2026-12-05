# Contracts, Layout, and Component Patterns

## 1. HTTP, Pagination, and Auth

- **HTTP client** (`src/services/http/index.ts`):
  - Re-exports `ApiError`, `freshRequestOptions`, `getPage`, `parseTokenResponse`, `requestActivity`, and `TokenResponseType` as the single entry point.
  - `readHttpResponse`: checks `response.ok` and `body.success === true && body.code === 'OK'`, returning `body.data`.
  - `getPage<T>(endpoint, params)`: passes `PageRequest` (`page`, `size`) plus query filters directly to `alova.Get<PageResult<T>>`.
  - `parseTokenResponse`: accepts `{ token: string, expiresIn?: number }` and returns `{ accessToken, expiresIn }`.
- **Auth** (`src/services/auth/index.ts`, `src/stores/auth.ts`):
  - `AuthSession` stores `{ accessToken }` under `vaxt.authSession` in `sessionStorage`.
  - Refresh and logout serialize via `withRefreshSessionLock` (`navigator.locks.request('vaxt:refresh', run)`).
- **Proxy** (`vite.config.ts`):
  - `/api` proxies to `process.env.VITE_API_TARGET ?? 'http://localhost:8080'` with `/api` prefix stripped.
- **Resource endpoints & permissions**:
  - Service endpoints map directly to resource roots (`/users`, `/menus`, `/organizations`, `/roles`, `/positions`) without a `/system` prefix.
  - Permission checks (`useSystemPermissions`) format codes as `${area}:${operation}` (e.g., `users:query`, `roles:update`) without a `system:` prefix.

## 2. Directory Responsibilities

| Directory | Contents |
| --- | --- |
| `src/assets/` | `styles/main.css`, `images/` |
| `src/components/` | Flat `PascalCase` reusable UI components (`DataTree.vue`, `ListPagination.vue`, `MenuIcon.vue`, `NodeKindLabel.vue`) |
| `src/composables/` | Flat `use*.ts` composables (`useListPagination.ts`, `useLoginForm.ts`, `useModal.ts`, etc.) |
| `src/constants/` | Shared UI & domain constants (`menus.ts`) |
| `src/layouts/` | Layout shells (`default.vue`) plus `_components/` for layout-only shell modules (`AppHeader.vue`, `AppNavigation.vue`, `AppBreadcrumb.vue`, `AppMenuTabs.vue`) |
| `src/pages/` | Flat route entry `.vue` files plus flat `_components/` for page-scoped split components |
| `src/services/` | `auth/`, `http/`, and one folder per backend resource (`menus/`, `organizations/`, `positions/`, `roles/`, `users/`) |
| `src/stores/` | `auth.ts`, `session-profile.ts` |
| `src/types/` | Cohesive domain & shared TypeScript interfaces (`common.ts`, `auth.ts`, `access-group.ts`, `menu.ts`, `organization.ts`, `user.ts`) |
| `src/utils/` | Pure helpers (`table-columns.ts`, `tree-records.ts`, `menu-icons.ts`) |

## 3. Adding a New Page / Module

1. Add types in `src/types/<domain>.ts` and API client in `src/services/<domain>/index.ts` (returning `Promise<PageResult<T>>`, `Promise<{ id: string }>`, or `Promise<void>`).
2. Add flat page component `src/pages/<domain>.vue` with explicit `antdv-next` and `@/components/*` imports.
3. Gate actions with `useSystemPermissions` (`allowed(...)`) or `hasPermission(...)`.
4. Add unit tests (`*.test.ts`) for any new service/composable logic and run `pnpm run ci`.
