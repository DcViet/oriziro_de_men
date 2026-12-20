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
const KIT_BUTTON := {"hand": "actions/interact", "check": "actions/confirm", "map": "nav/map", "bag": "nav/bag"}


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


## Nút tròn điều khiển: đĩa tối viền vàng, icon vàng của họa sĩ ở giữa ("đặt biểu tượng lên nền tối cho nổi").
## `id` là tên nút (left, right, down, up, punch, kick, hand, pause, close, check, map, bag); `d` là đường kính.
static func kit_button(ci: CanvasItem, id: String, c: Vector2, cell: float, a: float = 1.0) -> void:
	# `cell` là ô đặt nút (như hình nút cũ có chừa lề); đĩa vẽ nhỏ hơn ô một chút để hai nút cạnh nhau không dính.
	var d := cell * DISC
	var r := d * 0.5
	ci.draw_circle(c + Vector2(0, d * 0.03), r, Color(0.04, 0.03, 0.02, 0.35 * a))
	ci.draw_circle(c, r, Color(0.09, 0.12, 0.18, 0.96 * a))
	ci.draw_arc(c, r - d * 0.02, 0.0, TAU, 48, Color(0.93, 0.76, 0.45, a), maxf(2.0, d * 0.035), true)
	ci.draw_arc(c, r - d * 0.075, 0.0, TAU, 48, Color(1.0, 0.95, 0.8, 0.28 * a), 1.5, true)
	var t := kit(KIT_BUTTON.get(id, "actions/" + id))
	var s := d * 0.64
	ci.draw_texture_rect(t, Rect2(c - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, a))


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


## Khung thông số (panels/hud): ảnh đại diện Mèn trong vòng khăn đỏ, tên, cấp, thanh cỏ và sương. `p` là góc trên trái, `w` là bề rộng.
static func stats_panel(ci: CanvasItem, font: Font, p: Vector2, w: float, level: int, grass: int, dew: int, cap: int) -> void:
	var h := w * 249.0 / 666.0
	ci.draw_texture_rect(kit("panels/hud"), Rect2(p, Vector2(w, h)), false)
	_portrait(ci, "slots/portrait_red", Vector2(p.x + w * 0.165, p.y + h * 0.40), w * 0.27, ChaseView.tex("idle.png"), HEAD_SHOT)
	var name := Lang.t("duel_me")
	ci.draw_string_outline(font, Vector2(p.x + w * 0.31, p.y + h * 0.27), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, 4, Color(0.05, 0.1, 0.08, 0.8))
	ci.draw_string(font, Vector2(p.x + w * 0.31, p.y + h * 0.27), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("fff1ca"))
	var lv := Lang.tf("h_level", [level])
	var lw := font.get_string_size(lv, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	ci.draw_string(font, Vector2(p.x + w * 0.94 - lw, p.y + h * 0.26), lv, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("f3c969"))
	var bw := w * 0.52
	var bh := bw * 99.0 / 559.0
	var x := p.x + w * 0.42
	var rows := [["grass", "fills/fill_food", grass, 0.555], ["drop", "fills/fill_water", dew, 0.81]]
	for row in rows:
		var cy: float = p.y + h * float(row[3])
		ico(ci, String(row[0]), Vector2(x - bh * 0.62, cy), bh * 0.95)
		res_bar(ci, Rect2(x, cy - bh * 0.5, bw, bh), float(row[2]) / float(cap), String(row[1]), "%d/%d" % [row[2], cap], font)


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
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = GOLD
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(radius)
	ci.draw_style_box(sb, r)


static func _text(ci: CanvasItem, font: Font, s: String, c: Vector2, size: int, col: Color = Color("fff1ca")) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var base := c.y + (font.get_ascent(size) - font.get_descent(size)) * 0.5
	ci.draw_string(font, Vector2(c.x - w * 0.5, base), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func _button(ci: CanvasItem, hits: Array, held: Dictionary, id: String, c: Vector2, w: float) -> void:
	kit_button(ci, id, c, w * (0.91 if held.get(id, false) else 1.0))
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
	ci.draw_texture_rect(tex_duel("arena.webp") if bg == "banyan" else tex("bg/%s.webp" % bg), Rect2(0, 0, W, H), false, TINTS.get(s.room, Color.WHITE))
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
		var my := floor_y - h - 22.0 + 5.0 * sin(s.now / 220.0)
		_box(ci, Rect2(float(r["x"]) - 18.0, my - 18.0, 36.0, 36.0), 18, Color("993d22"))
		_text(ci, font, "!", Vector2(float(r["x"]), my), 25)
	_hero(ci, s)
	_home_effects(ci, font, s)
	if s.mode != "":
		_modal(ci, font, s, held, hits, sound_on)
		return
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
	"tea": [["chair", 380, 190, false], ["tea", 560, 180, false], ["chair", 740, 190, true], ["vase", 1090, 170, false]],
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


static func _decor(ci: CanvasItem, s: VillageSim) -> void:
	var fl: float = s.cur()["floor"]
	var base := fl - 16.0
	if s.room == "bedroom":
		# Chưa có giường: tạm trải một chiếc lá lớn làm chỗ nằm.
		ico(ci, "leaf", Vector2(560, base - 40.0), 320.0)
	for item in DECOR.get(s.room, []):
		var name := String(item[0])
		var d := float(item[2])
		var top: float = base - d * float(FOOT[name])
		var x := float(item[1])
		ci.draw_texture_rect(tex("props/%s.png" % name), Rect2(x - d * 0.5, top, -d if bool(item[3]) else d, d), false)
	if s.room == "pantry":
		# Kho thức ăn bày đúng số đang có: mỗi 4 đơn vị một giỏ cỏ, một bình sương.
		for i in mini(4, ceili(s.home.grass / 4.0)):
			ico(ci, "basket", Vector2(570.0 + i * 62.0, base - 34.0 - (i % 2) * 6.0), 100.0)
		for i in mini(4, ceili(s.home.dew / 4.0)):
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
		if DOOR_TAGS.has(id):
			# Cửa và biển chỉ đường có chữ để người chơi thấy lối đi.
			var tag_at := Vector2(clampf(sx, 80.0, W - 90.0), fl - 150.0 + 4.0 * sin(s.now / 220.0))
			_tag(ci, font, Lang.t(DOOR_TAGS[id]), tag_at)
			if id == "road" and s.road_open:
				ico(ci, "medal", tag_at + Vector2(0, -48.0), 44.0)
		else:
			_mark(ci, font, s, sx, fl - 150.0)


const DOOR_TAGS := {"exit": "h_out", "cave": "h_cave", "hole": "h_hole", "out": "h_back", "surface": "h_surface", "den": "h_den",
	"pasture": "h_pasture", "road": "h_road"}


static func _tag(ci: CanvasItem, font: Font, label: String, c: Vector2) -> void:
	var w := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 34.0
	_box(ci, Rect2(c.x - w * 0.5, c.y - 19.0, w, 38.0), 19, Color("993d22"))
	_text(ci, font, label, c, 18)


## Đối thủ đứng chờ ngoài hang: quay mặt về phía Dế Mèn, có biển tên; đã thắng thì kèm huy chương.
static func _rival(ci: CanvasItem, font: Font, s: VillageSim, i: int, x: float, fl: float) -> void:
	Art.ellipse(ci, Vector2(x, fl), 62.0, 9.0, Color(0.31, 0.14, 0.04, 0.33), 0.0, 24)
	var f := 1 if sin(s.now / 260.0 + i) > 0.4 else 0
	# Ảnh gốc quay mặt sang trái; bề rộng âm là lật ngang.
	var w := -RIVAL_D if s.x > x else RIVAL_D
	ci.draw_texture_rect_region(tex_duel("anim%d.webp" % i), Rect2(x - RIVAL_D * 0.5, fl - RIVAL_D * 438.0 / 480.0, w, RIVAL_D), Rect2(480.0 * f, 0, 480, 480))
	var y := fl - 252.0
	_box(ci, Rect2(x - 92.0, y - 19.0, 184.0, 38.0), 19, NAVY)
	_text(ci, font, "%s · %s" % [Lang.t("duel_n%d" % i), Lang.tf("h_level", [DuelSim.LEVELS[i]])], Vector2(x, y), 18)
	if s.beaten[i]:
		ico(ci, "medal", Vector2(x + 92.0, y - 6.0), 46.0)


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
		ci.draw_string_outline(font, c + Vector2(26, 11), "+%d" % int(h.pop["n"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 6, Color(0.13, 0.06, 0.02, 0.9 * al))
		ci.draw_string(font, c + Vector2(26, 11), "+%d" % int(h.pop["n"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1, 0.96, 0.8, al))


static func _hud(ci: CanvasItem, font: Font, s: VillageSim, held: Dictionary, hits: Array) -> void:
	var h := s.home
	# Hàng trên: vật phẩm, tên phòng, sổ Nhật ký, tạm nghỉ.
	_box(ci, Rect2(493, 22, 294, 59), 29, NAVY)
	_text(ci, font, Lang.t("room_%s" % s.room), Vector2(640, 53), 29)
	# Bản đồ, túi, huy hiệu gộp vào một cuốn sổ Nhật ký; nút này mở lại đúng tab đã xem gần nhất.
	DiaryView.row(ci, hits, false, "book", Rect2(1004, 26, 162, 66), Lang.t("t_diary"), true, "", 34)
	_button(ci, hits, held, "pause", Vector2(1214, 59), 109.0)
	# Khung thông số của họa sĩ: ảnh đại diện, tên, cấp, kho cỏ và kho sương (có / sức chứa).
	stats_panel(ci, font, Vector2(10, 8), 440.0, h.level(), h.grass, h.dew, h.cap())
	# Số vật phẩm đã nhặt, đặt dưới tên phòng.
	var items := Rect2(540, 90, 200, 40)
	_pill(ci, items)
	_pic(ci, "props/clover.png", Vector2(items.position.x + 28.0, items.get_center().y), 40.0)
	_text(ci, font, Lang.tf("v_items", [s.collected(), VillageSim.NEED]), Vector2(items.get_center().x + 16.0, items.get_center().y), 19)
	_button(ci, hits, held, "left", Vector2(79, 638), 146.0)
	_button(ci, hits, held, "right", Vector2(213, 638), 146.0)
	_button(ci, hits, held, "down", Vector2(337, 638), 111.0)
	_button(ci, hits, held, "punch", Vector2(836, 640), 107.0)
	_button(ci, hits, held, "kick", Vector2(936, 640), 107.0)
	_button(ci, hits, held, "hand", Vector2(1055, 638), 140.0)
	_button(ci, hits, held, "up", Vector2(1201, 638), 153.0)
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
	if hint != "" and s.climb == 0:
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


## Icon nhỏ của từng tab trong sổ Nhật ký.
const TAB_ICON := {"map": "nav/map", "bag": "nav/bag", "badges": "nav/medal", "settings": "nav/settings"}


## Chấm Bãi Cỏ Sương trên bản đồ (giữa Đồi cỏ ở (672, 138) và Gốc Đa ở (1150, 170)).
const PASTURE_PIN := Vector2(910.0, 158.0)
## Bề ngang sổ Nhật ký khi mở xong; sổ trượt vào từ mép phải.
const BOOK_W := 1000.0
## Bản đồ trong sổ vẽ ở 880 x 495 (cùng tỉ lệ 16:9 với ảnh làng).
const MAP_SIZE := Vector2(880.0, 495.0)


## Sổ Nhật ký của Dế Mèn: bốn tab (Bản đồ, Túi đồ, Huy hiệu, Cài đặt) trên một trang giấy trượt từ phải.
## Hình giấy, tab là hình tạm vẽ bằng code (xem DiaryView) đến khi họa sĩ giao bộ giao diện nhật ký.
static func _book(ci: CanvasItem, s: VillageSim, held: Dictionary, hits: Array, sound_on: bool) -> void:
	var e := s.book_eased()
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.08, 0.09, 0.16, 0.66 * e))
	var x := W - BOOK_W * e
	# Chỉ nhận chạm khi sổ đã trượt xong; chạm vào phần làng còn thấy thì gập sổ lại.
	var live: Array = []
	if s.book_ready():
		live = hits
		hits.append({"rect": Rect2(0, 0, W - BOOK_W, H), "id": "close"})
	DiaryView.paper(ci, x, BOOK_W)
	ci.draw_line(Vector2(x + 34.0, 77.0), Vector2(W, 77.0), Color("8a5a24"), 3.0)
	var tabs := [["map", "b_map"], ["bag", "v_bag"], ["badges", "h_badges"], ["settings", "t_settings"]]
	for i in tabs.size():
		var id: String = tabs[i][0]
		var active: bool = s.mode == ("pause" if id == "settings" else id)
		DiaryView.tab(ci, live, false, id, Rect2(x + 52.0 + i * 198.0, 16.0, 190.0, 56.0), Lang.t(tabs[i][1]), active, TAB_ICON[id])
	DiaryView.close_x(ci, live, held.get("close", false), Vector2(x + BOOK_W - 52.0, 46.0))
	match s.mode:
		"map":
			_book_map(ci, s, live, x)
		"bag":
			_book_bag(ci, s, x)
		"badges":
			_book_badges(ci, s, x)
		"pause":
			_book_settings(ci, live, held, x, sound_on)


## Chấm địa điểm trên bản đồ: nhãn giấy, cam nếu đang ở đó, xanh nếu đã xong.
static func _book_pin(ci: CanvasItem, hits: Array, c: Vector2, label: String, here: bool, done: bool, id: String) -> void:
	var w := maxf(118.0, DiaryView.hand.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 38.0 + (22.0 if done else 0.0))
	var r := Rect2(c.x - w * 0.5, c.y - 19.0, w, 38.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = DiaryView.ORANGE if here else (Color("cfe3a8") if done else Color("f7e9c6"))
	sb.border_color = Color("6e2a0e") if here else Color("8a5a24")
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(19)
	sb.shadow_color = Color(0.2, 0.1, 0.02, 0.4)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	ci.draw_style_box(sb, r)
	var tx := c.x + (10.0 if done else 0.0)
	DiaryView.ink(ci, label, Vector2(tx, c.y), 23, Color("fff1ca") if here else DiaryView.INK)
	if done:
		var t := Vector2(r.position.x + 20.0, c.y)
		ci.draw_polyline(PackedVector2Array([t + Vector2(-6, 0), t + Vector2(-2, 5), t + Vector2(7, -6)]), Color("3f7a22") if not here else Color("fff1ca"), 3.5, true)
	hits.append({"rect": r.grow_individual(4, 5, 4, 5), "id": id})


static func _book_map(ci: CanvasItem, s: VillageSim, hits: Array, x: float) -> void:
	var img := Rect2(Vector2(x + 64.0, 100.0), MAP_SIZE)
	ci.draw_rect(Rect2(img.position - Vector2(7, 7), img.size + Vector2(20, 22)), Color(0.2, 0.1, 0.02, 0.28))
	ci.draw_rect(img.grow(10.0), Color("fffaf0"))
	ci.draw_texture_rect(tex("bg/village.webp"), img, false)
	# hai miếng băng dính ở góc trên
	ci.draw_colored_polygon(PackedVector2Array([img.position + Vector2(-34, 6), img.position + Vector2(40, -20), img.position + Vector2(56, -2), img.position + Vector2(-18, 24)]), Color(0.55, 0.78, 0.62, 0.7))
	var tr := Vector2(img.end.x, img.position.y)
	ci.draw_colored_polygon(PackedVector2Array([tr + Vector2(-56, -2), tr + Vector2(-40, -20), tr + Vector2(34, 6), tr + Vector2(18, 24)]), Color(0.95, 0.76, 0.55, 0.72))
	var k := MAP_SIZE.x / W
	for id in s.rooms():
		var room: Dictionary = s.rooms()[id]
		if not room.has("pin"):
			continue
		var pin: Array = room["pin"]
		var c := img.position + Vector2(float(pin[0]), float(pin[1])) * k
		var done: bool = s.bag.has(room["item"]) or (id == "cellar" and s.won)
		_book_pin(ci, hits, c, Lang.t("room_%s" % id), id == s.room, done, "go-" + id)
	# Bãi Cỏ Sương: màn riêng trên đường mòn giữa Đồi cỏ và Gốc Đa, nên chấm nằm giữa hai chấm đó.
	_book_pin(ci, hits, img.position + PASTURE_PIN * k, Lang.t("h_pasture"), false, false, "go-pasture")
	DiaryView.ink_left(ci, Lang.t("v_pick"), Vector2(x + 64.0, 652.0), 30)


static func _book_bag(ci: CanvasItem, s: VillageSim, x: float) -> void:
	var mid := x + 64.0 + (BOOK_W - 100.0) * 0.5
	var j := 0
	for id in s.rooms():
		var room: Dictionary = s.rooms()[id]
		if room["item"] == "chest" or room["item"] == "":
			continue
		var u := mid + (j - 1) * 250.0
		j += 1
		var have: bool = s.bag.has(room["item"])
		var r := Rect2(u - 105.0, 130.0, 210.0, 270.0)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("fffaf0") if have else Color("efe0b6")
		sb.border_color = Color("8a5a24")
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(14)
		sb.shadow_color = Color(0.2, 0.1, 0.02, 0.3)
		sb.shadow_size = 6
		sb.shadow_offset = Vector2(0, 4)
		ci.draw_style_box(sb, r)
		var kit_item: String = BAG_KIT.get(room["item"], "")
		if kit_item != "":
			ico_kit(ci, kit_item, Vector2(u, 245.0), 150.0, Color(1, 1, 1, 1.0 if have else 0.25))
		else:
			_pic(ci, "props/%s.png" % room["item"], Vector2(u, 245.0), 150.0, 1.0 if have else 0.25)
		DiaryView.ink(ci, Lang.t("item_%s" % room["item"]), Vector2(u, 360.0), 32, DiaryView.INK if have else Color("4a2f1799"))
		if have:
			var t := Vector2(r.end.x - 28.0, r.position.y + 28.0)
			ci.draw_polyline(PackedVector2Array([t + Vector2(-9, 0), t + Vector2(-3, 7), t + Vector2(10, -8)]), Color("3f7a22"), 4.5, true)
	var done := s.collected() >= VillageSim.NEED
	DiaryView.ink(ci, Lang.tf("v_items", [s.collected(), VillageSim.NEED]), Vector2(mid, 470.0), 40, DiaryView.ORANGE, DiaryView.head)
	DiaryView.ink(ci, Lang.t("v_bag_done" if done else "v_bag_todo"), Vector2(mid, 540.0), 32)


static func _book_badges(ci: CanvasItem, s: VillageSim, x: float) -> void:
	var n := Badges.count()
	var step := minf(96.0, 480.0 / float(n))
	for i in n:
		var cy := 144.0 + step * 0.5 + i * step
		var have: bool = i < s.badges.size() and s.badges[i]
		ico(ci, "medal", Vector2(x + 112.0, cy), 70.0, Color("d29a6a") if have else Color(0.34, 0.32, 0.3, 0.6))
		DiaryView.ink_left(ci, Lang.t(Badges.NAMES[i]), Vector2(x + 180.0, cy), 34, DiaryView.INK if have else Color("4a2f1799"))
		if have:
			var t := Vector2(x + BOOK_W - 150.0, cy)
			ci.draw_polyline(PackedVector2Array([t + Vector2(-14, 0), t + Vector2(-4, 12), t + Vector2(16, -12)]), Color("3f7a22"), 6.0, true)
	DiaryView.ink(ci, Lang.t("h_badge_hint"), Vector2(x + 64.0 + (BOOK_W - 100.0) * 0.5, 664.0), 28, Color("6e4a22"))


static func _book_settings(ci: CanvasItem, hits: Array, held: Dictionary, x: float, sound_on: bool) -> void:
	var cx := x + 64.0 + (BOOK_W - 100.0) * 0.5 - 220.0
	DiaryView.row(ci, hits, held.get("sound", false), "sound", Rect2(cx, 150.0, 440.0, 84.0), Lang.t("v_sound_on" if sound_on else "v_sound_off"), false)
	DiaryView.row(ci, hits, held.get("lang", false), "lang", Rect2(cx, 256.0, 440.0, 84.0), Lang.NAMES[Lang.current], false)
	DiaryView.row(ci, hits, held.get("home", false), "home", Rect2(cx, 362.0, 440.0, 84.0), Lang.t("h_home"), false)
	DiaryView.row(ci, hits, held.get("check", false), "check", Rect2(cx, 520.0, 440.0, 88.0), Lang.t("resume"), true)


## Bảng mở rương (kết thúc phần nhặt đồ ở làng).
static func _modal(ci: CanvasItem, font: Font, s: VillageSim, held: Dictionary, hits: Array, sound_on: bool) -> void:
	if s.book_open():
		_book(ci, s, held, hits, sound_on)
		return
	ci.draw_rect(Rect2(0, 0, W, H), Color("141528ad"))
	_box(ci, Rect2(270, 144, 740, 432), 32, Color("202335f5"))
	_text(ci, font, Lang.t("v_win"), Vector2(640, 212), 42)
	_pic(ci, "props/lamp.png", Vector2(640, 332), 162.0)
	var b := Rect2(488, 447, 304, 72)
	_box(ci, b, 30, Color("8e3d24"))
	_text(ci, font, Lang.t("v_again"), b.get_center(), 30)
	hits.append({"rect": b, "id": "restart"})
	_button(ci, hits, held, "close", Vector2(1218, 58), 110.0)
