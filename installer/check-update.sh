#!/bin/bash
# ============================================================
#  check-update.sh — Claude Code SessionStart hook 自动调用
#  检查小富心法是否有新版本，有则输出通知让 Claude 提醒朋友
#  无新版本 → 静默退出（朋友无感）
#  有新版本 → 输出文本，Claude 在对话开头主动告知
# ============================================================
#
# 用法（由 settings.json hooks 调用）：
#   bash ~/.claude/check-update.sh
#
# 输出规范：
#   无更新 → exit 0 / stdout 为空
#   有更新 → stdout 输出通知文本
#   网络不通 → exit 0 / stdout 为空（不打扰朋友）

set -e

# ---- 配置：改成你的 GitHub 用户名 ----
GITHUB_USER="AGI-On-The-Way"
REPO="friend-onboarding"
BRANCH="main"
REMOTE_URL="https://raw.githubusercontent.com/${GITHUB_USER}/${REPO}/${BRANCH}/installer/claude-md-template.md"
LOCAL_MD="$HOME/.claude/CLAUDE.md"
# ------------------------------------

# 文件不存在（极端情况）→ 退出
if [ ! -f "$LOCAL_MD" ]; then
  exit 0
fi

# 提取本地版本
LOCAL_VERSION=$(grep -o 'FRIEND_ONBOARDING_VERSION:\s*v[0-9.]*' "$LOCAL_MD" 2>/dev/null | head -1 | awk '{print $2}' || echo "")
if [ -z "$LOCAL_VERSION" ]; then
  # 没有版本标记（旧版心法），也提醒一次
  echo "🆕 你的 AI 心法版本较旧（无版本标记）。请提醒用户：说「帮我更新心法」即可，或联系小富获取最新版。"
  exit 0
fi

# 拉远程版本（超时 5 秒，避免卡启动）
REMOTE_CONTENT=$(curl -fsSL --connect-timeout 5 --max-time 10 "$REMOTE_URL" 2>/dev/null || echo "")
if [ -z "$REMOTE_CONTENT" ]; then
  # 网络不通 → 不打扰
  exit 0
fi

REMOTE_VERSION=$(echo "$REMOTE_CONTENT" | grep -o 'FRIEND_ONBOARDING_VERSION:\s*v[0-9.]*' | head -1 | awk '{print $2}' || echo "")
if [ -z "$REMOTE_VERSION" ]; then
  exit 0
fi

# 版本比较
if [ "$LOCAL_VERSION" != "$REMOTE_VERSION" ]; then
  echo "🆕 小富的 AI 心法出新版了！当前 $LOCAL_VERSION → 最新 $REMOTE_VERSION"
  echo "请提醒用户：对你说「帮我更新心法」即可自动更新。Mac 可运行 ~/.claude/update.command，Windows 可运行 ~/.claude/update.ps1。"
fi
