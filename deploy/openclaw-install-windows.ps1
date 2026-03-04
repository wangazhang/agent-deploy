<#
OpenClaw Windows one-click installer for beginners.

Recommended mode (WSL2):
  PowerShell -ExecutionPolicy Bypass -File .\openclaw-install-windows.ps1 -Mode WSL

Native Windows mode:
  PowerShell -ExecutionPolicy Bypass -File .\openclaw-install-windows.ps1 -Mode Native
#>

param(
    [ValidateSet("WSL", "Native")]
    [string]$Mode = "WSL",

    [ValidateSet("npm", "git")]
    [string]$InstallMethod = "npm",

    [string]$Tag = "latest",
    [string]$Distro = "Ubuntu",
    [switch]$NoOnboard,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

function Test-Admin {
    $current = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($current)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Require-Command([string]$Name) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "未找到命令: $Name"
    }
}

Write-Host ""
Write-Host "OpenClaw Windows 一键部署脚本" -ForegroundColor Cyan
Write-Host "Mode=$Mode InstallMethod=$InstallMethod Tag=$Tag" -ForegroundColor Gray
Write-Host ""

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if ($Mode -eq "WSL") {
    Require-Command "wsl.exe"

    if (-not (Test-Admin)) {
        Write-Warning "建议以管理员身份运行（首次安装 WSL 时通常需要）。"
    }

    $wslList = wsl -l -q 2>$null
    if (-not $wslList) {
        Write-Host "未检测到已安装发行版，尝试初始化 WSL..." -ForegroundColor Yellow
        wsl --install
        Write-Host "WSL 已触发安装。请重启系统后再次运行此脚本。" -ForegroundColor Yellow
        exit 0
    }

    if (-not ($wslList -match "^$Distro$" -or $wslList -match "^$Distro\s*$")) {
        Write-Warning "未找到发行版 '$Distro'。当前发行版列表："
        $wslList | ForEach-Object { Write-Host "  $_" }
        Write-Host "请修改 -Distro 参数，或先运行: wsl --install -d Ubuntu" -ForegroundColor Yellow
        exit 1
    }

    $linuxArgs = @("--install-method", $InstallMethod, "--version", $Tag)
    if ($NoOnboard) { $linuxArgs += "--no-onboard" }
    if ($DryRun) { $linuxArgs += "--dry-run" }
    $linuxArgLine = ($linuxArgs -join " ")

    $linuxCmd = "curl -fsSL --proto '=https' --tlsv1.2 https://openclaw.ai/install.sh | bash -s -- $linuxArgLine"

    Write-Host "在 WSL 中执行安装..." -ForegroundColor Green
    wsl -d $Distro -- bash -lc $linuxCmd

    Write-Host "" 
    Write-Host "WSL 模式安装流程结束。接下来在 WSL 中执行：" -ForegroundColor Green
    Write-Host "  openclaw onboard --install-daemon"
    Write-Host "  openclaw gateway status"
    Write-Host "  openclaw dashboard"
    exit 0
}

# Native mode
Write-Warning "你正在使用 Native 模式。官方仍推荐 Windows 使用 WSL2。"

$script = iwr -useb https://openclaw.ai/install.ps1
$installer = [scriptblock]::Create($script)

$params = @{
    InstallMethod = $InstallMethod
    Tag = $Tag
}
if ($NoOnboard) { $params.NoOnboard = $true }
if ($DryRun) { $params.DryRun = $true }

& $installer @params

Write-Host ""
Write-Host "Native 模式安装流程结束。若 openclaw 不可用，请重开 PowerShell。" -ForegroundColor Green
Write-Host "常见修复: npm config get prefix 并将该目录加入用户 PATH。" -ForegroundColor Yellow
