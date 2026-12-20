# Thiết kế game — Cuộc phiêu lưu của Mèn Gió (bản phiêu lưu)

Bản nháp thiết kế sau khi chốt hướng mới: **game chính là phiêu lưu khám phá; game nhỏ là đấu tay đôi 1 đối 1; làm nhiệm vụ để lấy trải nghiệm, trải nghiệm quy về vùng khám phá và huy hiệu.** Những chỗ ghi "Giả định" là chỗ tôi tự chọn để có cái chạy được; sửa được.

## 1. Trụ cột

1. **Đi và nhìn.** Người chơi dạo trong thế giới cắt ngang (hang, bãi cỏ, đầm sen, bụi tre), nói chuyện, nhặt, mở lối. Không có đồng hồ ép.
2. **Nhiệm vụ là xương sống.** Mỗi vùng có chuỗi nhiệm vụ bám theo truyện của Tô Hoài; làm xong thì mở lối và mở nhân vật mới. Nhà là hang dế; ra ngoài mới là phiêu lưu.
3. **Một thang đo duy nhất: trải nghiệm (XP).** Mọi việc (khám phá, nhiệm vụ, thắng đấu) đều cộng XP vào **vùng** nơi nó xảy ra. XP của vùng quyết định **huy hiệu** của vùng.
4. **Đấu tay đôi là trò nhỏ, không cản đường.** Có thể từ chối hoặc làm sau; thắng là thưởng và lấy huy hiệu cao hơn, thua chỉ là thử lại.

## 2. Hai tầng của thế giới

Chốt: game có **hai nơi tách bạch**, mỗi nơi một góc nhìn và một bộ hình riêng.

| | **Hang dế** (dưới đất) | **Mặt đất** (phiêu lưu) |
|---|---|---|
| Vai trò | Nhà của dế: nơi nghỉ, cất giữ, nhìn lại thành tích | Nơi dế ra đi phiêu lưu |
| Góc nhìn | Mặt cắt ngang (bản đồ đã có) | **Bản đồ isometric** riêng; các màn chơi nằm trên bản đồ này |
| Nội dung | Phòng, vật dụng, nhân vật ở nhà, bảng huy hiệu, nhận nhiệm vụ | Vùng, màn chơi, nhiệm vụ, điểm khám phá, đấu 1v1, cảnh chạy trốn |
| Hình ảnh | **Họa sĩ cung cấp** background và asset | Background riêng cho từng màn + bản đồ isometric, **sau này** |
| Trạng thái trong code | Bản đồ hang là ảnh họa sĩ (`art/village/bg/village.webp`) trong sổ Nhật ký | Chưa có |

```
Hang dế ─ cửa hang ─▶ Bản đồ isometric ─ chọn màn ─┬─ khám phá (điểm khám phá)  ─┐
   ▲                                               ├─ nhiệm vụ                  ─┼─▶ XP vùng ─▶ huy hiệu
   │                                               ├─ đấu 1v1                   ─┤
   └──────────── về nhà nghỉ, xem huy hiệu ◀───────└─ cảnh chạy trốn (mục 7)    ─┘
```

- **Hang dế (đã có bộ asset đầu của họa sĩ: `Lang_De_Game_Kit`, nhập ở `godot/art/village`)**: tranh cắt ngang toàn hang là **màn chọn điểm**; bốn điểm đã vào được (phòng nhạc, xưởng may, đồi cỏ, hầm đèn), mỗi điểm là một cảnh nhìn ngang có sàn đi bộ, vật phẩm và thang. Mã: `village_sim.gd`, `village_view.gd`. Các phòng còn lại trong tranh chờ họa sĩ giao thêm cảnh. Ý tưởng ban đầu: Dế Mèn đi giữa các phòng; mỗi phòng có việc riêng (giường để nghỉ và lưu, giá sách xem nhật ký nhiệm vụ, phòng huy hiệu, bếp và kho cất vật nhặt được). Phòng nào họa sĩ giao thêm thì thêm vào `manifest.json` và `map`, không cần sửa code.
- **Mặt đất**: bản đồ isometric gồm các vùng, mỗi vùng là một chuỗi **màn chơi**. Một màn là một cảnh có background riêng, và có thể là khám phá, nhiệm vụ, đấu, hoặc chạy trốn.
- **Cửa ra**: các nút chương hiện nay trên bản đồ cắt ngang (ở phía trên các đường hầm) trở thành **lối thoát lên mặt đất** về bản đồ isometric.

## 3. Vùng khám phá và huy hiệu

Giả định 6 vùng, trùng với bản đồ và 5 chương đang có.

| # | Vùng | Chủ đề truyện (đối chiếu lại bản gốc khi làm) | Huy hiệu | Đối thủ đấu |
|---|---|---|---|---|
| 0 | **Hang nhà** | Mèn tự phụ, láng giềng Dế Choắt, bài học đầu | Huy hiệu Chủ Hang | Tập đấu với Dế Trũi (hướng dẫn) |
| 1 | **Bãi cỏ** (chương 1) | Rời hang sau chuyện Choắt | Cỏ Non | Dế lạ ở bãi cỏ |
| 2 | **Hang rễ** (chương 2) | Đường hầm, mạng nhện | Rễ Cây | Nhện chăng tơ |
| 3 | **Đầm sen** (chương 3) | Nước, ếch, chuồn chuồn | Lá Sen | Ếch ộp |
| 4 | **Bụi tre** (chương 4) | Rừng tre, nhện, bọ ngựa | Mầm Tre | Bọ Ngựa |
| 5 | **Đường du ký** (chương 5) | Chặng cuối, Chị Cốc | Dế Mèn Du Ký | Chị Cốc (trùm) |

**Ba bậc huy hiệu** mỗi vùng: Đồng, Bạc, Vàng. Điều kiện theo phần trăm XP tối đa của vùng, không theo con số tuyệt đối:

| Bậc | Điều kiện | Mở ra |
|---|---|---|
| Đồng | 40% XP vùng | Lối sang vùng kế |
| Bạc | 75% XP vùng, đã thắng đấu của vùng | Một chiêu đánh hoặc phụ kiện |
| Vàng | 100%: mọi điểm khám phá, mọi nhiệm vụ, thắng đấu không bị trúng quá 1 đòn (tùy chọn) | Bản vẽ, tranh, trang sách minh họa |

Huy hiệu tổng: cả 6 Vàng thì mở kết thúc đặc biệt.

## 4. Trải nghiệm (XP)

| Nguồn | XP | Ghi chú |
|---|---|---|
| Điểm khám phá (một chỗ đặc biệt: hang giấu, góc nhìn, vật kỷ niệm) | 20 | 5 điểm mỗi vùng |
| Nhiệm vụ nhánh | 40 | 2 đến 3 mỗi vùng |
| Nhiệm vụ chính | 80 | 1 đến 2 mỗi vùng, mở lối |
| Thắng đấu | 60 | 1 trận mỗi vùng, thưởng thêm khi giữ máu cao |
| Hạt sương nhặt dọc đường | 1 | Chỉ để thưởng nhỏ, không tính vào tối đa của huy hiệu |

Mỗi vùng tối đa khoảng 300 XP (5×20 + 3×40 + 1×80 + 60 = 360 nếu đủ). Con số chỉnh khi có nội dung thật.

**Cấp của Dế Mèn** là tổng XP mọi vùng. Cấp mở: ô trang bị, chiêu mới, thanh máu dài hơn (nhẹ, chỉ để thưởng; huy hiệu mới là thứ quan trọng).

## 5. Nhiệm vụ

Loại nhiệm vụ nên có, từ dễ làm đến khó làm:

| Loại | Ví dụ | Cần có trong code |
|---|---|---|
| Nói chuyện / giao đồ | Mang lá khô cho Dế Trũi | Hội thoại, túi đồ |
| Nhặt | Gom 5 giọt sương cho bà ve | Vật nhặt, bộ đếm |
| Khám phá | Tìm góc nhìn trên ngọn cỏ | Điểm kích hoạt trên bản đồ |
| Đố mẹo | Mở cửa hang bằng cách xếp rễ đúng chỗ | Một hai cơ chế nhỏ (đẩy, kéo, bật) |
| Chạy trốn | Thoát khỏi Chị Cốc (đoạn đuổi bắt, `chase_sim.gd`) | Phần chạy bất tận cũ (`sim.gd`) đã bỏ |
| Đấu | Thử sức với đối thủ vùng | Trò đấu 1v1 (mục 6) |

Dữ liệu nhiệm vụ là JSON/GDScript trong `quests.gd`: `id`, `zone`, `kind`, `giver`, `steps[]`, `requires[]`, `xp`, `reward`. Trạng thái trong save: `locked | available | active | done`.

## 6. Đấu tay đôi 1 đối 1 (trò nhỏ)

Nhìn ngang như màn chạy, đấu trên một võ đài nhỏ trong cảnh nền của vùng. Dùng lại đấm, đá đã có.

| Thứ | Giả định |
|---|---|
| Điều khiển | Trái/phải: đi. Nhảy. Cúi = đỡ. J = đấm. K = đá. Nút ảo tương ứng. |
| Luật cơ bản | Đấm nhanh, ngắn tầm, ít sát thương. Đá chậm hơn, tầm xa, sát thương lớn, đỡ được bằng cúi nhưng đấm xuyên đỡ khi đối thủ đang hụt hơi. Nhảy tránh đòn thấp. |
| Hụt đòn | Hụt hơi (giống màn chạy): người đánh hụt bị lộ sơ hở. |
| Máu | Mỗi bên 100. Hết máu thua. Hết giờ thì ai nhiều máu hơn thắng. |
| Đối thủ | Mỗi đối thủ có **một mẹo** để học: ếch hay nhảy, nhện thả tơ, bọ ngựa đánh nhanh, Chị Cốc có đòn mổ cần cúi tránh rồi phản công. |
| Độ khó | Không cần chỉnh nhiều: học mẹo là thắng. Không phạt nặng khi thua. |

Cần sim riêng như `sim.gd`: `duel_sim.gd`, thuần mô phỏng, kiểm thử được bằng bot (hai bot đấu nhau, kết quả xác định).

## 7. Phần chạy hiện có

**Giả định:** giữ phần chạy làm **cảnh chạy trốn** trong cốt truyện (ví dụ sau khi trêu Chị Cốc ở vùng 1, và chặng cuối). Nó không còn là cấu trúc game mà là một loại nhiệm vụ (mục 5). Tiết kiệm công đã làm, và chạy, nhảy, đấm, đá đã có đủ.

## 8. Ánh xạ sang code hiện có

| Cái đã có | Dùng làm |
|---|---|
| `village_sim.gd`, `village_view.gd` (mới) | **Hang dế**: hub đi bộ giữa phòng, đã chạy được với 4 phòng của họa sĩ |
| (đã bỏ) `map_art.gd`, `chapter_view.gd`, `sim.gd`, `chapters.gd` | Bản đồ cắt ngang vẽ bằng code, trang chọn chương và màn chạy bất tận đã gỡ; game chỉ dùng bản đồ của họa sĩ. Huy hiệu nay là sáu huy hiệu ở `badges.gd` |
| `save_data.gd` (sao, kỷ lục) | Mở rộng: XP theo vùng, điểm đã khám phá, nhiệm vụ, huy hiệu, cấp |
| `lang.gd` | Thêm chuỗi nhiệm vụ, hội thoại, huy hiệu |
| Tests | Thêm: XP/huy hiệu, vòng đời nhiệm vụ, đấu |

File mới cần: `zones.gd`, `quests.gd`, `walk_sim.gd` (đi bộ trong hang), `dialog.gd`, `duel_sim.gd`, và khi có bản đồ isometric: `iso_map.gd` (lưới ô, vị trí màn, đường đi), `level.gd` (một màn: loại, background, mục tiêu).

## 9. Thứ tự làm (lát cắt dọc, mỗi lát chơi được)

Làm được ngay, không đợi hình (dùng hình tạm):

1. **Khung dữ liệu**: `zones.gd`, XP theo vùng, huy hiệu, lưu/đọc. Có kiểm thử.
2. **Hang dế**: Dế Mèn đi tự do giữa các phòng, tương tác với vật dụng (nghỉ, xem huy hiệu, xem nhiệm vụ), bảng huy hiệu trong phòng.
3. **Đấu 1v1**: `duel_sim.gd`, một đối thủ, bot kiểm thử, màn đấu trên nền tạm.
4. **Nhiệm vụ và hội thoại**: hộp thoại, hệ nhiệm vụ, nối với XP.

Cần có hình/bản đồ trước:

5. **Bản đồ isometric** và các màn chơi: khi có bản đồ và background từ họa sĩ. Trong lúc chờ, có thể dựng khung (lưới ô, nút màn, đường đi) bằng hình tạm để chốt cách điều hướng.
6. Điền nội dung vùng 1 đến 5, hoàn thiện huy hiệu và kết thúc.

## 10. Nhu cầu hình ảnh thêm

**Họa sĩ cung cấp (đã chốt):**
- **Hang dế**: đã nhận tranh cắt ngang và 4 cảnh phòng (`godot/art/village`). Còn chờ cảnh các phòng khác trong tranh và asset từng phòng: giường, bàn, giá sách, hũ, chậu cây, võng, tinh thể, nấm phát sáng, bảng huy hiệu.
- **Bản đồ isometric** mặt đất (sau): ô nền theo vùng, cây, đá, nước, nhà, cầu, đường; kèm nút màn.
- **Background từng màn** trên mặt đất (sau): mỗi màn một nền; màn chạy trốn cần nền 3 lớp cuộn.

**Còn lại:**

- Dế Mèn: đỡ đòn, bị đánh, ngã, thắng, nói chuyện (đứng yên có sẵn). Đã có đấm, đá, đi, nhảy, ngồi.
- Đối thủ: Dế lạ, Nhện, Ếch, Bọ Ngựa, Chị Cốc: mỗi người đứng, đòn 1, đòn 2, bị đánh, ngã. Prompt có trong `ART_PROMPTS.md`.
- NPC: Dế Choắt, Dế Trũi, vài dân làng.
- Giao diện: bảng huy hiệu (3 bậc × 6 vùng), thanh máu, khung hội thoại, biểu tượng nhiệm vụ.

## 11. Chưa chốt (cần bạn quyết)

Đã chốt: hang dế là mặt cắt ngang, mặt đất là bản đồ isometric với các màn chơi.

1. **Màn chơi trên bản đồ isometric** là gì: mỗi nút là một **cảnh tự chứa** (một background, một loại màn: khám phá, nhiệm vụ, đấu, hay chạy trốn)? Hay Dế Mèn **đi tự do trên bản đồ isometric** để gặp sự kiện? (Giả định: nút màn, giống bản đồ chương hiện nay nhưng góc nhìn isometric.)
2. **Phần chạy**: giữ làm một loại màn chạy trốn (giả định) hay bỏ?
3. **Đấu**: một người chơi với máy (giả định) hay có hai người chơi cùng máy?
4. **Huy hiệu vàng có bắt buộc thắng đấu không sát thương** hay chỉ cần đủ XP?
5. **Độ dài**: bản đầu 1 vùng hay đủ 6 vùng?
6. **Trong hang dế**, nhân vật đi tự do bằng nút di chuyển hay chạm vào phòng/vật dụng để tương tác (không đi bộ)? (Giả định: đi bộ ngang giữa các phòng, chạm vật dụng để dùng.)

## 12. Chuẩn map 2,5D

Áp dụng cho mọi map đi bộ trên mặt phẳng nhìn chếch (Chợ Lá, sân đấu nhện, Bãi Cỏ Sương và các map sau; tất cả là điểm đến riêng). Mẫu chuẩn là map đánh nhện (`road_sim.gd`, `road_view.gd`); Bãi Cỏ Sương (`pasture_sim.gd`, `pasture_view.gd`) làm theo. Mô phỏng thuần, kiểm thử được; lớp vẽ không giữ trạng thái đi.

**Điều khiển**
- Cần điều khiển ảo dùng chung (`DuelView._stick`), phím WASD hoặc mũi tên. Không có chạm để đi tới chỗ. Mô phỏng nhận `held["dir"]` (Vector2, dài tối đa 1) hoặc `left/right/up/down`.
- **Cần nổi:** chạm vào chỗ trống ở nửa trái màn (`DuelView.STICK_ZONE`) thì cần hiện ngay dưới ngón, khỏi phải mò đúng vòng ở góc; chạm trong vòng góc (`STICK_GRAB`) thì kéo từ vòng đó như cũ. Kéo xa hơn `STICK_FOLLOW` (84) thì tâm cần trôi theo ngón, nên đổi hướng chỉ cần nhích ngón. Nhả ngón thì cần về góc.
- **Đẩy nhẹ đã đi nhanh:** đầy tốc độ khi kéo `STICK_REACH / STICK_BOOST` (52 / 1,35, tức 38 điểm ảnh); knob vẽ đúng chỗ ngón.
- Vùng chết 0,08: cần nghiêng nhẹ hơn thì đứng yên.

**Di chuyển**
- Vị trí cộng dồn `d * tốc độ * dt`; chiều dọc bị chia cho độ dẹt phối cảnh (`SQUASH`, khoảng 1,35 đến 1,45): đi lên xuống chậm hơn đi ngang. Khoảng cách (nhặt, chạm lối ra, tầm đánh) luôn tính bằng cùng độ dẹt.
- **Tốc độ tính theo thân Mèn** (`Stage.walk_speed(y) = 1,7 x cỡ thân`): cùng số thân mỗi giây ở mọi map nên qua map nào cũng cùng cảm giác (khoảng 300 điểm ảnh mỗi giây ở giữa màn). Đánh nhện (329 x 245) giữ riêng vì là cảnh đánh.
- Giới hạn đi được: hình chữ nhật có vát (`_limit` của map nhện) hoặc đa giác (`ZONES` của bãi). Vướng bờ thì trượt: thử đi trọn, rồi chỉ chiều ngang, rồi chỉ chiều dọc. Không bao giờ để Mèn ra ngoài vùng.
- **Tỷ lệ chung** (`stage.gd`, `Stage`): cỡ Mèn theo độ sâu `Stage.body_size(y) = 153 + 0,06 y` (xa thì nhỏ; 179 ở y = 430, bằng cỡ cũ ở dốc Chợ Lá), bóng đổ dưới chân theo cỡ. Bãi Cỏ Sương, dốc Chợ Lá dùng chung; cỏ, lá sương, tầm nhặt của bãi cũng tỉ lệ theo `body_size`. Map mới phải lấy cỡ và tốc độ ở `Stage`, đừng tự đặt. Võ đài (cảnh đánh nhau) giữ cỡ riêng 230 vì tầm đánh tính theo điểm ảnh.

**Hoạt ảnh đi** (đây là phần hay bị giật, giữ đúng)
- Dáng đi: `walk_right.webp`, vẽ lật quanh điểm chân khi đi trái. Mỗi bước ba tư thế `WALK_SEQ = [0, 1, 2]`, không chồng mờ hai ô.
- Nhịp chân tính theo quãng đường đã đi, **cộng dồn từng khung**: `bước += quãng đường nhích được / (STEP_FRAC x cỡ vẽ lúc đó)`, `STEP_FRAC = 0,5` ở làng và đuổi bắt, 0,66 ở các map 2,5D (đi nhanh hơn nên bước dài ra, giữ khoảng 2,6 bước mỗi giây). Không được tính `tổng quãng đường / cỡ hiện tại`: cỡ đổi theo độ sâu thì nhịp nhảy cả tư thế mỗi khung. Màn vẽ nhận thẳng số bước (`ChaseView._walker_steps`).
- Hướng mặt chỉ đổi khi cần nghiêng ngang vượt `FACE_DEAD = 0,3`, tính từ cần chứ không từ phần đã nhích được: đi thẳng lên xuống mà cần rung nhẹ thì không quay mặt qua lại.
- Dáng đi bật khi đang cầm cần và giữ khi bị chặn bờ tối đa `STALL_GRACE = 0,12` giây rồi mới đứng nghỉ, tránh nháy đi/đứng ở bờ.
- Đứng nghỉ dùng idle V4 (`Clip.draw_idle`) ở cỡ `cỡ vẽ x 0,00217` (cao ngang dáng đi, đổi tư thế không nhảy cỡ). Mọi chỗ đổi tư thế phải khớp chiều cao, vị trí chân và cỡ.

**Vào, ra, sang map khác**
- **Map 2,5D là điểm đến riêng** (nhiệm vụ, màn chơi nhỏ), không bao giờ nối thẳng với map 2D ở mép màn hình. Vào qua một **cửa** là chỗ bấm bàn tay có biển tên (ở Đồi cỏ: cửa Bãi Cỏ Sương; ở Gốc Đa: cửa Chợ Lá, các đối thủ võ đài), hoặc chấm trên bản đồ. Mép phòng ngoài hang là vách.
- Vào, ra điểm đến đều có **chuyển cảnh tối dần rồi sáng dần** (0,22 giây mỗi chiều, `Main._transition`); lúc tối dần màn cũ đứng yên và bỏ qua thao tác chạm, phím.
- Vào là **cầm lái ngay** (không tự đi vào), đứng ngoài vòng cần điều khiển ảo. Mỗi điểm đến có **một lối ra** là một vùng chạm trên đường đi (góc màn hình) hoặc nút hành động, và ra là về **đúng chỗ cạnh cửa đã vào** (`VillageSim.RETURN_AT`), cách cửa chừng 140 điểm ảnh, ngoài tầm với để không bấm nhầm.
- Cách bày cửa ở màn 2D: các chỗ bấm cách nhau ít nhất 200, cách mép 100, và chỗ đứng vừa tới không chạm sẵn chỗ nào (kiểm thử `_test_spots`); năm chỗ cách đều 270 là kín.
- Sang phòng bên cạnh trong hang (màn cắt ngang): Mèn đi hẳn ra khỏi màn (tâm ảnh cách mép 70 điểm ảnh) rồi mới đổi phòng, vào phòng mới đúng chỗ nối tiếp (`x - 1280` hoặc `x + 1280`). Quay lại ngay vẫn phải đi ra khỏi màn mới về phòng cũ, không bật ngược.

**Kiểm thử bắt buộc cho mỗi map 2,5D** (`tests/test_sim.gd`)
- Điểm vào, điểm nhặt, lối ra nằm trong vùng đi được; chỗ vào không nằm sẵn trong vùng lối ra và ngoài vòng cần ảo; ra thì về đúng cạnh cửa đã vào.
- Số bước tăng đều từng khung khi đi lên xuống (mỗi khung không quá 0,2 bước); cần rung ngang nhẹ không quay mặt; kẹt bờ không nháy đi/đứng.
- Cần ở giữa thì đứng yên; cần vẫn trong vùng; chạy `tests/touch_village.gd` (có đi bằng cần cảm ứng thật) sau khi sửa lớp vẽ.

## 13. Chuẩn giao diện "nhật ký của Dế Mèn"

Hướng giao diện: mọi bảng nổi (menu, nhật ký, túi, huy hiệu, cài đặt, nhiệm vụ) là **trang giấy nhật ký trượt từ mép phải** (khoảng 38% bề ngang), gáy lò xo ở mép trái, chữ viết tay (Patrick Hand) cho nội dung, Bangers cho tiêu đề trang và nút, Barriecito cho tên game (cả ba OFL, đủ dấu tiếng Việt), một nút chính màu cam đỏ mỗi trang, nút Quay lại ở đáy trang.

- Đã làm: màn mở đầu (`title_sim.gd`, `title_view.gd`) theo **bộ giao diện 01** của họa sĩ (`art/kit`): tranh nền `brand/scene.webp`, logo `brand/logo.png`, nút chính là tấm khăn đỏ (Bắt đầu hoặc Tiếp tục, đổi sang `primary_pressed` khi nhấn), hai nút phụ xanh rêu Nhật ký và Cài đặt; bố cục theo phần trăm khung 16:9 ghi trong `CLAUDE.md` của kit (`TitleView.LOGO_AT`, `PRIMARY_AT`...). Ba nút hiện ngay, không còn bước chạm để mở. Bấm Nhật ký (huy hiệu) hoặc Cài đặt (âm thanh, ngôn ngữ, Chính sách kèm liên kết tới trang chính sách đầy đủ trên orizirostudio.com) thì trang nhật ký trượt từ phải và tranh trượt sang trái. Dòng phụ "Cuộc phiêu lưu của" nằm sẵn trong ảnh logo nên chưa dịch được sang tiếng Anh. Màn mở đầu không nhắc tới truyện gốc. Hình giấy, gáy, băng dính của trang nhật ký là hình tạm vẽ bằng code, chờ họa sĩ.
- **Bộ giao diện 01 đã dùng:** **nút điều khiển tròn giữ kiểu cũ** (`art/village/ui`: đĩa xanh than viền vàng, mũi tên, bàn tay, đấm, đá, tạm dừng kem, vòng lá; vẽ bằng `VillageView.kit_button`) theo ý người làm game, nên các nút `actions/` và `buttons/` của kit không dùng ở đó; icon tab sổ Nhật ký (`TAB_ICON`); huy hiệu (`nav/medal`); cỏ, sương, cuộn tơ, giỏ cỏ, bình sương, lá hứng sương (`items/`, bản màu nước của kit V2: giỏ và bình bày trong kho thức ăn, lá hứng sương là giọt sương nhặt ở Bãi Cỏ Sương); khung thông số ở HUD làng (`panels/hud` kèm chân dung `slots/portrait_red` lấy từ sprite đứng nghỉ, thanh cỏ, sương `plates/resource` + `fills/fill_food`, `fill_water`, phần màu cắt từ trái theo tỉ lệ chứ không kéo giãn); khung lời thoại `panels/dialogue` (`VillageView.speech`, tự xuống dòng, có tham số tên người nói) dùng cho dòng gợi ý và thông báo ở làng; thanh máu võ đài (`plates/health` + `fills/fill_hp`) và chân dung hai bên (`portrait_red`, `portrait_blue`). **Thống nhất khung toàn game (`godot/kit.gd`, lớp `Kit`):** mọi hộp có viền vàng vẽ bằng code trước đây (`DuelView._rect`, `VillageView._box`) và mọi nút chữ (`DuelView._btn`) nay đi qua `Kit`: bảng tên, nhãn, chú thích dùng `plates/title`; nhãn cảnh báo (nền đỏ) dùng `plates/selected` ngả đỏ; nút thường dùng `plates/secondary` (xanh rêu, chữ kem), nút chính dùng `plates/selected` (vàng, chữ nâu); bảng lớn dùng `panels/inventory` (xanh, hộp thoại, trợ giúp, chọn đối thủ), `panels/reward` (vàng, màn thắng: võ đài, Chợ Lá, thủ thành, mở rương, chữ tự đổi sang mực nâu qua `Kit.on_gold`) và `panels/defeat` (đỏ, màn thua); sổ Nhật ký ở làng và trang Nhật ký ở màn mở đầu dùng `panels/journal_page`, tab là nút xanh rêu hoặc vàng, ô vật phẩm là `plates/paper`. Khung kéo 9 phần theo lề trong manifest của kit, bốn góc giữ tỉ lệ (`Kit.SLICE`). Hộp không viền (thanh, vạch) vẫn vẽ phẳng. Nút điều khiển tròn vẫn là kiểu cũ theo ý người làm game. **Mở đường bằng đấu:** Dế đồng mở cửa Bãi Cỏ Sương, Dế chũi mở đường tới Quán trà (kèm Phòng ngủ, Phòng đọc), Bọ ngựa mở đường tới Gốc Đa, Xén tóc mở đường ra Chợ Lá; bốn nhiệm vụ đấu trong sổ ghi rõ điều này. **Thanh trên cùng một hàng mảnh:** ảnh Mèn, cấp, rồi cỏ và sương dạng biểu tượng kèm "số/sức chứa" (vàng khi đầy), tên phòng (chạm mở bản đồ hang), số vật phẩm và ba nút tròn nhỏ. Lần đầu chơi kho đầy một nửa. **Sức chứa** = sức chứa theo cấp kho thức ăn (12, 20, 30, 42, 56, 72) + 1 mỗi cấp Mèn từ cấp 2. **Nâng kho thức ăn** (✋ ở Kho thức ăn) tốn tài nguyên nhiệm vụ. **Nhiệm vụ** gồm bốn chuỗi nhiều bậc (hái cỏ 3/12/30/60/100, hứng sương như vậy, hành trình Chợ Lá → mở đường → đuổi bắt → thủ thành, thắng 1 đến 4 đối thủ); mỗi bậc thưởng tài nguyên và XP, nhận xong thì bậc kế hiện ra. **Trang bị kiểu Diablo** (tab Túi đồ, nút Trang bị): Mèn đứng giữa, tám ô quanh (Đầu, Cổ, Thân, Eo, Mắt, Lưng, Chân, Phụ kiện); chạm món trong túi trang bị bên phải để mặc (món cùng ô tự về túi), chạm ô để tháo. Vẫn là trạng thái trang bị, hình Mèn đổi khi họa sĩ gửi lớp trang phục. **Chỉ đường giữa các phòng:** ở mép phòng có lối sang phòng bên cạnh hiện mũi tên có tên phòng (ví dụ "Phòng nhạc ▶"); chạm là sang thẳng, hoặc đi ra khỏi mép như cũ (`edge-left`, `edge-right`). Chạm tên phòng ở HUD mở bản đồ hang. **Ở làng/hang chỉ còn năm nút trên màn hình** (◀ ▶ ▼ ngồi ở cụm trái, ✋ và ⬆ nhảy ở cụm phải): đấm đá ở làng chỉ là hoạt ảnh nên bỏ khỏi HUD, vẫn dùng được bằng phím J, K; leo thang và vào cửa dùng bàn tay. Kit V3 còn dư, chưa dùng: 18 mảnh 3×3 của hai khung inventory và journal_page, 16 nút ghép sẵn `buttons/`, ô `slots/slot_*`, `key_*`, `rune_*`, `portrait_green`, `portrait_gold`, `fills/fill_energy`. Chưa có trong kit nên còn hình cũ: sáo trúc, cỏ ba lá ở HUD, nút và thanh máu ở võ đài. Chưa dùng: guard, back, retry, bolt, slash, play (đã dùng ở nút chính), coin, heart, star, timer, trophy, quest, lock, music, các món trang bị và nguyên liệu khác.
- Đã làm: **sổ Nhật ký trong làng (kit V8 của họa sĩ)**: `journal_view.gd` (vẽ, tọa độ theo khung 1600×900 của kit, thu 0,8), `journal_sim.gd` (dữ liệu, thao tác), `VillageSim.jr`. Năm tab: **Nhật ký** (năm trang chặng đường, mỗi trang một ảnh lớn, ba dòng chuyện, ảnh nhỏ, kỷ vật, dải ba ảnh chọn chặng; trang chỉ mở khi đã đến chặng đó: Đồi Cỏ luôn mở, Bãi Cỏ Sương, Chợ Lá, đoạn đuổi bắt, thủ thành), **Bản đồ** (trang trái là bản đồ hang: ảnh làng của họa sĩ, mỗi phòng một chấm, chạm là đến thẳng phòng đó, kể cả Bãi Cỏ Sương; chạm vào bản đồ hoặc nút Phóng to thì mở **bản đồ hang toàn màn hình** (`JournalView.draw_cavemap`, chế độ `cavemap`): phóng 1×–4× bằng nút + −, bánh xe chuột hoặc hai ngón, kéo để di chuyển, chạm yên trên chấm thì đến phòng đó, nút 1× về vừa khung, đóng thì về tab Bản đồ; trang phải là năm nơi của nhật ký: đi tới được Đồi Cỏ, Bãi Cỏ Sương, và Gốc Đa là cửa Chợ Lá; hai nơi sau chỉ mở khi chơi tới), **Nhiệm vụ** (năm việc có tiến độ và thưởng, nhận một lần), **Túi đồ** (Vật phẩm: cỏ, sương lấy từ kho thật ở hang, đồ thưởng, ba dụng cụ; Trang bị: bảy món mặc sẵn và túi ngủ thưởng nhiệm vụ, chỉ đổi trạng thái mặc/tháo, **chưa đổi hình Mèn và không ảnh hưởng chỉ số** vì chưa có lớp trang phục) và **Huy hiệu** (sáu huy hiệu thật, 3 sao sáng khi đã đạt). Nút **Nhật ký** mở lại tab đã xem; nút tạm nghỉ mở **bảng Tạm dừng** riêng (âm thanh, ngôn ngữ, về hang, tiếp tục). Phím N Nhật ký, M bản đồ, Q nhiệm vụ, B túi, H huy hiệu; Esc/P tạm dừng. Sổ chỉ nhận chạm khi đã mở xong. Lưu (`SaveData`): `visited` (nơi đã đến), `stats` (cỏ, sương nhặt ở Bãi Cỏ Sương), `claimed` (nhiệm vụ đã nhận), `items`, `owned`, `worn`; file cũ không có các khóa này vẫn đọc được. Nhiệm vụ nằm trong `JournalSim.QUESTS` (nguồn tiến độ: bộ đếm, nơi đã đến, số trận thắng, cờ của save). Phông chữ sổ: Nunito Bold Italic, Caveat Bold (OFL, `godot/ui`). Bảng mở rương vẫn là bảng riêng. **Cửa hàng (`store.gd`, `JournalView.draw_shop`):** nút Cửa hàng (phím C) ở HUD làng mở một cuốn sổ riêng: danh sách gói bên phải, chi tiết, giá và nút Mua bên trái, bảng xác nhận mua và bảng đã mua, nút Khôi phục giao dịch. Ba gói Noel (đồng, giá hiển thị tạm): Gói Noel combo 59.000₫ (ba trang phục + ba đồ trang trí, rẻ hơn mua lẻ), Trang phục Noel 29.000₫, Trang trí hang Noel 39.000₫. Quyền lợi lưu ở `SaveData` (`purchased`, `decor_owned`, `decor_placed`), cấp một lần, khôi phục được. Trang phục mặc theo chỗ (mũ thay mũ, khăn thay khăn). Tab **Trang trí** trong Túi đồ đặt hoặc cất đồ trang trí; đồ đã đặt hiện ở Hang của tôi (`VillageView._decor`). Chỉ là mỹ phẩm, không đổi chỉ số. **Đang ở chế độ thử (`Store.test_mode`): mua không tính tiền, màn hình ghi rõ; chưa nối Google Play/App Store** (xem BUILD_MOBILE.md). Hình món Noel là hình tạm nhuộm màu từ asset có sẵn (`JournalSim.ART`), chờ họa sĩ vẽ trang phục (lớp gắn lên sprite Mèn) và đồ trang trí thật.
- Sẽ làm: đưa nhiệm vụ vào trang "Hôm nay" (thêm tab), dùng cùng khung cho màn chạy, tạm dừng, kết quả, đấu 1 chọi 1.
- Kiểm thử bắt buộc: logic trang ở `tests/test_sim.gd` (`_test_title`, `_test_book`), cảm ứng ở `tests/touch_title.gd` và `tests/touch_village.gd` (mở sổ, đổi tab, chọn phòng, gập sổ); kịch bản kiểm thử khác đặt `main.skip_title = true` để vào thẳng làng.

Tên game: **Cuộc phiêu lưu của Mèn Gió**. Logo tạm bằng chữ (`TitleView._logo`): dòng nhỏ "Cuộc phiêu lưu của" (Bangers) trên chữ lớn "MÈN GIÓ" (Barriecito, nhiều lớp: bóng, viền tối, viền vàng, ánh sáng mép trên, ruột cam). Họa sĩ sẽ giao logo chữ vẽ tay thay thế.
