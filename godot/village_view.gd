class_name VillageView
## Vẽ Làng Dế bằng ảnh của họa sĩ (art/village). Vẽ theo hệ 1280 x 720; người gọi đặt biến đổi
## để khớp màn hình rồi đổi tọa độ chạm về cùng hệ. Khung, nhãn, bảng túi đồ vẽ bằng code để
## đổi chữ được, đúng như họa sĩ dặn trong README của bộ asset.

const W := 1280.0
const H := 720.0
const DIR := "res://art/village/"
## Bề rộng vẽ ô hoạt ảnh của Dế Mèn trong cảnh 1280 x 720. Bộ asset gốc vẽ 286 (BASE_W) nên nhân vật
## cao hơn cả tủ sách; thu còn khoảng 0,83 để cân với đồ trong phòng (ghế, tủ, thang).
const BASE_W := 286.0
const HERO_W := 236.0
const CELL := 320.0
const GOLD := Color("e7b762")

static var _tex := {}
static var _icons := {}
static var _duel := {}
static var _kit := {}

## Tên icon cũ (art/ui) đã có bản mới trong bộ giao diện 01 của họa sĩ (art/kit).
const KIT_ICON := {"grass": "items/grass", "drop": "items/dew", "medal": "nav/medal", "basket": "items/basket", "bottle": "items/water_jug"}
## Tên nút điều khiển (art/village/ui cũ) ứng với icon trong art/kit; không có ở đây thì tên nút chính là tên icon.
## Đường kính đĩa nút so với ô đặt nút.
const DISC := 0.76
## Phần đĩa nhìn thấy so với cả ảnh nút cũ.
const BUTTON_DISC := 0.73


## Ảnh của màn giao đấu (art/duel).
static func tex_duel(name: String) -> Texture2D:
	if not _duel.has(name):
		_duel[name] = load("res://art/duel/%s" % name) as Texture2D
	return _duel[name]
const NAVY := Color("202335f5")


## Ảnh trong bộ giao diện 01 (art/kit), ví dụ "nav/map", "actions/punch", "plates/primary".
static func kit(path: String) -> Texture2D:
	if not _kit.has(path):
		_kit[path] = load("res://art/kit/%s.png" % path) as Texture2D
	return _kit[path]


## Icon giao diện giữ tỉ lệ, cạnh dài nhất là `size`, tâm ở c. Tên có trong KIT_ICON thì dùng bản của bộ giao diện 01,
## còn lại là icon cũ ở art/ui.
static func ico(ci: CanvasItem, name: String, c: Vector2, size: float, col: Color = Color.WHITE) -> void:
	var t: Texture2D
	if KIT_ICON.has(name):
		t = kit(KIT_ICON[name])
	else:
		if not _icons.has(name):
			_icons[name] = load("res://art/ui/%s.png" % name) as Texture2D
		t = _icons[name]
	var k := size / float(maxi(t.get_width(), t.get_height()))
	var sz := Vector2(t.get_width(), t.get_height()) * k
	ci.draw_texture_rect(t, Rect2(c - sz * 0.5, sz), false, col)


## Nút tròn điều khiển theo kiểu cũ (đĩa xanh than viền vàng, mũi tên hoặc hình kem, vòng lá phía dưới; art/village/ui).
## Giữ kiểu này cho mũi tên, bàn tay, đấm, đá, tạm dừng... theo ý người làm game; icon của bộ giao diện 01 dùng ở chỗ khác (tab, màn mở đầu).
## `id` là tên nút (left, right, down, up, punch, kick, hand, pause, close, check, map, bag); `cell` là ô đặt nút.
## Tên nút trong game -> tên tệp buttons/btn_*.png của bộ UI màu nước (nút đã ghép sẵn, có bản _pressed).
const BTN_FILE := {"left": "left", "right": "right", "up": "up", "down": "down", "hand": "interact", "pause": "pause", "close": "close",
	"check": "confirm", "punch": "punch", "kick": "kick", "bag": "bag", "journal": "journal", "settings": "settings", "play": "play", "retry": "retry"}
## Đĩa trong ảnh nút mới chiếm khoảng 92% bề rộng ảnh.
const BTN_DISC := 0.92


## Nút điều khiển khi chơi (đi, nhảy, chạm, đấm, đá) dùng bộ nút khối đĩa xanh đen viền vàng (art/village/ui), đẹp và dễ thấy hơn đĩa màu nước trên nền cảnh.
const PLAY_BTN := ["left", "right", "up", "down", "hand", "punch", "kick"]


static func kit_button(ci: CanvasItem, id: String, c: Vector2, cell: float, a: float = 1.0, pressed: bool = false) -> void:
	if PLAY_BTN.has(id):
		# Đĩa trong ảnh chiếm khoảng 73% bề rộng; vẽ ảnh lớn hơn ô một chút để đĩa nhìn thấy bằng DISC x ô.
		var od := cell * DISC / BUTTON_DISC
		ci.draw_texture_rect(tex("ui/%s.png" % id), Rect2(c - Vector2(od, od) * 0.5, Vector2(od, od)), false, Color(1, 1, 1, a))
		return
	# Vẽ ảnh lớn hơn ô một chút để đĩa nhìn thấy bằng DISC x ô như trước.
	var d := cell * DISC / BTN_DISC
	var rr := Rect2(c - Vector2(d, d) * 0.5, Vector2(d, d))
	if BTN_FILE.has(id):
		var f: String = BTN_FILE[id]
		ci.draw_texture_rect(kit("buttons/btn_%s%s" % [f, "_pressed" if pressed else ""]), rr, false, Color(1, 1, 1, a))
	else:
		# Không có nút ghép sẵn (bản đồ...): nút giấy kem với biểu tượng ở 63%.
		ci.draw_texture_rect(kit("slots/key_paper"), rr, false, Color(1, 1, 1, a))
		ico_kit(ci, "nav/" + id, c, d * 0.63, Color(1, 1, 1, a))


static func _pill(ci: CanvasItem, r: Rect2) -> void:
	_box(ci, r, int(r.size.y * 0.5), NAVY)


static func _bar(ci: CanvasItem, r: Rect2, frac: float, fill: Color, label: String = "", font: Font = null) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("efe3bf")
	sb.border_color = Color("5a3a1a")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(int(r.size.y * 0.5))
	ci.draw_style_box(sb, r)
	if frac > 0.0:
		var f := StyleBoxFlat.new()
		f.bg_color = fill
		f.set_corner_radius_all(int(r.size.y * 0.5) - 2)
		ci.draw_style_box(f, Rect2(r.position + Vector2(3, 3), Vector2(maxf(r.size.y - 6.0, (r.size.x - 6.0) * clampf(frac, 0.0, 1.0)), r.size.y - 6.0)))
	if label != "" and font != null:
		var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var p := Vector2(r.get_center().x - tw * 0.5, r.get_center().y + 6.0)
		ci.draw_string_outline(font, p, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 5, Color(0.1, 0.05, 0.02, 0.85))
		ci.draw_string(font, p, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("fff6dc"))


## Thanh số liệu trên khung rỗng của họa sĩ (`plate` là plates/resource hoặc plates/health, `fill` là fills/...): phần màu nằm
## trong lòng thanh (x 6 đến 94%, y 26 đến 74%), cắt theo tỉ lệ còn lại từ bên trái chứ không kéo giãn hai đầu.
static func res_bar(ci: CanvasItem, r: Rect2, frac: float, fill: String, label: String, font: Font, plate: String = "plates/resource", size: int = 17) -> void:
	var inner := Rect2(r.position + Vector2(r.size.x * 0.06, r.size.y * 0.26), Vector2(r.size.x * 0.88, r.size.y * 0.48))
	ci.draw_texture_rect(kit(plate), r, false)
	var k := clampf(frac, 0.0, 1.0)
	if k > 0.0:
		var t := kit(fill)
		ci.draw_texture_rect_region(t, Rect2(inner.position, Vector2(inner.size.x * k, inner.size.y)), Rect2(0, 0, t.get_width() * k, t.get_height()))
	if label != "":
		var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var p := Vector2(r.get_center().x - tw * 0.5, r.get_center().y + size * 0.35)
		ci.draw_string_outline(font, p, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(0.1, 0.05, 0.02, 0.85))
		ci.draw_string(font, p, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("fff6dc"))


## Vùng đầu Mèn trong ô đầu tiên của bảng đứng nghỉ (ô 512), dùng làm ảnh đại diện.
const HEAD_SHOT := Rect2(192, 42, 126, 126)


## Cỡ chữ chung của thanh trên cùng ở làng (cấp, cỏ, sương, tên phòng, số vật phẩm).
const TOP_TEXT := 20


## Phông viết tay của họa sĩ (MenGioPen, bản tùy chỉnh từ Caveat) cho thanh trên cùng, biển gỗ và tên đối thủ.
static var PEN: Font = preload("res://ui/MenGioPen.ttf")
const PEN_INK := Color("593618")
const PEN_FULL := Color("a03719")


## Chữ viết tay canh giữa quanh (cx, cy), co nhỏ cho vừa bề rộng `maxw`.
static func pen(ci: CanvasItem, s: String, cx: float, cy: float, size: int, maxw: float, col: Color = PEN_INK) -> void:
	var sz := size
	while sz > 14 and PEN.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > maxw:
		sz -= 1
	var w := PEN.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	var base := cy + (PEN.get_ascent(sz) - PEN.get_descent(sz)) * 0.5
	ci.draw_string(PEN, Vector2(cx - w * 0.5, base), s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)


## Thanh thông số góc trên trái (hud/stats, hud/avatar của bộ UI màu nước): ảnh Mèn, cấp, rồi cỏ và sương dạng biểu tượng kèm "số/sức chứa" (đỏ gạch khi đầy).
static func stats_pill(ci: CanvasItem, _font: Font, _p: Vector2, level: int, grass: int, dew: int, cap: int) -> void:
	ci.draw_texture_rect(kit("hud/stats"), Rect2(59, 26, 406, 61), false)
	ci.draw_texture_rect(kit("hud/avatar"), Rect2(15, 13, 91, 91), false)
	pen(ci, Lang.tf("h_level", [level]), 151, 56, 35, 96)
	ci.draw_texture_rect(kit("hud/grass"), Rect2(207, 32, 45, 45), false)
	pen(ci, "%d/%d" % [grass, cap], 289, 56, 35, 76, PEN_FULL if grass >= cap else PEN_INK)
	ci.draw_texture_rect(kit("hud/dew"), Rect2(326, 32, 45, 45), false)
	pen(ci, "%d/%d" % [dew, cap], 401, 56, 35, 78, PEN_FULL if dew >= cap else PEN_INK)


## Ảnh đại diện trong vòng tròn của khung chân dung (slots/portrait_*): tâm vòng ở 50% ngang, 41% dọc, bán kính 29% bề ngang.
static func _portrait(ci: CanvasItem, frame: String, c: Vector2, size: float, art: Texture2D, src: Rect2) -> void:
	var tl := c - Vector2(size * 0.5, size * 0.41)
	# Ruột khung là nền nâu đặc nên vẽ khung trước rồi mới đặt ảnh lên trên.
	ci.draw_texture_rect(kit(frame), Rect2(tl, Vector2(size, size)), false)
	var r := size * 0.27
	DuelView._disc(ci, art, src, Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), c, r)


## Khung lời thoại (panels/dialogue): nền giấy, đuôi khăn đỏ ở góc dưới trái. `r` là ô đặt khung (giữ tỉ lệ ảnh, căn giữa theo chiều ngang,
## sát đáy ô). Có `speaker` thì tên người nói nằm trên cùng; lời tự xuống dòng trong vùng giấy, không chạm đuôi khăn.
static func speech(ci: CanvasItem, font: Font, r: Rect2, text: String, speaker: String = "") -> void:
	var w := r.size.x
	var k := w / 668.0
	var h := 270.0 * k
	var o := Vector2(r.position.x, r.end.y - h)
	ci.draw_texture_rect(kit("panels/dialogue"), Rect2(o, Vector2(w, h)), false)
	var tx := o.x + 58.0 * k
	var tw := 540.0 * k
	var top := o.y + 30.0 * k
	var bottom := o.y + 138.0 * k
	var brown := Color("6b3f1c")
	var fs := clampi(int(26.0 * k * 1.15), 18, 26)
	if speaker != "":
		ci.draw_string(font, Vector2(tx, top + fs), speaker, HORIZONTAL_ALIGNMENT_LEFT, tw, int(fs * 1.12), Color("8a4a14"))
		top += fs * 1.5
	var sz := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, tw, fs)
	var y := top + maxf(0.0, (bottom - top - sz.y) * 0.5)
	ci.draw_multiline_string(font, Vector2(tx, y + font.get_ascent(fs)), text, HORIZONTAL_ALIGNMENT_LEFT, tw, fs, 3, brown)


static func tex(path: String) -> Texture2D:
	if not _tex.has(path):
		_tex[path] = load(DIR + path) as Texture2D
	return _tex[path]


## Hệ số và độ lệch để vẽ khung 1280 x 720 vừa màn hình có viền.
static func fit(screen: Vector2) -> Array:
	var s := minf(screen.x / W, screen.y / H)
	return [s, (screen - Vector2(W, H) * s) * 0.5]


static func _pic(ci: CanvasItem, path: String, c: Vector2, w: float, a: float = 1.0) -> void:
	ci.draw_texture_rect(tex(path), Rect2(c - Vector2(w, w) * 0.5, Vector2(w, w)), false, Color(1, 1, 1, a))


static func _box(ci: CanvasItem, r: Rect2, radius: int, fill: Color) -> void:
	# Mọi hộp có viền vàng của làng là khung của họa sĩ (Kit); `radius` không còn dùng.
	Kit.frame(ci, r, fill)


static func _text(ci: CanvasItem, font: Font, s: String, c: Vector2, size: int, col: Color = Color("fff1ca")) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var base := c.y + (font.get_ascent(size) - font.get_descent(size)) * 0.5
	ci.draw_string(font, Vector2(c.x - w * 0.5, base), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


## Nút vuông nhỏ chỉ có biểu tượng (khung nút của họa sĩ), vùng chạm bằng cả nút.
static func _chip(ci: CanvasItem, hits: Array, held: Dictionary, id: String, c: Vector2, w: float, icon: String, primary: bool) -> void:
	var r := Rect2(c - Vector2(w, w) * 0.5, Vector2(w, w)).grow(4.0)
	var d := w * (0.93 if held.get(id, false) else 1.0)
	# Đồng xu và sổ nhật ký là biểu tượng rời, không có nút nền (bộ UI màu nước).
	ico_kit(ci, icon, c, d)
	hits.append({"rect": r, "id": id})


## Nút bàn tay dùng chung cho mọi bản đồ 2D (hang, đồi cỏ, chợ, lối về, cánh đồng): cùng chỗ, cùng cỡ, cùng kiểu nhấn.
## Có thứ để bấm (near) thì nút sáng, viền vàng; không có thì mờ đi. `hit_id` là tên lệnh gửi về màn chơi.
const HAND_AT := Vector2(1062, 638)
const HAND_CELL := 150.0


static func hand_button(ci: CanvasItem, hits: Array, held: Dictionary, hit_id: String, near: bool) -> void:
	var down: bool = held.get(hit_id, false)
	kit_button(ci, "hand", HAND_AT, HAND_CELL * (0.95 if down else 1.0), 1.0 if near else 0.45, down)
	if near:
		ci.draw_arc(HAND_AT, HAND_CELL * 0.43, 0.0, TAU, 48, Color("ffda46"), 4.0, true)
	hits.append({"rect": Rect2(HAND_AT - Vector2(HAND_CELL, HAND_CELL) * 0.5, Vector2(HAND_CELL, HAND_CELL)), "id": hit_id})


static func _button(ci: CanvasItem, hits: Array, held: Dictionary, id: String, c: Vector2, w: float) -> void:
	kit_button(ci, id, c, w * (0.95 if held.get(id, false) else 1.0), 1.0, held.get(id, false))
	hits.append({"rect": Rect2(c - Vector2(w, w) * 0.5, Vector2(w, w)), "id": id})


static func message(s: VillageSim) -> String:
	var a := s.msg_args
	match s.msg:
		"v_start", "v_need_all", "v_far", "h_full_grass", "h_full_dew":
			return Lang.t(s.msg)
		"v_lack_road":
			return Lang.tf("v_lack_road", [a[0], a[1]])
		"v_have":
			return Lang.tf("v_have", [Lang.t("item_%s" % a[0]).to_lower()])
		"v_got":
			return Lang.tf("v_got", [Lang.t("item_%s" % a[0]).to_lower(), a[1]])
		"v_got_all":
			return Lang.t("v_got_all")
	return ""


## Vẽ toàn cảnh. `hits` nhận các vùng chạm {rect, id} theo hệ 1280 x 720; `held` là các nút đang giữ.
static func draw(ci: CanvasItem, font: Font, s: VillageSim, held: Dictionary, hits: Array, sound_on: bool = true) -> void:
	var r := s.cur()
	var bg := String(r.get("bg", s.room))
	var back: Texture2D
	match bg:
		"banyan":
			back = tex_duel("arena.webp")
		"field":
			back = ChaseView.tex("field.webp")
		_:
			back = tex("bg/%s.webp" % bg)
	ci.draw_texture_rect(back, Rect2(0, 0, W, H), false, TINTS.get(s.room, Color.WHITE))
	_decor(ci, s)
	_spots(ci, font, s)
	if s.room == "cellar":
		var y := 362.0
		while y > -125.0:
			_pic(ci, "props/ladder.png", Vector2(float(s.cfg["ladderX"]), y), 278.0)
			y -= 206.0
	if s.item_visible():
		var item: String = r["item"]
		var h := 162.0 if item == "chest" else 116.0
		var floor_y: float = r["floor"]
		_pic(ci, "props/%s.png" % item, Vector2(float(r["x"]), floor_y - h * 0.43), h)
		# Khung lấp lánh quanh món nhặt được (extra/pickup), nhấp nháy nhẹ.
		var glow := 0.65 + 0.35 * sin(s.now / 220.0)
		ico_kit(ci, "extra/pickup", Vector2(float(r["x"]), floor_y - h * 0.5), h * 1.3, Color(1, 1, 1, glow))
	_hero(ci, s)
	_home_effects(ci, font, s)
	if s.mode != "":
		_modal(ci, font, s, held, hits, sound_on)
		return
	_edges(ci, font, s, held, hits)
	_hud(ci, font, s, held, hits)


## Cỡ vẽ ô đứng nghỉ V4 (ô 512, cao khoảng 437 kể cả râu): 0,5 cho cao bằng dáng đi, ngồi, nhảy (khoảng 220), để đổi tư thế không bị nhảy cỡ.
const IDLE_SCALE := 0.5


static func _hero(ci: CanvasItem, s: VillageSim) -> void:
	var pose := s.hero_pose()
	if String(pose[0]).begins_with("sit_") and s.home.busy == "" and s.action == "" and s.climb == 0:
		# Đứng yên thì dùng chuyển động đứng nghỉ (thở, ngẩng đầu, chống hông); ngồi hái hay bấm xuống vẫn dáng ngồi.
		var fl := float(s.cur()["floor"])
		Art.ellipse(ci, Vector2(s.x, fl), 55.0 * HERO_W / BASE_W, 8.0 * HERO_W / BASE_W, Color(0.31, 0.14, 0.04, 0.33), 0.0, 24)
		Clip.draw_idle(ci, ChaseView.tex("idle.png"), Vector2(s.x, fl), IDLE_SCALE, s.now / 1000.0, s.dir == "left")
		return
	hero_at(ci, pose[0], pose[1], s.x, pose[2], s.climb == 0, float(s.cur()["floor"]), HERO_W, float(pose[3]))


## Vẽ Dế Mèn ô `i` của hoạt ảnh `id`, chân ở (x, y); bóng đổ trên sàn `floor_y` nếu shadow.
## `pos` >= 0 là số bước đã đi (lẻ) của dáng đi bộ: chọn ô theo WALK_SEQ, không chồng mờ.
static func hero_at(ci: CanvasItem, id: String, i: int, x: float, y: float, shadow: bool, floor_y: float, w: float = HERO_W, pos: float = -1.0) -> void:
	if shadow:
		Art.ellipse(ci, Vector2(x, floor_y), 55.0 * w / BASE_W, 8.0 * w / BASE_W, Color(0.31, 0.14, 0.04, 0.33), 0.0, 24)
	var piv: float = float(VillageSim.data()["hero"]["pivot"][1])
	var dest := Rect2(x - w * 0.5, y - w * piv, w, w)
	if pos >= 0.0:
		walk_draw(ci, tex("hero/%s.webp" % id), pos, dest)
	else:
		ci.draw_texture_rect_region(tex("hero/%s.webp" % id), dest, Rect2((i % 3) * CELL, (i / 3) * CELL, CELL, CELL))


## Dáng đi bộ gồm sáu ô, hai nửa gần như trùng nhau (chạm gót, qua chân, nhấc gối) nên chỉ lấy ba ô đầu: mỗi bước
## ba tư thế rõ ràng, giữ lâu hơn, không chồng mờ nên không bị thấy "ba chân".
const WALK_SEQ := [0, 1, 2]
## Bước đi dài bằng chừng này lần cỡ vẽ (bước tự nhiên khoảng 0,43; lấy 0,5 để nhịp chậm hơn mà chân chỉ trượt nhẹ).
const STEP_FRAC := 0.5


## Ô dáng đi bộ tại `steps` bước đã đi (một bước = một lượt ba tư thế).
static func walk_cell(steps: float) -> int:
	return int(WALK_SEQ[int(floorf(fposmod(steps, 1.0) * float(WALK_SEQ.size()))) % WALK_SEQ.size()])


## Vẽ dáng đi bộ (bảng 3 cột ô CELL) tại `steps` bước đã đi.
static func walk_draw(ci: CanvasItem, tx: Texture2D, steps: float, dest: Rect2) -> void:
	var i := walk_cell(steps)
	ci.draw_texture_rect_region(tx, dest, Rect2((i % 3) * CELL, (i / 3) * CELL, CELL, CELL))


## Đồ mẫu bày trong các phòng chưa có tranh riêng: [ảnh, x, cỡ, lật]. Đồ đứng ở mép sau của sàn.
const DECOR := {
	"home": [["chair", 340, 170, false], ["lamp", 1085, 160, false]],
	"tea": [["chair", 300, 190, false], ["tea", 470, 180, false], ["chair", 640, 190, true], ["vase", 880, 170, false]],
	"bedroom": [["vase", 340, 150, false], ["lamp", 790, 150, false], ["chair", 960, 190, true]],
	"study": [["chair", 400, 190, false], ["book", 640, 130, false], ["vase", 830, 160, false], ["lamp", 970, 170, false]],
	"pantry": [["rice", 320, 150, false], ["rice", 440, 140, false], ["lamp", 1040, 150, false]],
}
## Phần đáy của hình trong ô 362 (tỉ lệ theo chiều cao), để đặt đồ chạm sàn.
const FOOT := {"book": 0.77, "chair": 0.854, "chest": 0.76, "lamp": 0.89, "rice": 0.823, "tea": 0.84, "vase": 0.92}
## Nhuộm nhẹ để các phòng dùng chung nền trống không giống hệt nhau.
const TINTS := {
	"tea": Color(0.93, 1.0, 0.9), "bedroom": Color(0.86, 0.9, 1.0), "study": Color(1.0, 0.93, 0.86), "pantry": Color(0.95, 0.9, 0.82),
}
## Cỡ ô vẽ đối thủ đứng ngoài hang (ô 480 của bảng khung, neo (240, 438)).
const RIVAL_D := 300.0


## Giữ được Gốc Đa: bạn bè tụ về đấu trường, đứng hàng sau, nhún nhẹ mừng chiến thắng.
static func _gathering(ci: CanvasItem, s: VillageSim) -> void:
	var fl: float = s.cur()["floor"]
	var y := fl - 70.0
	var crowd := [["moth", 300.0, 150.0, -1.0], ["bee", 392.0, 158.0, 1.0], ["ant", 486.0, 152.0, 1.0], ["lady", 790.0, 152.0, -1.0]]
	for i in crowd.size():
		var g: Array = crowd[i]
		var a := RoadView.tex("%s.png" % g[0])
		var h: float = g[2]
		var w := h * a.get_width() / float(a.get_height())
		var at := Vector2(float(g[1]), y + 3.0 * sin(i * 1.7 + s.now / 260.0))
		DuelView._ellipse(ci, at.x, y, 34, 8, Color("31182345"))
		DuelView._set_local(ci, Transform2D(0.0, Vector2(float(g[3]), 1.0), 0.0, at))
		ci.draw_texture_rect(a, Rect2(-w * 0.5, -h, w, h), false)
		DuelView._set_local(ci, Transform2D.IDENTITY)
	# Dế đồng đứng cuối hàng, nhỏ lại theo hàng sau.
	var d := RIVAL_D * 0.64
	var f := 1 if sin(s.now / 300.0) > 0.4 else 0
	DuelView._ellipse(ci, 1100.0, y, 40, 8, Color("31182345"))
	ci.draw_texture_rect_region(tex_duel("anim0.webp"), Rect2(1100.0 - d * 0.5, y - d * 438.0 / 480.0, d, d), Rect2(480.0 * f, 0, 480, 480))


static func _decor(ci: CanvasItem, s: VillageSim) -> void:
	var fl: float = s.cur()["floor"]
	var base := fl - 16.0
	if s.room == "banyan" and s.siege_done:
		_gathering(ci, s)
	if s.room == "bedroom":
		# Chưa có giường: tạm trải một chiếc lá lớn làm chỗ nằm.
		ico(ci, "leaf", Vector2(560, base - 40.0), 320.0)
	for item in DECOR.get(s.room, []):
		var name := String(item[0])
		var d := float(item[2])
		var top: float = base - d * float(FOOT[name])
		var x := float(item[1])
		ci.draw_texture_rect(tex("props/%s.png" % name), Rect2(x - d * 0.5, top, -d if bool(item[3]) else d, d), false)
	if s.room == "home":
		# Đồ trang trí mua ở cửa hàng và đã đặt vào hang (hình tạm nhuộm màu, chờ họa sĩ).
		for k in JournalSim.DECOR:
			if not s.jr.is_placed(k):
				continue
			var a := JournalSim.art_of(k)
			var name := String(a[0]).trim_prefix("props/")
			var d := {"noel_tree": 210.0, "noel_gift": 120.0, "noel_lamp": 160.0}[k] as float
			var top: float = base - d * float(FOOT.get(name, 0.85))
			var x: float = JournalSim.DECOR_X[k]
			ci.draw_texture_rect(JournalView.img(String(a[0])), Rect2(x - d * 0.5, top, d, d), false, a[1])
	if s.room == "pantry":
		# Kho thức ăn bày đúng số đang có: mỗi 4 đơn vị một giỏ cỏ, một bình sương.
		for i in ceili(4.0 * s.home.grass / s.home.cap()):
			ico(ci, "basket", Vector2(570.0 + i * 62.0, base - 34.0 - (i % 2) * 6.0), 100.0)
		for i in ceili(4.0 * s.home.dew / s.home.cap()):
			ico(ci, "bottle", Vector2(830.0 + i * 46.0, base - 44.0), 90.0)


static func _mark(ci: CanvasItem, font: Font, s: VillageSim, x: float, y: float) -> void:
	var my := y + 5.0 * sin(s.now / 220.0)
	_box(ci, Rect2(x - 18.0, my - 18.0, 36.0, 36.0), 18, Color("993d22"))
	_text(ci, font, "!", Vector2(x, my), 25)


## Chỗ tương tác ngoài hang: bụi cỏ, lá hứng sương, cửa hang, đối thủ và biển chỉ đường.
static func _spots(ci: CanvasItem, font: Font, s: VillageSim) -> void:
	var fl: float = s.cur()["floor"]
	for sp in s.spots():
		var sx: float = sp["x"]
		var id: String = sp["id"]
		if id.begins_with("duel"):
			_rival(ci, font, s, int(id.substr(4)), sx, fl)
			continue
		if id == "upgrade":
			var tag_up := Vector2(clampf(sx, 200.0, W - 200.0), fl - 250.0)
			var uc := s.jr.pantry_cost(s.home)
			_tag(ci, font, Lang.t("h_upgrade_max") if uc.is_empty() else Lang.tf("h_upgrade", [JournalSim.cost_text(uc)]), tag_up)
		elif DOOR_TAGS.has(id):
			# Cửa và biển chỉ đường có chữ để người chơi thấy lối đi.
			# Mọi biển đứng yên: biển cắm đất cắm chân cột xuống mặt đường, biển vào hang treo cạnh cửa.
			var tag_at := Vector2(clampf(sx, 90.0, W - 150.0), fl - 150.0)
			var gate_of := {"pasture": "tunnel", "hole": "pasture", "road": "road", "secret": "soon"}
			var shut: bool = gate_of.has(id) and not s.gate_open(String(gate_of[id]))
			# Cửa hang có biển "mũi tên xuống"; lối ra ngoài, Bãi Cỏ Sương, Chợ Lá là biển cắm đất (bản khóa có ổ khóa).
			if id in ["exit", "cave", "hole", "out", "den", "tea", "leave_tea", "secret", "pasture"]:
				Kit.sign(ci, PEN, "entrance", Lang.t(DOOR_TAGS[id]), tag_at, 76.0, shut, 26)
			else:
				# Cắm chân cột xuống đường, có bóng dưới chân; cột dài hơn để biển vẫn ở độ cao cũ.
				var post_h := 122.0
				var foot := fl - 4.0
				DuelView._ellipse(ci, tag_at.x, foot, 30, 7, Color(0.2, 0.12, 0.04, 0.3))
				tag_at = Vector2(tag_at.x, foot - post_h * 0.5)
				Kit.sign(ci, PEN, "post", Lang.t(DOOR_TAGS[id]), tag_at, post_h, shut, 26)
			if id == "road" and s.road_open:
				ico(ci, "medal", tag_at + Vector2(0, -92.0), 44.0)
		else:
			_mark(ci, font, s, sx, fl - 150.0)


## Biển, tên đối thủ và mũi tên nhún lên xuống: biên độ (điểm) và nhịp (ms chia 2π).
const BOB := 9.0
const BOB_T := 170.0
const DOOR_TAGS := {"exit": "h_out", "cave": "h_cave", "hole": "h_hole", "out": "h_back", "surface": "h_surface", "den": "h_den",
	"pasture": "h_pasture", "road": "h_road", "tea": "h_den", "leave_tea": "h_back", "secret": "h_secret"}


static func _tag(ci: CanvasItem, font: Font, label: String, c: Vector2) -> void:
	Kit.sign(ci, PEN, "wood", label, c, 50.0, false, 26)


## Đỉnh đầu đối thủ thứ i (trên biển tên) để bong bóng trò chuyện nằm ngay trên đầu.
static func rival_head(s: VillageSim, i: int) -> Vector2:
	return Vector2(s.spot_x("duel%d" % i), float(s.cur()["floor"]) - 215.0)


## Đối thủ đứng chờ ngoài hang: quay mặt về phía Dế Mèn, có biển tên; đã thắng thì kèm huy chương.
static func _rival(ci: CanvasItem, font: Font, s: VillageSim, i: int, x: float, fl: float) -> void:
	Art.ellipse(ci, Vector2(x, fl), 62.0, 9.0, Color(0.31, 0.14, 0.04, 0.33), 0.0, 24)
	var f := 1 if sin(s.now / 260.0 + i) > 0.4 else 0
	# Ảnh gốc quay mặt sang trái; bề rộng âm là lật ngang.
	var w := -RIVAL_D if s.x > x else RIVAL_D
	ci.draw_texture_rect_region(tex_duel("anim%d.webp" % i), Rect2(x - RIVAL_D * 0.5, fl - RIVAL_D * 438.0 / 480.0, w, RIVAL_D), Rect2(480.0 * f, 0, 480, 480))
	var y := fl - 252.0
	# Tên đối thủ là chữ viết tay có viền kem (đọc được cả trên nền tối) và mũi tên vàng chỉ xuống đầu.
	var nm := "%s · %s" % [Lang.t("duel_n%d" % i), Lang.tf("h_level", [DuelSim.LEVELS[i]])]
	var nw := PEN.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	var nb := y + (PEN.get_ascent(32) - PEN.get_descent(32)) * 0.5
	ci.draw_string_outline(PEN, Vector2(x - nw * 0.5, nb), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, 8, Color(1.0, 0.96, 0.82, 0.85))
	ci.draw_string(PEN, Vector2(x - nw * 0.5, nb), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, PEN_INK)
	ico_kit(ci, "hud/pointer", Vector2(x, y + 28.0), 24.0)
	if s.beaten[i]:
		ico(ci, "medal", Vector2(x + nw * 0.5 + 30.0, y - 6.0), 46.0)


## Thanh tiến độ khi đang hái, và số "+n" bay lên sau khi nhận.
static func _home_effects(ci: CanvasItem, font: Font, s: VillageSim) -> void:
	var h := s.home
	if h.busy != "":
		var r := Rect2(s.x - 48.0, float(s.cur()["floor"]) - 214.0 * HERO_W / BASE_W, 96.0, 14.0)
		_bar(ci, r, h.work_fraction(), Color("6fae3c") if h.busy == "grass" else Color("4aa3d8"))
	if h.pop_age >= 0.0:
		var k := h.pop_age
		var c := Vector2(s.x + 70.0, float(s.cur()["floor"]) - (250.0 + 60.0 * k) * HERO_W / BASE_W)
		var al := 1.0 - k * k
		ico(ci, "grass" if h.pop["kind"] == "grass" else "drop", c, 38.0, Color(1, 1, 1, al))
		ci.draw_texture_rect(kit("extra/bubble"), Rect2(c.x + 6.0, c.y - 25.0, 100.0, 50.0), false, Color(1, 1, 1, al))
		ci.draw_string_outline(font, c + Vector2(26, 11), "+%d" % int(h.pop["n"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 6, Color(0.13, 0.06, 0.02, 0.9 * al))
		ci.draw_string(font, c + Vector2(26, 11), "+%d" % int(h.pop["n"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1, 0.96, 0.8, al))


## Mũi tên chỉ đường ở hai mép phòng: ghi tên phòng bên cạnh. Chạm là sang thẳng, hoặc cứ đi ra khỏi mép cũng được.
static func _edges(ci: CanvasItem, font: Font, s: VillageSim, held: Dictionary, hits: Array) -> void:
	if s.climb != 0:
		return
	var fl: float = s.cur()["floor"]
	var pulse := 0.5 + 0.5 * sin(s.now / 320.0)
	for side in ["left", "right"]:
		var to := String(s.cur()[side])
		var go := String(s.cur().get(side + "_go", ""))
		if to == "" and go == "":
			continue
		var name := Lang.t("room_%s" % (to if to != "" else go))
		var shut := (s.room_locked(to) != "") if to != "" else (not s.gate_open(go))
		var nudge := (-1.0 if side == "left" else 1.0) * 5.0 * pulse
		# Biển gỗ mũi tên (signs/left, right); bị khóa thì biển có ổ khóa.
		var probe := Kit.sign(ci, PEN, side, name, Vector2(-9999, -9999), 56.0, shut, 26)
		var cx := (6.0 + nudge + probe.size.x * 0.5) if side == "left" else (W - 6.0 + nudge - probe.size.x * 0.5)
		var r := Kit.sign(ci, PEN, side, name, Vector2(cx, fl - 90.0), 56.0, shut, 26)
		var hr := r.grow_individual(4, 8, 4, 8)
		hits.append({"rect": hr, "id": "edge-" + side})


static func _hud(ci: CanvasItem, font: Font, s: VillageSim, held: Dictionary, hits: Array) -> void:
	var h := s.home
	# Thanh trên cùng một hàng mảnh để nhường chỗ cho cảnh: thanh thông số, tên phòng, số vật phẩm, ba nút tròn nhỏ ở góc phải.
	stats_pill(ci, font, Vector2.ZERO, h.level(), h.grass, h.dew, h.cap())
	# Thẻ tên phòng và số vật phẩm (hud/location, hud/clover). Chạm vào để mở bản đồ hang (biết mình đang ở đâu, đi đâu).
	ci.draw_texture_rect(kit("hud/location"), Rect2(567, 26, 256, 58), false)
	pen(ci, Lang.t("room_%s" % s.room), 626, 56, 34, 112)
	ci.draw_texture_rect(kit("hud/clover"), Rect2(687, 34, 43, 43), false)
	pen(ci, "%d/%d" % [s.collected(), VillageSim.NEED], 765, 56, 34, 76)
	hits.append({"rect": Rect2(567, 18, 256, 74), "id": "map"})
	_chip(ci, hits, held, "shop", Vector2(1081, 50), 62.0, "nav/coin", false)
	_chip(ci, hits, held, "book", Vector2(1159.5, 50.5), 75.0, "nav/journal", true)
	_button(ci, hits, held, "pause", Vector2(1235.5, 50.5), 70.0)
	_button(ci, hits, held, "left", Vector2(79, 638), 146.0)
	_button(ci, hits, held, "right", Vector2(213, 638), 146.0)
	_button(ci, hits, held, "down", Vector2(337, 638), 111.0)
	# Chỉ năm nút: đi trái phải, ngồi (cụm trái), bàn tay và nhảy (cụm phải). Đấm đá ở làng chỉ là hoạt ảnh nên bỏ khỏi màn hình
	# (vẫn bấm được bằng phím J, K trên máy tính); leo thang và vào cửa đã có bàn tay.
	_button(ci, hits, held, "up", Vector2(1213, 638), 150.0)
	var r := s.cur()
	var hint := ""
	var spot := s.spot_near()
	if s.now < s.until:
		hint = message(s)
	elif s.near_ladder():
		hint = Lang.t("v_ladder")
	elif spot != "" and s.home.busy == "":
		var what := ""
		if spot.begins_with("duel"):
			var i := int(spot.substr(4))
			what = Lang.tf("h_duel", [Lang.t("duel_n%d" % i)])
		else:
			what = Lang.t(DOOR_TAGS.get(spot, "h_read"))
		hint = Lang.tf("v_take", [what])
		if spot.begins_with("duel"):
			var c := HomeSim.duel_cost(int(spot.substr(4)))
			hint += "  (" + Lang.tf("cost_short", [c[0], c[1]]) + ")"
	elif s.item_visible() and s.near_item():
		hint = Lang.tf("v_take", [Lang.t("item_%s" % r["item"])])
	hand_button(ci, hits, held, "hand", (spot != "" or s.near_ladder() or (s.item_visible() and s.near_item())) and s.home.busy == "" and not ChatView.active)
	if hint != "" and s.climb == 0 and not ChatView.active:
		var box := Rect2(398, 520, 400, 190)
		speech(ci, font, box, hint)
		# Chạm vào khung lời cũng như bấm nút bàn tay (đỡ phải với tới nút ở góc).
		hits.append({"rect": Rect2(box.position.x, box.end.y - 160.0, box.size.x, 160.0), "id": "hand"})


## Món trong túi đã có icon của họa sĩ (thiếu thì dùng hình cũ ở art/village/props, chờ họa sĩ vẽ tiếp).
const BAG_KIT := {"thread": "items/silk", "dew": "items/dew"}


## Hình trong bộ giao diện 01, giữ tỉ lệ, cạnh dài nhất là `size`.
static func ico_kit(ci: CanvasItem, path: String, c: Vector2, size: float, col: Color = Color.WHITE) -> void:
	var t := kit(path)
	var k := size / float(maxi(t.get_width(), t.get_height()))
	var sz := Vector2(t.get_width(), t.get_height()) * k
	ci.draw_texture_rect(t, Rect2(c - sz * 0.5, sz), false, col)


## Sổ Nhật ký (kit V8) và bảng Tạm dừng vẽ ở JournalView.
static func _book(ci: CanvasItem, font: Font, s: VillageSim, held: Dictionary, hits: Array) -> void:
	JournalView.draw(ci, font, s, held, hits)


## Bảng mở rương (kết thúc phần nhặt đồ ở làng).
static func _modal(ci: CanvasItem, font: Font, s: VillageSim, held: Dictionary, hits: Array, sound_on: bool) -> void:
	if s.book_open():
		_book(ci, font, s, held, hits)
		return
	if s.mode == "pause":
		JournalView.draw_pause(ci, font, held, hits, sound_on)
		return
	if s.mode == "shop":
		JournalView.draw_shop(ci, font, s, held, hits)
		return
	if s.mode == "cavemap":
		JournalView.draw_cavemap(ci, font, s, held, hits)
		return
	ci.draw_rect(Rect2(0, 0, W, H), Color("141528ad"))
	Kit.panel(ci, Rect2(270, 144, 740, 432), "reward")
	_text(ci, font, Lang.t("v_win"), Vector2(640, 212), 42, Color("4a2a0c"))
	_pic(ci, "props/lamp.png", Vector2(640, 332), 162.0)
	var b := Rect2(488, 447, 304, 72)
	Kit.button(ci, b, false)
	_text(ci, font, Lang.t("v_again"), b.get_center() - Vector2(0, 2), 30, Kit.label_color(false))
	hits.append({"rect": b, "id": "restart"})
	_button(ci, hits, held, "close", Vector2(1218, 58), 110.0)
