#!/bin/bash
# ============================================================
#  auto-memory.sh — Claude Code Stop hook
#  守卫：检查 MEMORY.md 是否臃肿，超阈值则提醒清理
#  记忆写入由 AI 在对话中完成（指针模式：写文件 + 更新索引）
# ============================================================
set -e

MEMORY_DIR="${MEMORY_DIR:-$HOME/.claude/memory}"
INDEX="$MEMORY_DIR/MEMORY.md"
MAX_LINES="${MEMORY_MAX_LINES:-80}"

mkdir -p "$MEMORY_DIR"

# 索引不存在 → 静默退出
if [ ! -f "$INDEX" ]; then
  exit 0
fi

LINE_COUNT=$(wc -l < "$INDEX" | xargs)

if [ "$LINE_COUNT" -gt "$MAX_LINES" ]; then
  echo ""
  echo "⚠️ 你的记忆索引已有 ${LINE_COUNT} 行（建议 < ${MAX_LINES} 行）。"
  echo "下次对话可以对 AI 说：「帮我看一下 MEMORY.md，清理掉不再需要的旧记忆」。"
  echo ""
fi
