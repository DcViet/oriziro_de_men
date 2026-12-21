# Đặt ba secret ký Android cho workflow "Build mobile" (CI dựng AAB ký thật). Chạy MỘT LẦN, trên máy bạn, đã đăng nhập `gh auth login`.
# Khóa và mật khẩu đọc từ thư mục ký ngoài repo; chỉ gửi thẳng lên GitHub Secrets (mã hóa), không in ra màn hình.
param([string]$SigningDir = "C:\Users\NAMDC\OriziroSigning", [string]$Repo = "DcViet/oriziro_de_men", [string]$IosTeamId = "", [string]$IosProfile = "")
$ErrorActionPreference = "Stop"
$info = Get-Content (Join-Path $SigningDir "THONG_TIN_KHOA_KY.txt") -Raw
$pw = ([regex]::Match($info, 'Mat khau : (\S+)')).Groups[1].Value
$b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $SigningDir "mengio-upload.keystore")))
$b64 | gh secret set ANDROID_KEYSTORE_BASE64 --repo $Repo
"mengio" | gh secret set ANDROID_KEYSTORE_USER --repo $Repo
$pw | gh secret set ANDROID_KEYSTORE_PASSWORD --repo $Repo
gh secret list --repo $Repo

# ---- iOS (chạy sau khi có .p12 từ tools\ios_make_p12.ps1 và hồ sơ cấp phép .mobileprovision):
#   .\tools\set_github_secrets.ps1 -IosTeamId ABCDE12345 -IosProfile C:\duong\dan\MenGio_AppStore.mobileprovision
if ($IosTeamId -ne "" -and $IosProfile -ne "") {
    $ios = Join-Path $SigningDir "ios"
    $iinfo = Get-Content (Join-Path $ios "THONG_TIN_IOS.txt") -Raw
    $ipw = ([regex]::Match($iinfo, 'Mat khau : (\S+)')).Groups[1].Value
    [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $ios "mengio-distribution.p12"))) | gh secret set IOS_CERT_P12_BASE64 --repo $Repo
    $ipw | gh secret set IOS_CERT_PASSWORD --repo $Repo
    [Convert]::ToBase64String([IO.File]::ReadAllBytes($IosProfile)) | gh secret set IOS_PROFILE_BASE64 --repo $Repo
    $IosTeamId | gh secret set IOS_TEAM_ID --repo $Repo
    "Apple Distribution" | gh secret set IOS_SIGN_IDENTITY --repo $Repo
    gh secret list --repo $Repo
}
