#Requires -Version 5.1
<#
    LarpMoreBetter 0.8.1 简体中文补丁 - 恢复英文原版脚本
    把 larp-launcher.exe.original.bak 还原为 larp-launcher.exe
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$InstallDir
)

$ErrorActionPreference = 'Stop'
$script:PatchDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $script:PatchDir 'patch-common.ps1')

Write-Host '================================================' -ForegroundColor Cyan
Write-Host '  LarpMoreBetter 0.8.1 中文补丁 - 恢复英文原版' -ForegroundColor Cyan
Write-Host '================================================' -ForegroundColor Cyan
Write-Host ''

$dir = Resolve-LmbInstallDirInteractive $InstallDir
if (-not $dir) {
    Stop-Patch '已取消：未选择有效的安装文件夹。'
}

$targetExe = Join-Path $dir 'larp-launcher.exe'
$backupExe = Join-Path $dir $script:BackupName

Write-Host ('安装文件夹：' + $dir)
Assert-LauncherNotRunning

if (-not (Test-Path -LiteralPath $backupExe -PathType Leaf)) {
    Stop-Patch ('找不到官方原版备份：' + $backupExe + '。无法自动恢复；可从官方 0.8.1 压缩包中重新解压原版 larp-launcher.exe。')
}

$backupHash = Get-Sha256 $backupExe
$targetHash = Get-Sha256 $targetExe

if ($targetHash -ieq $backupHash) {
    Write-Host ''
    Write-Host '启动器已经是官方英文原版，无需恢复。' -ForegroundColor Green
    exit 0
}

# 校验备份版本，避免误还原到其他版本
$backupVersion = ''
try { $backupVersion = (Get-Item -LiteralPath $backupExe).VersionInfo.FileVersion } catch { }
$backupVersion = ('' + $backupVersion).Trim()
if ($backupVersion -and ($backupVersion -notlike '0.8.1*')) {
    Write-Host ('提示：备份版本为 ' + $backupVersion + '，并非 0.8.1。') -ForegroundColor Yellow
}

$staging = Join-Path $dir 'larp-launcher.exe.restore.tmp'
try {
    Copy-Item -LiteralPath $backupExe -Destination $staging -Force
    if ((Get-Sha256 $staging) -ine $backupHash) {
        throw '临时文件校验失败'
    }
    Move-Item -LiteralPath $staging -Destination $targetExe -Force
} catch {
    if (Test-Path -LiteralPath $staging) {
        Remove-Item -LiteralPath $staging -Force -ErrorAction SilentlyContinue
    }
    Stop-Patch ('恢复原版启动器失败：' + $_.Exception.Message + '。请关闭占用程序后重试。')
}

if ((Get-Sha256 $targetExe) -ine $backupHash) {
    Stop-Patch '恢复后校验失败：启动器文件与备份不一致。请手动把 larp-launcher.exe.original.bak 复制为 larp-launcher.exe。'
}

Write-Host ''
Write-Host '恢复成功！启动器已还原为官方英文原版。' -ForegroundColor Green
Write-Host '  - 备份文件仍保留在安装目录中，方便以后再次安装中文补丁。'
Write-Host '  - 存档、lmb.toml、模组和日志均未被修改。'
Write-Host ''
