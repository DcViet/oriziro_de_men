# Dế Mèn Du Ký: tài liệu thiết kế

> Đây là đặc tả của **phần chạy**. Hướng game hiện nay (phiêu lưu, nhiệm vụ, đấu 1v1, huy hiệu) nằm ở docs/GAME_DESIGN.md.

## 1. Tổng quan

> **Đã lỗi thời:** phần chạy bất tận (Chị Cốc đuổi, năm chương, bản đồ cắt ngang vẽ bằng code) đã bỏ khỏi game. Xem README.md và docs/GAME_DESIGN.md. Phần dưới giữ lại làm tham khảo.

Game chạy một ngón, màn hình ngang, mỗi chương 1 đến 2 phút. Dế Mèn tự chạy từ trái sang phải; người chơi nhảy và cúi. Chị Cốc đuổi sau lưng: vấp vật cản thì khoảng cách tới Chị Cốc co lại, hết khoảng cách là thua. Qua chương thì mở chương kế trên bản đồ.

- Kỹ thuật: Godot 4.7 (GDScript), dự án trong `godot/`. Chưa cấu hình xuất Android, iOS, Web.
- Hệ tọa độ phần chạy: màn hình logic 960 x 540 (mở rộng theo tỉ lệ máy), mặt đất cách đáy 110 px. Độ cao trong mô phỏng tính từ mặt đất lên.
- Tên nhân vật và bối cảnh lấy cảm hứng từ truyện của Tô Hoài. Lời thoại, màn chơi viết mới. Xem mục Bản quyền trong README.

## 2. Luật chơi

Lõi nằm ở `godot/sim.gd`, chạy bước cố định 1/120 giây.

| Thông số | Giá trị |
|---|---|
| Trọng lực | 2300 px/s² |
| Nhảy từ đất, nhảy đôi | 800, 700 px/s (cao khoảng 139 px khi giữ nút) |
| Nhả nút sớm | Cắt nửa vận tốc lên, sau 0.09 s (nhảy ngắn vẫn qua được đá) |
| Rơi nhanh | Giữ nút cúi khi đang rơi: trọng lực x2.4 |
| Hộp va chạm Dế Mèn | Rộng 28; cao 50 khi đứng, 24 khi cúi |
| Khoảng cách Chị Cốc | Bắt đầu 0.7; vấp -0.3; hạt sương +0.03; hồi 0.02 mỗi giây; về 0 là thua |
| Sau khi vấp | Bất tử 1.2 s, chậm lại còn 55% tốc độ trong 0.5 s |
| Đệm lệnh nhảy | 0.1 s (chạm sớm một chút vẫn nhảy khi chạm đất) |
| Đánh (đấm, đá) | Kéo dài 0.4 s, chỉ trúng trong 0.08 đến 0.24 s sau khi ra đòn, tầm với 70 px trước thân (cộng quãng vật cản tiến tới trong cửa sổ đó). Trúng: vật cản vỡ không vấp, khoảng cách +0.04, nghỉ 0.15 s. Hụt: hụt hơi 0.7 s. Vũng nước không đánh vỡ được. Đá khi trước mặt là đá hoặc gai, đấm với chuồn chuồn và mạng nhện |

Vật cản (hộp theo bề rộng và khoảng độ cao):

| Loại | Cách qua | Ghi chú |
|---|---|---|
| Đá | Nhảy | rộng 48, cao 44 |
| Gai | Nhảy | rộng 70, cao 34 |
| Vũng nước | Nhảy (bay cho tới khi qua hết) | rộng 120, chỉ vướng khi chân sát đất |
| Chuồn chuồn | Cúi, hoặc nhảy đôi bay cao | độ cao 40 đến 84 |
| Mạng nhện | Chỉ cúi được | từ độ cao 36 lên đến trần |

Hạt sương xếp thành vòng cung trên đá, gai, vũng (dẫn người chơi nhảy đúng chỗ) và thành hàng thấp dưới chuồn chuồn, mạng nhện (dẫn cúi). Khoảng trống giữa vật cản luôn đủ 1 giây chạy trở lên.

## 3. Chương

Thứ tự đi từ trái sang phải trên bản đồ. Qua chương này (ít nhất 1 sao) mới mở chương sau.

| Chương | Nơi | Đích | Tốc độ | Vật cản |
|---|---|---|---|---|
| 1 | Bãi cỏ (mặt đất) | 500 m | 300 đến 380 | đá, gai, chuồn chuồn |
| 2 | Hầm rễ cây (dưới đất) | 600 m | 320 đến 410 | đá, mạng nhện, vũng, gai |
| 3 | Đầm sen (mặt đất) | 700 m | 340 đến 430 | vũng, đá, chuồn chuồn |
| 4 | Bụi tre và mạng nhện | 900 m | 370 đến 470 | gai, mạng nhện, chuồn chuồn, vũng |
| 5 | Đường du ký (bất tận) | không có | 380 đến 560 | tất cả |

Sao: 1 sao khi qua chương; thêm 1 nếu vấp không quá 1 lần; thêm 1 nếu nhặt từ 60% hạt sương. Chương bất tận lưu quãng đường xa nhất.

## 4. Bản đồ du ký

Mặt cắt ngang một khu đất, thế giới 1600 x 900. Bố cục lấy cảm hứng từ tranh minh họa cắt ngang hang thú (mặt đất có đồi cỏ và cây lớn, bên dưới là lớp đất sẫm với đường hầm sáng và các phòng ấm đèn). Hình trong game tự vẽ bằng code, không dùng ảnh gốc.

- Phía trên: ba lớp đồi có vân chéo, cây tròn nhỏ, nhà, hàng rào, hai thân cây lớn bên trái với rễ phủ quanh phòng nhà Dế Mèn, cây xanh xám bên phải, gốc cây gãy ở giữa.
- Phía dưới: đường hầm chính nằm ngang, các nhánh dốc lên mặt đất và xuống phòng sâu, 10 phòng có đồ đạc nhỏ và cư dân (bọ cánh cứng), thang, rễ thõng, đá cuội.
- Chương 1, 3, 4 ở mặt đất (nút số cắm trên cột gỗ cạnh cửa hang). Chương 2 ở phòng dưới rễ cây, chương 5 ở phòng sâu có tinh thể phát sáng.
- Chạm nút chương: Dế Mèn đi dọc đường hầm (tìm đường bằng BFS trên các điểm nối) rồi mở màn giới thiệu chương.
- Chọn chương là một trang nhật ký (`chapter_view.gd`) trên ảnh nền của họa sĩ; bản đồ cắt ngang vẽ bằng code đã bỏ.
- Thu phóng kiểu "cover": lấp đầy màn hình, tâm ở (800, 410), tối đa theo chiều cao 640 để các nút luôn nằm trong khung.

## 5. Đồ họa phần chạy

Ba tầng nền cuộn lệch tốc độ (trời và mây, hai lớp đồi, trang trí giữa) trên mặt cắt đất có đá và rễ như bản đồ. Mỗi chương một bảng màu và một kiểu trang trí: cỏ, hầm rễ cây (trần đất, rễ thõng, đèn vàng), sen, tre, đom đóm lúc hoàng hôn. Dế Mèn cúi thì co lại, nhảy thì chân duỗi và cánh vỗ. Chị Cốc lộ ra từ mép trái khi khoảng cách dưới 0.75, màn hình đỏ nhấp nháy khi dưới 0.3.

## 6. Việc tiếp theo

- Xuất Android, iOS, Web; CI chạy kiểm thử.
- Nhạc nền; thay âm thanh tổng hợp bằng tiếng thật.
- Thêm chương theo truyện (mỗi chương chỉ cần một mục trong `chapters.gd`, một hàng tự thêm trong `chapter_view.gd`, hai khóa bản dịch).
- Nhân vật phụ: Dế Choắt, Dế Trũi, Bọ Ngựa xuất hiện ở các phòng trên bản đồ.
- Xin phép người giữ bản quyền truyện trước khi phát hành thương mại.
