#Requires -Version 5.1
<#
    LarpMoreBetter 0.8.1 简体中文补丁安装脚本
    - 只在安装目录中替换 larp-launcher.exe
    - 首次安装前把官方原版启动器备份为 larp-launcher.exe.original.bak
    - 不修改 lmb.toml、bin\、存档、模组、日志或游戏目录
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$InstallDir,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$script:PatchDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $script:PatchDir 'patch-common.ps1')

$patchedExe = Join-Path $script:PatchDir 'larp-launcher.exe'
$expectedVersion = '0.8.1'

Write-Host '================================================' -ForegroundColor Cyan
Write-Host '  LarpMoreBetter 0.8.1 简体中文补丁 - 安装程序' -ForegroundColor Cyan
Write-Host '================================================' -ForegroundColor Cyan
Write-Host ''

if (-not (Test-Path -LiteralPath $patchedExe -PathType Leaf)) {
    Stop-Patch '补丁包不完整：找不到补丁包文件夹中的 larp-launcher.exe。请重新解压完整的补丁包。'
}

$dir = Resolve-LmbInstallDirInteractive $InstallDir
if (-not $dir) {
    Stop-Patch '已取消：未选择有效的安装文件夹。可把安装文件夹拖到“安装中文补丁.bat”上重试。'
}

$targetExe = Join-Path $dir 'larp-launcher.exe'
$backupExe = Join-Path $dir $script:BackupName
$backupHashFile = Join-Path $dir $script:BackupHashName

if ((Resolve-RealPath $targetExe) -ieq (Resolve-RealPath $patchedExe)) {
    Stop-Patch '检测到补丁包被放进了安装文件夹内部。请保持补丁包为独立文件夹，不要覆盖原安装目录，然后再运行本安装脚本。'
}

Write-Host ('安装文件夹：' + $dir)
Assert-LauncherNotRunning

$sourceHash = Get-Sha256 $patchedExe
$targetHash = Get-Sha256 $targetExe

if ($targetHash -ieq $sourceHash) {
    Write-Host ''
    Write-Host '此安装文件夹中的启动器已经是中文补丁版，无需重复安装。' -ForegroundColor Green
    if (Test-Path -LiteralPath $backupExe -PathType Leaf) {
        Write-Host ('英文原版备份：' + $backupExe)
    } else {
        Write-Host '注意：未找到原始英文版备份文件，无法自动恢复英文原版。' -ForegroundColor Yellow
    }
    exit 0
}

$targetVersion = ''
try { $targetVersion = (Get-Item -LiteralPath $targetExe).VersionInfo.FileVersion } catch { }
$targetVersion = ('' + $targetVersion).Trim()

if ($targetVersion -and ($targetVersion -notlike ($expectedVersion + '*'))) {
    if (-not $Force) {
        Stop-Patch ('检测到安装文件夹中的启动器版本为 ' + $targetVersion + '，本补丁仅适用于 ' + $expectedVersion + '。为避免破坏更新的版本，已停止。若确认仍要覆盖，请用 -Force 参数运行本脚本。')
    }
    Write-Host ('警告：目标启动器版本为 ' + $targetVersion + '，仍按 -Force 继续。') -ForegroundColor Yellow
}

# 1. 备份官方原版（只在备份不存在时创建，避免覆盖唯一原版备份）
if (-not (Test-Path -LiteralPath $backupExe -PathType Leaf)) {
    Copy-Item -LiteralPath $targetExe -Destination $backupExe -Force
    if ((Get-Sha256 $backupExe) -ine $targetHash) {
        Stop-Patch '原版启动器备份校验失败，未做任何修改。'
    }
    try {
        $lines = @(
            'LarpMoreBetter launcher original backup (created by the Simplified Chinese patch installer)',
            ('file: ' + $script:BackupName),
            ('version: ' + $targetVersion),
            ('sha256: ' + (Get-Sha256 $backupExe))
        )
        [System.IO.File]::WriteAllLines($backupHashFile, $lines, (New-Object System.Text.UTF8Encoding($false)))
    } catch { }
    Write-Host ('已备份官方原版启动器：' + $backupExe)
} else {
    Write-Host ('已存在官方原版备份，保持不变：' + $backupExe)
}

# 2. 通过临时文件 + 重命名替换，尽量保证替换过程完整
$staging = Join-Path $dir 'larp-launcher.exe.zh-patch.tmp'
try {
    Copy-Item -LiteralPath $patchedExe -Destination $staging -Force
    if ((Get-Sha256 $staging) -ine $sourceHash) {
        throw '临时文件校验失败'
    }
    Move-Item -LiteralPath $staging -Destination $targetExe -Force
} catch {
    if (Test-Path -LiteralPath $staging) {
        Remove-Item -LiteralPath $staging -Force -ErrorAction SilentlyContinue
    }
    Stop-Patch ('复制中文启动器失败：' + $_.Exception.Message + '。原版启动器应未被修改，可尝试关闭杀毒软件/占用程序后重试。')
}

if ((Get-Sha256 $targetExe) -ine $sourceHash) {
    Stop-Patch '安装后校验失败：启动器文件与补丁不一致。请运行“恢复英文原版.bat”还原。'
}

Write-Host ''
Write-Host '安装成功！' -ForegroundColor Green
Write-Host '  - 启动器界面现在默认显示简体中文。'
Write-Host '  - 游戏本体、存档、lmb.toml、模组、日志和游戏目录均未被修改。'
Write-Host '  - 启动器提示需要更新时，官方更新可能覆盖本补丁；可选择暂不更新，更新后重新安装本补丁。'
Write-Host ('  - 如需恢复英文原版：双击“恢复英文原版.bat”（备份位于 ' + $backupExe + '）。')
Write-Host '  - 启动器语言也可在 lmb.toml 的 [launcher] 下设置 launcher_language = "en"（或 "auto"）。'
Write-Host '  - 游戏内 F10 菜单语言由游戏自身提供，可用 F10 菜单、--lang zh-CN 或环境变量 LARP_LANGUAGE=zh-CN 切换。'
Write-Host ''
