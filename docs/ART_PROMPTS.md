# Prompt vẽ nhân vật — Dế Mèn Du Ký

Dùng cho họa sĩ hoặc công cụ tạo ảnh (Midjourney, Firefly, Flux, SDXL, ChatGPT/DALL·E...). Prompt viết bằng tiếng Anh vì các công cụ hiểu tốt hơn. Ghép **khối phong cách chung** ở đầu mỗi prompt, rồi thêm khối riêng của nhân vật.

Tài liệu này khớp với bộ Dế Mèn đã giao (`De_Men_Sprites`) và với `ART_SPEC.md` (kích thước, neo, tên file).

## Cách làm để các nhân vật cùng một họ với Dế Mèn

1. **Đưa ảnh Dế Mèn vào làm tham chiếu phong cách** (ví dụ `godot/art/demen/kick_right/02.png`). Đặt trọng số tham chiếu phong cách khoảng 60–80%, không phải tham chiếu nhân vật (nếu không con mới cũng sẽ có mũ và khăn của Dế Mèn).
2. Vẽ **bảng mẫu nhân vật** trước (nhiều góc, một tờ), duyệt xong mới vẽ các tư thế.
3. Mỗi tư thế vẽ trên **nền phẳng một màu** (xanh lục chroma `#00FF00` hoặc hồng `#FF00FF`), rồi tách nền. Tách xong **xóa bụi alpha** (bộ làm sạch trong `tools/art/import_demen.mjs` làm được việc này). Bộ Dế Mèn lần đầu bị khoảng 5.800 điểm bán trong suốt mỗi khung.
4. Mọi nhân vật **quay mặt sang phải**, **neo chân ở cùng một chỗ ở mọi khung**, chừa lề quanh hình.
5. Lưu ý bản quyền: truyện của Tô Hoài còn bảo hộ (ông mất năm 2014). Phát hành thương mại cần xin phép người giữ quyền.

## Khối phong cách chung (dán vào đầu mọi prompt)

```
Hand-painted 2D game character illustration in the style of a children's storybook, gouache and ink on textured paper, slightly crafted paper-cutout feel. Warm earthy palette: burnt sienna, ochre, olive and moss green, dusty indigo, brick red accents. Warm brown outlines, never pure black. Soft light from the upper left. Anthropomorphic insect-sized character wearing small hand-made clothes made of leaves, cloth and twine, humble traditional Vietnamese village feel. Seen from eye level, full body, side view facing right. Clean silhouette, readable at small size. Isolated on a flat solid #00FF00 background, no ground, no shadow, no text, no frame, no border.
```

## Khối loại trừ (dán vào ô negative prompt, nếu công cụ có)

```
pixel art, 3D render, photo, anime, chibi, glossy vector, neon colors, pure black outlines, cast shadow on ground, background scenery, text, watermark, signature, extra limbs, cropped, motion blur
```

---

## 1. Chị Cốc (bắt buộc, kẻ đuổi theo)

Đang là hình tạm. Cò đen xanh thẫm, cổ dài, mỏ vàng có móc, mắt đỏ dữ. Cực kỳ to so với Dế Mèn (chiếm khoảng nửa chiều rộng màn hình), nên cần chi tiết ở cỡ lớn. Cần **2 tranh** cánh giương và cánh hạ, **cùng tư thế thân, cùng neo**, chỉ khác cánh (game luân phiên để vỗ cánh).

Kích thước: `chars/cuoc_up.png` và `chars/cuoc_down.png`, mỗi ảnh 1353 × 957 px (tỉ lệ 1.414). Neo (0.656, 0.959): ngang ở tâm đầu, dọc ở chân chạm đất.

```
[STYLE BLOCK]
Subject: Chị Cốc, a huge, fearsome black-blue crested heron-like wading bird, the village bully of Vietnamese folk story. Tall slender body, long S-curved neck stretched forward, deep blue-black feathers with a teal sheen, shaggy chest feathers, long yellow-orange beak with a hooked tip, fierce angry red eye with a heavy brow, thin dark-olive legs with sharp claws. A slightly comic scowl, menacing but still storybook, not gory. She is mid-stride, leaning forward as if chasing something, head low and forward on the right, strongly dynamic pose. Wings fully raised and spread up and back, feathers fanned, individual primaries visible. Facing right. Feet planted on the ground line at the bottom edge. Wide canvas 1353x957, generous margin around the wings and beak.
```

Biến thể cho tranh thứ hai: giữ nguyên câu trên, thay câu về cánh thành:

```
Wings lowered and swept down and back, tips almost touching the ground line behind her, body and legs and head position exactly identical to the raised-wing version.
```

Mẹo: vẽ tranh đầu, rồi dùng tranh đầu làm tham chiếu nhân vật 90–100% cho tranh hai và chỉ đổi cánh.

Tùy chọn giai đoạn 2: `cuoc_peck` (mổ xuống), `cuoc_angry` (chồm cổ lên khi thua).

---

## 2. Dế Choắt (nhân vật cốt truyện, cảnh mở đầu chương và bản đồ)

Dế gầy, ốm yếu, thấp bé, người dài lêu đêu như gã nghiện thuốc phiện, cánh ngắn củn, mắt hiền, hang bên cạnh Dế Mèn. Tương phản với Dế Mèn: Mèn cường tráng, Choắt mong manh.

Dùng ở: chương 1 (hồi tưởng), cảnh kết hoặc hộp thoại. Không cần chạy.

```
[STYLE BLOCK]
Subject: Dế Choắt, a frail, skinny young male cricket, thin as a rake, hunched narrow shoulders, long spindly limbs, a thin pale-ochre dull brown carapace instead of Dế Mèn's glossy reddish brown, very short stunted wings like tattered rags on his back, big gentle worried eyes, drooping antennae, shy and sickly look. Wears a patched, faded grey-blue cloth vest, frayed rope belt, bare feet. Humble, kind, fragile. Standing relaxed with one hand holding a small walking stick made of a dry twig, head slightly bowed. Facing right. Full body, 3/4 view allowed. Canvas 768x768, centered, feet near the bottom with margin.
```

Tư thế nên xin thêm (mỗi tư thế một prompt, giữ tham chiếu nhân vật): đứng yên, ho nhẹ, vẫy tay, nằm yếu (cảnh ngã bệnh).

---

## 3. Dế Trũi (bạn đồng hành ở phần "Du Ký")

Bạn đồng hành nhỏ nhắn của Dế Mèn trong chuyến phiêu lưu ("Dế Trũi" trong tác phẩm). Trẻ trung, láu lỉnh, mau mắn, khác Dế Choắt ở chỗ khỏe mạnh.

```
[STYLE BLOCK]
Subject: Dế Trũi, a small, quick, cheerful young cricket companion, compact build, slightly shorter than the hero, dark chestnut brown carapace with a hint of olive, short sturdy antennae, bright curious eyes with a mischievous grin. Wears a short sleeveless indigo-green leaf tunic, a small satchel of woven grass over one shoulder, a rolled-up leaf map poking from the satchel, and a soft cloth headband. Cheerful eager pose, one hand pointing forward, as if saying "this way!". Facing right. Full body. Canvas 768x768.
```

---

## 4. Nhện chăng tơ (nhân vật ở chương mạng nhện)

Hiện mạng nhện là hình tạm có một chú nhện ở giữa (`props/web.png`). Nếu muốn nhện thành **nhân vật có mặt và có tính cách**:

```
[STYLE BLOCK]
Subject: a cunning old female spider, the weaver of the web, round dusky plum-brown abdomen with an ochre hourglass pattern, long thin banded legs, four small sharp eyes with a sly, patient look, wearing a tiny tattered lace shawl made of spider silk and a bead necklace of dew drops. Hanging head-down from a single silk thread, legs curled in. Painted delicate silk threads catch the light. Facing right. No web other than a single hanging thread. Canvas 768x768, margin around legs.
```

Với `props/web.png` (tỉ lệ 0.765, 312×408): mạng nhện tròn, tâm ở neo, nhện ở giữa, **không** vẽ sợi treo (game tự vẽ).

---

## 5. Bọ Ngựa (kẻ chặn đường, nhân vật phụ)

Dáng bí hiểm, nghiêng người, hai càng cưa gập trước ngực như gã võ sĩ. Có thể dùng làm vật cản mới hoặc nhân vật gặp ở chương bụi tre.

```
[STYLE BLOCK]
Subject: a lean, tall praying mantis warrior, pale jade-green carapace with ochre and cream stripes, triangular head with two big calm golden eyes with narrow dark pupils, thin antennae, long slender neck, folded raptorial forelegs held like a martial artist's guard, wears a bamboo-weave sash and a small conical straw cap, disciplined and calm, slightly intimidating. Standing tall and balanced, one leg slightly forward. Facing right. Canvas 768x1024, feet near the bottom with margin.
```

---

## 6. Ếch ộp (đầm sen, chương 3)

Ếch lớn ngồi chễm chệ trên lá sen, mắt lồi, họng phập phồng, vẻ đô đốc đầm. Hợp làm nhân vật phụ hoặc vật cản (cú đớp lưỡi).

```
[STYLE BLOCK]
Subject: a plump old pond frog squatting on the edge of a lotus leaf, wet olive-green and mossy skin with darker mottled spots, pale cream throat sac inflated, big heavy-lidded golden eyes protruding above the head, wide mouth set in a lazy dignified frown, wears a faded red scarf like a village elder's turban and a bead string around the neck. Pose: crouched forward, one hand resting on a knee, as if about to speak or snap its tongue. Facing right. Canvas 1024x768. Lotus leaf only under its feet, cut cleanly.
```

---

## 7. Cào Cào và Châu Chấu (dân làng, nhân vật phụ nền)

Hai kiểu côn trùng nhỏ làm "dân làng" đứng trong các phòng trên bản đồ. Cào cào thân dài xanh non, châu chấu xám nâu thấp lùn.

```
[STYLE BLOCK]
Subject: a grasshopper villager, long slim fresh-green body, folded long hind legs, small wing cases, round friendly eyes, wears a woven straw hat and a small blue cloth bag, carrying a bundle of grass seeds on a bamboo pole across the shoulder. Walking pose. Facing right. Canvas 512x512.
```

```
[STYLE BLOCK]
Subject: a locust villager, stocky short body, dusty grey-brown with cream stripes, strong thick hind legs, small round hat made of a dried leaf, holds a tiny clay pot of water in both hands, sleepy contented look. Standing pose. Facing right. Canvas 512x512.
```

---

## 8. Quy trình khi cần bộ chuyển động (như bộ Dế Mèn)

Khi đã chốt nhân vật, xin họa sĩ giao theo đúng định dạng đã giao cho Dế Mèn để nhập thẳng vào game bằng công cụ có sẵn:

```
Deliver as numbered PNG frames, 512x512 RGBA, one folder per animation, e.g. walk_right/00.png..05.png. Same pivot on every frame at (256,492) from top-left, same scale and body proportions across frames, character always facing right. Provide an animations.json with the frame durations in milliseconds and a loop flag. Alpha channel must be clean: no semi-transparent stray pixels floating outside the silhouette. Keep antennae, scarf and clothing details consistent frame to frame.
```

Bộ tối thiểu cho từng nhân vật có chạy trong game:

| Nhân vật | Chuỗi cần |
|---|---|
| Chị Cốc | `fly_right` hoặc `run_right` (4–6 khung, vỗ cánh), `peck_right` (mổ), `angry_right` |
| Dế Choắt | `stand_right`, `cough_right`, `wave_right` |
| Dế Trũi | `stand_right`, `walk_right`, `point_right` |
| Nhện | `hang_idle` (nhún nhẹ), `drop` (thả xuống) |

## Kiểm tra khi nhận ảnh

- Có lề quanh hình, râu/mỏ/cánh không chạm mép.
- Nền trong suốt thật, không viền trắng hay viền xanh chroma.
- Cùng neo và cùng cỡ giữa các khung (thử xếp chồng 2 khung xem có nhảy không).
- Đặt cạnh Dế Mèn: cùng độ đậm nét viền, cùng nhiệt độ màu, cùng hướng sáng (trên-trái).
