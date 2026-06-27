# ============================================================
#  inject-memory.ps1 — Windows 版 · SessionStart hook
#  把轻量 MEMORY.md 索引注入当前对话上下文。
# ============================================================
$ErrorActionPreference = 'SilentlyContinue'

$memoryDir = if ($env:MEMORY_DIR) { $env:MEMORY_DIR } else { "$env:USERPROFILE\.claude\memory" }
$index = "$memoryDir\MEMORY.md"
$maxBytes = if ($env:MEMORY_INJECT_MAX_BYTES) { [int]$env:MEMORY_INJECT_MAX_BYTES } else { 12000 }

if (-not (Test-Path $index)) { exit 0 }
$content = Get-Content $index -Raw -Encoding UTF8
if ([string]::IsNullOrWhiteSpace($content)) { exit 0 }

Write-Output "[小富记忆索引]"
Write-Output "以下是用户希望跨对话保留的记忆索引。需要细节时，先读对应的 ~/.claude/memory/<文件名>。"
Write-Output ""
if ([System.Text.Encoding]::UTF8.GetByteCount($content) -gt $maxBytes) {
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($content)
    $content = [System.Text.Encoding]::UTF8.GetString($bytes, 0, $maxBytes)
}
Write-Output $content
