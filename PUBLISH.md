# friend-onboarding 发布手册

> 目标：把本项目发布成一个独立 GitHub repo + 一个可下载的 `claude-deepseek-installer.zip`。  
> 重要：当前目录在 `~/AI` monorepo 里，**不要直接从 `/Users/Jerry/AI` 推公开仓库**。

## 当前发布信息

| 项 | 值 |
|---|---|
| GitHub repo | `https://github.com/AGI-On-The-Way/friend-onboarding` |
| SSH remote | `git@github-agi-on-the-way:AGI-On-The-Way/friend-onboarding.git` |
| 发布目录 | `~/Desktop/friend-onboarding-release` |
| 当前版本 | `v1.3` |
| 在线小包链接 | `https://github.com/AGI-On-The-Way/friend-onboarding/raw/main/claude-deepseek-installer.zip` |
| 本地离线大包 | `~/AI/workspaces/friend-onboarding/claude-deepseek-offline-installer.zip` |
| 已有 Release | `https://github.com/AGI-On-The-Way/friend-onboarding/releases/tag/v1` |

本机 `~/.ssh/config` 已有 `github-agi-on-the-way` Host，使用 `~/.ssh/id_ed25519_agi_on_the_way` 推送到 `AGI-On-The-Way` 账号。

## 0. 发布前检查

在 `friend-onboarding` 目录执行：

```bash
cd ~/AI/workspaces/friend-onboarding
bash build.sh
bash -n installer/install.command installer/update.command installer/check-update.sh installer/inject-memory.sh installer/auto-memory.sh
python3 -m py_compile build/md2html.py
unzip -l claude-deepseek-installer.zip
```

确认：

- zip 里有根目录 `开始安装.html`
- zip 里有 `installer/install.command`
- zip 里有 `installer/安装-Windows.bat`
- zip 里没有 `讲师笔记.md`
- zip 里没有任何真实 API key

给没有代理的朋友必须额外生成离线大包：

```bash
bash build-offline.sh
unzip -l claude-deepseek-offline-installer.zip | grep claude-code-cache
```

离线大包会包含 Mac arm64/x64 + Windows x64/arm64 的 Anthropic 官方 npm 原生包。`installer/claude-code-cache/` 不进 git。

## 1. 确认 GitHub 地址

决定公开仓库地址，例如：

```text
https://github.com/AGI-On-The-Way/friend-onboarding
```

然后把下面 4 个文件里的 owner/repo 改成真实值：

- `installer/check-update.sh`
- `installer/check-update.ps1`
- `installer/update.command`
- `installer/update.ps1`

要改的变量：

```bash
GITHUB_USER="AGI-On-The-Way"
REPO="friend-onboarding"
BRANCH="main"
```

PowerShell 版对应：

```powershell
$githubUser = "AGI-On-The-Way"
$repo = "friend-onboarding"
$branch = "main"
```

改完后重新打包：

```bash
bash build.sh
```

## 2. 导出一个干净发布目录

不要在 monorepo 里直接 `gh repo create --source=.`。用干净目录：

```bash
SRC="$HOME/AI/workspaces/friend-onboarding"
OUT="$HOME/Desktop/friend-onboarding-release"

rm -rf "$OUT"
mkdir -p "$OUT"
rsync -a "$SRC/" "$OUT/" \
  --exclude ".git" \
  --exclude ".claude" \
  --exclude ".codex" \
  --exclude ".hermes" \
  --exclude "build/__pycache__" \
  --exclude "installer/claude-code-cache" \
  --exclude "claude-deepseek-offline-installer.zip" \
  --exclude "installer/讲师笔记.md"

cd "$OUT"
git init
git branch -M main
git add .
git commit -m "Release v1.3"
```

## 3. 创建 GitHub 仓库

如果已安装并登录 GitHub CLI：

```bash
gh auth status
gh repo create AGI-On-The-Way/friend-onboarding \
  --public \
  --source=. \
  --remote=origin \
  --push
```

如果不用 GitHub CLI，就在 GitHub 网页手动创建空仓库，然后：

```bash
git remote add origin git@github-agi-on-the-way:AGI-On-The-Way/friend-onboarding.git
git push -u origin main
```

## 4. 创建 Release

如果只是修文案或小版本，先确保 `main` 上的 `claude-deepseek-installer.zip` 已更新；README 的主下载链接走 `raw/main`，朋友不会拿到旧包。

```bash
VERSION=v1.3
git tag "$VERSION"
git push origin "$VERSION"

gh release create "$VERSION" claude-deepseek-installer.zip \
  --title "friend-onboarding $VERSION" \
  --notes "Claude Code + DeepSeek 一键上手包：安装脚本、心法层、自动更新、记忆索引和 /progress 接力。"
```

如果不用 GitHub CLI，就去 GitHub 网页：

1. 打开 repo 的 Releases
2. 点 Draft a new release
3. Tag 填新版本号，例如 `v1.3`
4. 上传 `claude-deepseek-installer.zip`
5. Publish release

## 5. 验证自动更新链路

发布后确认 raw URL 可访问：

```bash
curl -fsSL "https://raw.githubusercontent.com/AGI-On-The-Way/friend-onboarding/main/installer/claude-md-template.md" \
  | grep FRIEND_ONBOARDING_VERSION
```

能看到版本号才算自动更新链路打通。

## 6. 给朋友的话术

有代理/能访问 `claude.ai` 的人可以发在线小包直链，不要发整个源码仓库：

```text
https://github.com/AGI-On-The-Way/friend-onboarding/raw/main/claude-deepseek-installer.zip
```

没有代理的朋友发本地离线大包 `claude-deepseek-offline-installer.zip`，不要让他们下载在线小包。

一句话：

> 解压 zip 后，先双击 `开始安装.html`，按页面一步步做。Key 只存在自己电脑，不要发给任何人。

## 7. 发新版

1. 改 `installer/claude-md-template.md`
2. 把 `FRIEND_ONBOARDING_VERSION` 改成新版本，例如从 `v1.3` 改到 `v1.4`
3. `bash build.sh`
4. rsync 到干净发布目录，提交并推 `main`
5. 需要正式归档时再打 tag、发 Release；没有 GitHub CLI/token 时，Release 附件需要在网页上传

朋友下次打开 Claude Code 时，会看到更新提醒；他说“帮我更新心法”后，Claude 会运行本机 `~/.claude/update.command` 或 `~/.claude/update.ps1`。
