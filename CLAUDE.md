# friend-onboarding workspace

> 给朋友的 Claude Code + DeepSeek 零基础上手包。核心创新：把"AI 使用心法"做成可分发、随安装自动生效、可持续更新的 **CLAUDE.md 产品层**。2026-06-23 起。

## 这是什么

让小白几分钟装好 Claude Code 并接上 DeepSeek（**免 Claude 会员**），且 AI 从第一天起自带小富的工作心法。

## 两条交付路线

- **脚本路线（主推）**：`installer/开始安装.html` 自动识别 OS → 双击对应脚本。Mac `install.command` / Windows `安装-Windows.bat`→`install.ps1`。直接写 `~/.claude/settings.json` 的 env 接 DeepSeek，**省掉 CC Switch**。
- **GUI 手动路线**：`windows/` `mac/` 图文教程，用 CC Switch GUI 配。教程顶部已引导用户优先走脚本路线。

## 安装后朋友得到什么

```
~/.claude/
├── CLAUDE.md              ← 心法（每次自动读，含指针记忆规范）
├── settings.json          ← DeepSeek + Claude Code hooks
├── check-update.{sh,ps1}  ← SessionStart: 自动检测小富新版
├── inject-memory.{sh,ps1} ← SessionStart: 注入 MEMORY.md 索引
├── auto-memory.{sh,ps1}   ← Stop: 记忆臃肿守卫（>80行提醒）
├── update.{command,ps1}   ← 用户说“帮我更新心法”时运行
├── memory/
│   └── MEMORY.md          ← 记忆索引（指针模式，SessionStart 注入）
└── skills/progress/       ← /progress 技能（接力用）
```

### 三个 hook

| Hook | 时机 | 作用 |
|---|---|---|
| check-update | SessionStart | curl GitHub 对比版本，有新则提醒 |
| inject-memory | SessionStart | 记忆注入上下文 |
| auto-memory | Stop | 检查 MEMORY.md 行数，超阈值提醒清理 |

### 核心功能

| 功能 | 实现 |
|---|---|
| 记忆 | 指针模式：AI 写独立文件 → 更新 MEMORY.md 索引 → SessionStart 注入 |
| 接力 | `/progress` → 写 PROGRESS.md → 新对话读接着做 |
| 更新 | 小富 git tag → GitHub Release → 朋友 Claude Code 自动提醒 |
| 离线安装 | `build-offline.sh` 下载官方 npm 原生包到 `installer/claude-code-cache/`，脚本优先包内安装 |

## 关键技术事实

- DeepSeek 接 Claude Code：`ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic`（末尾不加斜杠）+ `ANTHROPIC_AUTH_TOKEN=<key>` + 模型 env，写进 settings.json 的 `env` → **不登录、不需会员**。
- 一键脚本默认模型：`ANTHROPIC_MODEL=deepseek-v4-flash`，sonnet/haiku/subagent 都走 flash；`/model opus` 走 `deepseek-v4-pro[1m]`。
- 安装位置跟随用户目录：Mac `~/.local/bin/claude` + `~/.claude/`；Windows `%USERPROFILE%\.local\bin\claude.exe` + `%USERPROFILE%\.claude\`。Windows 通常是 C 盘，但如果用户目录迁到其他盘，会跟随 `%USERPROFILE%`。
- 公开 GitHub 小包不进 Claude Code 本体；安装时从 `claude.ai` 官方下载并重试 3 次。给无代理朋友要用 `build-offline.sh` 生成的 `claude-deepseek-offline-installer.zip`，内置 Mac/Windows 官方 npm 原生包，脚本优先从包内 `claude-code-cache/` 安装。
- `installer/claude-code-cache/` 和 `claude-deepseek-offline-installer.zip` 不进 git；Anthropic npm 包许可证为 all rights reserved，公共仓库只放离线安装机制和生成脚本。
- 心法层 = `installer/claude-md-template.md`，脚本装到 `~/.claude/CLAUDE.md`。人读版讲义 = `installer/把AI用顺-心法讲义.html`（自包含 HTML，双击浏览器打开）。
- Windows `.ps1` 写配置用 `[System.IO.File]::WriteAllText`（避免 PS 5.1 `Set-Content -Encoding UTF8` 的 BOM 坑）。
- Windows `.bat` 必须 CRLF 行尾（`build.sh` 自动修复）。
- Mac hook 用 bash 脚本，Windows hook 用 PowerShell 脚本——各自平台原生，零额外依赖。

## 构建与发布

```bash
bash build.sh                    # 生成 claude-deepseek-installer.zip
bash build-offline.sh            # 生成 claude-deepseek-offline-installer.zip（本地离线大包）
```

`build.sh` 做：清理 → md→html 转换 → CRLF 修复 → 校验 → 打包。
排除：`.DS_Store`、`讲师笔记.md`。

当前公开仓库：`https://github.com/AGI-On-The-Way/friend-onboarding`。发布必须走 `~/Desktop/friend-onboarding-release` 干净导出目录，SSH remote 使用 `git@github-agi-on-the-way:AGI-On-The-Way/friend-onboarding.git`，不要从 `/Users/Jerry/AI` monorepo 直接推公开 GitHub。

当前在线小包下载链接：`https://github.com/AGI-On-The-Way/friend-onboarding/raw/main/claude-deepseek-installer.zip`。给朋友优先发本地 `claude-deepseek-offline-installer.zip`；Release 用于正式归档，没有 GitHub CLI/token 时附件需要网页手动上传。

## 红线

- 安装包里**绝不放任何真实 API key**（脚本交互式让用户自己粘）。
- 心法层是产品灵魂、持续迭代；改它先问"对所有朋友通用吗"——投研等领域专属的别放（分层）。
- `讲师笔记.md` 只在本地，不进 git、不进 zip。

## 待办

- 私密图 3 张（DeepSeek 实名/创建 key/充值，用户自截）+ 本地图 2 张（脚本运行画面，首装时截）。
- Windows 脚本端到端真机实测（Mac 无 PowerShell；逻辑与 Mac 版同构 + 已修 BOM + CRLF + PS hooks）。
- Windows 脚本端到端真机实测通过后，才能给非技术朋友大规模分发。
