# Đặt ba secret ký Android cho workflow "Build mobile" (CI dựng AAB ký thật). Chạy MỘT LẦN, trên máy bạn, đã đăng nhập `gh auth login`.
# Khóa và mật khẩu đọc từ thư mục ký ngoài repo; chỉ gửi thẳng lên GitHub Secrets (mã hóa), không in ra màn hình.
param([string]$SigningDir = "C:\Users\NAMDC\OriziroSigning", [string]$Repo = "DcViet/oriziro_de_men")
$ErrorActionPreference = "Stop"
$info = Get-Content (Join-Path $SigningDir "THONG_TIN_KHOA_KY.txt") -Raw
$pw = ([regex]::Match($info, 'Mat khau : (\S+)')).Groups[1].Value
$b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $SigningDir "mengio-upload.keystore")))
$b64 | gh secret set ANDROID_KEYSTORE_BASE64 --repo $Repo
"mengio" | gh secret set ANDROID_KEYSTORE_USER --repo $Repo
$pw | gh secret set ANDROID_KEYSTORE_PASSWORD --repo $Repo
gh secret list --repo $Repo
