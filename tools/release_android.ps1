# Dựng APK release ký bằng khóa thật. Khóa nằm NGOÀI repo (mặc định C:\Users\NAMDC\OriziroSigning), mật khẩu đọc từ
# tệp THONG_TIN_KHOA_KY.txt trong thư mục đó, không bao giờ ghi vào repo.
#   .\tools\release_android.ps1                    -> godot\build\android\MenGio.apk (ký bằng khóa tải lên)
#   .\tools\release_android.ps1 -Aab               -> godot\build\android\MenGio.aab (gói nộp Google Play)
#   .\tools\release_android.ps1 -VersionCode 2     -> đặt mã phiên bản (phải tăng mỗi lần tải lên Play)
param([string]$SigningDir = "C:\Users\NAMDC\OriziroSigning", [string]$VersionCode = "", [switch]$Aab)
$ErrorActionPreference = "Stop"
$info = Get-Content (Join-Path $SigningDir "THONG_TIN_KHOA_KY.txt") -Raw
$pw = ([regex]::Match($info, 'Mat khau : (\S+)')).Groups[1].Value
if ($pw -eq "") { throw "Không đọc được mật khẩu trong THONG_TIN_KHOA_KY.txt" }
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = Join-Path $SigningDir "mengio-upload.keystore"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "mengio"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = $pw
if ($Aab) {
    # Gói .aab cho Google Play (dựng bằng Gradle; cần godot\android\build, xem docs/STORE_RELEASE.md mục 2.2).
    $proj = Join-Path (Split-Path $PSScriptRoot -Parent) "godot"
    if (-not (Test-Path (Join-Path $proj "android\build\build.gradle"))) { throw "Chưa cài Android build template vào godot\android\build" }
    if ($VersionCode -ne "") {
        $cfg = Join-Path $proj "export_presets.cfg"
        $txt = [IO.File]::ReadAllText($cfg) -replace "(?m)^version/code=.*$", "version/code=$VersionCode"
        [IO.File]::WriteAllText($cfg, $txt, (New-Object Text.UTF8Encoding $false))
    }
    Push-Location $proj
    try {
        # Không dùng -Wait: nó chờ cả Gradle daemon (java.exe sống thêm vài giờ) nên script sẽ treo sau khi dựng xong.
        $p = Start-Process -FilePath godot -ArgumentList "--headless", "--export-release", "`"Android AAB`"", "build/android/MenGio.aab" -NoNewWindow -PassThru
        $null = $p.Handle; $p.WaitForExit()
        if ($p.ExitCode -ne 0) { throw "godot thoát với mã $($p.ExitCode)" }
        Get-ChildItem build/android -Filter *.aab | Select-Object Name, @{n = "MB"; e = { [math]::Round($_.Length / 1MB, 1) } }
    } finally { Pop-Location }
} else {
    & (Join-Path $PSScriptRoot "build_android.ps1") -Release -VersionCode $VersionCode
}
