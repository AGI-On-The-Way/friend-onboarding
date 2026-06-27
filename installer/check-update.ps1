# ============================================================
#  check-update.ps1 — Windows 版 · SessionStart hook
#  检查小富心法是否有新版本，有则输出通知
# ============================================================
$ErrorActionPreference = 'SilentlyContinue'

$githubUser = "AGI-On-The-Way"
$repo = "friend-onboarding"
$branch = "main"
$remoteUrl = "https://raw.githubusercontent.com/$githubUser/$repo/$branch/installer/claude-md-template.md"
$localMd = "$env:USERPROFILE\.claude\CLAUDE.md"

if (-not (Test-Path $localMd)) { exit 0 }

$localContent = Get-Content $localMd -Raw -Encoding UTF8
$localVersion = if ($localContent -match 'FRIEND_ONBOARDING_VERSION:\s*(v[\d.]+)') { $Matches[1] } else { "" }

if (-not $localVersion) {
    Write-Output "🆕 你的 AI 心法版本较旧（无版本标记）。请提醒用户：说「帮我更新心法」即可，或联系小富获取最新版。"
    exit 0
}

try {
    $remoteContent = Invoke-RestMethod -Uri $remoteUrl -TimeoutSec 10
} catch {
    exit 0
}

$remoteVersion = if ($remoteContent -match 'FRIEND_ONBOARDING_VERSION:\s*(v[\d.]+)') { $Matches[1] } else { "" }
if (-not $remoteVersion) { exit 0 }

if ($localVersion -ne $remoteVersion) {
    Write-Output "🆕 小富的 AI 心法出新版了！当前 $localVersion → 最新 $remoteVersion"
    Write-Output "请提醒用户：对你说「帮我更新心法」即可自动更新。Mac 可运行 ~/.claude/update.command，Windows 可运行 ~/.claude/update.ps1。"
}
