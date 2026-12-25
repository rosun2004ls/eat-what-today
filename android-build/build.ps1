# 把 D:\Projects\web 打包成 APK（纯 SDK 命令行工具链，不依赖 Gradle / Android Studio / Node）
# 依赖：Android SDK build-tools 29.0.2 + platforms/android-26 + JDK 8
# 用法：pwsh -File build.ps1

param(
    [string]$Sdk = "$env:LOCALAPPDATA\Android\Sdk",
    [string]$Jdk = "$env:JAVA_HOME",
    [string]$Out = "D:\Projects\web\今天吃什么.apk"
)

$ErrorActionPreference = 'Stop'
$root  = $PSScriptRoot
$bt    = Join-Path $Sdk "build-tools\29.0.2"
$aapt2 = Join-Path $bt "aapt2.exe"
$d8    = Join-Path $bt "d8.bat"
$align = Join-Path $bt "zipalign.exe"
$sign  = Join-Path $bt "apksigner.bat"
$aj    = Join-Path $Sdk "platforms\android-26\android.jar"
$javac = Join-Path $Jdk "bin\javac.exe"
$keytool = Join-Path $Jdk "bin\keytool.exe"

foreach ($p in @($aapt2, $d8, $align, $sign, $aj, $javac, $keytool)) {
    if (-not (Test-Path $p)) { throw "缺少工具: $p" }
}

$build = Join-Path $root "build"
if (Test-Path $build) { Remove-Item $build -Recurse -Force }
New-Item -ItemType Directory -Force -Path @(
    (Join-Path $build "classes"),
    (Join-Path $build "dex")
) | Out-Null

# 0. 同步网页到 assets（改完 index.html 直接重新构建即可）
$webRoot = Split-Path $root -Parent
Copy-Item (Join-Path $webRoot "index.html") (Join-Path $root "assets\index.html") -Force

# 1. 资源
Write-Host "==> aapt2 compile"
& $aapt2 compile --dir (Join-Path $root "res") -o (Join-Path $build "res.zip")
if ($LASTEXITCODE -ne 0) { throw "aapt2 compile 失败" }

# 2. 链接资源 + assets，生成未签名 APK
Write-Host "==> aapt2 link"
& $aapt2 link -o (Join-Path $build "base.apk") -I $aj `
    --manifest (Join-Path $root "AndroidManifest.xml") `
    (Join-Path $build "res.zip") `
    -A (Join-Path $root "assets") `
    --min-sdk-version 21 --target-sdk-version 26
if ($LASTEXITCODE -ne 0) { throw "aapt2 link 失败" }

# 3. 编译 Java
Write-Host "==> javac"
& $javac -encoding UTF-8 -source 8 -target 8 -bootclasspath $aj `
    -d (Join-Path $build "classes") `
    (Join-Path $root "java\com\rosun\eatwhat\MainActivity.java")
if ($LASTEXITCODE -ne 0) { throw "javac 失败" }

# 4. 转 dex
Write-Host "==> d8"
$classFiles = Get-ChildItem (Join-Path $build "classes") -Recurse -Filter *.class | ForEach-Object { $_.FullName }
& $d8 --lib $aj --min-api 21 --output (Join-Path $build "dex") $classFiles
if ($LASTEXITCODE -ne 0) { throw "d8 失败" }

# 5. 把 classes.dex 放进 APK 根目录（用 Python zipfile，.NET 的 Update 模式写出的包 zipalign 读不了）
Write-Host "==> 打包 classes.dex"
$dexed = Join-Path $build "app-dexed.apk"
$py = (Get-Command python -ErrorAction SilentlyContinue).Source
if (-not $py) { $py = "E:\Python\python.exe" }
if (-not (Test-Path $py)) { throw "需要 Python 3 来重新打包 APK" }
& $py (Join-Path $root "repack.py") (Join-Path $build "base.apk") (Join-Path $build "dex\classes.dex") $dexed
if ($LASTEXITCODE -ne 0) { throw "repack 失败" }

# 6. 4 字节对齐（失败不中断，仅损失加载性能）
Write-Host "==> zipalign"
$aligned = Join-Path $build "app-aligned.apk"
& $align -f 4 $dexed $aligned
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $aligned)) {
    Write-Warning "zipalign 失败，改用未对齐包继续（不影响安装）"
    $aligned = $dexed
}

# 7. 签名（首次自动生成 keystore）
$ks = Join-Path $root "eatwhat.keystore"
if (-not (Test-Path $ks)) {
    Write-Host "==> 生成 keystore"
    & $keytool -genkeypair -v -keystore $ks -storepass eatwhat123 -keypass eatwhat123 `
        -alias eatwhat -keyalg RSA -keysize 2048 -validity 10000 `
        -dname "CN=EatWhat, OU=Dev, O=rosun, L=Wuhan, ST=Hubei, C=CN"
    if ($LASTEXITCODE -ne 0) { throw "keytool 失败" }
}

Write-Host "==> apksigner"
& $sign sign --ks $ks --ks-pass pass:eatwhat123 --key-pass pass:eatwhat123 --out $Out $aligned
if ($LASTEXITCODE -ne 0) { throw "apksigner 失败" }

& $sign verify --print-certs $Out
Write-Host ""
Write-Host ("OK -> {0}  ({1} MB)" -f $Out, [math]::Round((Get-Item $Out).Length / 1MB, 2))
