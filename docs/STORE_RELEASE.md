# Phát hành lên Google Play và App Store

Tài liệu này là danh sách việc từ lúc có bản build tới lúc bấm "Gửi duyệt". Chi tiết cách dựng APK/AAB/IPA ở [BUILD_MOBILE.md](BUILD_MOBILE.md). Nội dung đăng ở [store/LISTING.md](store/LISTING.md), câu trả lời khai báo ở [store/COMPLIANCE.md](store/COMPLIANCE.md), ảnh đã làm sẵn ở thư mục `store/`.

## Tình trạng hiện tại

| Hạng mục | Tình trạng |
|---|---|
| Mã gói, tên, phiên bản (`com.orizirostudio.mengio`, 1.0.0) | Xong, trong `godot/export_presets.cfg` |
| Gói AAB cho Google Play | **Đã dựng và ký thật** trên máy này: `godot/build/android/MenGio.aab` (khoảng 116 MB, mã phiên bản 1, target SDK 36, minSdk 24, không xin quyền nào). Dựng lại: `.\tools\release_android.ps1 -Aab` |
| Dự án Xcode / IPA | CI ra dự án chưa ký; ký thật cần chứng chỉ và hồ sơ từ tài khoản Apple (mục 3); khóa riêng và CSR đã tạo sẵn |
| Chính sách quyền riêng tư (hai ngôn ngữ) | Đã viết: `docs/privacy/cuocphieuluucuamengio.html`. **Chưa đăng lên web** |
| Mô tả, từ khóa, ghi chú duyệt, khai báo | Xong: `docs/store/` |
| Ảnh chụp, ảnh đại diện Play | Xong: `store/` |
| Mua trong ứng dụng, quảng cáo | **Không có**: đã gỡ hẳn cửa hàng, gói Noel, nút xem quảng cáo và đồng hồ chờ hồi sức khỏi mã nguồn |
| Icon ứng dụng | Xong: icon màu nước của họa sĩ (MenGio_PhanChieu_V2), dựng bằng `godot/tests/make_icons.gd` (iOS 1024, Android 192/512 và icon thích ứng 432, Windows .ico). Chưa có icon đơn sắc (themed) cho Android 13+, không bắt buộc |
| Khóa ký Android thật | **Đã tạo** (mục 2.1); secret GitHub chưa đặt, bạn chạy `tools/set_github_secrets.ps1` |
| Tài khoản nhà phát triển | **Việc của chủ studio** (bên dưới) |

## 0. Nhánh làm việc và đường ra bản phát hành

| Nhánh | Dùng để | Khi đẩy lên GitHub |
|---|---|---|
| `dev` | Sửa lỗi và phát triển hằng ngày | Chạy kiểm thử, dựng thử Windows và Web. Không đăng Pages, không dựng bản cửa hàng |
| `main` | Chỉ chứa mã đã ổn, là nguồn của mọi bản phát hành | Chạy kiểm thử và đăng GitHub Pages (bản chơi thử, trang chính sách riêng tư) |

Ra một bản mới:

1. Làm và kiểm trên `dev` (bộ kiểm thử `tests/test_sim.gd` phải 0 sai).
2. Tăng số phiên bản trong `godot/export_presets.cfg`: `version/name` và `application/short_version` (ví dụ 1.0.1), cùng `version/code` của Android (số nguyên, mỗi lần tải lên Play phải lớn hơn lần trước; bản đang ở Play là 1). Số build iOS do CI tự tăng theo số lần chạy.
3. Gộp `dev` vào `main` rồi đẩy `main`.
4. Android: `tools\release_android.ps1 -Aab -VersionCode <số mới>` rồi kéo tệp `.aab` vào Play Console (hoặc lấy gói `MenGio-Android-AAB-signed` từ workflow "Build mobile").
5. iOS: chạy workflow "Build mobile" trên `main` với `upload_ios=true` (hết máy arm64 thì thêm `ios_runner=macos-26-intel`), sau đó tạo phiên bản mới trên App Store Connect, gắn build và gửi duyệt.

Đừng tạo tag dạng `v*` trên `dev`: tag đó tự kích hoạt workflow "Build mobile".

## 1. Việc chỉ chủ studio làm được

1. **Google Play Console**: phí một lần 25 USD, xác minh danh tính (cá nhân) hoặc D-U-N-S (tổ chức). Tài khoản cá nhân mới thường phải chạy thử nghiệm kín 14 ngày với số người thử Google yêu cầu trước khi lên bản chính thức, nên mở sớm.
2. **Apple Developer Program**: 99 USD mỗi năm. Cần cho cả TestFlight lẫn App Store.
3. **Đăng trang chính sách** `docs/privacy/cuocphieuluucuamengio.html` lên đúng địa chỉ https://orizirostudio.com/chinhsachriengtu/cuocphieuluucuamengio (game cũng mở đúng địa chỉ này, `TitleView.POLICY_URL`).
4. **Email liên hệ công khai** của studio (Play bắt buộc), điền vào `docs/store/LISTING.md` rồi vào cửa hàng.
5. **Đồng ý tạo khóa ký Android thật** (mục 2). Việc này chỉ làm khi chủ studio bảo làm.
6. Quyết định **nhóm tuổi mục tiêu** (xem `docs/store/COMPLIANCE.md`).

## 2. Android (Google Play)

### 2.1 Khóa ký

**Đã tạo ngày 22/12/2026** (chủ studio đồng ý): khóa tải lên (upload key) cho **Play App Signing**, RSA 2048, alias `mengio`, chủ thể `CN=Oriziro Studio, O=Oriziro Studio, C=VN`, hiệu lực tới 2054.

- Nơi cất: `C:\Users\NAMDC\OriziroSigning\` (**ngoài repo**): `mengio-upload.keystore` và `THONG_TIN_KHOA_KY.txt` (có mật khẩu). **Sao lưu cả hai tệp ở ít nhất hai nơi.** Mất khóa tải lên thì phải xin Google đặt lại, còn mật khẩu thì không lấy lại được.
- Dấu vân tay SHA-256 (công khai, dùng khi Google hay dịch vụ khác hỏi): `0B:97:1E:5A:6A:AF:03:E0:CB:21:8E:E6:6D:C0:DB:11:FB:F7:32:2B:5C:3C:66:06:A0:68:70:58:F1:87:5C:60`
- Mật khẩu không nằm trong repo, trong `export_presets.cfg` hay trong lịch sử trò chuyện. Repo chỉ có hai script đọc khóa từ thư mục trên.
- Đã thử: dựng APK release bằng khóa này, `apksigner verify` xác nhận đúng chữ ký Oriziro Studio, không xin quyền nào, target SDK 36.

Khi tải AAB lần đầu lên Play Console, giữ nguyên lựa chọn **Play App Signing** (Google giữ khóa phát hành, bạn dùng khóa này để tải lên).

### 2.2 Dựng AAB

**Cách A, trên GitHub (khuyên dùng):** chạy một lần `.\tools\set_github_secrets.ps1` trên máy bạn (đặt ba secret từ khóa ở 2.1), tức là đặt ba secret `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_USER`, `ANDROID_KEYSTORE_PASSWORD` (cách tạo base64 ở BUILD_MOBILE.md), rồi tab Actions > **Build mobile** > Run workflow. Lấy tệp `MenGio-Android-AAB-signed`. Nếu artifact có chữ `TEST-signed-KHONG-DANG-CUA-HANG` nghĩa là chưa có secret: **không nộp lên Play**.

**Cách B, trên máy Windows:** `.\tools\release_android.ps1` dựng APK ký thật (thử nhanh); muốn ra AAB thì cài Android build template (Project > Install Android Build Template trong editor), đặt ba biến môi trường `GODOT_ANDROID_KEYSTORE_RELEASE_PATH/USER/PASSWORD`, rồi:

```powershell
cd godot
godot --headless --export-release "Android AAB" build/android/MenGio.aab
```

Mỗi lần nộp bản mới, `version/code` phải **lớn hơn** bản đã tải lên (CI tự tăng; trên máy thì sửa `version/code` ở preset "Android AAB").

Kiểm tra trước khi nộp:

```powershell
# không có quyền nào, target 36
& "$env:LOCALAPPDATA\Android\Sdk\build-tools\<phiên bản>\aapt2.exe" dump badging build\android\MenGio.apk
```

### 2.3 Play Console, từng bước

1. Tạo ứng dụng: tên, ngôn ngữ mặc định Tiếng Việt, loại Game, miễn phí.
2. **Nội dung ứng dụng** (App content): chính sách quyền riêng tư, quảng cáo = không, quyền truy cập = không hạn chế, phân loại nội dung (IARC), đối tượng mục tiêu, **Data safety** = không thu thập. Đáp án ở `docs/store/COMPLIANCE.md`.
3. **Trang cửa hàng chính**: chép từ `docs/store/LISTING.md`; icon 512 (`godot/icons/playstore_512.png`), ảnh đại diện 1024×500, ảnh chụp từ `store/play/`. Thêm bản dịch English.
4. **Thử nghiệm nội bộ** (Internal testing) trước: tải AAB, thêm email người thử, cài thử trên máy thật.
5. **Thử nghiệm kín** nếu tài khoản yêu cầu, rồi **Sản xuất** (Production): chọn quốc gia, gửi duyệt. Duyệt lần đầu thường vài ngày.

## 3. iOS (App Store)

Không cần Mac để ký: CI chạy trên máy macOS của GitHub. Mình đã tạo sẵn **khóa riêng và tệp yêu cầu chứng chỉ** (CSR) ở `C:\Users\NAMDC\OriziroSigning\ios\` (ngoài repo). Các bước còn lại cần đăng nhập Apple nên chỉ chủ tài khoản làm được:

1. **Chứng chỉ**: developer.apple.com > Certificates, Identifiers & Profiles > Certificates > **+** > **Apple Distribution** > tải lên `MenGio.certSigningRequest` > tải về tệp `distribution.cer`.
2. **App ID**: Identifiers > **+** > App IDs > App > Bundle ID (Explicit) = `com.orizirostudio.mengio`, không bật capability nào.
3. **Hồ sơ cấp phép**: Profiles > **+** > **App Store Connect** (Distribution) > chọn App ID trên và chứng chỉ ở bước 1 > tải về `.mobileprovision`.
4. **Team ID** (10 ký tự): trang Membership details của tài khoản.
5. Ghép chứng chỉ với khóa riêng thành `.p12`, rồi đặt secret (chạy trên máy bạn):

```powershell
.\tools\ios_make_p12.ps1 -Cer C:\duong\dan\distribution.cer
.\tools\set_github_secrets.ps1 -IosTeamId ABCDE12345 -IosProfile C:\duong\dan\MenGio_AppStore.mobileprovision
```

6. GitHub > Actions > **Build mobile** > Run workflow (kiểu xuất mặc định **0 = App Store**). Lấy artifact `MenGio-iOS-ipa`.
7. Tạo ứng dụng trong **App Store Connect** (tên, ngôn ngữ chính, Bundle ID, SKU tùy ý, ví dụ `mengio-001`).
8. Tải IPA lên App Store Connect, không cần Mac: tạo **khóa API** (App Store Connect > Users and Access > Integrations > App Store Connect API, quyền App Manager, tải `AuthKey_XXXX.p8`), chạy `.\tools\set_github_secrets.ps1 -AscKeyId ... -AscIssuerId ... -AscKeyFile ...`, rồi chạy lại **Build mobile** với ô **upload_ios** bật: CI tự đẩy IPA lên TestFlight. (Có Mac thì dùng Transporter cũng được.) Chờ Apple xử lý rồi thử qua **TestFlight** trên iPhone và iPad thật.
9. Trang phiên bản: chép từ `docs/store/LISTING.md`; ảnh iPhone 6.5 inch và iPad 13 inch từ `store/apple/`; icon 1024 (không trong suốt, không bo góc: Apple tự bo).
10. Khai báo ở `docs/store/COMPLIANCE.md`: App Privacy = không thu thập, nhóm tuổi, mã hóa, ghi chú cho người duyệt. Chọn bản build, **Gửi duyệt**.

## 4. Trước khi bấm gửi

- [ ] Chơi hết game một lượt trên **máy Android và iPhone thật** (hiệu năng, nút cảm ứng, tai thỏ, thanh điều hướng, xoay ngang, tắt mở lại giữ tiến độ).
- [ ] Trang chính sách đã đăng và mở được từ nút trong game.
- [ ] Xem lại icon trên máy thật (Android có nhiều kiểu mặt nạ: tròn, vuông bo; chữ MÈN GIÓ nằm sát mép dưới nên đã thu nhỏ vào vùng an toàn).
- [ ] Phiên bản: `version/name`, `version/code` (Android) và `short_version`, `version` (iOS) khớp và tăng.
- [ ] Ảnh chụp đúng ngôn ngữ và không có chữ tạm, ví dụ nút "Cửa hàng".
- [ ] Game vẫn không có mua hàng hay quảng cáo; nếu thêm lại thì phải khai báo lại theo `docs/store/COMPLIANCE.md`.
- [ ] Tên trên cửa hàng khớp `package/name` trong preset ("Cuộc phiêu lưu của Mèn Gió").

## 5. Làm ảnh chụp cửa hàng lại

Ảnh thô chụp từ các script `godot/tests/shot_*.gd` có sẵn ở 1872×1053 (đúng 16:9, vừa màn hình; chụp cỡ lớn hơn màn hình thì cửa sổ bị cắt). Rồi ghép ra đúng cỡ từng cửa hàng:

```powershell
cd godot
foreach ($t in 'title','village','road','chase','siege','duel','ui') {
  Start-Process -Wait -NoNewWindow godot -ArgumentList '--path','.','--resolution','1872x1053','-s',"tests/shot_$t.gd",'--','C:\tam\anh_tho','--nosave'
}
godot --headless --path . -s tests/make_store_art.gd -- C:/tam/anh_tho ../store
```

Danh sách 8 cảnh chọn nằm ở hằng `PICKS` trong `tests/make_store_art.gd` (đổi tên ảnh thô là đổi cảnh). Ảnh ra dạng JPG, không trong suốt. Ảnh Apple (iPhone 6.5 inch 2778×1284, iPad 13 inch 2752×2064) có nền hai bên hoặc trên dưới là chính ảnh game phóng to rồi làm mờ, vì game cố định 16:9. Ảnh đại diện Play 1024×500 ghép từ tranh bìa `godot/art/ui/loading_bg.webp`. Làm lại ảnh sau khi họa sĩ giao icon, hình mới hoặc sửa chữ trong game.
