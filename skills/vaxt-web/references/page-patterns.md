# Page Patterns and Directory Layout

## Directory responsibilities

| Directory | Role |
| --- | --- |
| `build/` | Custom Vite plugins (`kubai-assets.ts`) |
| `src/assets/` | Global stylesheet (`styles/main.css`) and static images (`images/`) |
| `src/components/` | Flat `PascalCase` shared UI components (`ScrollCard.vue`, `scrollable-popups.ts`, `DataTree.vue`, `DictionarySelect.vue`, `DictionarySwitch.vue`, `ListPagination.vue`, `MenuIcon.vue`, `NodeKindLabel.vue`, `SystemEditorLoading.vue`) |
| `src/composables/` | Flat `use*.ts` composables for permissions, actions, editors, pagination, dialogs, trees, auth, and motion |
| `src/layouts/` | Layout shells (`default.vue`) and layout-only `_components/` |
| `src/pages/` | Flat route `.vue` pages and page-scoped `_components/` |
| `src/router/` | Dynamic route resolution (`index.ts`) and login redirect helpers (`login-redirect.ts`) |
| `src/services/` | `auth/`, `http/`, shared `dictionary-options.ts`, and one folder per backend resource |
| `src/stores/` | Module-singleton Vue stores (`shallowRef` / `readonly`: `auth.ts`, `dictionary-options.ts`, `session-profile.ts`) |
| `src/types/` | Shared and per-domain TypeScript interfaces (`common.ts`, `auth.ts`, `<domain>.ts`) |
| `src/utils/` | Pure helpers (`dictionary-values.ts`, `menu-icons.ts`, `table-columns.ts`, `tree-records.ts`) |

## Shared dictionary options

- `watchDictionarySession` in `src/App.vue` preloads `GET /dictionary-options` on sign-in and retries on route change after failures.
- Read cached options with `useDictionaryOptions()` (`src/stores/dictionary-options.ts`). Dictionary write services call `refreshDictionaryOptions()` automatically.
- Render dictionary controls with `DictionarySelect.vue`, `DictionarySwitch.vue`, and `dictionaryLabel` / `dictionaryChoices` (`src/utils/dictionary-values.ts`) so disabled or unlisted existing values stay readable.

## Admin composables

- `useSystemPermissions(area)`: returns `{ permission, allowed }` for `${area}:${operation}`.
- `useSystemAction()`: serializes mutations (`writing`), relies on `alovaInstance` for `ApiError` toasts in `run()`, and refreshes session profile plus page data in `changed()`.
- `useSystemEditor()` + `SystemEditorLoading.vue`: race-safe `'loading' | 'ready'` inline editor state machine so forms open immediately while option requests finish.
- `useListPagination(fetchPage, initialPageSize = 10)`: paginated table state with automatic clamping to `lastPage` after deletions.
- `useDictionaryCatalog()` and `useTreeData()`: tree loading with request-generation race protection.

## Adding a new page

1. Add domain types in `src/types/<domain>.ts` (extending `SystemArea` in `src/types/common.ts` for permissioned areas) and API methods in `src/services/<domain>/index.ts`.
2. Add a flat route page `src/pages/<domain>.vue` (placing split forms in `src/pages/_components/`) wrapped in `ScrollCard`, using Antdv Next, Tailwind CSS, `AppSelect`, `AppModal`, and explicit imports.
3. Gate actions with `useSystemPermissions` and execute mutations through `useSystemAction()`.
4. Add unit tests (`*.test.ts`) for new service, store, or composable logic and run `pnpm run ci`.
