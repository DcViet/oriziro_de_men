# Dựng APK release ký bằng khóa thật. Khóa nằm NGOÀI repo (mặc định C:\Users\NAMDC\OriziroSigning), mật khẩu đọc từ
# tệp THONG_TIN_KHOA_KY.txt trong thư mục đó, không bao giờ ghi vào repo.
#   .\tools\release_android.ps1                    -> godot\build\android\MenGio.apk (ký bằng khóa tải lên)
#   .\tools\release_android.ps1 -VersionCode 2     -> đặt mã phiên bản (phải tăng mỗi lần tải lên Play)
param([string]$SigningDir = "C:\Users\NAMDC\OriziroSigning", [string]$VersionCode = "")
$ErrorActionPreference = "Stop"
$info = Get-Content (Join-Path $SigningDir "THONG_TIN_KHOA_KY.txt") -Raw
$pw = ([regex]::Match($info, 'Mat khau : (\S+)')).Groups[1].Value
if ($pw -eq "") { throw "Không đọc được mật khẩu trong THONG_TIN_KHOA_KY.txt" }
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = Join-Path $SigningDir "mengio-upload.keystore"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "mengio"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = $pw
& (Join-Path $PSScriptRoot "build_android.ps1") -Release -VersionCode $VersionCode
