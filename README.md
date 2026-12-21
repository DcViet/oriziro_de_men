# Cuộc phiêu lưu của Mèn Gió

Game chạy một ngón, màn hình ngang, của **Oriziro Studio** ([orizirostudio.com](https://orizirostudio.com)). Dế Mèn sống trong hang, ra ngoài hái cỏ, hứng sương, đấu võ đài, mở đường về Chợ Lá, thoát khỏi Chị Cốc và giữ Gốc Đa. Mỗi nơi là một màn riêng; hình do họa sĩ cung cấp, phần chưa có là hình tạm.

Bản đồ là mặt cắt ngang một khu đất: đồi cỏ phía trên, mạng đường hầm và các căn phòng ấm đèn phía dưới. Mỗi chương là một điểm trên bản đồ; Dế Mèn đi dọc đường hầm tới đó.

Godot 4.7, GDScript, renderer GL Compatibility. Dế Mèn dùng sprite vẽ tay của họa sĩ (`godot/art/demen`); Chị Cốc, vật cản là **hình tạm** (PNG dựng từ `tools/art`), bản đồ vẽ bằng code để game chạy được; asset chuyên nghiệp do họa sĩ giao sẽ thay vào không cần sửa code, xem `docs/ART_SPEC.md`. Âm thanh tổng hợp lúc khởi động.

> **Hướng phát triển mới:** phiêu lưu khám phá, đấu tay đôi 1v1 làm game nhỏ, nhiệm vụ cho XP quy về vùng và huy hiệu. Xem [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md) (mục 12 là chuẩn map 2,5D) và [docs/ART_BRIEF_UI_UX.md](docs/ART_BRIEF_UI_UX.md) (yêu cầu UI/UX cho họa sĩ). Phần chạy hiện có sẽ thành cảnh chạy trốn trong cốt truyện.

## Chạy

```
godot --path godot
```

| Việc | Phím | Cảm ứng |
|---|---|---|
| Nhảy, nhảy đôi khi đang bay | Space, mũi tên lên, W | Chạm nửa phải màn hình |
| Cúi (chui qua mạng nhện, chuồn chuồn) | Mũi tên xuống, S | Giữ nửa trái màn hình |
| Đánh: đá vỡ đá và gai, đấm vỡ chuồn chuồn và mạng nhện | J, K, X, Z | Nút Đánh ở góc dưới bên phải |
| Tạm dừng | Esc, P | Nút tạm dừng |

**Làng Dế (đi bộ; Hang của tôi là phòng đầu tiên):** Dế Mèn đi trái phải, nhảy; hái cỏ, hứng sương ở **Bãi Cỏ Sương** (màn riêng, bản đồ của họa sĩ trong `Bai_Co_Suong_Kit`) là **điểm đến riêng** (màn 2,5D): vào qua cửa **Bãi Cỏ Sương** ở cuối phải Đồi cỏ (đứng ở cửa bấm bàn tay, màn tối dần rồi sáng dần), ra bằng đoạn mòn góc dưới trái thì về đúng chỗ cạnh cửa đó. Không còn đường mòn xuyên từ Đồi cỏ sang Gốc Đa: mép Đồi cỏ và Gốc Đa là vách. Bản đồ làng (M) cũng có chấm Bãi Cỏ Sương, chọn là sang thẳng bãi. Trên bãi dùng **cần điều khiển** như võ đài và Chợ Lá (hoặc WASD, mũi tên); tới gần cỏ non hay giọt sương là tự nhặt. Mỗi lượt có 5 cỏ non và 5 giọt sương; nhặt hết là đầy giỏ, bấm Hái lượt mới (hoặc đi ra rồi vào lại bãi). Món nhặt vào kho ngay (kho chứa 10 + cấp, đầy thì để lại), 1 cỏ được 1 XP, 1 sương 3 XP. Đồi cỏ và trong hang không còn chỗ hái (đứng ở cửa bên trái trong Hang của tôi rồi bấm E để ra Đồi cỏ). Huy hiệu theo sao từng chương xem ở nút huy chương (H) hoặc ở Phòng đọc. Sương nhặt khi chạy được cộng vào kho.

**Tiêu hao cỏ non, giọt sương:** ra khỏi hang là phải mang theo hành trang, trả trước khi vào (thua trận đấu thì được trả lại; game không có quảng cáo hay mua hàng). Một trận võ đài tốn 2 cỏ, 1 sương với Dế đồng, mỗi đối thủ sau thêm 1 cỏ, 1 sương (đến 5 cỏ, 4 sương với Xén tóc); thắng thì thưởng nhiều hơn phí. Đi sang Chợ Lá từ cửa Chợ Lá ở Gốc Đa tốn 4 cỏ, 2 sương một lần (đoạn Chợ Lá, đuổi bắt, thủ thành là một hành trình liền, không trả thêm). Thiếu thì không vào được: võ đài và cửa Chợ Lá đều báo cần bao nhiêu, bảng giá hiện sẵn ở thẻ đối thủ và dòng gợi ý; muốn đi tiếp phải sang Bãi Cỏ Sương hái cỏ, hứng sương. Mọi mức phí đều nhỏ hơn sức chứa kho thức ăn ở cấp 0 (12), nên kho đầy luôn đủ cho mọi lượt. Sức chứa cỏ, sương tăng theo **cấp Dế Mèn** (+1 mỗi cấp) và **kho thức ăn**: đứng ở Kho thức ăn, bấm ✋ ở chỗ "Nâng kho" để dùng tài nguyên nhận từ nhiệm vụ (mật ong, dâu rừng, hạt dẻ, hoa sen) nâng sức chứa nền từ 12 lên 20, 30, 42, 56, 72 (`HomeSim.PANTRY_CAP`, `JournalSim.PANTRY_COST`). Nhiệm vụ trong sổ chia bốn chuỗi nhiều bậc (hái cỏ, hứng sương, hành trình, thắng đấu), mỗi bậc thưởng tài nguyên và XP. Mới chơi kho đầy một nửa (6 cỏ, 6 sương). Hằng số ở `godot/home_sim.gd` (`duel_cost`, `ROAD_COST`).

**Mở đường bằng đấu:** mỗi đối thủ là một nhiệm vụ mở một lối. Thắng Dế đồng (Đồi cỏ) mở cửa Bãi Cỏ Sương; thắng Dế chũi (hang trống) mở đường tới Quán trà, Phòng ngủ, Phòng đọc; thắng Bọ ngựa (Quán trà) mở đường tới võ đài Gốc Đa; thắng Xén tóc (Gốc Đa) mở đường ra Chợ Lá. Lối còn khóa hiện ổ khóa ở cửa, mũi tên mép phòng và chấm bản đồ; bấm vào thì báo cần thắng ai (`VillageSim.GATES`, `ROOM_GATE`). Thua Dế đồng (trận mở cửa Bãi Cỏ Sương, lúc chưa có chỗ nạp cỏ, sương) thì kho được bù lên mức khởi đầu 6 cỏ, 6 sương nếu đang thấp hơn, kèm lời an ủi ở bảng kết quả (`HomeSim.gift_after_first_loss`). **Võ đài Gốc Đa (giao đấu 1 chọi 1):** mỗi đối thủ đứng chờ một nơi (Dế đồng ở Đồi cỏ, Dế chũi ở hang trống của lối giả, Bọ ngựa ở Quán trà, Xén tóc ở võ đài Gốc Đa); đứng trước đối thủ rồi bấm E (hoặc nút bàn tay) để thách đấu, rời sân thì về đúng chỗ cũ. Đi tự do trên sân bằng cần điều khiển (hoặc WASD, mũi tên), giữ J để đấm đá liên tiếp, giữ K hoặc Space để đỡ, ba chiêu Q (Lướt Gió), E (Cước Sóng), R (Bão Lá Vàng, cần 100% nộ), Esc tạm dừng. Đối thủ đánh dấu vùng đỏ trước khi ra đòn: chạy ra khỏi đó để né. Hạ đối thủ trong 60 giây để nhận cỏ, sương, XP; thắng lần đầu được huy hiệu và thêm 40 XP. Máu Dế Mèn = 70 + 10 × cấp. Giao diện và luật theo kit của họa sĩ (De_Men_1v1_Kit, ảnh mẫu ở [docs/reference/arena](docs/reference/arena/)).

**Lối về Chợ Lá (màn mới):** ở Gốc Đa đi tiếp sang phải. Tự điều khiển Dế Mèn đi qua Chợ Lá (chợ 2D, chỉ đi ngang: hai nút mũi tên hoặc A / D), sang Dốc Dương Xỉ (cần bên trái, hoặc WASD / mũi tên), đi tới từng nút tơ và bấm bàn tay (E) để tháo bẫy, đọc thoại (Enter) rồi chọn **gọi dân chợ** (bớt một lính) hoặc **thách đấu** (50% nộ). Đánh 75 giây, điều khiển như ở võ đài: phá vòng vây nhện rồi đẩy lui Mụ Tơ Sắt. Nhện chạy thì lại chỗ đoàn khách báo tin, rồi dẫn họ (đi nối đuôi) theo lối phía trên ra khỏi dốc. Thắng lần đầu được huy chương Người mở lối và 40 XP; thua thì thử lại. Máu = 70 + 10 × cấp nhưng không dưới 130 như kit. Cốt truyện, tranh và luật theo kit của họa sĩ (Loi_Ve_Cho_La_Kit; cảnh chợ theo Cho_La_V2_Kit, ảnh mẫu ở [docs/reference/road](docs/reference/road/)).

**Đuổi bắt (sau Chợ Lá):** thắng băng nhện rồi bấm **Đi tiếp** (đã thắng một lần thì ở chợ có nút **Đuổi bắt**). Chạy trên đường Gốc Đa qua 16 vật cản: nhảy quả gai (Space / W), giữ cúi tránh ong (S). Vấp 3 lần thì có cảnh Lão Chả sà xuống kẹp khăn, tha đi rồi thả xuống Hang Rễ Đa: leo 12 bậc bằng A / D và nhảy, mốc lưu ở bậc 4 và 8 (chỉ trong lượt đó). Có bậc trượt qua lại (2, 5, 7, 10, 11) và bậc đất đỏ đứng lên 2 giây là sụp, 3,5 giây sau mới hiện lại (3, 6, 9, 11). Lão Chả đi vắng 4 đến 6 giây rồi về nhà 2,4 đến 3 giây (đồng hồ ở giữa phía trên, có báo trước 1,3 giây): chỉ nhảy lúc Lão đi; Lão ở nhà mà Dế Mèn đang trên không thì bị tóm, ném về mốc lưu; đứng yên trên bậc thì Lão không thấy. Qua được bằng đường nào cũng mở màn chương II, Thung lũng Lúa Vàng, rồi bấm **Đi qua cánh đồng**: Dế Mèn tự đi hết cánh đồng, màn tối dần và vào trận cuối; lần đầu được 40 XP; bảng hướng dẫn có nút **Xem cảnh gắp** (xem rồi leo luôn, không tính thưởng). Nền đường là đồi cỏ chia ba dải trượt khác tốc độ. Theo kit Goc_Da_Parallax_Kit và Cho_La_V2_Kit (nền đường, cánh đồng), ảnh mẫu ở [docs/reference/chase](docs/reference/chase/).

**Đoạn kết và cảnh bí mật:** thắng trận cuối bấm **Ăn mừng**: chữ cuối game (có nút Bỏ qua), rồi cả làng mở hội, đất rung, một chú mối bị thương bò lên cầu cứu, lộ thành phố dưới lòng đất và tên phần II **Dế Mèn và Vùng Đất Mối** (Coming Soon). Đã giữ được Gốc Đa thì bảng hướng dẫn đuổi bắt có nút **Xem đoạn kết**. Vết nứt, chú mối (đang dùng ảnh tạm), bản đồ rách chờ họa sĩ vẽ. Phần II dự định làm 2,5D xuyên suốt: thành phố ngầm, mê cung hang động, các bộ tộc mối, trận đánh lớn hơn.

Lúc game đang tải hiện tranh nền riêng của họa sĩ (`godot/art/ui/loading_bg.webp`, đã có logo, tách khỏi tranh bìa màn mở đầu `godot/art/title/scene.webp`; tải xong thì ảnh tải mờ dần sang bìa); ảnh khởi động `godot/art/ui/loading.png` dựng bằng `tests/make_splash.gd`).

**Thủ thành Gốc Đa (trận cuối):** đặt đồng minh và cây vào 12 ô để chặn 5 đợt, 81 kiến đi từ ổ kiến tới cửa hang (10 điểm cửa; kiến đỏ trừ 1, kiến giáp 2, Kiến Vương 10). Dế Mèn chém lan, Dế Chũi làm choáng, Xén Tóc đánh mạnh (đổi chỗ miễn phí); Gai dẻ 35 hạt bắn nhanh, Hoa sương 40 hạt làm chậm, Nấm lửa 55 hạt nổ lan. Chạm quân để nâng tới cấp 3, bán cây thu 70%. Bão lá đánh cả đường, hồi 15 giây; nút ×1 / ×2 đổi tốc độ; phím 1 đến 6, Space, R, P. Thông Chợ Lá được tặng Gai dẻ và Hoa sương, qua đoạn đuổi bắt được Nấm lửa (mỗi loại trồng miễn phí một lần mỗi trận). Thắng là hết truyện, nhận huy chương Vệ binh Gốc Đa và 60 XP lần đầu. Bảng hướng dẫn đuổi bắt có nút **Thủ thành Gốc Đa** để vào thẳng. Theo kit Thu_Thanh_Goc_Da_Kit, ảnh mẫu ở [docs/reference/siege](docs/reference/siege/).

**Chuyển động V3 (gói Men_Animation_V3 của họa sĩ):** tám bộ atlas ô 512 x 512 thay ảnh tĩnh hoặc ảnh sáu ô cũ: Dế Mèn chạy (`sprint`, nhịp theo quãng đường, khi đang chạy đua thẳng; nhảy và cúi vẫn dùng ảnh cũ), Lão Chả vỗ cánh (`wing`, neo ở đầu mỏ, ở cả lúc đuổi lẫn lúc lượn trên hang), ong (`buzz`), nhện thường và Nhện Chúa bò (`crawl0`, `crawl1`; nhện đang nhảy vẫn ảnh cũ) và ba loại kiến đi bộ (`march0` trinh sát, `march1` giáp, `march2` Kiến Vương). Gói V4.1 thêm ba bộ cho Dế Mèn: `idle` (đứng nghỉ, chu kỳ 5 giây có nhịp nghỉ, ngẩng đầu, chống hông; dùng ở làng, ở chợ và lúc hội thoại Chợ Lá, màn giới thiệu đường chạy, bậc trong hang, cánh đồng khi đứng yên), `dip` (hạ người 85 ms, đứng lên 115 ms) và `low` (chạy cúi, đổi ô mỗi 24 đơn vị đường) cho thao tác giữ cúi tránh ong; ong đã ở sát (dưới 300) thì vào thẳng thế thấp. Mô phỏng chỉ thêm hai đồng hồ `duck_t`, `rise_t` ở `ChaseSim`.

**Nhịp và độ mượt của chuyển động:** mỗi lúc chỉ vẽ đúng một ô, không chồng mờ hai ô (chồng lên thì chân hai tư thế hiện cùng lúc, trông như ba chân). Dáng đi bộ (ô 320) bỏ bớt từ sáu xuống ba ô (`VillageView.WALK_SEQ`: chạm gót, qua chân, nhấc gối), nhịp chân tính theo quãng đường (`STEP_FRAC`), còn khoảng 2,4 bước mỗi giây: tốc độ đi ở làng 340 → 280 (`VillageSim.WALK_SPEED`), cánh đồng 270 → 200 (`ChaseSim.FIELD_SPEED`). Trong hang, Dế Mèn đi nhanh nên dùng dáng chạy (sprint) thay vì dáng đi bé xíu đổi chân liên hồi. Đứng nghỉ chạy nửa nhịp gốc (`Clip.IDLE_SPEED`, chờ họa sĩ chỉnh lại); ở đường chạy, một vòng chân tám ô dài 280 điểm ảnh (`SPRINT_STRIDE`), chạy cúi 34 điểm ảnh mỗi ô, vỗ cánh Lão Chả 0,75 và ong 0,65 nhịp gốc. Điểm neo, nhịp và thứ tự ô nằm trong `godot/clip.gd` (lấy từ clips.json của gói); atlas ở `godot/art/chase`, `art/road`, `art/siege`. Gói nguồn bị bỏ qua khỏi git (`.gitignore`).

**Làng Dế (đi bộ):** ← → (hoặc A D) đi, Space/↑ nhảy, giữ ↓ ngồi (↓ ở chân thang thì leo), E dùng hoặc nhặt, M bản đồ, B túi đồ, J đấm, K đá (chỉ trình diễn), Esc tạm nghỉ. Trên điện thoại dùng các nút vẽ sẵn trên màn hình.

- **Trong hang:** Hang của tôi → Phòng nhạc → Xưởng may → Quán trà → Phòng ngủ → Phòng đọc; cuối Phòng đọc và Quán trà có lối lên Gốc Đa; Hầm đèn (leo thang từ phòng nhạc) → Kho thức ăn (bày đúng số cỏ, sương đang có).
- **Ngoài hang:** mặt đất (Đồi cỏ, Gốc Đa) là màn 2D, mỗi nơi năm chỗ bấm cách đều 270, xếp từ trái sang phải theo thứ tự dùng. Các màn 2,5D (Bãi Cỏ Sương, Chợ Lá, võ đài) là điểm đến riêng, vào qua cửa có chuyển cảnh và về đúng chỗ cửa. Đồi cỏ: cửa hang thật (100, vào Hang của tôi), hang nhỏ lối giả (370, vào hang trống), Dế đồng (640), cửa Bãi Cỏ Sương (1180). Gốc Đa: Xén tóc (640), hang chủ tiệm trà (Quán trà) (910), cửa Chợ Lá (1180). Hang trống của lối giả gồm ba đoạn dài, đoạn giữa có Dế chũi chặn đường, đi tới cuối có lối lên Gốc Đa. Quán trà có Bọ ngựa đứng ở phía Phòng ngủ.
- **Luật bố cục chỗ tương tác** (có kiểm thử): hai chỗ cùng phòng cách nhau ít nhất 200 px, cách mép phòng ít nhất 100 px; chỗ đứng khi vừa qua cửa, vừa sang phòng hay chọn phòng trên bản đồ không chạm sẵn chỗ nào (nên không bấm nhầm quay ra); đồ trang trí không giả làm đồ tương tác (chỉ một rương thật, ở Hầm đèn). Hằng số ở `godot/village_sim.gd` (`EXTRA_ROOMS`, `LINKS`, `DOORS`, `ENTRY`, `MIN_GAP`, `EDGE_GAP`).
- Nhặt sáo (phòng nhạc), cuộn chỉ (xưởng may), giọt sương (Quán trà; giọt sương nhặt nằm trong hang từ trước khi có Bãi Cỏ Sương), rồi xuống hầm đèn mở rương.

Các phòng mới dùng **nền trống tạm** (`art/village/bg/plain.webp`, dựng bằng `tools/art/make_plain_room.gd`) và đồ mẫu, chờ họa sĩ vẽ.

| Chọn chương trên bản đồ | Phím 1 đến 5 | Chạm vào nút số |

Bản debug có phím tắt: F1 đến F5 vào thẳng từng chương, F9 mở khóa tất cả (không lưu).

## Kiểm thử

```
godot --headless --path godot -s tests/test_sim.gd
```

2935 ca (cùng tests/touch_village.gd, touch_arena.gd, touch_road.gd, touch_chase.gd, touch_siege.gd và touch_title.gd cho cảm ứng: giữ, trượt, kéo cần, hai ngón): đấm đá, Làng Dế (đi bộ, nhặt, leo thang, mở rương), từng loại vật cản, luật đuổi bắt và thắng thua, bản dịch, font đủ ký tự tiếng Việt, lưu game.

## Cấu trúc

| Tệp | Vai trò |
|---|---|
| `godot/village_sim.gd`, `village_view.gd` | Làng Dế: tám phòng trong hang và hai khu ngoài hang đi bộ nhìn ngang, vật phẩm, thang, bản đồ chọn điểm; ảnh của họa sĩ ở `godot/art/village` |
| `godot/siege_sim.gd`, `siege_view.gd` | Trận thủ thành Gốc Đa; ảnh ở `godot/art/siege` |
| `godot/chase_sim.gd`, `chase_view.gd` | Đoạn đuổi bắt, leo hang và đi qua cánh đồng; ảnh ở `godot/art/chase` |
| `godot/road_sim.gd`, `road_view.gd` | Lối về Chợ Lá: đoạn đi, bẫy tơ, đối thoại, đánh băng nhện; ảnh của họa sĩ ở `godot/art/road`, dùng chung chiêu và nút với `duel_sim.gd`, `duel_view.gd` |
| `godot/art.gd` | Hàm vẽ dùng chung (sprite PNG trong `godot/art/`, elip, sao) |
| `godot/badges.gd` | Sáu huy hiệu: bốn đối thủ, Người mở lối, Vệ binh Gốc Đa |
| `godot/sprite_spec.gd` | Hợp đồng sprite: chiều rộng, điểm neo, tỉ lệ khung cho họa sĩ |
| `tools/art/` | Bộ dựng hình tạm (Node + resvg): `npm install && node build.mjs` |
| `docs/ART_SPEC.md` | Bảng yêu cầu đồ họa cho họa sĩ |
| `godot/chapter_view.gd` | Trang chọn chương kiểu nhật ký trên nền ảnh Bãi Cỏ Sương |
| `godot/main.gd` | Màn hình, đầu vào, giao diện, hiệu ứng |
| `godot/lang.gd` | Tiếng Việt và tiếng Anh |
| `godot/save_data.gd` | Ngôn ngữ, âm thanh, tiến độ làng, kho cỏ sương, đối thủ đã thắng, các mốc cốt truyện |
| `godot/sfx.gd` | Âm thanh tổng hợp |
| `SPEC.md` | Tài liệu thiết kế |

## Bản quyền

Mã nguồn và đồ họa trong repo này thuộc Oriziro Studio, giữ toàn quyền.

Truyện *Dế Mèn phiêu lưu ký* của Tô Hoài **còn trong thời hạn bảo hộ** (tác giả mất năm 2014). Tên nhân vật, tình tiết và bối cảnh lấy cảm hứng từ truyện; lời thoại và cốt truyện màn chơi ở đây viết mới. Trước khi phát hành thương mại (App Store, Google Play), cần xin phép người giữ quyền.

Font Exo 2 theo giấy phép SIL OFL, xem `godot/ui/Exo2-OFL.txt`.
