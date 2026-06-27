#!/bin/bash
# ============================================================
#  inject-memory.sh — Claude Code SessionStart hook
#  把轻量 MEMORY.md 索引注入当前对话上下文。
# ============================================================
set -euo pipefail

MEMORY_DIR="${MEMORY_DIR:-$HOME/.claude/memory}"
INDEX="$MEMORY_DIR/MEMORY.md"
MAX_BYTES="${MEMORY_INJECT_MAX_BYTES:-12000}"

if [ ! -s "$INDEX" ]; then
  exit 0
fi

echo "[小富记忆索引]"
echo "以下是用户希望跨对话保留的记忆索引。需要细节时，先读对应的 ~/.claude/memory/<文件名>。"
echo ""
head -c "$MAX_BYTES" "$INDEX"
echo ""
