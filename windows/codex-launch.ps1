<#
.SYNOPSIS
  在 Windows 上多开 Codex 桌面 App（手动版「Codex 多开助手」）。

.DESCRIPTION
  每个实例使用独立的 CODEX_HOME（配置 / auth / 会话）和独立的
  --user-data-dir（应用数据；用于绕过 Electron 单实例锁，让第二个窗口能开起来）。
  这样两个窗口彼此隔离，可分别登录不同账号、使用不同 Provider。

.PARAMETER Profile
  实例名，例如 work / personal / projectA。会在
  %USERPROFILE%\CodexProfiles\<Profile>\ 下创建隔离目录。

.PARAMETER CodexExe
  可选。Codex.exe 的完整路径。不填则自动探测常见安装位置。

.EXAMPLE
  .\codex-launch.ps1 -Profile work
  .\codex-launch.ps1 -Profile personal

.EXAMPLE
  .\codex-launch.ps1 -Profile work -CodexExe "D:\Apps\codex\Codex.exe"
#>
param(
  [Parameter(Mandatory = $true)]
  [string]$Profile,

  [string]$CodexExe
)

$ErrorActionPreference = "Stop"

# --- 1. 定位 Codex.exe ---------------------------------------------------------
if (-not $CodexExe) {
  $candidates = @(
    "$env:LOCALAPPDATA\Programs\codex\Codex.exe",
    "$env:LOCALAPPDATA\Programs\Codex\Codex.exe",
    "$env:LOCALAPPDATA\Programs\openai-codex\Codex.exe",
    "$env:ProgramFiles\Codex\Codex.exe"
  )
  $CodexExe = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}

if (-not $CodexExe -or -not (Test-Path $CodexExe)) {
  Write-Error @"
没找到 Codex.exe。请手动指定路径：
  .\codex-launch.ps1 -Profile $Profile -CodexExe "C:\路径\Codex.exe"

找路径方法：开始菜单搜 Codex → 右键 → 打开文件位置 → 右键快捷方式 → 属性 → 看『目标』。
"@
  exit 1
}

# --- 2. 准备隔离目录 -----------------------------------------------------------
$Base        = Join-Path $env:USERPROFILE "CodexProfiles\$Profile"
$CodexHome   = Join-Path $Base "codex-home"
$UserDataDir = Join-Path $Base "user-data"

New-Item -ItemType Directory -Force -Path $CodexHome, $UserDataDir | Out-Null

# --- 3. 启动 -------------------------------------------------------------------
$env:CODEX_HOME = $CodexHome
Start-Process -FilePath $CodexExe -ArgumentList "--user-data-dir=`"$UserDataDir`""

Write-Host "已启动 Codex 实例: $Profile" -ForegroundColor Green
Write-Host "  exe           = $CodexExe"
Write-Host "  CODEX_HOME    = $CodexHome"
Write-Host "  user-data-dir = $UserDataDir"
Write-Host ""
Write-Host "提示：每个实例第一次打开需各自登录一次（auth 存在各自的 CODEX_HOME 里）。"
