# HTTP, Auth, and Routing

## HTTP client and response contract

- Entry point: `src/services/http/index.ts` exports `alovaInstance` (default), `ApiError`, `freshRequestOptions`, `getPage`, `parseTokenResponse`, `requestActivity`, `setRequestErrorMessage`, `TokenResponseType`, and `withRefreshSessionLock`.
- `readHttpResponse` (`src/services/http/http-response.ts`) verifies `response.ok` and `body.success === true && body.code === 'OK'`, returning `body.data`.
- Type write service methods explicitly as `Promise<{ id: string }>` or `Promise<void>`.
- Paginate with `getPage<T>(endpoint, params)` using `PageRequest` (`page`, `size`) and `PageResult<T>` (`items`, `total`).
- Pass `params: { revision }` (`Versioned<T>`) on versioned mutations.
- `vite.config.ts` proxies `/api` to `process.env.VITE_API_TARGET ?? 'http://localhost:8080'` with the `/api` prefix stripped.

## Centralized error reporting

- `src/App.vue` wires `setRequestErrorMessage` to `message.useMessage()`.
- `alovaInstance` (`src/services/http/request-errors.ts`) reports each `ApiError` once per instance, skipping `meta.silent`, `REQUEST_ABORTED`, and stale `sessionGeneration` requests.
- Non-`ApiError` causes normalize to `REQUEST_ABORTED`, `REQUEST_TIMEOUT`, `INVALID_RESPONSE`, or `NETWORK_ERROR`.
- Pages focus on recovery behavior (keeping form drafts, inline field validation) and let `alovaInstance` handle request failure toasts.

## Auth, token refresh, and routing

- `src/services/auth/index.ts` targets `VaxtAuthController`: `/auth/captcha` returns `{ data: { captchaId, content } }`, and `/auth/login` and `/auth/refresh` return `{ token, expiresIn }` parsed via `parseTokenResponse`.
- `useAuthStore()` (`src/stores/auth.ts`) stores `{ accessToken }` under `vaxt.authSession` in `sessionStorage` and tracks `sessionGeneration` (`setSession` increments it; `rotateAccessToken` preserves it).
- `fetchWithAuthRetry` intercepts HTTP `401`, serializes refresh through `withRefreshSessionLock` (`navigator.locks.request('vaxt:refresh', run)` with in-process fallback), verifies `tokenAccountId` matches before rotating, and retries once.
- `src/router/index.ts` resolves dynamic menu routes via `resolvePageComponent(path)` (`import.meta.glob(['../pages/**/*.vue', '!../pages/**/_*/**'])`) and drives `<KeepAlive>` caching via `isMenuRoute(name)` for `menu.cacheable` pages.
- `watch(auth.session, ...)` redirects to `/login` when the session clears; `src/router/login-redirect.ts` validates safe internal redirect paths.

## Endpoints and permissions

- Mount resource API calls at `/<resource>`.
- Authorize UI actions with `<resource>:<action>` via `useSystemPermissions(area)` (`allowed(...)`) or `hasPermission(...)` from `useSessionProfile()`, using `v-if="allowed(...)"` to control element visibility.
