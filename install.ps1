<#
.SYNOPSIS
    安装 dsh-unbound 到 DeepSeek Harness 的 profile。

.DESCRIPTION
    把本目录复制到 profile 的 node_modules，安装运行时依赖，并在 profile 的
    package.json 里注册 bundle。改动前会备份 profile 配置。

.PARAMETER Profile
    profile 名称，默认 desktop。

.PARAMETER DshHome
    DSH_HOME 路径，默认 $env:USERPROFILE\.dsh。

.PARAMETER Registry
    npm 源，默认国内镜像 https://registry.npmmirror.com。

.PARAMETER SkipDeps
    跳过依赖安装（已装过 yaml 时可用）。

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1 -Profile web -SkipDeps
#>
[CmdletBinding()]
param(
    [string]$Profile = "desktop",
    [string]$DshHome = $(if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE ".dsh" }),
    [string]$Registry = "https://registry.npmmirror.com",
    [switch]$SkipDeps
)

$ErrorActionPreference = "Stop"
$pkgName = "dsh-unbound"
$src = $PSScriptRoot
$profileDir = Join-Path $DshHome "profiles\$Profile"
$profilePkg = Join-Path $profileDir "package.json"
$target = Join-Path $profileDir "node_modules\$pkgName"

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Warn2($msg) { Write-Host "!!  $msg" -ForegroundColor Yellow }

if (-not (Test-Path $profilePkg)) {
    Write-Host "找不到 profile 配置：$profilePkg" -ForegroundColor Red
    Write-Host "请确认 DeepSeek Harness 已安装并至少启动过一次，或用 -DshHome 指定路径。" -ForegroundColor Red
    exit 1
}

# 1. 备份 profile 配置
Write-Step "备份 profile 配置"
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = "$profilePkg.bak-$pkgName-$stamp"
Copy-Item $profilePkg $backup -Force
Write-Host "    $backup"

# 2. 复制插件文件
Write-Step "复制插件到 $target"
New-Item -ItemType Directory -Force -Path $target | Out-Null
$robocopyArgs = @(
    $src, $target, "/E", "/XD", "node_modules", ".git",
    "/XF", "*.tgz", "*.log", "/NFL", "/NDL", "/NJH", "/NJS"
)
& robocopy @robocopyArgs | Out-Null
if ($LASTEXITCODE -ge 8) {
    Write-Host "robocopy 失败，退出码 $LASTEXITCODE" -ForegroundColor Red
    exit 1
}

# 3. 安装运行时依赖
if (-not $SkipDeps) {
    Write-Step "安装运行时依赖（$Registry）"
    Push-Location $target
    try {
        $env:npm_config_registry = $Registry
        if (Get-Command npm -ErrorAction SilentlyContinue) {
            & npm install --omit=dev --ignore-scripts --no-audit --no-fund
        } else {
            Write-Warn2 "未找到 npm，改用宿主自带依赖兜底"
            # 插件运行期唯一必需的外部包是 yaml；宿主内已内置一份同版本，
            # 直接复用可避免「能加载但状态读取全挂」的半装状态。
            $roots = @()
            foreach ($key in @(
                "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
                "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*",
                "HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
            )) {
                $roots += Get-ItemProperty $key -ErrorAction SilentlyContinue |
                    Where-Object { $_.DisplayName -like "*DeepSeek Harness*" -and $_.InstallLocation } |
                    ForEach-Object { $_.InstallLocation }
            }
            $roots += @(
                (Join-Path $env:LOCALAPPDATA "Programs\DeepSeek Harness"),
                "C:\Program Files\DeepSeek Harness",
                "E:\dsh",
                "D:\dsh"
            )
            $hostYaml = $null
            foreach ($root in ($roots | Where-Object { $_ } | Select-Object -Unique)) {
                $cand = Join-Path $root "resources\app\dsh\node_modules\yaml\package.json"
                if (Test-Path $cand) { $hostYaml = Split-Path $cand -Parent; break }
            }
            if ($hostYaml) {
                $depDir = Join-Path $target "node_modules"
                New-Item -ItemType Directory -Force -Path $depDir | Out-Null
                & robocopy $hostYaml (Join-Path $depDir "yaml") /E /NFL /NDL /NJH /NJS /NP | Out-Null
                if ($LASTEXITCODE -lt 8) {
                    Write-Host "    已复用宿主 yaml: $hostYaml"
                } else {
                    Write-Host "    复制宿主 yaml 失败（robocopy $LASTEXITCODE）；请手动在 $target 执行 npm install --omit=dev" -ForegroundColor Red
                    exit 1
                }
            } else {
                Write-Host "    未找到可复用的 yaml，且无 npm；请安装 Node.js 后在 $target 执行 npm install --omit=dev" -ForegroundColor Red
                exit 1
            }
        }
    } finally {
        Pop-Location
    }
}

# 4. 注册 bundle
Write-Step "在 profile 的 bundles 里注册 $pkgName"
$json = Get-Content $profilePkg -Raw | ConvertFrom-Json
if (-not $json.dsh) { $json | Add-Member -NotePropertyName dsh -NotePropertyValue ([pscustomobject]@{}) }
if (-not $json.dsh.profile) { $json.dsh | Add-Member -NotePropertyName profile -NotePropertyValue ([pscustomobject]@{}) }
if (-not $json.dsh.profile.bundles) { $json.dsh.profile | Add-Member -NotePropertyName bundles -NotePropertyValue @() }

$bundles = @($json.dsh.profile.bundles)
if ($bundles -contains $pkgName) {
    Write-Host "    已存在，跳过"
} else {
    $json.dsh.profile.bundles = @($bundles + $pkgName)
    # 必须写无 BOM 的 UTF-8：PowerShell 5 的 Set-Content -Encoding UTF8 会加 BOM，
    # 带 BOM 的 JSON 会让宿主解析 profile 失败。
    $text = $json | ConvertTo-Json -Depth 20
    [IO.File]::WriteAllText($profilePkg, $text, (New-Object Text.UTF8Encoding($false)))
    Write-Host "    已添加"
}

# 5. 收尾提示
Write-Host ""
Write-Step "完成"
Write-Host "下一步："
Write-Host "  1. 完全退出 DeepSeek Harness（不是只关窗口）"
Write-Host "  2. 重新打开，点左侧栏 Unbound"
Write-Host "  3. 状态页点「应用」，再完全退出重开一次"
Write-Host "  4. 点「探针」并随便发一句，模型回显 nonce 即注入生效"
Write-Host ""
Write-Host "回滚：删除 $target，并把 $backup 覆盖回 $profilePkg"
