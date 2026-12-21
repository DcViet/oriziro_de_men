# Đối chiếu với App Store Review Guidelines

Nguồn: https://developer.apple.com/app-store/review/guidelines/ (bản "Last Updated: October 16, 2026", đọc ngày 22/12/2026). Đây là rà soát kỹ thuật của mã nguồn và nội dung đăng, không phải tư vấn pháp lý. Apple có thể diễn giải khác; mục nào ghi "cần chủ studio" là việc mã nguồn không tự giải quyết được.

## Đã sửa trong mã nguồn

| Điều | Vấn đề | Đã làm |
|---|---|---|
| 3.1.1, 2.3.1(b), 5.6 | Cửa hàng bày ba gói có giá tiền đồng nhưng không mua được và không dùng In-App Purchase. Bày giá cho nội dung số không bán qua IAP, hay quảng bá giá không có thật, là lý do từ chối | **Ẩn hẳn cửa hàng** khi các gói khóa (`Store.packs_enabled == false`): không còn nút đồng xu ở làng, phím tắt và lệnh `shop` không mở gì. Mở lại bằng đúng công tắc đó khi đã nối StoreKit |
| 2.1(a) | Tab "Trang trí" trong Túi đồ chỉ có chữ mời "ghé Cửa hàng mua gói Noel" | Ẩn tab này khi cửa hàng đóng và chưa có đồ trang trí; bỏ chữ "cửa hàng" trong lời nhắc túi trang bị trống |
| 2.1(a), 2.2 | Dòng "Chế độ thử: bấm mua KHÔNG tính tiền" | Chỉ nằm trong cửa hàng, nay không tới được |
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

1. **5.2.1 Sở hữu trí tuệ (rủi ro lớn nhất, không phải lỗi mã).** Game lấy cảm hứng từ "Dế Mèn phiêu lưu ký" của Tô Hoài; dòng chữ cuối game (`end_cr3`) và mô tả cửa hàng nêu tên tác phẩm và tác giả. Tác phẩm còn trong thời hạn bảo hộ. Apple yêu cầu có quyền với mọi tư liệu của bên thứ ba và có thể đòi giấy tờ nếu có khiếu nại. Nếu studio **đã có thỏa thuận** với người giữ quyền: giữ nguyên, chuẩn bị sẵn giấy tờ. Nếu **chưa có**: cần hỏi ý kiến pháp lý trước khi phát hành; việc bỏ tên tác phẩm khỏi mô tả không thay cho việc xin phép nếu nội dung được coi là phóng tác.
2. **2.1(a) Màn Trang bị khóa.** Túi đồ > Trang bị hiện bộ đồ Mèn đang mặc kèm ổ khóa và dòng "Trang bị mặc định đang tạm khoá." Người duyệt có thể coi là nội dung chưa xong. Đã giữ theo yêu cầu của chủ studio và có khai trong ghi chú duyệt. Cách an toàn hơn: ẩn tab Trang bị cho tới khi có trang phục mới.
3. **2.1(a) "Coming Soon — Part II"** ở cuối game. Lời giới thiệu phần sau là chuyện thường gặp và có khai trong ghi chú; rủi ro thấp.
4. **2.2 Số phiên bản 0.1.0.** Apple không cấm, nhưng số dưới 1.0 dễ bị hiểu là bản thử. Nên đặt **1.0.0** cho bản lên cửa hàng (`version/name`, `short_version` trong `export_presets.cfg`).
5. **1.3 Kids Category.** Không chọn Kids Category: game có liên kết ra ngoài (trang studio, chính sách) mà không có cổng phụ huynh. Nếu muốn vào Kids Category phải thêm cổng phụ huynh trước hai liên kết đó.
6. **2.1 Chưa thử trên iPhone, iPad thật.** Lỗi treo, sập hay giao diện bị tai thỏ che là lý do từ chối hay gặp nhất. Phải thử qua TestFlight trước khi gửi duyệt.
7. **2.3.3 Ảnh chụp.** Ảnh trong `store/apple/` là ảnh trong game (đạt). Ảnh có viền mờ hai bên vì game 16:9; nếu người duyệt phàn nàn thì làm ảnh đúng tỉ lệ máy.
