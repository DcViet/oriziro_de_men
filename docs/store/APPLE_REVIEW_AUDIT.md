# Đối chiếu với App Store Review Guidelines

Nguồn: https://developer.apple.com/app-store/review/guidelines/ (bản "Last Updated: October 16, 2026", đọc ngày 22/12/2026). Đây là rà soát kỹ thuật của mã nguồn và nội dung đăng, không phải tư vấn pháp lý. Apple có thể diễn giải khác; mục nào ghi "cần chủ studio" là việc mã nguồn không tự giải quyết được.

## Đã sửa trong mã nguồn

| Điều | Vấn đề | Đã làm |
|---|---|---|
| 3.1.1, 2.3.1(b), 5.6 | Cửa hàng bày ba gói có giá tiền đồng nhưng không dùng In-App Purchase; nút "Xem quảng cáo (thử)" sau khi thua | **Gỡ hẳn** cửa hàng, gói Noel, đồ trang trí mua bằng tiền, nút xem quảng cáo và đồng hồ chờ hồi sức khỏi mã nguồn (`store.gd` đã xóa). Thua trận đấu thì cỏ, sương được trả lại, không còn cảnh hết cỏ sương vì thua |
| 2.1(a) | Màn Trang bị có ổ khóa và dòng "tạm khoá"; tab "Trang trí" mời ghé cửa hàng | Màn Trang bị thành màn xem bộ đồ Mèn đang mặc (chạm một món để đọc), không còn ổ khóa hay chữ khóa; tab Trang trí đã gỡ |
| 2.2 | Số phiên bản 0.1.0 và chữ "(thử)" | Đặt **1.0.0**; không còn chữ thử nào trong game |
| 2.3.8, 5.1.4(b) | Từ khóa "trẻ em" / "kids" ngụ ý ứng dụng cho trẻ em trong khi không nằm trong Kids Category | Đã bỏ khỏi từ khóa ở `LISTING.md` |
| 2.3.1(a), 2.5.19 | Phải khai các phần khóa và phím tắt trong ghi chú cho người duyệt | Đã viết lại ghi chú ở `COMPLIANCE.md` |

## Đã kiểm, không vi phạm

| Điều | Kết quả |
|---|---|
| 2.5.2 (không tải mã về chạy) | Không có HTTPRequest, không nạp gói tài nguyên ngoài. `JavaScriptBridge` chỉ chạy ở bản web |
| 5.1.1, 5.1.2 (dữ liệu) | Không thu thập gì; tiến độ lưu trong máy. Có trang chính sách và nút mở nó trong game (Chính sách ở màn mở đầu) |
| 3.1.1(a) (liên kết ngoài) | Chỉ hai liên kết: trang studio và trang chính sách. **Cần chủ studio** bảo đảm trang web không bán hay mời mua vật phẩm của game |
| 2.3.10 (nhắc nền tảng khác) | Lời trong game không có "Android", "Google", "Windows", "PC" |
| 2.5.19 (tính năng ẩn) | Không có phím gỡ lỗi hay mã gian lận. Phím tắt bàn phím chỉ trùng với nút trên màn hình |
| 2.4.1 (iPad) | Bản xuất cho iPhone và iPad; `UIRequiresFullScreen` bật nên chỉ ngang màn hình là hợp lệ |
| Mã hóa xuất khẩu | Mẫu xuất của Godot đã đặt `ITSAppUsesNonExemptEncryption = false` |
| Privacy manifest | Mẫu xuất iOS của Godot 4.7.2 có sẵn `PrivacyInfo.xcprivacy` |
| HIG: nút thoát ứng dụng | Game không có nút Thoát |
| 4.8, 5.1.1(v) (đăng nhập, xóa tài khoản) | Không có tài khoản |

## Còn rủi ro, cần chủ studio quyết định

1. **5.2.1 Sở hữu trí tuệ.** Đã bỏ dòng chữ cuối game và mọi câu trong mô tả cửa hàng nhắc tên tác phẩm, tác giả khác. Nhân vật chính trong game vẫn tên **Dế Mèn** (cũng là tên loài dế), cùng các nhân vật côn trùng khác; nếu có khiếu nại, Apple xét trên nội dung chứ không chỉ trên lời ghi nguồn. Tài liệu nội bộ trong repo công khai (`README.md`, `docs/STORY.md`, `docs/ART_*.md`, `docs/GAME_DESIGN.md`) vẫn ghi nguồn cảm hứng; chủ studio quyết định có sửa hay không.
2. **2.1(a) "Coming Soon — Part II"** ở cuối game. Lời giới thiệu phần sau là chuyện thường gặp và có khai trong ghi chú; rủi ro thấp.
3. **1.3 Kids Category.** Không chọn Kids Category: game có liên kết ra ngoài (trang studio, chính sách) mà không có cổng phụ huynh. Nếu muốn vào Kids Category phải thêm cổng phụ huynh trước hai liên kết đó.
4. **2.1 Chưa thử trên iPhone, iPad thật.** Lỗi treo, sập hay giao diện bị tai thỏ che là lý do từ chối hay gặp nhất. Phải thử qua TestFlight trước khi gửi duyệt.
5. **2.3.3 Ảnh chụp.** Ảnh trong `store/apple/` là ảnh trong game (đạt). Ảnh có viền mờ hai bên vì game 16:9; nếu người duyệt phàn nàn thì làm ảnh đúng tỉ lệ máy.
