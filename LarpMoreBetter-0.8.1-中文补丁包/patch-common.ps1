# LarpMoreBetter 0.8.1 简体中文补丁 - 安装/恢复脚本公共函数

try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }

$script:BackupName = 'larp-launcher.exe.original.bak'
$script:BackupHashName = 'larp-launcher.exe.original.sha256.txt'

function Stop-Patch([string]$Message) {
    Write-Host ''
    Write-Host ('[错误] ' + $Message) -ForegroundColor Red
    exit 1
}

function ConvertTo-CleanPath([string]$PathText) {
    if ([string]::IsNullOrWhiteSpace($PathText)) { return '' }
    return $PathText.Trim().Trim('"').Trim("'").Trim()
}

function Test-LmbInstallDir([string]$Dir) {
    if ([string]::IsNullOrWhiteSpace($Dir)) { return $false }
    if (-not (Test-Path -LiteralPath $Dir -PathType Container)) { return $false }
    $exe = Join-Path $Dir 'larp-launcher.exe'
    $cfg = Join-Path $Dir 'lmb.toml'
    return (Test-Path -LiteralPath $exe -PathType Leaf) -and (Test-Path -LiteralPath $cfg -PathType Leaf)
}

function Find-LmbInstallDir([string]$Requested) {
    $req = ConvertTo-CleanPath $Requested
    if ($req) {
        if (Test-LmbInstallDir $req) {
            return (Resolve-Path -LiteralPath $req).Path.TrimEnd('\')
        }
        Stop-Patch ('指定的安装文件夹无效（需要同时包含 larp-launcher.exe 和 lmb.toml）：' + $req)
    }
    $parent = Split-Path -Parent $script:PatchDir
    if ([string]::IsNullOrWhiteSpace($parent)) { return $null }
    $preferred = Join-Path $parent 'LarpMoreBetter-0.8.1'
    if (Test-LmbInstallDir $preferred) {
        return (Resolve-Path -LiteralPath $preferred).Path.TrimEnd('\')
    }
    $found = New-Object 'System.Collections.Generic.List[string]'
    if (Test-Path -LiteralPath $parent -PathType Container) {
        foreach ($d in @(Get-ChildItem -LiteralPath $parent -Directory -ErrorAction SilentlyContinue)) {
            if ($d.FullName.TrimEnd('\') -ieq $script:PatchDir.TrimEnd('\')) { continue }
            if (Test-LmbInstallDir $d.FullName) { $found.Add($d.FullName.TrimEnd('\')) }
        }
    }
    if ($found.Count -eq 1) { return $found[0] }
    return $null
}

function Resolve-LmbInstallDirInteractive([string]$Requested) {
    $dir = Find-LmbInstallDir $Requested
    if ($dir) { return $dir }
    Write-Host '未自动找到 LarpMoreBetter 安装文件夹。'
    Write-Host '请把安装文件夹（其中包含 larp-launcher.exe 和 lmb.toml）拖到本窗口，然后按回车：'
    for ($i = 0; $i -lt 3; $i++) {
        $typed = Read-Host '安装文件夹路径'
        $typed = ConvertTo-CleanPath $typed
        if (-not $typed) { break }
        if (Test-LmbInstallDir $typed) {
            return (Resolve-Path -LiteralPath $typed).Path.TrimEnd('\')
        }
        Write-Host '该路径无效：文件夹中需要同时存在 larp-launcher.exe 和 lmb.toml。' -ForegroundColor Yellow
    }
    return $null
}

function Assert-LauncherNotRunning {
    $procs = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -ieq 'larp-launcher' })
    if ($procs.Count -gt 0) {
        Stop-Patch '启动器正在运行。请先完全退出 LarpMoreBetter 启动器（以及正在进行的启动流程），然后重试。'
    }
}

function Get-Sha256([string]$Path) {
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

function Resolve-RealPath([string]$Path) {
    return (Resolve-Path -LiteralPath $Path).Path
}
