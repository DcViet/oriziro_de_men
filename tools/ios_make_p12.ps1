# Ghép chứng chỉ Apple Distribution (.cer tải từ developer.apple.com) với khóa riêng đã tạo sẵn thành tệp .p12 cho CI.
# Khóa riêng nằm ngoài repo: C:\Users\NAMDC\OriziroSigning\ios\mengio-ios.key (tạo cùng tệp yêu cầu MenGio.certSigningRequest).
#   .\tools\ios_make_p12.ps1 -Cer C:\duong\dan\distribution.cer
# Ra: <thư mục ký>\ios\mengio-distribution.p12; mật khẩu .p12 ghi vào <thư mục ký>\ios\THONG_TIN_IOS.txt (ngoài repo).
param([Parameter(Mandatory = $true)][string]$Cer, [string]$SigningDir = "C:\Users\NAMDC\OriziroSigning")
$ErrorActionPreference = "Stop"
$ios = Join-Path $SigningDir "ios"
$key = Join-Path $ios "mengio-ios.key"
if (-not (Test-Path $key)) { throw "Không thấy khóa riêng $key" }
$openssl = (Get-Command openssl -ErrorAction SilentlyContinue).Source
if (-not $openssl) { $openssl = "C:\Program Files\Git\usr\bin\openssl.exe" }
$pem = Join-Path $ios "distribution.pem"
& $openssl x509 -inform DER -in $Cer -out $pem 2>$null
if ($LASTEXITCODE -ne 0) { & $openssl x509 -in $Cer -out $pem }   # .cer dạng PEM
if ($LASTEXITCODE -ne 0) { throw "Không đọc được $Cer" }
$pw = -join ((48..57) + (65..90) + (97..122) | Get-Random -Count 24 | ForEach-Object { [char]$_ })
$p12 = Join-Path $ios "mengio-distribution.p12"
# 3DES + SHA1 để macOS (security import trên runner) đọc được.
& $openssl pkcs12 -export -inkey $key -in $pem -out $p12 -name "Apple Distribution: Oriziro Studio" -certpbe PBE-SHA1-3DES -keypbe PBE-SHA1-3DES -macalg sha1 -passout "pass:$pw"
if ($LASTEXITCODE -ne 0) { throw "openssl pkcs12 lỗi" }
$subject = & $openssl x509 -in $pem -noout -subject -enddate
Set-Content -Path (Join-Path $ios "THONG_TIN_IOS.txt") -Encoding UTF8 -Value @"
CHUNG CHI iOS - Cuoc phieu luu cua Men Gio (Oriziro Studio). KHONG CHIA SE, KHONG DUA LEN GITHUB.
Tep .p12 : mengio-distribution.p12 (cung thu muc)
Mat khau : $pw
$subject
"@
Write-Host "Xong: $p12"
Write-Host "Mật khẩu đã ghi trong $ios\THONG_TIN_IOS.txt"
