<p align="right">
  <strong>English</strong> | <a href="README.zh-CN.md">简体中文</a>
</p>

# Vaxt Skills

Official Agent Skills repository for [`vaxt`](https://github.com/iamgusdev/vaxt), [`vaxt-template`](https://github.com/iamgusdev/vaxt-template), and [`vaxt-web`](https://github.com/iamgusdev/vaxt-web).

## Included skills

- `skills/vaxt/`: Agent Skill for `com.valcub:vaxt` and `vaxt-template`. Covers DDL-first guardrails, dual-track routing, MyBatis XML placement, cross-module read ports, security, i18n, `@EnableVaxtRedisson`, pagination, and ArchUnit rules.
- `skills/vaxt-web/`: Agent Skill for `vaxt-web` (Vue 3, TypeScript, Vite, Tailwind CSS, and `antdv-next`). Covers Antdv Next + Tailwind CSS priority, on-demand Element Plus `ElScrollbar` and `ScrollCard`, centralized `alovaInstance` error reporting, strict `vaxt` backend contracts, dictionaries, flat page layout, explicit imports, session permission checks, and the `pnpm run ci` gate.

## Installation

### Option 1: Skills CLI

```bash
npx skills add iamgusdev/vaxt-skills
```

### Option 2: Manual installation (Antigravity, Cursor, Claude Code)

Clone this repository and copy or symlink the skills you need (`vaxt`, `vaxt-web`, or both) into your project `.agents/skills/` or global `~/.gemini/config/skills/` directory:

```bash
git clone https://github.com/iamgusdev/vaxt-skills.git
mkdir -p .agents/skills
cp -R vaxt-skills/skills/vaxt vaxt-skills/skills/vaxt-web .agents/skills/
```

## Validation

Run the included link and frontmatter validator before committing skill changes:

```bash
./scripts/validate-skills.sh
```
