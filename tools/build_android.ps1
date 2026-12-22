# Build APK Android bang may nay (Windows).
#   .\tools\build_android.ps1            -> ban debug (ky bang khoa debug cua Godot, cai thu duoc)
#   .\tools\build_android.ps1 -Release   -> ban release, ky bang khoa that
# Khoa that dat NGOAI repo (thu muc signing/ da bi .gitignore). Cach tao khoa: docs/BUILD_MOBILE.md.
# Truoc khi chay -Release dien 3 bien moi truong:
#   GODOT_ANDROID_KEYSTORE_RELEASE_PATH, GODOT_ANDROID_KEYSTORE_RELEASE_USER, GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
# -VersionCode 7 de dat ma phien ban (so nguyen tang dan moi lan phat hanh).
param([switch]$Release, [string]$VersionCode = "")

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$proj = Join-Path $root "godot"
Push-Location $proj
function Invoke-Godot {
    $p = Start-Process -FilePath godot -ArgumentList $args -NoNewWindow -PassThru
    $null = $p.Handle; $p.WaitForExit()
    if ($p.ExitCode -ne 0) { throw "godot thoat voi ma $($p.ExitCode)" }
}

try {
    New-Item -ItemType Directory -Force build/android | Out-Null
    Invoke-Godot --headless --import
    if ($Release) {
        foreach ($v in "GODOT_ANDROID_KEYSTORE_RELEASE_PATH", "GODOT_ANDROID_KEYSTORE_RELEASE_USER", "GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD") {
            if (-not (Test-Path "env:$v")) { throw "Thieu bien moi truong $v (xem docs/BUILD_MOBILE.md)" }
        }
        if ($VersionCode -ne "") {
            $p = Join-Path $proj "export_presets.cfg"
            $txt = [IO.File]::ReadAllText($p) -replace '(?m)^version/code=.*$', "version/code=$VersionCode"
            [IO.File]::WriteAllText($p, $txt, (New-Object Text.UTF8Encoding $false))
        }
        Invoke-Godot --headless --export-release Android build/android/MenGio.apk
    } else {
        Invoke-Godot --headless --export-debug Android build/android/MenGio-debug.apk
    }
    Get-ChildItem build/android -Filter *.apk | Select-Object Name, @{n = "MB"; e = { [math]::Round($_.Length / 1MB, 1) }}
} finally {
    Pop-Location
}
