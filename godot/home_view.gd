class_name HomeView
## Vẽ màn "Hang của tôi" theo mẫu giao diện của họa sĩ (docs/reference/home_ui_mockup.png), hệ
## 1280 x 720: chân dung và cấp, hai thanh kho (cỏ, sương), tên màn, số đếm, huy hiệu, ba nút lớn
## Hái cỏ, Hứng sương, Ra ngoài. Phông nền hiện dùng tạm cảnh phòng nhạc cho tới khi họa sĩ giao
## cảnh "Hang của tôi" không kèm giao diện.

const W := 1280.0
const H := 720.0
const GOLD := Color("e7b762")
const NAVY := Color("202335f5")
const FLOOR_Y := 500.0
const HERO_X := 405.0
const BG := "bg/music.webp"

static var _icons := {}


static func ico(name: String) -> Texture2D:
	if not _icons.has(name):
		_icons[name] = load("res://art/ui/%s.png" % name) as Texture2D
	return _icons[name]


## Vẽ icon giữ tỉ lệ, cạnh dài nhất là `size`, tâm ở c.
static func _ico(ci: CanvasItem, name: String, c: Vector2, size: float, col: Color = Color.WHITE) -> void:
	var t := ico(name)
	var k := size / float(maxi(t.get_width(), t.get_height()))
	var sz := Vector2(t.get_width(), t.get_height()) * k
	ci.draw_texture_rect(t, Rect2(c - sz * 0.5, sz), false, col)


static func _pill(ci: CanvasItem, r: Rect2, fill: Color = NAVY, border: Color = GOLD) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(int(r.size.y * 0.5))
	ci.draw_style_box(sb, r)


static func _text(ci: CanvasItem, font: Font, s: String, c: Vector2, size: int, col: Color = Color("fff1ca")) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var base := c.y + (font.get_ascent(size) - font.get_descent(size)) * 0.5
	ci.draw_string(font, Vector2(c.x - w * 0.5, base), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func _bar(ci: CanvasItem, r: Rect2, frac: float, fill: Color) -> void:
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
		var inner := Rect2(r.position + Vector2(3, 3), Vector2(maxf(r.size.y - 6.0, (r.size.x - 6.0) * clampf(frac, 0.0, 1.0)), r.size.y - 6.0))
		ci.draw_style_box(f, inner)


static func _big_button(ci: CanvasItem, font: Font, hits: Array, id: String, r: Rect2, label: String, enabled: bool, progress: float, draw_icon: Callable) -> void:
	_pill(ci, r)
	if progress > 0.0:
		var f := StyleBoxFlat.new()
		f.bg_color = Color("f2a63a55")
		f.set_corner_radius_all(int(r.size.y * 0.5) - 4)
		ci.draw_style_box(f, Rect2(r.position + Vector2(4, 4), Vector2(maxf(r.size.y - 8.0, (r.size.x - 8.0) * progress), r.size.y - 8.0)))
	draw_icon.call(Vector2(r.position.x + 72.0, r.get_center().y))
	_text(ci, font, label, Vector2(r.position.x + 72.0 + (r.size.x - 72.0) * 0.5 + 8.0, r.get_center().y), 34, Color("fff1ca") if enabled else Color("fff1ca88"))
	hits.append({"rect": r, "id": id})


static func _speaker(ci: CanvasItem, c: Vector2, on: bool) -> void:
	var col := Color("fff1ca")
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -4), c + Vector2(-4, -4), c + Vector2(3, -10), c + Vector2(3, 10), c + Vector2(-4, 4), c + Vector2(-9, 4)]), col)
	if on:
		ci.draw_arc(c + Vector2(5, 0), 6.0, -0.9, 0.9, 10, col, 2.5, true)
		ci.draw_arc(c + Vector2(5, 0), 11.0, -0.9, 0.9, 10, col, 2.5, true)
	else:
		ci.draw_line(c + Vector2(6, -7), c + Vector2(14, 7), Color("e0583e"), 3.0, true)
		ci.draw_line(c + Vector2(14, -7), c + Vector2(6, 7), Color("e0583e"), 3.0, true)


## Vẽ toàn màn. `hits` nhận {rect, id} theo hệ 1280 x 720.
static func draw(ci: CanvasItem, font: Font, h: HomeSim, hits: Array, sound_on: bool) -> void:
	ci.draw_texture_rect(VillageView.tex(BG), Rect2(0, 0, W, H), false)
	_props(ci, h)
	_hero(ci, font, h)
	_hud(ci, font, h, hits, sound_on)
	if h.msg_left > 0.0:
		var r := Rect2(380, 556, 520, 40)
		_pill(ci, r)
		_text(ci, font, Lang.t(h.msg), r.get_center(), 21)
	if h.mode == "badges":
		_badges(ci, font, h, hits)


static func _props(ci: CanvasItem, h: HomeSim) -> void:
	# Kho cỏ và bình sương hiện ra theo lượng đang có.
	if h.grass > 0:
		_ico(ci, "basket", Vector2(1140.0, FLOOR_Y - 30.0), 118.0)
	if h.dew > 0:
		_ico(ci, "bottle", Vector2(1212.0, FLOOR_Y - 38.0), 96.0)


static func _hero(ci: CanvasItem, font: Font, h: HomeSim) -> void:
	var anims: Dictionary = VillageSim.data()["animations"]
	var id := "sit_right"
	var ms := 0.0
	if h.busy == "grass":
		ms = h.t * 1000.0 * 0.78
	elif h.busy == "dew":
		ms = 0.0
	var i := VillageSim.frame_in(anims[id], ms)
	VillageView.hero_at(ci, id, i, HERO_X, FLOOR_Y, true, FLOOR_Y)
	if h.pop_age >= 0.0:
		var k := h.pop_age / 1.0
		var c := Vector2(HERO_X + 70.0, FLOOR_Y - 250.0 - 60.0 * k)
		var a := 1.0 - k * k
		_ico(ci, "grass" if h.pop["kind"] == "grass" else "drop", c, 38.0, Color(1, 1, 1, a))
		ci.draw_string_outline(font, c + Vector2(26, 11), "+%d" % int(h.pop["n"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 6, Color(0.13, 0.06, 0.02, 0.9 * a))
		ci.draw_string(font, c + Vector2(26, 11), "+%d" % int(h.pop["n"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1, 0.96, 0.8, a))


static func _hud(ci: CanvasItem, font: Font, h: HomeSim, hits: Array, sound_on: bool) -> void:
	# Chân dung và cấp.
	var pc := Vector2(80, 60)
	ci.draw_circle(pc, 46.0, Color("e9d3a2"))
	var anims: Dictionary = VillageSim.data()["animations"]
	var f0 := VillageSim.frame_in(anims["sit_right"], 0.0)
	ci.draw_texture_rect_region(VillageView.tex("hero/sit_right.webp"), Rect2(pc + Vector2(-44, -44), Vector2(88, 88)), Rect2((f0 % 3) * 320 + 88, (f0 / 3) * 320 + 14, 140, 140))
	ci.draw_arc(pc, 46.0, 0.0, TAU, 48, GOLD, 4.0, true)
	var lv := Rect2(22, 104, 116, 34)
	_pill(ci, lv)
	_text(ci, font, Lang.tf("h_level", [h.level()]), lv.get_center(), 20)
	# Hai thanh kho.
	var cap := float(h.cap())
	_ico(ci, "grass", Vector2(172, 47), 40.0)
	_bar(ci, Rect2(198, 36, 170, 24), float(h.grass) / cap, Color("6fae3c"))
	_ico(ci, "drop", Vector2(172, 92), 38.0)
	_bar(ci, Rect2(198, 80, 170, 24), float(h.dew) / cap, Color("4aa3d8"))
	# Tên màn.
	var title := Rect2(498, 21, 287, 58)
	_pill(ci, title)
	_text(ci, font, Lang.t("h_title"), title.get_center(), 30)
	# Số đếm.
	var gc := Rect2(926, 32, 112, 56)
	_pill(ci, gc)
	_ico(ci, "grass", Vector2(953, 60), 38.0)
	_text(ci, font, str(h.grass), Vector2(1003, 60), 28)
	var dc := Rect2(1057, 32, 112, 56)
	_pill(ci, dc)
	_ico(ci, "drop", Vector2(1081, 60), 38.0)
	_text(ci, font, str(h.dew), Vector2(1133, 60), 28)
	# Huy hiệu.
	_ico(ci, "medal", Vector2(1218, 58), 82.0)
	hits.append({"rect": Rect2(1176, 14, 84, 92), "id": "badges"})
	# Nút nhỏ: sang Làng Dế, ngôn ngữ, âm thanh.
	var mp := Vector2(1218, 142)
	ci.draw_circle(mp, 25.0, NAVY)
	ci.draw_arc(mp, 25.0, 0.0, TAU, 32, GOLD, 3.0, true)
	ci.draw_texture_rect(VillageView.tex("ui/map.png"), Rect2(mp - Vector2(22, 22), Vector2(44, 44)), false)
	hits.append({"rect": Rect2(mp - Vector2(28, 28), Vector2(56, 56)), "id": "village"})
	var lg := Rect2(1190, 184, 56, 36)
	_pill(ci, lg)
	_text(ci, font, Lang.CODES[Lang.current].to_upper(), lg.get_center(), 19)
	hits.append({"rect": lg, "id": "lang"})
	var sd := Rect2(1190, 228, 56, 36)
	_pill(ci, sd)
	_speaker(ci, sd.get_center(), sound_on)
	hits.append({"rect": sd, "id": "sound"})
	# Ba nút lớn.
	var idle := h.busy == "" and h.mode == ""
	_big_button(ci, font, hits, "grass", Rect2(61, 607, 333, 78), Lang.t("h_grass"), idle and not h.is_full("grass"), h.work_fraction() if h.busy == "grass" else 0.0, func(c: Vector2) -> void: _ico(ci, "grass", c, 62.0))
	_big_button(ci, font, hits, "dew", Rect2(455, 607, 364, 78), Lang.t("h_dew"), idle and not h.is_full("dew"), h.work_fraction() if h.busy == "dew" else 0.0, func(c: Vector2) -> void: _ico(ci, "leaf", c, 70.0))
	_big_button(ci, font, hits, "out", Rect2(871, 607, 346, 78), Lang.t("h_out"), idle, 0.0, func(c: Vector2) -> void: _outside_icon(ci, c))


static func _outside_icon(ci: CanvasItem, c: Vector2) -> void:
	# Ô tranh nhỏ về đồi cỏ phía ngoài (cắt từ cảnh đồi cỏ).
	var r := Rect2(c + Vector2(-50, -29), Vector2(100, 58))
	ci.draw_texture_rect_region(VillageView.tex("bg/meadow.webp"), r, Rect2(330, 330, 760, 440))
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = GOLD
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(8)
	ci.draw_style_box(sb, r)


static func _badges(ci: CanvasItem, font: Font, h: HomeSim, hits: Array) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color("141528ad"))
	var panel := Rect2(160, 110, 960, 480)
	var sb := StyleBoxFlat.new()
	sb.bg_color = NAVY
	sb.border_color = GOLD
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(32)
	ci.draw_style_box(sb, panel)
	_text(ci, font, Lang.t("h_badges"), Vector2(640, 168), 40)
	var tints := [Color(0.34, 0.32, 0.3, 0.6), Color("d29a6a"), Color("b4c0da"), Color.WHITE]
	var n := Chapters.count()
	for i in n:
		var cx := 640.0 + (float(i) - float(n - 1) * 0.5) * 180.0
		var st := h.stars[i] if i < h.stars.size() else 0
		_ico(ci, "medal", Vector2(cx, 290), 150.0, tints[clampi(st, 0, 3)])
		var name := Lang.t("ch%d_name" % (i + 1))
		ci.draw_multiline_string(font, Vector2(cx - 80.0, 392.0), name, HORIZONTAL_ALIGNMENT_CENTER, 160.0, 20, 2, Color("fff1ca") if st > 0 else Color("fff1ca99"))
		for k in 3:
			Art.star(ci, Vector2(cx + (k - 1) * 30.0, 462), 12.0, Color("f7d24a") if k < st else Color(1, 1, 1, 0.18))
	_text(ci, font, Lang.t("h_badge_hint"), Vector2(640, 546), 20, Color("fff1ca"))
	var cl := Rect2(1068 - 40, 110 - 20, 80, 80)
	ci.draw_texture_rect(VillageView.tex("ui/close.png"), cl, false)
	hits.append({"rect": cl, "id": "close"})
