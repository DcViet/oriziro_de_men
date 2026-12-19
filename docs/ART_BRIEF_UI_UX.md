# Yêu cầu UI / UX cho họa sĩ — Cuộc phiêu lưu của Mèn Gió

Gửi họa sĩ. Tài liệu này nói: game có những màn hình nào, người chơi đi qua chúng ra sao, cái nào đã đẹp rồi, cái nào còn là **hình tạm do lập trình dựng bằng code**, và **cần họa sĩ giao bộ UI kit nào** để thay thế mà không phải sửa code.

Ảnh chụp **toàn bộ màn hình hiện tại** (1280 × 720) ở [`docs/reference/screens/`](reference/screens/). Mở ảnh cạnh tài liệu này; số trong ngoặc như `[01]` là số thứ tự ảnh.

Các tài liệu liên quan: [`ART_SPEC.md`](ART_SPEC.md) (sprite nhân vật, vật cản, kích thước, neo), [`GAME_DESIGN.md`](GAME_DESIGN.md) (thiết kế game), [`ART_DIRECTION.md`](ART_DIRECTION.md) (phong cách).

---

## 1. Game là gì (một đoạn)

Game 2D **trên điện thoại, xoay ngang**, chuyển thể "Dế Mèn phiêu lưu ký" của Tô Hoài. Nhà của Dế Mèn là **hang dế**: nơi đi bộ trong các phòng, hái cỏ, hứng sương, lên cấp, xem huy hiệu. Ra ngoài là **phiêu lưu**: các chương chạy né vật cản trước Chị Cốc, và **giao đấu 1 chọi 1** với bốn đối thủ. Mọi việc cộng XP, XP quy ra cấp và huy hiệu.

> **Cập nhật:** màn chạy bất tận (các mục [13], [14], [15], bản đồ chương và màn giới thiệu chương) đã bỏ khỏi game, không cần vẽ. Chỉ giữ bản đồ hang của họa sĩ. Huy hiệu nay có sáu cái: bốn đối thủ, Người mở lối, Vệ binh Gốc Đa.

## 2. Luồng màn hình

```mermaid
flowchart TD
    T["Mở game / Tiêu đề: ảnh nền + trang nhật ký trượt từ phải (ĐÃ CÓ bản tạm)"] --> H
    H["Hang của tôi [01][02]<br/>đi bộ, hái cỏ, hứng sương"]
    H -- "nút Nhật ký" --> N["Sổ Nhật ký (ĐÃ CÓ bản tạm): tab Bản đồ [04], Túi đồ [05], Huy hiệu [03], Cài đặt [06]"]
    H -- "nút tạm dừng" --> N
    H <-- "đi bộ giữa các phòng" --> R["Phòng nhạc [07], xưởng may, phòng trà [18],<br/>phòng ngủ [19], phòng đọc [20], hầm đèn, kho [21]"]
    H -- "cửa ra, bấm bàn tay" --> O["Ngoài hang: Đồi cỏ [16], Gốc Đa [17]"]
    O -- "đứng trước đối thủ, bấm bàn tay" --> D0["Võ đài Gốc Đa: sân, cách chơi"]
    D0 <--> D1["Chọn đối thủ [08]"]
    D0 --> D2["Trận đấu [09], tạm dừng"] --> D3["Kết quả đấu [10]"] --> O
    O -- "biển Đi phiêu lưu" --> C1["Bản đồ chương [11]"]
    O -- "Gốc Đa, đi tiếp sang phải" --> L1["Chợ Lá [22]"] --> L2["Dốc Dương Xỉ: bẫy tơ [23], đối thoại"] --> L3["Đánh nhện và Mụ Tơ Sắt [24]"] --> O
    L3 -- "Đi tiếp" --> C1["Đuổi bắt [26]"] --> C3["Chương II [29]"]
    C3 --> F1["Đi qua cánh đồng [31]"] --> TD["Thủ thành Gốc Đa [32]"] --> END["Gốc Đa bình yên, hết [33]"] --> O
    C1 -- "vấp 3 lần [27]" --> C2["Leo Hang Rễ Đa [28]"] --> C3
    C1 --> C2["Giới thiệu chương [12]"] --> C3["Chạy [13]"]
    C3 -- "tạm dừng" --> C4["Tạm dừng chạy [14]"]
    C3 --> C5["Kết thúc chương [15]"] --> C1
    C1 -- "nút Về hang" --> H
```

Chữ trong ngoặc vuông là số ảnh trong `docs/reference/screens/`. Mục tiêu UX: từ lúc mở game đến lúc **vào được một trận hoặc một chương không quá 2 chạm**; không có màn hình nào bắt người chơi đọc quá 2 dòng chữ.

## 3. Hiện trạng: cái nào đã đúng phong cách, cái nào còn tạm

**Chuẩn tham chiếu cho UX/UI mới: kit Võ đài Gốc Đa** của họa sĩ (ảnh mẫu ở [`docs/reference/arena/`](reference/arena/), đã đưa vào game). Các màn còn lại nên theo cùng cách làm: nền tranh riêng cho từng cảnh; thanh trạng thái nền xanh đậm `#10282f` viền vàng `#ecc173` ở hai góc trên; cần điều khiển tròn bên trái, cụm nút hành động bên phải (nút chính to nhất); nút chữ dạng viên thuốc có bóng, **một nút chính màu cam đỏ `#bb471c`** mỗi màn; bảng nổi một khung lớn, tiêu đề vàng; cảnh báo bằng vùng đỏ và nhãn chữ.

Phong cách nền của bộ **Làng Dế** và **Hang của tôi**: tranh gouache ấm, **khung viên thuốc xanh đêm `#202335` viền vàng `#e7b762`**, nút tròn viền vàng có vòng nguyệt quế, chữ kem `#fff1ca`. Mọi thứ mới nên **cùng họ** với bộ này.

| # | Màn hình | Tình trạng | Việc cần |
|---|---|---|---|
| 01–07 | Hang của tôi, hái cỏ, huy hiệu, bản đồ hang, túi, tạm dừng, các phòng | Nền và nút của họa sĩ; **khung, thanh, chữ vẽ bằng code**; nền "Hang của tôi" đang mượn **cảnh phòng nhạc** | Cảnh "Hang của tôi" riêng (có cửa tròn nhìn ra đồi); khung, thanh kho, bảng huy hiệu vẽ tay (xem mục 5) |
| 08–10 | Võ đài: chọn đối thủ, trận đấu, kết quả | **Đã theo kit của họa sĩ** (nền sân, nhân vật, nút, bố cục HUD). Khung, thanh, cần điều khiển và hiệu ứng chiêu vẽ bằng code theo mã mẫu của kit | Phông tiêu đề (kit dùng Georgia, không nhúng được vào game); màn "VS" mở trận nếu muốn |
| 11 | **Bản đồ chương** | **Hình tạm hoàn toàn** (vẽ bằng code, **khác hẳn phong cách** của bộ họa sĩ) | Vẽ lại; về sau thay bằng bản đồ isometric |
| 12 | Giới thiệu chương | Tạm (hộp màu be, chữ code) | Thiết kế lại theo bộ khung mới |
| 13 | **Chạy** (HUD, nền) | Tạm: nền 3 lớp vẽ bằng code, thanh Chị Cốc, thanh tiến độ, đếm sương, nút Đánh | Nền 5 chương, HUD, nút Đánh theo bộ mới |
| 14–15 | Tạm dừng chạy, kết thúc chương | Tạm (hộp màu be, sao bằng code) | Thiết kế lại; ăn khớp bảng kết quả đấu [10] |
| — | **Tiêu đề / Màn mở game** | **Có bản tạm**: ảnh nền Đồi cỏ + Dế Mèn đứng nghỉ, trang nhật ký trượt từ phải (Bắt đầu/Tiếp tục, Nhật ký, Cài đặt); giấy, gáy lò xo, băng dính vẽ bằng code, phông Patrick Hand, Barriecito (tên game), Bangers (tiêu đề trang, nút) | Ảnh nền Dế Mèn chạm giọt sương, trang nhật ký, nút, băng dính, nhãn dán vẽ tay |
| — | Cài đặt, hướng dẫn lần đầu, nhật ký nhiệm vụ, hộp thoại, lên cấp | **Chưa có** | Mới (xem mục 4 để biết thứ tự ưu tiên) |

## 4. Danh sách màn hình cần thiết kế (theo ưu tiên)

Mỗi màn giao **một ảnh dựng thử 1280 × 720** (mockup, có chữ để duyệt bố cục), để lập trình bám theo; sau khi duyệt thì xuất các mảnh rời (mục 7).

### Ưu tiên 1 (cần cho bản thử chơi đầu tiên)

1. **Màn tiêu đề.** Logo "Cuộc phiêu lưu của Mèn Gió" (kiểu chữ riêng, cho chữ Việt có dấu đầy đủ), nền hang hoặc đồi cỏ, nút **Chơi**, nút nhỏ **Cài đặt**, ngôn ngữ, âm thanh, dòng bản quyền "Oriziro Studio". Hiện chữ "Dế Mèn Du Ký" trên bản đồ [11] chỉ là chữ phông.
2. **Hang của tôi, nền sạch** (không kèm giao diện), theo mẫu `docs/reference/home_ui_mockup.png`: cửa tròn nhìn ra đồi ở bên phải, bàn tròn (đặt giỏ cỏ và bình nước lên), sàn rộng để đi bộ, chỗ trống bên trái cho đối thủ thách đấu. Sàn ngang như các phòng khác (floor ~ y 494 trong hệ 1280 × 720).
3. **Bản đồ chương** (thay [11]): chọn 1 trong 5 chương; trạng thái khóa, đang mở, hoàn thành; 1–3 sao và huy hiệu mỗi chương. Bản đầu có thể vẫn là mặt cắt ngang, **vẽ lại cho cùng họ tranh** với hang của họa sĩ.
4. **Hộp giới thiệu chương** [12]: tên chương, 2 dòng truyện, 3 điều kiện sao, nút Bắt đầu và Quay lại.
5. **HUD chạy** [13]: thanh Chị Cốc (đang đuổi), thanh tiến độ chương, số giọt sương, nút tạm dừng, nút Đánh. Gợi ý vùng chạm: **nửa trái màn hình = cúi, nửa phải = nhảy**, nút Đánh góc phải dưới; thể hiện nhẹ nhàng (vòng tròn mờ) cho người chơi mới.
6. **Tạm dừng và kết thúc chương** [14][15]: cùng khung với bảng kết quả đấu [10]; 3 sao có hiệu ứng nảy; nút Chơi lại, Chương kế, Về bản đồ.
7. **Hướng dẫn lần đầu** (overlay): bốn mẹo (nhảy, cúi, đánh, bàn tay), mỗi mẹo một khung nhỏ có mũi tên chỉ vào nút.

### Ưu tiên 2

8. **Cài đặt**: âm nhạc, hiệu ứng, ngôn ngữ (Việt, Anh), xóa dữ liệu, thông tin tác giả.
9. **Nhật ký nhiệm vụ**: danh sách nhiệm vụ (chưa làm, đang làm, xong), phần thưởng XP; **hộp thoại** nhân vật (khung có chỗ ảnh chân dung, tên, 2–3 dòng, nút Tiếp).
10. **Lên cấp** và **nhận thưởng**: hiệu ứng nổ sao, bảng "Cấp 6", biểu tượng mở khóa; chữ "+XP" bay lên.
11. **Màn "VS"** đầu trận đấu: hai chân dung đối mặt, tên, lực.
12. **Sổ Nhật ký** (tab Túi đồ [05], Bản đồ hang [04], Huy hiệu [03], Cài đặt [06]): hiện là trang giấy, tab, gáy lò xo, băng dính vẽ bằng code; cần họa sĩ vẽ bìa sổ, trang giấy, bốn tab (có trạng thái đang mở), nút đóng, nút Nhật ký trên màn hình, thẻ vật phẩm, khung ảnh bản đồ.
13. **Màn hoàn thành Làng Dế** (nhặt đủ 3 món, mở rương) và màn kết thúc truyện.

### Ưu tiên 3 (sau)

14. **Bản đồ isometric** mặt đất (xem `GAME_DESIGN.md`) và các ô cảnh trên đó.
15. Màn bộ sưu tập (huy hiệu, tranh, trang sách), màn giới thiệu nhân vật, màn credits.

### Cảnh và đồ vật cần vẽ cho các phòng mới (đang dùng tạm, làm trước)

Các ảnh [16]–[21] dùng **nền trống tạm** (ghép đối xứng từ tranh phòng nhạc) và đồ mẫu có sẵn. Cần họa sĩ vẽ, cùng khổ 1672 × 941 và cùng độ cao sàn như phòng nhạc:

| Cảnh | Nội dung | Đồ vật rời cần thêm (PNG 362 × 362) |
|---|---|---|
| Hang của tôi | cửa ra ngoài rõ ở **bên trái**, chỗ hái cỏ và hứng sương | bàn để giỏ và bình |
| Phòng trà | bàn tròn, ghế, ấm chén, tranh treo | bộ bàn trà, gối ngồi |
| Phòng ngủ | giường lá, đèn đầu giường, rèm | **giường** (đang tạm dùng một chiếc lá), chăn, gối |
| Phòng đọc | giá sách, bàn viết | **giá sách**, bàn, đèn bàn (sách mở dùng để xem huy hiệu) |
| Kho thức ăn | kệ gỗ nhiều tầng | **kệ**, hũ, bao, giỏ rỗng, bình rỗng |
| Gốc Đa (nhìn ngang) | bãi đất dưới gốc đa, cùng kiểu với Đồi cỏ | **biển chỉ đường** "phiêu lưu", cửa hang |

**Màn Lối về Chợ Lá** dùng tranh và cốt truyện theo kit của họa sĩ; người chơi tự điều khiển Dế Mèn đi [22], tới nút tơ bấm bàn tay [23], rồi dẫn đoàn khách ra khỏi dốc [25]. Còn thiếu, đang làm bằng code hoặc dùng ảnh tĩnh: hoạt ảnh đi cho bốn khách đi chợ (đang trượt và nhún, kể cả lúc nối đuôi theo Dế Mèn), hoạt ảnh Dế Mèn đi nhìn chéo lên và xuống cho cảnh isometric, hoạt ảnh đi, đánh, bại cho nhện và Mụ Tơ Sắt (đang dùng một đến hai ảnh), mạng tơ (đang vẽ bằng code).

**Đoạn kết và cảnh bí mật** (sau trận thủ thành, mở sang phần II "Dế Mèn và Vùng Đất Mối"): đã dựng nhịp và lời, còn chờ họa sĩ vẽ: vết nứt dưới rễ cây đa (vài khung lan dần), chú mối bị thương bò lên (đang dùng tạm ảnh kiến trinh sát nhuộm trắng), mảnh bản đồ rách, cảnh thành phố ngầm của mối theo hướng 2,5D (đang dùng tạm bản đồ 2,5D phủ tối), dáng ăn mừng của cả làng.

**Đoạn đuổi bắt** [26]-[29] theo kit Goc_Da_Parallax_Kit, cảnh gắp [27], leo hang canh Lão Chả đi vắng [28], bị ném về mốc [30] (bậc sụp đang dùng ảnh bậc rêu nhuộm đỏ: cần ảnh bậc đất nứt riêng, và tư thế Lão Chả đậu trong tổ). Còn thiếu: hoạt ảnh chạy của Dế Mèn (đang dùng hoạt ảnh đi), ong vỗ cánh (đang là một ảnh), đoạn cánh đồng nên có tranh cuộn ngang liền mạch riêng (đang lát gương đường và cỏ của `field.webp`, cuối đường ghép cảnh cây đa từ `hill.webp`).

**Thủ thành Gốc Đa** [32]-[33] theo kit Thu_Thanh_Goc_Da_Kit. Còn thiếu: hoạt ảnh đi và gục cho ba loại kiến (đang là một ảnh, chỉ nhún, gục thì biến mất), hoạt ảnh bắn cho ba cây, hình khác nhau theo cấp 2 và 3, tranh kết truyện.

Đối thủ ngoài hang hiện dùng khung thủ thế của bảng đấu; nếu có **hoạt ảnh đứng chờ** (vẫy tay, khoanh tay) thì đẹp hơn.

## 5. Bộ UI kit cần vẽ

Hiện tất cả mục dưới đây **vẽ bằng code** (hình chữ nhật bo góc, màu phẳng). Cần họa sĩ vẽ tay để **thay bằng ảnh** mà vẫn đổi chữ được (chữ do game vẽ để dịch Việt, Anh; **không vẽ chữ vào ảnh**).

### 5.1 Khung và nền chữ (xuất dạng **9-slice**, kèm lề cắt)

| Tên gợi ý | Dùng ở đâu | Ghi chú |
|---|---|---|
| `panel_pill` (nhỏ, cao ~60) | tên phòng, ô đếm, thanh gợi ý, nhãn chiêu | xanh đêm viền vàng, như hiện nay |
| `panel_modal` (lớn) | huy hiệu, kết quả, tạm dừng, giới thiệu chương, hộp thoại | có thể có góc trang trí |
| `panel_card` + `panel_card_selected` | thẻ đối thủ ở màn chọn đấu | nền giấy kem; viền cam khi chọn |
| `chip_green`, `chip_blue`, `chip_red` | nhãn độ khó (Dễ, Vừa sức, Khó), "Sắp ra đòn" | bo tròn hoàn toàn |
| `button_primary` (đỏ gạch), `button_secondary` (xanh đêm), `button_small` | Thách đấu, Chơi lại, Về hang, Tập kỹ năng | **ba trạng thái** mỗi nút: thường, đang nhấn, khóa |

### 5.2 Thanh

Mỗi thanh gồm **khung rỗng** và **ruột** (9-slice ngang), để game co theo phần trăm:

`bar_frame`, `fill_grass` (xanh lá), `fill_water` (xanh dương), `fill_hp_player` (xanh lá cây), `fill_hp_enemy` (cam), `fill_energy` (hổ phách), `fill_progress` (chương chạy), `fill_boss` (Chị Cốc).

### 5.3 Nút tròn và biểu tượng (PNG 362 × 362, đồng bộ nút của bộ Làng Dế)

Đã có: trái, phải, xuống, lên (nhảy), bàn tay, đấm, đá, bản đồ, túi, tạm dừng, đóng, dấu tích. Mọi màn dùng chung bộ này (Làng Dế, đuổi bắt, leo hang, cánh đồng; nút tạm dừng cả ở võ đài và thủ thành).

Cần thêm:

- Nút tròn **Đỡ đòn** (hiện là hộp chữ), **Đánh** cho màn chạy (hiện hộp cam), **Trợ giúp** và **Tốc độ ×1/×2** cho thủ thành (đang vẽ bằng code), **Chơi lại**, **Chương kế**, **Về hang** (ngôi nhà), **Cài đặt** (bánh răng), **Âm thanh bật/tắt**, **Ngôn ngữ** (VI/EN; có thể là lá cờ hoặc chữ do game vẽ nên chỉ cần nền tròn).
- Biểu tượng nhỏ: **sao** (đầy, rỗng, kèm bản có ánh), **huy chương** theo hạng (**Đồng, Bạc, Vàng, khóa xám**; hiện game chỉ nhuộm màu một huy chương gốc nên màu chưa đẹp), **cấp** (huy hiệu số), **XP**, **máu**, **năng lượng**, **đồng hồ**, **khóa**, **dấu chấm than nhiệm vụ**, **mũi tên chỉ**.
- **Huy hiệu riêng** cho từng chương (5) và từng đối thủ (4): Dế đồng, Dế chũi, Bọ ngựa, Xén tóc.
- Vật phẩm trong hang còn thiếu: nhiều loại nguyên liệu, thức ăn, đồ trang trí cho túi và kho (xem danh sách `props/` đã có).

### 5.4 Chữ (phông)

Hiện dùng Exo 2 (miễn phí). Nếu họa sĩ muốn phông khác cho tiêu đề và con số, **cần hỗ trợ đầy đủ chữ Việt có dấu** (kể cả "ữ ỳ ặ ỗ") và giấy phép nhúng vào game; gửi file phông kèm giấy phép.

## 6. Quy tắc UX cho điện thoại

- **Khung thiết kế 1280 × 720 (16:9), nằm ngang.** Màn hình thật dài hơn thì game giữ khung 16:9 và để viền; **đặt mọi nút cách mép ít nhất 36 px** (tai thỏ, góc bo).
- **Vùng chạm tối thiểu 88 × 88 px** (xấp xỉ 7 mm); nút chính nên 120–150 px như bộ Làng Dế. Hai nút gần nhau cách ≥ 12 px.
- **Hai ngón cái**: trái = di chuyển (trái, phải, xuống), phải = hành động (nhảy, bàn tay, đánh, đá, đỡ). Không đặt nút quan trọng ở giữa phía trên (bị tay che khi cầm).
- Mọi nút có **trạng thái đang nhấn** (thu nhỏ ~91%) và **trạng thái không dùng được** (mờ 55%, kèm số đếm ngược, như nút chiêu).
- **Chữ**: tối thiểu 20 px ở khung 1280 × 720 cho chữ phụ, 26 px trở lên cho nút. Chừa **thêm 30% chiều dài** cho bản tiếng Anh. Tương phản chữ nền ≥ 4,5 : 1.
- **Không truyền thông tin chỉ bằng màu** (độ khó ghi cả chữ, máu có thanh và số).
- Phản hồi ngay: chạm nút thì có chuyển động dưới 100 ms (nảy, sáng); nhận thưởng có số bay lên.
- **Một việc một màn**: mỗi hộp có một nút chính nổi bật (màu đỏ gạch), các nút khác phẳng.

## 7. Cách giao asset

| Loại | Định dạng | Ghi chú |
|---|---|---|
| Mockup từng màn | PNG 1280 × 720 | để duyệt bố cục; có thể kèm nguồn Figma hoặc PSD |
| Khung, thanh | PNG RGBA, **9-slice**, kèm file `.json` ghi lề cắt trái, trên, phải, dưới | xuất ở **2×** (khung rộng hơn một lần) cho màn nét |
| Nút tròn, biểu tượng | PNG RGBA 362 × 362 (hoặc 2×), nền trong suốt, **căn giữa** | tên theo mục 5.3, chữ thường, gạch dưới |
| Cảnh nền phòng, nền chạy, bản đồ | WebP hoặc PNG, 1672 × 941 (phòng), 1920+ × 540 cuộn ngang (chạy) | xem `ART_SPEC.md` |
| Hiệu ứng (nổ, tia, bụi, lấp lánh, lên cấp) | bảng khung PNG, lưới đều, 3 cột như bộ Dế Mèn | ghi **số khung và mili giây mỗi khung** trong JSON |
| Chuyển động giao diện | **không cần vẽ**: game tự làm nảy, mờ dần, trượt | chỉ cần ghi chú ý đồ |

**Đặt tên**: chữ thường không dấu, gạch dưới (`panel_modal.png`, `fill_hp_enemy.png`). **Thư mục**: `godot/art/ui/` cho khung, thanh, biểu tượng; `godot/art/village/ui/` cho nút tròn; `godot/art/bg/` cho nền mới. Thả đúng tên là game dùng; muốn đổi cỡ thì báo lập trình.

## 8. Quy trình đề nghị (mỗi màn)

1. **Lập trình gửi khung dây** (đã có sẵn ảnh chụp hiện tại ở `docs/reference/screens/`; sẽ bổ sung mô tả từng phần tử khi họa sĩ cần).
2. **Họa sĩ vẽ một bảng phong cách** (style tile) cho UI: màu, viền, nút, thanh, phông, biểu tượng mẫu. **Duyệt chung trước khi vẽ cả bộ.**
3. Họa sĩ dựng **mockup** từng màn theo thứ tự ưu tiên ở mục 4.
4. Duyệt, rồi xuất **các mảnh rời** theo mục 7.
5. Lập trình thay vào game, chụp lại màn hình, gửi lại để họa sĩ **kiểm tra trên màn thật** (và nếu có thể, trên điện thoại).
6. Lặp lại cho màn kế.

Đề nghị giao **theo đợt nhỏ** (ví dụ đợt 1: bảng phong cách, tiêu đề, Hang của tôi sạch, khung và thanh; đợt 2: bản đồ chương, giới thiệu, HUD chạy, tạm dừng, kết thúc), để game luôn chạy được ở mỗi đợt.

## 9. Việc lập trình sẽ làm song song

- Thay các khung bằng code sang ảnh 9-slice ngay khi nhận được.
- Hiệu ứng chuyển động giao diện (nảy, mờ, trượt, số bay lên).
- Màn Cài đặt, nhật ký nhiệm vụ, hộp thoại, hướng dẫn lần đầu (phần logic) với khung tạm để họa sĩ thay.
- Vùng an toàn (tai thỏ), xoay ngang cố định, thử trên điện thoại thật.

## 10. Câu hỏi cần họa sĩ trả lời

1. Họa sĩ muốn **giữ cặp viên thuốc xanh đêm + viền vàng** làm ngôn ngữ chung, hay đề xuất khác?
2. Phông chữ: dùng Exo 2, hay có phông riêng?
3. Cảnh **mặt đất phiêu lưu**: bản đồ isometric hay vẫn là cảnh nhìn ngang như bộ Làng Dế? (ảnh hưởng thứ tự vẽ)
4. Thời gian dự kiến mỗi đợt, và đợt nào họa sĩ muốn lập trình hỗ trợ khung dây chi tiết hơn.
