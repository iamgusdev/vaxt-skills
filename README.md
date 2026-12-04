<p align="right">
  <strong>English</strong> | <a href="README.zh-CN.md">简体中文</a>
</p>

# Vaxt Skills

Official Agent Skills repository for [`vaxt`](https://github.com/iamgusdev/vaxt) and [`vaxt-template`](https://github.com/iamgusdev/vaxt-template).

## Included Skill

- `skills/vaxt/`: Unified Agent Skill for `com.valcub:vaxt` and `vaxt-template` — covering DDL-First guardrails, Dual-Track Routing, MyBatis XML placement, cross-module read ports, security, i18n, `@EnableVaxtRedisson`, pagination, and ArchUnit rules.

## Installation

### Option 1: Skills CLI

```bash
npx skills add iamgusdev/vaxt-skills
```

### Option 2: Manual Installation (Antigravity / Cursor / Claude Code)

Clone this repository and copy or symlink the `vaxt` skill into your project `.agents/skills/` or global `~/.gemini/config/skills/` directory:

```bash
git clone https://github.com/iamgusdev/vaxt-skills.git
mkdir -p .agents/skills
cp -R vaxt-skills/skills/vaxt .agents/skills/
```

## Validation

Run the included link and frontmatter validator before committing skill changes:

```bash
./scripts/validate-skills.sh
```
