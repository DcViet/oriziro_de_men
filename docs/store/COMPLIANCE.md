# Câu trả lời khai báo cho cửa hàng

Dựa trên bản 1.0.0: **ngoại tuyến hoàn toàn, không tài khoản, không quảng cáo, không mua trong ứng dụng** (mã cửa hàng và quảng cáo đã gỡ hẳn; nếu thêm lại phải khai báo lại, xem cuối tệp). Cách duy nhất game dùng mạng là mở trình duyệt tới trang web studio và trang chính sách khi người chơi bấm. Dữ liệu chơi (tiến độ, cài đặt âm thanh, ngôn ngữ) chỉ nằm trong tệp lưu trên máy, không gửi đi đâu. Đối chiếu lại với `docs/privacy/cuocphieuluucuamengio.html` trước khi nộp: hai nơi phải nói cùng một điều.

Các câu hỏi của cửa hàng đổi theo thời gian: dưới đây là đáp án dự kiến, hãy đọc kỹ từng câu hỏi hiện hành rồi trả lời đúng sự thật.

## Google Play Console

| Mục | Trả lời |
|---|---|
| Ứng dụng hay trò chơi | Trò chơi (Game) |
| Miễn phí hay trả phí | Miễn phí (không đổi được sau này) |
| Ứng dụng có quảng cáo | Không |
| Quyền truy cập ứng dụng (App access) | Không hạn chế, không cần đăng nhập |
| Đối tượng mục tiêu | Chọn nhóm tuổi theo ý định; xem ghi chú "Đối tượng trẻ em" bên dưới |
| Ứng dụng tin tức, y tế, tài chính, chính phủ | Không |
| Quyền (permissions) | Không xin quyền nào. Đã kiểm bằng `aapt2 dump permissions` trên APK: không có dòng quyền nào (kể cả INTERNET); targetSdk 36, minSdk 24. Kiểm lại trên AAB trước khi nộp |
| **Data safety** | "Ứng dụng có thu thập hoặc chia sẻ dữ liệu người dùng bắt buộc không": **Không**. Không thu thập, không chia sẻ. Dữ liệu được mã hóa khi truyền: không áp dụng. Không có cách yêu cầu xóa dữ liệu vì không có dữ liệu trên máy chủ |
| Chính sách quyền riêng tư | https://orizirostudio.com/chinhsachriengtu/cuocphieuluucuamengio |
| Phân loại nội dung (IARC) | Loại: Game. Bạo lực: có bạo lực hoạt hình/giả tưởng nhẹ (côn trùng đánh nhau, không máu, không thương tích thật). Không máu me, không tình dục, không ngôn từ thô tục, không cờ bạc, không chất cấm, không chia sẻ vị trí, không tương tác người dùng, không mua hàng. Kết quả dự kiến: PEGI 7 / ESRB Everyone 10+ / IARC 7+ (theo đúng kết quả bảng câu hỏi trả về) |
| Khai báo quảng cáo, mã định danh quảng cáo (Advertising ID) | Không dùng |
| Giao dịch trong ứng dụng | Không có |

**Tài khoản cá nhân mới:** Google yêu cầu thử nghiệm kín (closed testing) với một số người thử tối thiểu trong 14 ngày liên tục trước khi xin lên bản chính thức. Xem điều kiện hiện hành trong Play Console (Dashboard > "Chạy thử nghiệm kín"). Tài khoản tổ chức thường không phải làm bước này.

**Đối tượng trẻ em:** game không có quảng cáo hay thu thập dữ liệu nên đáp ứng được chính sách Gia đình (Families). Nếu chọn nhóm tuổi dưới 13, Play áp dụng thêm chính sách Families (ví dụ nội dung phải phù hợp, không SDK không được chứng nhận); game hiện không có SDK nào. Chọn nhóm tuổi là quyết định của chủ sản phẩm.

## App Store Connect

| Mục | Trả lời |
|---|---|
| Giá | Miễn phí |
| Nhóm tuổi (Age Rating) | Trả lời bảng câu hỏi: bạo lực hoạt hình/giả tưởng: **Ít khi/nhẹ (Infrequent/Mild)**; mọi mục khác (tình dục, ngôn từ thô tục, cờ bạc, chất cấm, kinh dị, y tế, nội dung do người dùng tạo, truy cập web không giới hạn): **Không**. Dự kiến 9+ |
| **App Privacy** (nhãn dinh dưỡng) | "Data Not Collected" (không thu thập dữ liệu) |
| Privacy Policy URL | https://orizirostudio.com/chinhsachriengtu/cuocphieuluucuamengio |
| Support URL | https://orizirostudio.com |
| Mã hóa xuất khẩu (Export Compliance) | Game không có mã hóa riêng và không có mạng tuỳ biến: trả lời **không dùng mã hóa nằm ngoài mã hóa của hệ điều hành** (None of the algorithms above / exempt). Nếu Apple hỏi mỗi lần nộp, có thể thêm khóa `ITSAppUsesNonExemptEncryption = NO` vào Info.plist của dự án Xcode xuất ra |
| Quảng cáo, Theo dõi (ATT) | Không dùng; không cần hộp thoại xin theo dõi |
| Đăng nhập, xóa tài khoản | Không có tài khoản, nên không cần chức năng xóa tài khoản |
| Mua trong ứng dụng | Không có |
| Thiết bị | iPhone và iPad (`application/targeted_device_family=2`): cần ảnh chụp cả hai loại |
| Bản tối thiểu | iOS 14.0 |
| Quyền camera, micro, ảnh | Game không xin quyền nào. Bản mẫu iOS của Godot luôn ghi ba khóa `NS*UsageDescription` vào Info.plist, nên ba chuỗi `privacy/*_usage_description` trong preset được điền câu "This game does not use…" thay vì để trống (chuỗi trống dễ bị App Store Connect báo thiếu mô tả mục đích) |
| Bản quyền | © Oriziro Studio |

**Ghi chú cho người duyệt (App Review Notes):**

```
Cuộc phiêu lưu của Mèn Gió is a single-player, fully offline adventure game. There is no account, login, ads, tracking or in-app purchase in this version, and no purchase UI.

How to play: on the title screen tap "Bắt đầu" (Play). A short story intro follows (tap to continue, or Skip). Language can be switched in Settings (Vietnamese / English).

Things you may notice:
- Journal > Bag > Outfit is a view of what the character wears; tap an item to read about it. There is nothing to buy anywhere in the game.
- After the final battle the ending shows a short teaser for a future Part II ("Coming Soon"). The current version is a complete story with its own ending.
- Keyboard shortcuts (for iPad keyboards) only mirror on-screen buttons; there are no hidden features.
- The only external links are the studio website and the privacy policy, opened in the browser from the Policy button on the title screen.
```

**Privacy manifest:** Godot sinh `PrivacyInfo.xcprivacy` khi xuất iOS. Sau lần xuất đầu, mở dự án Xcode kiểm tra tệp này tồn tại (Apple từ chối bản thiếu khai báo API lý do bắt buộc).

## Nếu sau này thêm mua trong ứng dụng hoặc quảng cáo

Bản 1.0.0 không có mã nào cho việc bán hay quảng cáo. Thêm lại là làm tính năng mới:

1. Mua hàng: bắt buộc dùng Google Play Billing và StoreKit (In-App Purchase), khai báo sản phẩm ở cả hai cửa hàng, giá lấy từ cửa hàng.
2. Quảng cáo: khai báo "có quảng cáo" ở Play, điền lại Data safety và App Privacy theo SDK quảng cáo dùng, cập nhật trang chính sách quyền riêng tư; nếu đối tượng có trẻ em thì chỉ dùng SDK được chứng nhận cho trẻ.
3. Cập nhật trang chính sách quyền riêng tư và mô tả cửa hàng (hiện ghi "không quảng cáo, không mua hàng").
