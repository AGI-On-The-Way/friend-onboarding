#!/bin/bash
# ============================================================
#  update.command — 一键更新心法 CLAUDE.md（Mac 双击运行）
#  从 GitHub 拉最新版，替换 ~/.claude/CLAUDE.md
#  也更新 helper scripts（如果有新版）
# ============================================================
set -e
cd "$(dirname "$0")"

GITHUB_USER="AGI-On-The-Way"
REPO="friend-onboarding"
BRANCH="main"
BASE_URL="https://raw.githubusercontent.com/${GITHUB_USER}/${REPO}/${BRANCH}/installer"

echo "============================================"
echo "   更新小富 AI 心法"
echo "============================================"
echo ""

CLAUDE_MD="$HOME/.claude/CLAUDE.md"
CLAUDE_DIR="$HOME/.claude"
CHECK_SCRIPT="$CLAUDE_DIR/check-update.sh"
INJECT_SCRIPT="$CLAUDE_DIR/inject-memory.sh"
AUTO_MEMORY_SCRIPT="$CLAUDE_DIR/auto-memory.sh"
UPDATE_SCRIPT="$CLAUDE_DIR/update.command"
PROGRESS_SKILL_DIR="$CLAUDE_DIR/skills/progress"

mkdir -p "$CLAUDE_DIR" "$PROGRESS_SKILL_DIR"

# --- 1. 拉最新 CLAUDE.md ---
echo "[1/3] 获取最新心法..."
TMP_MD="$(mktemp)"
if ! curl -fsSL --connect-timeout 10 --max-time 30 "${BASE_URL}/claude-md-template.md" -o "$TMP_MD"; then
  echo "      拉取失败。请检查网络是否能访问 GitHub。"
  echo "      也可以直接找小富要最新版。"
  rm -f "$TMP_MD"
  printf "按回车键关闭..."
  read -r _
  exit 1
fi

NEW_VERSION=$(grep -o 'FRIEND_ONBOARDING_VERSION:\s*v[0-9.]*' "$TMP_MD" | head -1 | awk '{print $2}' || echo "未知")
echo "      最新版本：$NEW_VERSION"

# --- 2. 备份旧版 → 替换 ---
echo "[2/3] 更新 CLAUDE.md..."
if [ -f "$CLAUDE_MD" ]; then
  cp "$CLAUDE_MD" "$CLAUDE_MD.bak.$(date +%s)"
  echo "      （已备份旧版）"
fi
cp "$TMP_MD" "$CLAUDE_MD"
rm -f "$TMP_MD"
echo "      心法已更新到 $NEW_VERSION"

# --- 3. 更新 helper scripts（如果有新版本） ---
echo "[3/3] 更新辅助脚本..."
download_helper() {
  local remote="$1"
  local local_path="$2"
  local executable="${3:-}"
  local tmp
  tmp="$(mktemp)"
  if curl -fsSL --connect-timeout 5 --max-time 10 "${BASE_URL}/${remote}" -o "$tmp" 2>/dev/null; then
    mv "$tmp" "$local_path"
    if [ "$executable" = "x" ]; then
      chmod +x "$local_path"
    fi
    echo "      已更新：$remote"
  else
    rm -f "$tmp"
    echo "      （跳过：$remote 下载失败）"
  fi
}

download_helper "check-update.sh" "$CHECK_SCRIPT" "x"
download_helper "inject-memory.sh" "$INJECT_SCRIPT" "x"
download_helper "auto-memory.sh" "$AUTO_MEMORY_SCRIPT" "x"
download_helper "update.command" "$UPDATE_SCRIPT" "x"
download_helper "skills/progress/SKILL.md" "$PROGRESS_SKILL_DIR/SKILL.md"

echo ""
echo "============================================"
echo "   更新完成！心法版本：$NEW_VERSION"
echo "============================================"
echo ""
echo "下次打开 Claude Code 就会用新心法。"
echo ""
printf "按回车键关闭..."
read -r _
