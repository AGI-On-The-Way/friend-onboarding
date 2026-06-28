#!/bin/bash
# ============================================================
#  一键安装 Claude Code + DeepSeek（小富版）
#  双击运行。做五件事：装 Claude Code、接上 DeepSeek、放好心法 CLAUDE.md、
#  装自动更新检测、写 SessionStart hook。不需要 Claude 会员；算力用你充值的 DeepSeek。
# ============================================================

set -e
cd "$(dirname "$0")"

INSTALLER_TMP=""
cleanup() {
  if [ -n "$INSTALLER_TMP" ] && [ -f "$INSTALLER_TMP" ]; then
    rm -f "$INSTALLER_TMP"
  fi
}
trap cleanup EXIT

ensure_local_bin_on_path() {
  mkdir -p "$HOME/.local/bin"
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
  esac

  for profile in "$HOME/.zshrc" "$HOME/.bashrc"; do
    if [ ! -f "$profile" ]; then
      touch "$profile"
    fi
    if ! grep -q 'friend-onboarding: Claude Code local bin' "$profile" 2>/dev/null; then
      {
        echo ''
        echo '# friend-onboarding: Claude Code local bin'
        echo 'export PATH="$HOME/.local/bin:$PATH"'
      } >> "$profile"
    fi
  done
}

install_bundled_claude() {
  cache_dir="./claude-code-cache"
  if [ ! -d "$cache_dir" ]; then
    return 1
  fi

  os="$(uname -s)"
  arch="$(uname -m)"
  platform=""
  if [ "$os" = "Darwin" ] && [ "$arch" = "arm64" ]; then
    platform="darwin-arm64"
  elif [ "$os" = "Darwin" ] && [ "$arch" = "x86_64" ]; then
    platform="darwin-x64"
  fi

  if [ -z "$platform" ]; then
    echo "      这个离线包暂不支持当前平台：$os $arch"
    return 1
  fi

  bundle="$(find "$cache_dir" -maxdepth 1 -type f -name "anthropic-ai-claude-code-${platform}-*.tgz" | sort | tail -1)"
  if [ -z "$bundle" ]; then
    echo "      包内没有当前平台的 Claude Code：$platform"
    return 1
  fi

  echo "      发现内置 Claude Code：$(basename "$bundle")"
  tmpdir="$(mktemp -d)"
  if ! tar -xzf "$bundle" -C "$tmpdir"; then
    rm -rf "$tmpdir"
    echo "      内置 Claude Code 解压失败。"
    return 1
  fi
  if [ ! -f "$tmpdir/package/claude" ]; then
    rm -rf "$tmpdir"
    echo "      内置包格式不对：找不到 package/claude。"
    return 1
  fi

  ensure_local_bin_on_path
  cp "$tmpdir/package/claude" "$HOME/.local/bin/claude"
  chmod +x "$HOME/.local/bin/claude"
  xattr -d com.apple.quarantine "$HOME/.local/bin/claude" 2>/dev/null || true
  rm -rf "$tmpdir"

  echo "      已从内置包安装 Claude Code：$("$HOME/.local/bin/claude" --version 2>/dev/null || echo "已安装")"
  return 0
}

echo "============================================"
echo "   一键安装 Claude Code + DeepSeek"
echo "============================================"
echo ""

# --- 1. 装 Claude Code ---
if command -v claude >/dev/null 2>&1 || [ -x "$HOME/.local/bin/claude" ]; then
  echo "[1/6] Claude Code 已安装，跳过"
  ensure_local_bin_on_path
else
  echo "[1/6] 正在安装 Claude Code..."
  if install_bundled_claude; then
    echo "      使用内置离线包完成安装，不需要访问 claude.ai"
  else
    echo "      包内没有可用离线包，改用官方在线安装（需要能访问 claude.ai）..."
  INSTALLER_TMP="$(mktemp)"
  DOWNLOAD_OK=0
  for attempt in 1 2 3; do
    echo "      下载尝试 ${attempt}/3 ..."
    if curl -fL --connect-timeout 15 --max-time 120 https://claude.ai/install.sh -o "$INSTALLER_TMP"; then
      DOWNLOAD_OK=1
      break
    fi
    echo "      这次没下载成功，3 秒后重试..."
    sleep 3
  done
  if [ "$DOWNLOAD_OK" -ne 1 ]; then
    echo ""
    echo "      Claude Code 安装包下载失败。"
    echo "      常见原因：当前网络访问不了 claude.ai，或被地区/公司网络拦截。"
    echo "      处理办法：换手机热点 / 换网络 / 开代理，确认浏览器能打开 https://claude.ai 后，再双击本文件。"
    echo "      可以放心重复双击：如果 Claude Code 已经装好，脚本会自动跳过下载。"
    echo ""
    printf "按回车键关闭..."
    read -r _
    exit 1
  fi
  if head -n 2 "$INSTALLER_TMP" | grep -qiE '<!doctype|<html|app-unavailable'; then
    echo ""
    echo "      下载到的不是 Claude Code 安装脚本，而是网页错误页。"
    echo "      常见原因：当前网络访问不了 claude.ai，或被地区/公司网络拦截。"
    echo "      处理办法：换手机热点 / 换网络 / 开代理，确认浏览器能打开 https://claude.ai 后，再双击本文件。"
    echo "      可以放心重复双击：如果 Claude Code 已经装好，脚本会自动跳过下载。"
    echo ""
    printf "按回车键关闭..."
    read -r _
    exit 1
  fi
  if ! bash "$INSTALLER_TMP"; then
    echo ""
    echo "      Claude Code 安装失败。请截图这整个窗口发给小富。"
    echo ""
    printf "按回车键关闭..."
    read -r _
    exit 1
  fi
  fi
fi
echo ""

# --- 2. 输入 DeepSeek key ---
echo "[2/6] 请粘贴你的 DeepSeek API Key（sk- 开头）"
echo "      （在 DeepSeek 开放平台创建，见《快速上手》第一段）"
printf "      Key: "
read -r DS_KEY
DS_KEY="$(printf "%s" "$DS_KEY" | xargs)"
if [ -z "$DS_KEY" ]; then
  echo "      没输入 key，退出。再双击一次重来。"
  exit 1
fi
case "$DS_KEY" in
  sk-*) ;;
  *)
    echo "      这看起来不像 DeepSeek API Key（通常以 sk- 开头）。"
    echo "      请重新去 DeepSeek 开放平台复制完整 key，再双击一次重来。"
    exit 1
    ;;
esac
echo ""

# --- 3. 写配置（合并，不覆盖已有 settings） ---
echo "[3/6] 正在接上 DeepSeek..."
mkdir -p "$HOME/.claude"
if command -v /usr/bin/python3 >/dev/null 2>&1; then
  /usr/bin/python3 - "$HOME/.claude/settings.json" "$DS_KEY" <<'PY'
import json, sys, os
path, key = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(path):
    try:
        with open(path) as f:
            data = json.load(f)
    except Exception:
        data = {}
env = data.get("env", {})
if not isinstance(env, dict):
    env = {}
env["ANTHROPIC_BASE_URL"] = "https://api.deepseek.com/anthropic"
env["ANTHROPIC_AUTH_TOKEN"] = key
env["ANTHROPIC_MODEL"] = "deepseek-v4-flash"
env["ANTHROPIC_DEFAULT_OPUS_MODEL"] = "deepseek-v4-pro[1m]"
env["ANTHROPIC_DEFAULT_SONNET_MODEL"] = "deepseek-v4-flash"
env["ANTHROPIC_DEFAULT_HAIKU_MODEL"] = "deepseek-v4-flash"
env["CLAUDE_CODE_SUBAGENT_MODEL"] = "deepseek-v4-flash"
env["CLAUDE_CODE_EFFORT_LEVEL"] = "max"
env["CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC"] = "1"
data["env"] = env
hooks = data.get("hooks", {})
if not isinstance(hooks, dict):
    hooks = {}

def normalize_event_groups(value):
    groups = []
    if not isinstance(value, list):
        return groups
    for item in value:
        if not isinstance(item, dict):
            continue
        if isinstance(item.get("hooks"), list):
            group = {"matcher": item.get("matcher", ""), "hooks": []}
            for handler in item["hooks"]:
                if isinstance(handler, dict) and handler.get("command"):
                    group["hooks"].append(handler)
            if group["hooks"]:
                groups.append(group)
        elif item.get("command"):
            groups.append({
                "matcher": "",
                "hooks": [{"type": "command", "command": item["command"]}],
            })
    return groups

def add_command_hook(hooks, event, command, matcher=""):
    groups = normalize_event_groups(hooks.get(event, []))
    for group in groups:
        for handler in group.get("hooks", []):
            if handler.get("command") == command:
                hooks[event] = groups
                return
    target = None
    for group in groups:
        if group.get("matcher", "") == matcher:
            target = group
            break
    if target is None:
        target = {"matcher": matcher, "hooks": []}
        groups.append(target)
    target["hooks"].append({"type": "command", "command": command})
    hooks[event] = groups

add_command_hook(hooks, "SessionStart", "bash ~/.claude/check-update.sh")
add_command_hook(hooks, "SessionStart", "bash ~/.claude/inject-memory.sh")
add_command_hook(hooks, "Stop", "bash ~/.claude/auto-memory.sh")
data["hooks"] = hooks
with open(path, "w") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
PY
else
  SETTINGS="$HOME/.claude/settings.json"
  if [ -f "$SETTINGS" ]; then
    cp "$SETTINGS" "$SETTINGS.bak.$(date +%s)"
    echo "      （系统没有 Python3，已备份原 settings.json 后写入新配置）"
  fi
  cat > "$SETTINGS" <<'SETEOF'
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.deepseek.com/anthropic",
    "ANTHROPIC_AUTH_TOKEN": "DS_KEY_PLACEHOLDER",
    "ANTHROPIC_MODEL": "deepseek-v4-flash",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "deepseek-v4-pro[1m]",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "deepseek-v4-flash",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "deepseek-v4-flash",
    "CLAUDE_CODE_SUBAGENT_MODEL": "deepseek-v4-flash",
    "CLAUDE_CODE_EFFORT_LEVEL": "max",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1"
  },
  "hooks": {
    "SessionStart": [
      {
        "matcher": "",
        "hooks": [
          {"type": "command", "command": "bash ~/.claude/check-update.sh"},
          {"type": "command", "command": "bash ~/.claude/inject-memory.sh"}
        ]
      }
    ],
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {"type": "command", "command": "bash ~/.claude/auto-memory.sh"}
        ]
      }
    ]
  }
}
SETEOF
  # 替换占位 key
  sed -i.bak "s/DS_KEY_PLACEHOLDER/$DS_KEY/" "$SETTINGS" 2>/dev/null || \
    sed -i '' "s/DS_KEY_PLACEHOLDER/$DS_KEY/" "$SETTINGS"
  rm -f "$SETTINGS.bak"
fi
echo "      DeepSeek 已接上（不需要 Claude 会员）"
echo ""

# --- 4. 放心法 CLAUDE.md ---
echo "[4/6] 正在放入心法 CLAUDE.md..."
CLAUDE_MD="$HOME/.claude/CLAUDE.md"
if [ -f "$CLAUDE_MD" ]; then
  cp "$CLAUDE_MD" "$CLAUDE_MD.bak.$(date +%s)"
  echo "      （已备份你原来的 CLAUDE.md）"
fi
cp "./claude-md-template.md" "$CLAUDE_MD"
echo "      心法已就位（以后小富更新，替换这个文件即可）"
echo ""

# --- 5. 装自动更新检测 ---
echo "[5/6] 正在装自动更新检测..."
cp "./check-update.sh" "$HOME/.claude/check-update.sh"
chmod +x "$HOME/.claude/check-update.sh"
cp "./update.command" "$HOME/.claude/update.command"
chmod +x "$HOME/.claude/update.command"
echo "      每次打开 Claude Code 会自动检查新版本"
echo ""

# --- 6. 装记忆系统 ---
echo "[6/6] 正在装记忆系统..."
mkdir -p "$HOME/.claude/memory"
touch "$HOME/.claude/memory/MEMORY.md"
cp "./inject-memory.sh" "$HOME/.claude/inject-memory.sh"
chmod +x "$HOME/.claude/inject-memory.sh"
cp "./auto-memory.sh" "$HOME/.claude/auto-memory.sh"
chmod +x "$HOME/.claude/auto-memory.sh"
mkdir -p "$HOME/.claude/skills/progress"
cp "./skills/progress/SKILL.md" "$HOME/.claude/skills/progress/SKILL.md"
echo "      跨对话记忆 + 接力进度已就位"
echo ""

echo "============================================"
echo "   全部搞定！"
echo "============================================"
echo "下一步："
echo "  1. 关掉这个窗口，重新打开「终端」"
echo "  2. 输入：claude   回车"
echo "  3. 进去后打：/status"
echo "     看到 base URL 是 api.deepseek.com/anthropic 就成功"
echo ""
echo "小提示："
echo "  - 文件位置：claude 在 ~/.local/bin/claude；配置/心法/记忆在 ~/.claude/"
echo "  - 默认模型：DeepSeek Flash；输入 /model opus 可切 DeepSeek Pro"
echo "  - 记忆系统已装好，但 MEMORY.md 一开始是空的；说「记住：xxx」才会写入"
echo "  - 打开 ~/.claude/CLAUDE.md 把「关于我」改成你自己的"
echo "  - 做完一步打 /progress → 开新对话能接上"
echo "  - 小富更新心法后，你的 Claude Code 会自动提醒"
echo "  - 想看使用讲义：双击 installer 里的「把AI用顺-心法讲义.html」"
echo ""
printf "按回车键关闭..."
read -r _
