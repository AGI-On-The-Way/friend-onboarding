# ============================================================
#  一键安装 Claude Code + DeepSeek（小富版 · Windows）
#  由「安装-Windows.bat」调起。做六件事：装 Claude Code、接上 DeepSeek、放好心法 CLAUDE.md、装自动更新检测、装记忆系统、写 hooks。
#  不需要 Claude 会员；算力用你充值的 DeepSeek。
# ============================================================

$ErrorActionPreference = 'Stop'

Write-Host "============================================"
Write-Host "   一键安装 Claude Code + DeepSeek"
Write-Host "============================================"
Write-Host ""

function Ensure-LocalBinOnPath {
    $localBin = "$env:USERPROFILE\.local\bin"
    New-Item -ItemType Directory -Force -Path $localBin | Out-Null

    $parts = @()
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($userPath) {
        $parts = $userPath -split ';' | Where-Object { $_ }
    }
    $already = $false
    foreach ($p in $parts) {
        if ($p.TrimEnd('\') -ieq $localBin.TrimEnd('\')) {
            $already = $true
            break
        }
    }
    if (-not $already) {
        $newPath = if ($userPath) { "$localBin;$userPath" } else { $localBin }
        [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
    }
    if (-not (($env:Path -split ';') | Where-Object { $_.TrimEnd('\') -ieq $localBin.TrimEnd('\') })) {
        $env:Path = "$localBin;$env:Path"
    }
}

function Install-BundledClaude {
    param([string]$TargetExe)

    $cacheDir = Join-Path $PSScriptRoot "claude-code-cache"
    if (-not (Test-Path $cacheDir)) { return $false }

    $arch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
    $platform = switch ($arch) {
        "X64" { "win32-x64" }
        "Arm64" { "win32-arm64" }
        default { "" }
    }
    if (-not $platform) {
        Write-Host "      这个离线包暂不支持当前平台：Windows $arch"
        return $false
    }

    $bundle = Get-ChildItem -Path $cacheDir -Filter "anthropic-ai-claude-code-$platform-*.tgz" -File -ErrorAction SilentlyContinue |
        Sort-Object Name |
        Select-Object -Last 1
    if (-not $bundle) {
        Write-Host "      包内没有当前平台的 Claude Code：$platform"
        return $false
    }
    if (-not (Get-Command tar -ErrorAction SilentlyContinue)) {
        Write-Host "      当前 Windows 没有 tar 命令，无法解压内置包。"
        return $false
    }

    Write-Host "      发现内置 Claude Code：$($bundle.Name)"
    $tmp = Join-Path $env:TEMP ("friend-onboarding-claude-" + [Guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    try {
        tar -xzf $bundle.FullName -C $tmp
        $sourceExe = Join-Path $tmp "package\claude.exe"
        if (-not (Test-Path $sourceExe)) {
            throw "内置包格式不对：找不到 package\claude.exe。"
        }
        Ensure-LocalBinOnPath
        Copy-Item $sourceExe $TargetExe -Force
        $version = try { & $TargetExe --version 2>$null } catch { "已安装" }
        Write-Host "      已从内置包安装 Claude Code：$version"
        return $true
    } catch {
        Write-Host "      内置 Claude Code 安装失败：$($_.Exception.Message)"
        return $false
    } finally {
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# --- 1. 装 Claude Code ---
$claudeExe = "$env:USERPROFILE\.local\bin\claude.exe"
if ((Get-Command claude -ErrorAction SilentlyContinue) -or (Test-Path $claudeExe)) {
    Write-Host "[1/6] Claude Code 已安装，跳过"
    Ensure-LocalBinOnPath
} else {
    Write-Host "[1/6] 正在安装 Claude Code..."
    if (Install-BundledClaude -TargetExe $claudeExe) {
        Write-Host "      使用内置离线包完成安装，不需要访问 claude.ai"
    } else {
        Write-Host "      包内没有可用离线包，改用官方在线安装（需要能访问 claude.ai）..."
    $installer = $null
    try {
        for ($attempt = 1; $attempt -le 3; $attempt++) {
            Write-Host "      下载尝试 $attempt/3 ..."
            try {
                $installer = (Invoke-WebRequest -Uri "https://claude.ai/install.ps1" -UseBasicParsing -TimeoutSec 120).Content
                if ($installer -match '<!doctype|<html|app-unavailable') {
                    throw "下载到的是网页错误页，不是 Claude Code 安装脚本。"
                }
                break
            } catch {
                if ($attempt -eq 3) { throw }
                Write-Host "      这次没下载成功，3 秒后重试..."
                Start-Sleep -Seconds 3
            }
        }
        $installer | Invoke-Expression
    } catch {
        Write-Host ""
        Write-Host "      Claude Code 安装包下载失败。"
        Write-Host "      常见原因：当前网络访问不了 claude.ai，或被地区/公司网络拦截。"
        Write-Host "      处理办法：换手机热点 / 换网络 / 开代理，确认浏览器能打开 https://claude.ai 后，再双击本文件。"
        Write-Host "      可以放心重复双击：如果 Claude Code 已经装好，脚本会自动跳过下载。"
        Write-Host ""
        Read-Host "按回车键关闭"
        exit 1
    }
    }
}
Write-Host ""

# --- 2. 输入 DeepSeek key ---
Write-Host "[2/6] 请粘贴你的 DeepSeek API Key（sk- 开头）"
Write-Host "      （在 DeepSeek 开放平台创建，见《快速上手》第一段）"
$key = Read-Host "      Key"
$key = $key.Trim()
if ([string]::IsNullOrWhiteSpace($key)) {
    Write-Host "      没输入 key，退出。再双击一次重来。"
    Read-Host "按回车键关闭"
    exit 1
}
if (-not $key.StartsWith("sk-")) {
    Write-Host "      这看起来不像 DeepSeek API Key（通常以 sk- 开头）。"
    Write-Host "      请重新去 DeepSeek 开放平台复制完整 key，再双击一次重来。"
    Read-Host "按回车键关闭"
    exit 1
}
Write-Host ""

# --- 3. 写配置（合并，不覆盖已有 settings） ---
Write-Host "[3/6] 正在接上 DeepSeek..."
$claudeDir = "$env:USERPROFILE\.claude"
New-Item -ItemType Directory -Force -Path $claudeDir | Out-Null
$settingsPath = "$claudeDir\settings.json"
if (Test-Path $settingsPath) {
    try { $data = Get-Content $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json } catch { $data = [PSCustomObject]@{} }
} else {
    $data = [PSCustomObject]@{}
}
if (-not ($data.PSObject.Properties.Name -contains 'env') -or $null -eq $data.env) {
    $data | Add-Member -NotePropertyName 'env' -NotePropertyValue ([PSCustomObject]@{}) -Force
}
$data.env | Add-Member -NotePropertyName 'ANTHROPIC_BASE_URL'  -NotePropertyValue 'https://api.deepseek.com/anthropic' -Force
$data.env | Add-Member -NotePropertyName 'ANTHROPIC_AUTH_TOKEN' -NotePropertyValue $key -Force
$data.env | Add-Member -NotePropertyName 'ANTHROPIC_MODEL' -NotePropertyValue 'deepseek-v4-flash' -Force
$data.env | Add-Member -NotePropertyName 'ANTHROPIC_DEFAULT_OPUS_MODEL' -NotePropertyValue 'deepseek-v4-pro[1m]' -Force
$data.env | Add-Member -NotePropertyName 'ANTHROPIC_DEFAULT_SONNET_MODEL' -NotePropertyValue 'deepseek-v4-flash' -Force
$data.env | Add-Member -NotePropertyName 'ANTHROPIC_DEFAULT_HAIKU_MODEL' -NotePropertyValue 'deepseek-v4-flash' -Force
$data.env | Add-Member -NotePropertyName 'CLAUDE_CODE_SUBAGENT_MODEL' -NotePropertyValue 'deepseek-v4-flash' -Force
$data.env | Add-Member -NotePropertyName 'CLAUDE_CODE_EFFORT_LEVEL' -NotePropertyValue 'max' -Force
$data.env | Add-Member -NotePropertyName 'CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC' -NotePropertyValue '1' -Force

if (-not ($data.PSObject.Properties.Name -contains 'hooks') -or $null -eq $data.hooks) {
    $data | Add-Member -NotePropertyName 'hooks' -NotePropertyValue ([PSCustomObject]@{}) -Force
}

function Normalize-ClaudeHookGroups {
    param([object]$Value)

    $groups = @()
    foreach ($item in @($Value)) {
        if ($null -eq $item) { continue }
        $names = $item.PSObject.Properties.Name
        if ($names -contains 'hooks') {
            $handlers = @()
            foreach ($handler in @($item.hooks)) {
                if ($null -eq $handler) { continue }
                $handlerNames = $handler.PSObject.Properties.Name
                if ($handlerNames -contains 'command' -and $handler.command) {
                    if (-not ($handlerNames -contains 'type')) {
                        $handler | Add-Member -NotePropertyName 'type' -NotePropertyValue 'command' -Force
                    }
                    $handlers += $handler
                }
            }
            if ($handlers.Count -gt 0) {
                $matcher = if ($names -contains 'matcher' -and $null -ne $item.matcher) { [string]$item.matcher } else { "" }
                $groups += [PSCustomObject]@{ matcher = $matcher; hooks = @($handlers) }
            }
        } elseif ($names -contains 'command' -and $item.command) {
            $groups += [PSCustomObject]@{
                matcher = ""
                hooks = @([PSCustomObject]@{ type = "command"; command = [string]$item.command })
            }
        }
    }
    return @($groups)
}

function Add-ClaudeCommandHook {
    param(
        [object]$Hooks,
        [string]$Event,
        [string]$Command,
        [string]$Matcher = ""
    )

    $existingValue = if ($Hooks.PSObject.Properties.Name -contains $Event) { $Hooks.$Event } else { @() }
    $groups = @(Normalize-ClaudeHookGroups $existingValue)

    foreach ($group in $groups) {
        foreach ($handler in @($group.hooks)) {
            if ($handler.PSObject.Properties.Name -contains 'command' -and $handler.command -eq $Command) {
                $Hooks | Add-Member -NotePropertyName $Event -NotePropertyValue @($groups) -Force
                return
            }
        }
    }

    $target = $null
    foreach ($group in $groups) {
        if ($group.matcher -eq $Matcher) {
            $target = $group
            break
        }
    }
    if ($null -eq $target) {
        $target = [PSCustomObject]@{ matcher = $Matcher; hooks = @() }
        $groups += $target
    }
    $target.hooks = @($target.hooks) + [PSCustomObject]@{ type = "command"; command = $Command }
    $Hooks | Add-Member -NotePropertyName $Event -NotePropertyValue @($groups) -Force
}

Add-ClaudeCommandHook $data.hooks "SessionStart" "powershell -NoProfile -ExecutionPolicy Bypass -File ~/.claude/check-update.ps1"
Add-ClaudeCommandHook $data.hooks "SessionStart" "powershell -NoProfile -ExecutionPolicy Bypass -File ~/.claude/inject-memory.ps1"
Add-ClaudeCommandHook $data.hooks "Stop" "powershell -NoProfile -ExecutionPolicy Bypass -File ~/.claude/auto-memory.ps1"

$jsonOut = $data | ConvertTo-Json -Depth 10
[System.IO.File]::WriteAllText($settingsPath, $jsonOut)  # 无 BOM，PS 5.1 也安全
Write-Host "      DeepSeek 已接上（不需要 Claude 会员）"
Write-Host ""

# --- 4. 放心法 CLAUDE.md ---
Write-Host "[4/6] 正在放入心法 CLAUDE.md..."
$claudeMd = "$claudeDir\CLAUDE.md"
$template = Join-Path $PSScriptRoot "claude-md-template.md"
if (Test-Path $claudeMd) {
    Copy-Item $claudeMd "$claudeMd.bak.$(Get-Date -Format yyyyMMddHHmmss)"
    Write-Host "      （已备份你原来的 CLAUDE.md）"
}
Copy-Item $template $claudeMd -Force
Write-Host "      心法已就位（以后小富更新，替换这个文件即可）"
Write-Host ""

# --- 5. 装自动更新检测 ---
Write-Host "[5/6] 正在装自动更新检测..."
$checkScript = "$claudeDir\check-update.ps1"
Copy-Item (Join-Path $PSScriptRoot "check-update.ps1") $checkScript -Force
Copy-Item (Join-Path $PSScriptRoot "update.ps1") "$claudeDir\update.ps1" -Force
Write-Host "      每次打开 Claude Code 会自动检查新版本"
Write-Host ""

# --- 6. 装记忆系统 ---
Write-Host "[6/6] 正在装记忆系统..."
$memDir = "$claudeDir\memory"
New-Item -ItemType Directory -Force -Path $memDir | Out-Null
New-Item -ItemType File -Force -Path "$memDir\MEMORY.md" | Out-Null
Copy-Item (Join-Path $PSScriptRoot "inject-memory.ps1") "$claudeDir\inject-memory.ps1" -Force
Copy-Item (Join-Path $PSScriptRoot "auto-memory.ps1") "$claudeDir\auto-memory.ps1" -Force
$skillDir = "$claudeDir\skills\progress"
New-Item -ItemType Directory -Force -Path $skillDir | Out-Null
Copy-Item (Join-Path $PSScriptRoot "skills\progress\SKILL.md") "$skillDir\SKILL.md" -Force
Write-Host "      跨对话记忆 + 接力进度已就位"

Write-Host "============================================"
Write-Host "   全部搞定！"
Write-Host "============================================"
Write-Host "下一步："
Write-Host "  1. 关掉这个窗口，重新打开 PowerShell"
Write-Host "  2. 输入：claude   回车"
Write-Host "  3. 进去后打：/status"
Write-Host "     看到 base URL 是 api.deepseek.com/anthropic 就成功"
Write-Host ""
Write-Host "小提示："
Write-Host "  - 文件位置：claude 在 $env:USERPROFILE\.local\bin\claude.exe；配置/心法/记忆在 $claudeDir"
Write-Host "  - 默认模型：DeepSeek Flash；输入 /model opus 可切 DeepSeek Pro"
Write-Host "  - 记忆系统已装好，但 MEMORY.md 一开始是空的；说「记住：xxx」才会写入"
Write-Host "  - 打开 $claudeMd 把「关于我」改成你自己的"
Write-Host "  - 做完一步打 /progress -> 开新对话能接上"
Write-Host "  - 小富更新心法后，你的 Claude Code 会自动提醒"
Write-Host "  - 想看使用讲义：双击 installer 里的「把AI用顺-心法讲义.html」"
Read-Host "按回车键关闭"
