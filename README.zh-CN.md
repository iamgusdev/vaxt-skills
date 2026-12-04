<p align="right">
  <a href="README.md">English</a> | <strong>简体中文</strong>
</p>

# Vaxt Skills

[`vaxt`](https://github.com/iamgusdev/vaxt) 与 [`vaxt-template`](https://github.com/iamgusdev/vaxt-template) 的官方 Agent Skills 仓库。

## 包含的 Skills

- `skills/vaxt/`：`com.valcub:vaxt` 底座库开发指南，涵盖函数式内核、安全认证、`VaxtMessageResolver` 国际化、`@EnableVaxtRedisson`、分页契约与端口扩展。
- `skills/vaxt-template/`：`vaxt-template` 业务工程开发规范，涵盖 DDL-First 防字段幻觉、双轨制领域建模、垂直切片、零 Lombok 与 ArchUnit 守卫。

## 安装方式

### 方式一：使用 Skills CLI

```bash
npx skills add iamgusdev/vaxt-skills
```

### 方式二：手动安装（Antigravity / Cursor / Claude Code）

克隆仓库后将 `skills/` 下的目录复制到工程的 `.agents/skills/` 或全局 `~/.gemini/config/skills/`：

```bash
git clone https://github.com/iamgusdev/vaxt-skills.git
mkdir -p .agents/skills
cp -R vaxt-skills/skills/vaxt .agents/skills/
cp -R vaxt-skills/skills/vaxt-template .agents/skills/
```

## 校验

修改 Skill 后运行内置校验脚本，检查 frontmatter 与引用链接：

```bash
./scripts/validate-skills.sh
```
