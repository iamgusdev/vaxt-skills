<p align="right">
  <a href="README.md">English</a> | <strong>简体中文</strong>
</p>

# Vaxt Skills

[`vaxt`](https://github.com/iamgusdev/vaxt)、[`vaxt-template`](https://github.com/iamgusdev/vaxt-template) 与 [`vaxt-web`](https://github.com/iamgusdev/vaxt-web) 的官方 Agent Skills 仓库。

## 包含的 Skill

- `skills/vaxt/`：`vaxt` 后端开发规范 Skill，覆盖 `com.valcub:vaxt` 底座（函数式内核、安全认证、`VaxtMessageResolver` 国际化、`@EnableVaxtRedisson`、分页与端口扩展）以及 `vaxt-template` 业务工程规范（DDL-First、双轨制领域建模、MyBatis XML、细粒度只读端口、零 Lombok 与 ArchUnit 守卫）。
- `skills/vaxt-web/`：`vaxt-web` 前端开发规范 Skill，覆盖 Vue 3、TypeScript、Vite、Tailwind CSS 与 `antdv-next` 约定，包括 Antdv Next 与 Tailwind CSS 优先原则、按需引入 Element Plus `ElScrollbar` 与 `ScrollCard`、`alovaInstance` 统一错误提示、严格 `vaxt` 后端契约、字典与扁平页面目录、显式导入、会话权限控制以及 `pnpm run ci` 门禁。

## 安装方式

### 方式一：使用 Skills CLI

```bash
npx skills add iamgusdev/vaxt-skills
```

### 方式二：手动安装（Antigravity / Cursor / Claude Code）

克隆仓库后将所需的 Skill（`skills/vaxt`、`skills/vaxt-web` 或两者）复制到工程的 `.agents/skills/` 或全局 `~/.gemini/config/skills/`：

```bash
git clone https://github.com/iamgusdev/vaxt-skills.git
mkdir -p .agents/skills
cp -R vaxt-skills/skills/vaxt vaxt-skills/skills/vaxt-web .agents/skills/
```

## 校验

修改 Skill 后运行内置校验脚本，检查 frontmatter 与引用链接：

```bash
./scripts/validate-skills.sh
```
