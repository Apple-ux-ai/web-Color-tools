# 色彩工坊 - Docker 部署打包脚本
# 在项目根目录执行: .\scripts\pack-for-docker.ps1
# 生成 color-tools-deploy.zip，可直接上传到服务器解压后 docker compose build && docker compose up -d

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$outZip = Join-Path $root "color-tools-deploy.zip"
$tempDir = Join-Path $env:TEMP ("color-tools-deploy-" + [Guid]::NewGuid().ToString('n').Substring(0, 8))

New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

$mustCopy = @(
    "src",
    "index.html",
    "package.json",
    "package-lock.json",
    "vite.config.ts",
    "tsconfig.json",
    "tailwind.config.js",
    "postcss.config.js",
    "Dockerfile",
    ".dockerignore",
    "docker-compose.yml"
)

foreach ($item in $mustCopy) {
    $src = Join-Path $root $item
    if (Test-Path $src) {
        $dest = Join-Path $tempDir $item
        if (Test-Path $src -PathType Container) {
            Copy-Item -Path $src -Destination $dest -Recurse -Force
        } else {
            Copy-Item -Path $src -Destination $dest -Force
        }
    }
}

# 可选：public、根目录图标
$optional = @("public")
foreach ($item in $optional) {
    $src = Join-Path $root $item
    if (Test-Path $src) {
        Copy-Item -Path $src -Destination (Join-Path $tempDir $item) -Recurse -Force
    }
}
Get-ChildItem -Path $root -Filter "*.png" -File | ForEach-Object { Copy-Item $_.FullName -Destination $tempDir -Force }
Get-ChildItem -Path $root -Filter "*.ico" -File | ForEach-Object { Copy-Item $_.FullName -Destination $tempDir -Force }

if (Test-Path $outZip) { Remove-Item $outZip -Force }
Compress-Archive -Path (Join-Path $tempDir "*") -DestinationPath $outZip -CompressionLevel Optimal
Remove-Item -Path $tempDir -Recurse -Force

$size = [math]::Round((Get-Item $outZip).Length / 1MB, 2)
Write-Host "已生成: $outZip ($size MB)" -ForegroundColor Green
Write-Host "请上传到宝塔 文件 -> /www/wwwroot/color-tools/ 解压后执行: docker compose build && docker compose up -d" -ForegroundColor Cyan
