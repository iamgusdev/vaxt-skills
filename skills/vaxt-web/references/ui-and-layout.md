# UI, Layout, and Scrollbars

## Component and styling hierarchy

- Build interfaces with Antdv Next components and their public APIs first.
- Style spacing, sizing, and responsive layout with Tailwind CSS v4 (`@tailwindcss/vite`, `@antdv-next/tailwind/compat.css`).
- Reuse shared utilities (`border-default`, `app-current-page`) and reduced-motion tokens from `src/assets/styles/main.css` and `src/composables/useMotionPreference.ts`.
- Use `useMessage()` (`src/composables/useMessage.ts`) and `useModal()` / `useConfirmDelete()` (`src/composables/useModal.ts`) backed by root providers in `src/App.vue`.

## Scrollbars (`ElScrollbar`)

- `src/main.ts` loads `element-plus/es/components/scrollbar/style/css` once.
- Import `ElScrollbar` explicitly wherever scrolling is needed:

```ts
import { ElScrollbar } from 'element-plus/es/components/scrollbar/index'
```

- `src/layouts/default.vue` sizes the root shell to `h-dvh overflow-hidden`, computes `--app-content-height` from `--app-header-height` (`3.5rem`) and `--app-tabs-height` (`2.75rem`), and wraps sidebar navigation and right-hand content in `ElScrollbar`.
- `src/components/ScrollCard.vue` wraps Antdv Next `Card` and `ElScrollbar` (`view-class="grid min-w-full w-min content-start gap-4 p-4"`). Put each management page's query bar, table, and pagination inside one `ScrollCard` so the whole card scrolls horizontally or vertically on overflow.
- `src/components/scrollable-popups.ts` exports `AppSelect` (using `SelectPopupScrollbar.vue`) and `AppModal` (centered, `maxHeight: 'calc(100dvh - 2rem)'` via `ElScrollbar`). `useModal()` applies `renderModalPanel` automatically.

## Icons

- Dynamic menu icons: use `<MenuIcon :name="..." :fallback="..." />` (`src/components/MenuIcon.vue`, `src/utils/menu-icons.ts`), backed by the `kubaiAssets()` Vite plugin (`build/kubai-assets.ts`, virtual module `virtual:vaxt-kubai`).
- Static UI icons: import directly from `kubai-icons-vue/icons/<slug>`.
- Standard Antdv controls: import from `@antdv-next/icons`.
