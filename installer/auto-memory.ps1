# ============================================================
#  auto-memory.ps1 — Windows 版 · Stop hook
#  检查 MEMORY.md 是否臃肿，超阈值则提醒清理
# ============================================================
$ErrorActionPreference = 'SilentlyContinue'

$memoryDir = if ($env:MEMORY_DIR) { $env:MEMORY_DIR } else { "$env:USERPROFILE\.claude\memory" }
$index = "$memoryDir\MEMORY.md"
$maxLines = if ($env:MEMORY_MAX_LINES) { [int]$env:MEMORY_MAX_LINES } else { 80 }

if (-not (Test-Path $index)) { exit 0 }

$lineCount = (Get-Content $index | Measure-Object -Line).Lines

if ($lineCount -gt $maxLines) {
    Write-Output ""
    Write-Output "⚠️ 你的记忆索引已有 $lineCount 行（建议 < $maxLines 行）。"
    Write-Output "下次对话可以对 AI 说：「帮我看一下 MEMORY.md，清理掉不再需要的旧记忆」。"
    Write-Output ""
}
