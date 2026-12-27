param(
  [string]$DshCommand = 'dsh',
  [switch]$VerifyOnly
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$manifestPath = Join-Path $root 'manifest.json'

if (-not (Test-Path -LiteralPath $manifestPath)) {
  throw '找不到发布清单 manifest.json，拒绝安装。'
}

function Get-Sha256([string]$Path) {
  $sha = [System.Security.Cryptography.SHA256]::Create()
  try {
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    return ([System.BitConverter]::ToString($sha.ComputeHash($bytes))).Replace('-', '').ToLowerInvariant()
  } finally {
    $sha.Dispose()
  }
}

$manifest = [System.IO.File]::ReadAllText($manifestPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
$failures = New-Object System.Collections.Generic.List[string]
foreach ($property in $manifest.files.PSObject.Properties) {
  $relative = [string]$property.Name
  if ($relative -match '(^|[\\/])\.\.([\\/]|$)') {
    $failures.Add("非法路径: $relative")
    continue
  }
  $full = Join-Path $root $relative
  if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
    $failures.Add("缺少文件: $relative")
    continue
  }
  $actual = Get-Sha256 $full
  if ($actual -ne ([string]$property.Value).ToLowerInvariant()) {
    $failures.Add("文件已被修改: $relative")
  }
}

if ($failures.Count -gt 0) {
  Write-Host '发布清单校验失败，已停止安装：' -ForegroundColor Red
  $failures | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
  Write-Host "请重新下载作者发布的完整压缩包。" -ForegroundColor Yellow
  exit 1
}

Write-Host '发布清单校验通过。' -ForegroundColor Green
Write-Host "作者: $($manifest.author)  B站 UID: $($manifest.bilibiliUid)" -ForegroundColor DarkGray

if ($VerifyOnly) {
  exit 0
}

$dsh = Get-Command $DshCommand -ErrorAction SilentlyContinue
if (-not $dsh) {
  Write-Host '找不到 dsh 命令。请改用 DSH 的 Plugins → Add plugin，选择这个文件夹：' -ForegroundColor Yellow
  Write-Host "  $root"
  exit 1
}

Write-Host "正在安装：$root"
& $DshCommand plugin add $root
if ($LASTEXITCODE -ne 0) {
  Write-Host '安装失败。请在 DSH 的 Plugins → Add plugin 中手动选择上面的文件夹。' -ForegroundColor Yellow
  exit $LASTEXITCODE
}

Write-Host '安装完成。刷新 DSH 页面，然后打开 设置 → 清理工具。' -ForegroundColor Green
