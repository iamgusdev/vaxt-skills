---
name: vaxt-web
description: Guides Vue 3, TypeScript, Vite, Tailwind CSS, and Antdv Next frontend development on vaxt-web for vaxt and vaxt-template backends. Use when adding or updating pages, layouts, scrollbars, services, composables, dictionary inputs, auth/session handling, pagination, or running CI checks in vaxt-web.
---

# Vaxt Web

Follow these core rules whenever working in `vaxt-web`. Read only the matching reference for the task at hand.

## Core rules

1. **Antdv Next and Tailwind CSS first**: Build pages, components, and layouts with Antdv Next components and public APIs, using Tailwind CSS v4 for spacing, sizing, and responsive layout. Write custom components or CSS only when neither meets the requirement.
2. **Element Plus `ElScrollbar` for scrollbars**: Import `ElScrollbar` on demand from `element-plus/es/components/scrollbar/index` (stylesheet loaded once in `src/main.ts`). Wrap each management page's query bar, table, and pagination inside one `ScrollCard`, and use `AppSelect` and `AppModal` for scrollable popups.
3. **Centralized error reporting and contextual feedback**: Let `alovaInstance` report `ApiError` failures once through Antdv Next's context message instance. Handle recovery (preserving drafts) and inline field validation in pages, and call `useMessage()` and `useModal()` / `useConfirmDelete()` for notifications and dialogs.
4. **Direct `vaxt` contracts**: Parse responses with `readHttpResponse` (`success === true && code === 'OK'`), paginate with `getPage` (`page`, `size`, `items`, `total`), call resource endpoints at `/<resource>`, authorize with `<resource>:<action>`, and pass `params: { revision }` on versioned writes.
5. **Flat pages, explicit imports, and tracked tests**: Keep `src/pages/` flat with page-scoped components under `src/pages/_components/`, organize shared code by role (`src/components/`, `src/composables/`, `src/services/`, `src/stores/`, `src/types/`, `src/utils/`), import every component explicitly, and keep `*.test.ts` tracked in Git.

## References

- Building UI, layouts, scrollbars, modals, or icons -> [UI, layout, and scrollbars](./references/ui-and-layout.md)
- Writing API services, error handling, auth refresh, or routes -> [HTTP, auth, and routing](./references/http-and-auth.md)
- Adding pages, dictionary inputs, or admin composables -> [Page patterns and directory layout](./references/page-patterns.md)

## Verification

Run the full CI gate after every change:

```bash
pnpm run ci
```

This runs `pnpm lint`, `pnpm typecheck`, `pnpm knip`, `pnpm test`, and `pnpm build`.
