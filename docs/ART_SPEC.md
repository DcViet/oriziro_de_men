# Bảng yêu cầu đồ họa — Dế Mèn Du Ký

Dành cho họa sĩ. Hình trong `godot/art/` hiện nay là **hình tạm** do Oriziro Studio dựng bằng code (xem `docs/reference/placeholder_sprites_board.png`), để game chạy được. Mục tiêu là thay toàn bộ bằng asset vẽ tay chuyên nghiệp mà **không phải sửa code**: chỉ thả PNG đúng tên, đúng tỉ lệ vào đúng thư mục.

## Phong cách

Truyện tranh thiếu nhi, màu gouache ấm, nhìn từ ngang tầm mắt côn trùng. Đất nâu, ánh đèn hổ phách trong hang, xanh lá ngả vàng ở mặt đất. Viền nâu ấm, không dùng đen tuyệt đối. Ánh sáng đến từ trên-trái. Tham khảo bố cục hang cắt ngang trong `docs/ART_DIRECTION.md`. Không sao chép tranh của họa sĩ khác.

Nhân vật dựa theo truyện của Tô Hoài, vẽ mới hoàn toàn: **Dế Mèn** (dế đực cánh nâu bóng, râu dài, mắt to, dáng tự phụ nhưng đáng mến) và **Chị Cốc** (cò đen xanh thẫm, cổ dài, mỏ vàng có móc, mắt đỏ dữ).

## Quy ước chung

- PNG nền **trong suốt**, 32 bit, sRGB. Không để viền răng cưa trắng.
- Nhân vật **quay mặt sang phải** (game tự lật khi cần).
- **Giữ đúng tỉ lệ khung** ở bảng dưới (sai quá 3% thì kiểm thử của game báo lỗi). Độ phân giải tùy họa sĩ; khuyến nghị **3 lần** kích thước trong game cho màn hình độ nét cao, ví dụ Dế Mèn 432 × 315 px.
- **Chừa lề** quanh hình (râu, cánh, mỏ không được chạm mép ảnh).
- **Điểm neo** là chỗ game đặt sprite: chân chạm đất (nhân vật, vật cản) hoặc tâm (giọt sương, mạng nhện). Đặt hình sao cho điểm neo rơi đúng tỉ lệ ở cột "Neo".
- Cùng một nhân vật, các khung hình phải **giữ nguyên neo và cỡ** để chạy mượt.

## Đã giao

**Dế Mèn** (`De_Men_Sprites_V2`, thay bản thử 01; không trộn hai bộ): 17 chuỗi khung 512 × 512 (ngồi và đứng dậy còn 5 khung), neo chung (256, 492). Game đang dùng `walk_right`, `jump_right`, `sit_right`, `punch_right`, `kick_right` (nhập qua `tools/art/import_demen.mjs`, có làm sạch bụi alpha), nằm ở `godot/art/demen/`. Hướng trái là ảnh lật. Làng Dế dùng cả 17 bảng (WebP 960 × 640) và vẽ nhân vật với bề rộng ô 236 trong cảnh 1280 × 720 (bộ asset gốc 286, thu lại cho cân với đồ trong phòng). Runner chưa dùng: leo, quay, đứng dậy. Góp ý cho lần giao sau: kênh alpha còn nhiều điểm bán trong suốt rời khỏi hình (khoảng 5.800 điểm mỗi khung), nên xuất lại sạch; râu, khăn và tư thế hơi dao động giữa các khung.

**Làng Dế** (`Lang_De_Game_Kit`, bộ dựng màn 01): tranh hang dế cắt ngang 1637 × 961, 4 cảnh phòng WebP 1672 × 941 (nhạc, xưởng may, đồi cỏ, hầm đèn), 17 sheet Dế Mèn 960 × 640 (3 cột × 2 hàng, ô 320), vật phẩm và nút giao diện PNG 362 × 362, `manifest.json` và `map.json` (hệ 1280 × 720). Nhập ở `godot/art/village`; xem `village_sim.gd`.

**Icon giao diện** (tờ 3 × 2): cỏ, giọt nước, giỏ cỏ, huy chương, lá đọng sương, bình nước; cắt bằng `tools/art/import_icons.mjs` vào `godot/art/ui`. **Mẫu giao diện** "Hang của tôi": `docs/reference/home_ui_mockup.png`. Còn thiếu: cảnh phòng "Hang của tôi" không kèm giao diện (cửa tròn nhìn ra đồi, bàn tròn), và hình ô "Ra ngoài" dạng tròn.

**Võ đài 1v1** (`De_Men_1v1_Kit`): mỗi đối thủ một bảng 4 × 3 ô 480, neo (240, 438), 12 khung: 0-1 thủ thế, 2-3 đi, 4-7 ra đòn (chạm ở khung 6), 8 đỡ, 9 trúng đòn, 10 bại, 11 ăn mừng. Trong `godot/art/duel`: nền sân `arena.webp` (1672 × 941), `anim0..3.webp` (hướng trái), chân dung `r0..r3` (480), icon nút `skill0..2` và `punch`, vật phẩm thưởng `i0` (cỏ), `i1` (sương), `i3` (huy hiệu). Khung, thanh máu, cần điều khiển và hiệu ứng chiêu được vẽ bằng code theo `arena.js`, `skills.js` của kit (`godot/duel_view.gd`).

**Lối về Chợ Lá** (`Loi_Ve_Cho_La_Kit`): trong `godot/art/road` có cảnh chợ 2D nhìn ngang `market.webp` (`Cho_La_V2_Kit`, hiện ở 1280 x 720, chân đi trên đường đất ở y = 519), cảnh dốc isometric `road.webp` và các ảnh tĩnh nền trong suốt: khách đi chợ `moth`, `bee`, `ant`, `lady`; nhện `spider` (đứng), `leap` (nhảy), `queen` (Mụ Tơ Sắt). Nhện vẽ hướng trái, neo giữa đáy. Khung, bảng thoại, mạng tơ và hiệu ứng vẽ bằng code theo `arena.js` của kit (`godot/road_view.gd`).

**Màn tải và đoạn kết:** `godot/art/ui/loading.png` (1280 x 720, PNG, tranh Lúa Vàng bản đầu) là ảnh lúc tải game (`boot_splash` trong `project.godot`). Trong `godot/art/ending`: `city.webp` (bản đồ 2,5D của `Cho_La_V2_Kit`, dùng cho phần hé lộ thành phố ngầm) và `termite.png` (ảnh tạm, chờ họa sĩ).

**Đuổi bắt** (`Goc_Da_Parallax_Kit`, nền đường và cánh đồng theo `Cho_La_V2_Kit`): trong `godot/art/chase`, đường Gốc Đa là một tranh `hill.webp` cắt ba dải ngang: đồi và cây đa (0 đến 63,5% chiều cao, trượt 0,105), đường đất (63,5 đến 70,7%, trượt 1), cỏ gần (phần còn lại, trượt 1,15); ô lẻ được lật gương nên hai mép không cần khớp sẵn. Cảnh gắp dùng `dangle.png` (4 tư thế đung đưa, ô vuông 2 x 2), mỏ dưới của chim được cắt riêng bằng code để há ra. Nền khác: `cave.webp` (hang dọc), `field.webp` (chương II, cũng chia dải như trên: đường đất ở khoảng 67 đến 74% chiều cao); Lão Chả hai tư thế vỗ cánh `up.png`, `down.png` (cùng ô, neo đầu mỏ); quả gai `burr.png`, ong `wasp.png`, bậc rêu `platform.png`. Bản trong game đã thu nhỏ so với bản giao (`godot/chase_view.gd`).

**Thủ thành Gốc Đa** (`Thu_Thanh_Goc_Da_Kit`): trong `godot/art/siege`, bản đồ `fort.webp` (1672 × 941, đường và 12 ô đặt quân tính theo tranh này, đổi tranh phải giữ nguyên đường đi); ba loại kiến `scout.png`, `shieldAnt.png`, `chief.png` (một ảnh, quay mặt sang phải, game tự nhún và lật); ba cây `thorn.png`, `dewbell.png`, `spore.png` (một ảnh). Đồng minh dùng khung đánh sẵn có của Dế Mèn, Dế Chũi, Xén Tóc (`godot/siege_view.gd`).

## Sprite chạy còn thiếu (thư mục `godot/art/`)

Chiều rộng là kích thước khi vẽ trong game (màn hình thiết kế 960 × 540). Neo tính theo tỉ lệ (rộng, cao) của ảnh, gốc ở góc trên-trái.

| File | Rộng trong game | Tỉ lệ khung (rộng:cao) | Neo (x, y) | Ghi chú |
|---|---|---|---|---|
| `chars/cuoc_up.png` | 451 | 1.414 (1353×957 ở 3x) | 0.656, 0.959 | Chị Cốc, cánh giương. Neo ở tâm đầu theo chiều ngang, chạm đất theo chiều dọc |
| `chars/cuoc_down.png` | 451 | 1.414 | 0.656, 0.959 | Cánh hạ |
| `props/rock.png` | 62.4 | 1.215 (187×154 ở 3x) | 0.5, 0.935 | Đá cản đường |
| `props/thorn.png` | 87.4 | 2.0 (262×131 ở 3x) | 0.5, 0.926 | Bụi gai |
| `props/puddle.png` | 135.7 | 4.462 (407×91 ở 3x) | 0.5, 0.585 | Vũng nước, nhìn gần như từ trên xuống. Neo ở mặt nước |
| `props/dragonfly_a.png` | 108 | 1.714 (324×189 ở 3x) | 0.417, 0.476 | Chuồn chuồn, **đầu quay sang phải** (game tự lật sang trái), cánh nhịp A |
| `props/dragonfly_b.png` | 108 | 1.714 | 0.417, 0.476 | Cánh nhịp B |
| `props/web.png` | 104 | 0.765 (312×408 ở 3x) | 0.5, 0.553 | Mạng nhện có nhện ở giữa. Tâm mạng ở neo; game tự vẽ sợi tơ treo từ trên xuống |
| `props/dew.png` | 27.7 | 0.808 (83×103 ở 3x) | 0.5, 0.596 | Giọt sương, vật nhặt |

Muốn đổi cỡ hoặc neo, sửa một dòng trong `godot/sprite_spec.gd`. Kiểm tra bằng `godot --headless --path godot -s tests/test_sim.gd` (phần "sprite").

### Va chạm (để sprite khớp luật chơi)

Hộp va chạm tính theo đơn vị game, từ chân lên: đá 48 rộng × 44 cao, gai 70 × 34, vũng nước 120 rộng (Dế Mèn rơi xuống nếu không nhảy), chuồn chuồn 60 × từ 40 đến 84 cao, mạng nhện 30 rộng từ độ cao 36 lên trần. Phần hình trông thấy nên xấp xỉ các hộp này, để người chơi thấy công bằng.

## Cần thêm sau (giai đoạn 2)

- **Hoạt ảnh Dế Mèn đầy đủ**: chu kỳ chạy 6–8 khung, nhảy (lấy đà, bay, rơi), lướt/cúi, vấp ngã, thắng. Chị Cốc: 4–6 khung vỗ cánh, mổ.
- **Nền chạy cho 5 chương** (cỏ, hang rễ, đầm sen, bụi tre, đường du ký), mỗi chương 3 lớp cuộn thị sai, ghép nối liền ngang: trời, đồi xa, cây gần. Cao 540, rộng tối thiểu 1920, cuộn lặp được.
- **(Đã bỏ)** ~~Bản đồ cắt ngang `godot/art/map/map_bg.png`~~, game không còn dùng bản đồ này; chỉ dùng bản đồ họa sĩ giao. Mô tả cũ: tỉ lệ **11 : 6** (ví dụ 2200 × 1200 hoặc 4400 × 2400), phủ vùng thế giới x −300..1900, y −150..1050. Nếu file có mặt, game dùng nó thay bản vẽ tạm. Đường hầm, phòng, cửa hang phải **trùng vị trí** với `docs/reference/map_layout_reference.png` (cùng tọa độ), vì nút chương và Dế Mèn đi dọc các đường hầm đó. Bố cục cắt ngang: mặt đất đồi cỏ, hai cây lớn bên trái, cây xanh xám bên phải, gốc cây gãy giữa bản đồ, 10 phòng ấm đèn nối nhau bằng hầm.
- Các phòng có sinh hoạt côn trùng nhỏ: giường, bàn, giá sách, hũ, chậu cây, võng, tinh thể và nấm phát sáng ở phòng sâu nhất.
- **Giao diện**: nút, khung hội thoại, huy hiệu sao, biểu tượng âm thanh. Làm sau khi chốt nhân vật.

## Giao nhận

Thả PNG vào `godot/art/...` đúng tên, chạy kiểm thử rồi mở game (F1 đến F5 nhảy vào chương 1–5 ở bản debug). Bản quyền hình do họa sĩ giao cho Oriziro Studio theo hợp đồng riêng; thêm tên người vẽ và giấy phép vào `docs/CREDITS.md` khi giao.
