# Dế Mèn Du Ký

Game chạy một ngón, màn hình ngang, của **Oriziro Studio** ([orizirostudio.com](https://orizirostudio.com)). Phỏng theo truyện của Tô Hoài: sau chuyện với Dế Choắt, Dế Mèn rời hang, Chị Cốc đuổi sát phía sau. Người chơi chạy qua các chương, nhảy qua đá và vũng nước, cúi dưới chuồn chuồn và mạng nhện, nhặt hạt sương để kéo giãn khoảng cách với Chị Cốc.

Bản đồ là mặt cắt ngang một khu đất: đồi cỏ phía trên, mạng đường hầm và các căn phòng ấm đèn phía dưới. Mỗi chương là một điểm trên bản đồ; Dế Mèn đi dọc đường hầm tới đó.

Godot 4.7, GDScript, renderer GL Compatibility. Toàn bộ đồ họa vẽ bằng code, không có tệp ảnh. Âm thanh tổng hợp lúc khởi động.

## Chạy

```
godot --path godot
```

| Việc | Phím | Cảm ứng |
|---|---|---|
| Nhảy, nhảy đôi khi đang bay | Space, mũi tên lên, W | Chạm nửa phải màn hình |
| Cúi (chui qua mạng nhện, chuồn chuồn) | Mũi tên xuống, S | Giữ nửa trái màn hình |
| Tạm dừng | Esc, P | Nút tạm dừng |
| Chọn chương trên bản đồ | Phím 1 đến 5 | Chạm vào nút số |

Bản debug có phím tắt: F1 đến F5 vào thẳng từng chương, F9 mở khóa tất cả (không lưu).

## Kiểm thử

```
godot --headless --path godot -s tests/test_sim.gd
```

112 ca: vật lý nhảy, từng loại vật cản, luật đuổi bắt và thắng thua, bản dịch, font đủ ký tự tiếng Việt, lưu game. Có một bot chơi thử mỗi chương với nhiều seed để chắc chắn mọi chương vượt được gần như không vấp.

## Cấu trúc

| Tệp | Vai trò |
|---|---|
| `godot/sim.gd` | Lõi mô phỏng một lượt chạy: nhảy, va chạm, sinh vật cản, Chị Cốc. Không đụng đồ họa |
| `godot/chapters.gd` | Dữ liệu 5 chương: tốc độ, vật cản, bảng màu. Thêm chương mới ở đây |
| `godot/art.gd` | Vẽ Dế Mèn, Chị Cốc, vật cản, nền phần chạy |
| `godot/map_art.gd` | Bản đồ cắt ngang: đồi, cây, đất, đường hầm, phòng, nút chương, đường đi |
| `godot/map_layer.gd` | Lớp vẽ tĩnh của bản đồ (vẽ một lần) |
| `godot/main.gd` | Màn hình, đầu vào, giao diện, hiệu ứng |
| `godot/lang.gd` | Tiếng Việt và tiếng Anh |
| `godot/save_data.gd` | Số sao từng chương, kỷ lục chạy bất tận, ngôn ngữ, âm thanh |
| `godot/sfx.gd` | Âm thanh tổng hợp |
| `SPEC.md` | Tài liệu thiết kế |

## Bản quyền

Mã nguồn và đồ họa trong repo này thuộc Oriziro Studio, giữ toàn quyền.

Truyện *Dế Mèn phiêu lưu ký* của Tô Hoài **còn trong thời hạn bảo hộ** (tác giả mất năm 2014). Tên nhân vật, tình tiết và bối cảnh lấy cảm hứng từ truyện; lời thoại và cốt truyện màn chơi ở đây viết mới. Trước khi phát hành thương mại (App Store, Google Play), cần xin phép người giữ quyền.

Font Exo 2 theo giấy phép SIL OFL, xem `godot/ui/Exo2-OFL.txt`.
