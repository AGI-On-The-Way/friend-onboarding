# ============================================================
#  update.ps1 — 一键更新心法 CLAUDE.md（Windows · 被 .bat 调起）
#  从 GitHub 拉最新版，替换 ~/.claude/CLAUDE.md
# ============================================================
$ErrorActionPreference = 'Stop'

$githubUser = "AGI-On-The-Way"
$repo = "friend-onboarding"
$branch = "main"
$baseUrl = "https://raw.githubusercontent.com/$githubUser/$repo/$branch/installer"

Write-Host "============================================"
Write-Host "   更新小富 AI 心法"
Write-Host "============================================"
Write-Host ""

$claudeMd = "$env:USERPROFILE\.claude\CLAUDE.md"
$claudeDir = "$env:USERPROFILE\.claude"
$checkScript = "$claudeDir\check-update.ps1"
$injectScript = "$claudeDir\inject-memory.ps1"
$autoMemoryScript = "$claudeDir\auto-memory.ps1"
$updateScript = "$claudeDir\update.ps1"
$progressSkillDir = "$claudeDir\skills\progress"
New-Item -ItemType Directory -Force -Path $claudeDir | Out-Null
New-Item -ItemType Directory -Force -Path $progressSkillDir | Out-Null

# --- 1. 拉最新 CLAUDE.md ---
Write-Host "[1/3] 获取最新心法..."
try {
    $remoteContent = Invoke-RestMethod -Uri "$baseUrl/claude-md-template.md" -TimeoutSec 30
} catch {
    Write-Host "      拉取失败。请检查网络是否能访问 GitHub。"
    Write-Host "      也可以直接找小富要最新版。"
    Read-Host "按回车键关闭"
    exit 1
}

$newVersion = if ($remoteContent -match 'FRIEND_ONBOARDING_VERSION:\s*(v[\d.]+)') { $Matches[1] } else { "未知" }
Write-Host "      最新版本：$newVersion"

# --- 2. 备份旧版 → 替换 ---
Write-Host "[2/3] 更新 CLAUDE.md..."
if (Test-Path $claudeMd) {
    Copy-Item $claudeMd "$claudeMd.bak.$(Get-Date -Format yyyyMMddHHmmss)"
    Write-Host "      （已备份旧版）"
}
[System.IO.File]::WriteAllText($claudeMd, $remoteContent)
Write-Host "      心法已更新到 $newVersion"

# --- 3. 更新 helper scripts ---
Write-Host "[3/3] 更新辅助脚本..."
function Update-HelperFile {
    param(
        [string]$Remote,
        [string]$Local
    )
    try {
        $content = Invoke-RestMethod -Uri "$baseUrl/$Remote" -TimeoutSec 10
        [System.IO.File]::WriteAllText($Local, $content)
        Write-Host "      已更新：$Remote"
    } catch {
        Write-Host "      （跳过：$Remote 下载失败）"
    }
}

Update-HelperFile "check-update.ps1" $checkScript
Update-HelperFile "inject-memory.ps1" $injectScript
Update-HelperFile "auto-memory.ps1" $autoMemoryScript
Update-HelperFile "update.ps1" $updateScript
Update-HelperFile "skills/progress/SKILL.md" "$progressSkillDir\SKILL.md"

Write-Host ""
Write-Host "============================================"
Write-Host "   更新完成！心法版本：$newVersion"
Write-Host "============================================"
Write-Host ""
Write-Host "下次打开 Claude Code 就会用新心法。"
Read-Host "按回车键关闭"
