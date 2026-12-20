# Danh mục đồ họa cho họa sĩ — Cuộc phiêu lưu của Mèn Gió

Gửi họa sĩ. Ba phần: **A. đang dùng** (đã đúng kit, không cần vẽ lại), **B. đang dùng tạm** (thay bằng bản thật, game không cần sửa code), **C. còn thiếu** (cần vẽ mới). Màn hình 1280 × 720 ngang. Quy cách giao file xem `ART_BRIEF_UI_UX.md` mục 5–7.

Ghi chú: mỗi dòng ghi đường dẫn trong `godot/art/` để đặt đúng chỗ khi thay.

---

## A. Đang dùng (đã có, giữ nguyên)

### A1. Khung, nền chữ, ô (`kit/plates`, `kit/panels`, `kit/slots`, `kit/fills`)
- Nút/bảng tên: `plates/` primary, primary_pressed, secondary, selected, title, paper, resource, health
- Bảng: `panels/` dialogue (khung lời thoại), hud, inventory, journal_page, reward, defeat
- Ô: `slots/` slot_off, slot_focus, slot_green, slot_paper, key_green, key_red, portrait_blue, portrait_red
- Thanh: `fills/` fill_hp, fill_energy, fill_food, fill_water

### A2. Biểu tượng điều khiển và thanh trên (`kit/actions`, `kit/nav`)
- Điều khiển: left, right, up, down, interact (bàn tay), punch, kick, play, pause, close, confirm
- Thanh trên và sổ: bag, coin, heart, home, journal, lock, map, medal, quest, settings, sound, star, trophy
- Thương hiệu: `brand/logo.png`, `brand/scene.webp` (bìa)

### A3. Vật phẩm và trang phục (`kit/items`, 16 món)
- Thu thập: grass (cỏ), dew (sương), honey, strawberry, chestnut, lotus, silk
- Dụng cụ: basket, leaf_cup, water_jug
- Trang phục: hat, goggles, boots, scarf, vest, sash, wings, bedroll

### A4. Trang nhật ký (`kit/pages`)
- 5 trang chặng: 01_Doi_Co, 02_Bai_Co_Suong, 03_Cho_La, 04_Bay_To, 05_Chim_Cha; `book.png`, `meadow.webp`

### A5. Nhân vật và cảnh
- Dế Mèn: `village/hero/*.webp` (đứng, đi, nhảy, ngồi, đấm, đá, leo, quay); `demen/*` (đi, nhảy, đấm, đá, ngồi theo khung)
- Đối thủ đấu: `duel/r0-r3.webp`, `anim0-3.webp`, `i0 i1 i3.webp`, `skill0-2.png`, `punch.png`, `arena.webp`
- Làng: `village/bg/` village, meadow, music, workshop, cellar, plain; đồ vật `village/props/` (sách, ghế, rương, cỏ ba lá, sương, sáo, thang, đèn, gạo, trà, chỉ, bình)
- Chợ Lá: `road/` market, road (nền), ant, bee, lady, queen, spider, moth, crawl0-1, leap
- Đuổi bắt: `chase/` field, hill, cave (nền), idle, sprint, up, down, low, dip, dangle, burr, buzz, wasp, wing, platform; `chars/cuoc_up|down`
- Thủ thành: `siege/` fort (nền), chief, scout, shieldAnt, march0-2, thorn, dewbell, spore
- Kết: `ending/city.webp`, `pasture/meadow.webp`, `props/` dew, dragonfly_a/b, puddle, rock, thorn, web

---

## B. Đang dùng TẠM (thay bằng bản vẽ thật)

| # | Hạng mục | Hiện trạng | Cần |
|---|---|---|---|
| B1 | Món Noel: nón, khăn, giày (`noel_hat/scarf/boots`) | nhuộm đỏ/xanh từ hat, scarf, boots | 3 icon 256 × 256 trong suốt, cùng nét `kit/items` |
| B2 | Đồ trang trí hang Noel: cây thông, hộp quà, đèn lồng | nhuộm từ clover, chest, lamp | 3 vật thể đứng trên sàn hang, cao khoảng 180–260 px, cùng nét `village/props` |
| B3 | 8 phòng ta thêm: Hang của tôi, Quán trà, Phòng ngủ, Phòng đọc, Hang trống ×3 (tunnel1-3), Kho thức ăn | một nền trống `village/bg/plain.webp` dựng từ phòng nhạc | mỗi phòng một nền 1280 × 720 (dài hơn nếu cuộn), cửa trái/phải cùng chiều với bản đồ hang |
| B4 | Thân mối ở đoạn kết | `ending/termite.png` ảnh tạm (kiến) | chú mối bị thương, 2 tư thế: trồi lên, nói |
| B5 | Giấy, gáy lò xo, băng dính, tab của nhật ký ở màn tiêu đề và khung phụ | vẽ bằng code (`diary_view`, `title_view`) | bộ giấy/tab theo kit V8 (nếu chưa có) |
| B6 | Kiến thủ thành | một ảnh, chỉ nhún; gục thì biến mất | đi 4 khung, gục 3 khung cho kiến đỏ, kiến giáp, Kiến Vương |
| B7 | Đối thủ đứng chờ ngoài hang | dùng khung thủ thế của bảng đấu | đứng chờ lặp 4–6 khung cho Dế đồng, Dế chũi, Bọ ngựa, Xén tóc |
| B8 | Cảnh hội thoại chen giữa màn (mới) | mượn `chase/field.webp`, `chase/hill.webp`, tối đi | xem C3 |

---

## C. Còn thiếu (vẽ mới)

### C1. Biểu tượng
1. **Ô trang bị rỗng** (bóng mờ) cho 8 chỗ: đầu, cổ, thân, eo, mắt, lưng, chân, giường. 128 × 128.
2. **Kho thức ăn 6 cấp** (cấp 0–5): kho nhỏ dần đầy hơn, 1 ảnh/cấp, dùng ở hang và nút nâng cấp. 256 × 256.
3. **XP / cấp độ**: huy hiệu cấp, mũi tên nâng cấp, dấu cộng "+N" nhận thưởng. 96 × 96.
4. **Biểu tượng nhiệm vụ**: 4 chuỗi nhiệm vụ (cỏ, sương, hành trình, đấu) mỗi chuỗi 1 icon; dấu "đã nhận", "có thể nhận". 96 × 96.
5. **Huy hiệu (tab Huy hiệu)**: mỗi huy hiệu một icon nhỏ: thắng Dế đồng, Dế chũi, Bọ ngựa, Xén tóc, Người mở lối, Giữ Gốc Đa. Có bản xám (chưa đạt). 128 × 128.
6. **Khóa theo màn đấu** kèm mũi tên cạnh phòng (hiện dùng `nav/lock` + mũi tên code): một mũi tên cạnh trái/phải đủ cỡ cảm ứng, có trạng thái khóa.
7. **Cửa hàng**: nền sản phẩm, nhãn "Combo / Tiết kiệm", nút Mua, dấu "Đã sở hữu".
8. **Thông báo nhặt đồ**: viền lấp lánh khi nhặt, bong bóng "+1".

### C2. Nhân vật cho hội thoại
Khung lời thoại (`panels/dialogue`) hiện chỉ có chữ. Cần **chân dung nửa người** 400 × 500 trong suốt, hướng nhìn vào giữa, 2 biểu cảm (thường, vui/lo):
- Dế Mèn, Cụ Kiến, Chị Phấn, Dế chũi, Xén tóc, Bọ ngựa, Dế đồng, Mụ Tơ Sắt, chú mối bị thương.

### C3. Nền cho cảnh hội thoại mới (1280 × 720, tối vừa, để chữ nổi)
- `market_start`: cổng Chợ Lá, khách đứng chen trên đường, tơ giăng.
- `siege_call`: cánh đồng lúa lúc chiều, xa xa bầy kiến đỏ kéo bụi.
- `siege_won`: Gốc Đa đêm, đèn lồng, làng mở hội.
- `market_end`: đường Chợ Lá thông, bóng chim lớn lướt qua phía trên.

### C4. Biểu tượng ứng dụng và cửa hàng (bắt buộc để đăng CH Play)
- Icon 512 × 512 (nền không trong suốt).
- Icon thích ứng Android: lớp trước 432 × 432, lớp nền 432 × 432, lớp đơn sắc 432 × 432 (Dế Mèn nằm trong vòng 288 px giữa).
- Ảnh nổi bật (Feature graphic) 1024 × 500.
- Ảnh chụp màn hình 4–8 tấm: ngang 1920 × 1080 hoặc 2160 × 1080.
- iOS (sau): 1024 × 1024 không trong suốt.

### C5. Cảnh mới nên có (không bắt buộc ngay)
- Cảnh kể chuyện giữa chặng (tranh tĩnh): Chợ Lá, đuổi bắt, thủ thành, hội Gốc Đa, khe nứt mối.
- Hang mối (phần II): nền, ô, vật cản, nhân vật mối.
- Hoạt ảnh Dế Mèn: mệt (thiếu cỏ/sương), vui (lên cấp), nhận thưởng.

---

## Thứ tự gợi ý
1. **C4** (đăng cửa hàng) và **B1-B2** (Noel đang bán).
2. **C2 + C3** (cảnh hội thoại liền mạch giữa các màn).
3. **C1** (biểu tượng nhỏ, nhiều nhưng nhanh), **B3** (phòng hang).
4. **B6-B7** (hoạt ảnh), rồi **C5**.
