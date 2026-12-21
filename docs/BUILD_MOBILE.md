# Build bản mobile (APK, IPA)

Game là Godot 4.7.2, ngang màn hình (landscape), bộ dựng GL Compatibility, nén ảnh ETC2/ASTC. Hai preset đã có trong `godot/export_presets.cfg`: **Android** và **iOS**.

| | Android | iOS |
|---|---|---|
| Mã gói | `com.orizirostudio.mengio` | `com.orizirostudio.mengio` |
| Phiên bản | `0.1.0` (mã số tăng mỗi lần build CI) | `0.1.0` |
| Kiến trúc | arm64-v8a | arm64 |
| Quyền (permission) | không xin quyền nào | không xin quyền nào |
| Icon | `godot/icons/icon_192.png` + icon thích ứng 432 (họa sĩ, dựng bằng `tests/make_icons.gd`) | `godot/icons/icon_1024.png` |
| Build ở đâu | Windows hoặc Linux hoặc CI | **chỉ macOS** (Windows chỉ xuất được dự án Xcode) |

## Android (APK)

**Trên máy này (Windows):** đã có JDK 17, Android SDK, bản mẫu xuất của Godot.

```powershell
.\tools\build_android.ps1            # APK debug: godot\build\android\MenGio-debug.apk
.\tools\build_android.ps1 -Release   # APK release, cần khóa ký (bên dưới)
```

Cài lên điện thoại: bật gỡ lỗi USB rồi `adb install -r godot\build\android\MenGio-debug.apk`, hoặc chép file sang điện thoại và mở.

**Khóa ký thật** đã tạo (xem [STORE_RELEASE.md](STORE_RELEASE.md) mục 2.1; script `tools/release_android.ps1`). Cách tạo lại nếu cần (làm một lần, cất kỹ, mất là không cập nhật được bản đã đăng):

```powershell
keytool -genkeypair -v -keystore C:\đường\dẫn\an\toàn\mengio-release.keystore -alias mengio -keyalg RSA -keysize 2048 -validity 10000
```

Đặt file khóa ngoài thư mục repo (hoặc trong `signing/`, đã bị `.gitignore`). Mật khẩu tuyệt đối không ghi vào `export_presets.cfg` (repo công khai). Trước khi chạy `-Release`:

```powershell
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = "C:\...\mengio-release.keystore"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "mengio"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = "<mật khẩu>"
```

**Google Play** bắt buộc file `.aab` cho app mới. Preset hiện xuất `.apk` bằng bản mẫu dựng sẵn. Muốn `.aab`: cài "Android build template" trong editor (Project > Install Android Build Template), bật `gradle_build/use_gradle_build`, đặt `export_format` là Android App Bundle, và cần thêm Android cmdline-tools. Chưa làm vì chưa cần đăng cửa hàng.

## iOS (IPA)

Cần **Mac** và **tài khoản Apple Developer** (99 USD/năm): Windows không dựng được IPA, chỉ ra dự án Xcode.

Cách 1, trên Mac có Godot và Xcode: mở project, Project > Export > iOS, điền `App Store Team ID`, `Bundle Identifier`, chứng chỉ và hồ sơ cấp phép (provisioning profile), bấm Export Project rồi Archive trong Xcode (hoặc Godot tự ra `.ipa` trên macOS).

Cách 2, GitHub Actions (không cần Mac): tab Actions > **Build mobile** > Run workflow. Chưa có secret Apple thì ra gói `MenGio-iOS-Xcode-project` (dự án Xcode chưa ký). Có đủ secret thì ra `MenGio-iOS-ipa` đã ký.

## GitHub Actions (`.github/workflows/mobile.yml`)

Chạy tay (Run workflow) hoặc khi đẩy tag `v*` (ví dụ `git tag v0.1.0 && git push --tags`). Chạy kiểm thử trước, rồi dựng Android và iOS.

Secrets (Settings > Secrets and variables > Actions), đều tùy chọn:

| Secret | Nội dung |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | file khóa mã hóa base64: `[Convert]::ToBase64String([IO.File]::ReadAllBytes("mengio-release.keystore"))` |
| `ANDROID_KEYSTORE_USER` | alias khóa (`mengio`) |
| `ANDROID_KEYSTORE_PASSWORD` | mật khẩu khóa |
| `IOS_TEAM_ID` | Team ID (10 ký tự, trong tài khoản Apple Developer) |
| `IOS_CERT_P12_BASE64` | chứng chỉ phân phối `.p12` mã hóa base64 |
| `IOS_CERT_PASSWORD` | mật khẩu file `.p12` |
| `IOS_PROFILE_BASE64` | hồ sơ cấp phép `.mobileprovision` mã hóa base64 |
| `IOS_SIGN_IDENTITY` | tên chứng chỉ, mặc định `Apple Distribution` |

Không có `ANDROID_KEYSTORE_*` thì CI ký APK bằng khóa dùng một lần (artifact tên có chữ `TEST-signed`): cài thử được, **không đăng cửa hàng**, và mỗi lần build là một khóa khác nên không cài đè được lên bản build trước.

Kiểu xuất iOS khi chạy tay: 0 App Store, 1 Ad-hoc (cài lên máy đã đăng ký UDID trong hồ sơ), 2 Development, 3 Enterprise; hồ sơ cấp phép phải cùng loại.

## Việc còn lại trước khi đăng

> Toàn bộ quy trình đăng cửa hàng (tài khoản, khóa ký, khai báo, ảnh, nội dung) nằm ở [STORE_RELEASE.md](STORE_RELEASE.md). Mục dưới đây là bản tóm tắt cũ.

- Icon: đã dùng bộ của họa sĩ (xem `tests/make_icons.gd`). Android còn thiếu icon đơn sắc cho biểu tượng theo chủ đề (không bắt buộc).
- Chính sách quyền riêng tư: trang đầy đủ (song ngữ) nằm ở `docs/privacy/cuocphieuluucuamengio.html`, tự chứa, không tải gì từ ngoài. Đăng lên `https://orizirostudio.com/chinhsachriengtu/cuocphieuluucuamengio` rồi điền địa chỉ đó vào Google Play (Chính sách quyền riêng tư) và App Store Connect (Privacy Policy URL). Game mở đúng địa chỉ này từ Chính sách > Xem chính sách đầy đủ (`TitleView.POLICY_URL`). Nếu game đổi cách xử lý dữ liệu (quảng cáo, trực tuyến, thống kê) phải sửa trang này trước khi phát hành. Khi khai báo "Data safety" (Google) và "App Privacy" (Apple): không thu thập dữ liệu nào.
- Thử trên máy thật: hiệu năng, độ nhạy nút cảm ứng, tai thỏ và thanh điều hướng (đã bật chế độ toàn màn hình).
- **Cửa hàng (`godot/store.gd`) đang ở CHẾ ĐỘ THỬ: bấm Mua là nhận luôn, không tính tiền.** Trước khi phát hành công khai phải: (1) nối Google Play Billing và StoreKit (cần tài khoản nhà phát triển, khai báo sản phẩm có mã `com.orizirostudio.mengio.noel_combo`, `noel_costume`, `noel_decor` như trong `Store.PRODUCTS`, loại không tiêu thụ), thay thân `Store.purchase` bằng lời gọi plugin và lấy giá thật từ cửa hàng; (2) đặt `Store.test_mode := false`; (3) cập nhật trang chính sách quyền riêng tư và khai báo "Data safety"/"App Privacy" cho giao dịch trong ứng dụng; (4) nếu dùng cho trẻ em thì kiểm quy định mua hàng cho trẻ. Hình món Noel hiện là hình tạm nhuộm màu từ asset có sẵn (`JournalSim.ART`), chờ họa sĩ.
