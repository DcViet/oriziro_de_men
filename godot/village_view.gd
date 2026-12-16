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


## Ảnh của màn giao đấu (art/duel).
static func tex_duel(name: String) -> Texture2D:
	if not _duel.has(name):
		_duel[name] = load("res://art/duel/%s" % name) as Texture2D
	return _duel[name]
const NAVY := Color("202335f5")


## Icon giao diện (art/ui) giữ tỉ lệ, cạnh dài nhất là `size`, tâm ở c.
static func ico(ci: CanvasItem, name: String, c: Vector2, size: float, col: Color = Color.WHITE) -> void:
	if not _icons.has(name):
		_icons[name] = load("res://art/ui/%s.png" % name) as Texture2D
	var t: Texture2D = _icons[name]
	var k := size / float(maxi(t.get_width(), t.get_height()))
	var sz := Vector2(t.get_width(), t.get_height()) * k
	ci.draw_texture_rect(t, Rect2(c - sz * 0.5, sz), false, col)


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
	_pic(ci, "ui/%s.png" % id, c, w * (0.91 if held.get(id, false) else 1.0))
	hits.append({"rect": Rect2(c - Vector2(w, w) * 0.5, Vector2(w, w)), "id": id})


static func message(s: VillageSim) -> String:
	var a := s.msg_args
	match s.msg:
		"v_start", "v_need_all", "v_far":
			return Lang.t(s.msg)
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
	ci.draw_texture_rect(tex("bg/%s.webp" % String(r.get("bg", s.room))), Rect2(0, 0, W, H), false)
	if s.room == "home":
		_home_props(ci, font, s)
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


static func _hero(ci: CanvasItem, s: VillageSim) -> void:
	var pose := s.hero_pose()
	hero_at(ci, pose[0], pose[1], s.x, pose[2], s.climb == 0, float(s.cur()["floor"]))


## Vẽ Dế Mèn ô `i` của hoạt ảnh `id`, chân ở (x, y); bóng đổ trên sàn `floor_y` nếu shadow.
static func hero_at(ci: CanvasItem, id: String, i: int, x: float, y: float, shadow: bool, floor_y: float, w: float = HERO_W) -> void:
	if shadow:
		Art.ellipse(ci, Vector2(x, floor_y), 55.0 * w / BASE_W, 8.0 * w / BASE_W, Color(0.31, 0.14, 0.04, 0.33), 0.0, 24)
	var piv: float = float(VillageSim.data()["hero"]["pivot"][1])
	var dest := Rect2(x - w * 0.5, y - w * piv, w, w)
	ci.draw_texture_rect_region(tex("hero/%s.webp" % id), dest, Rect2((i % 3) * CELL, (i / 3) * CELL, CELL, CELL))


## Cỏ, sương ở phòng nhà: nguồn (bụi cỏ, lá đọng sương), kho (giỏ, bình) và lối ra.
static func _home_props(ci: CanvasItem, font: Font, s: VillageSim) -> void:
	var fl: float = s.cur()["floor"]
	for sp in s.spots():
		var sx: float = sp["x"]
		var id: String = sp["id"]
		match id:
			"duel":
				var rt: Texture2D = tex_duel("r0.webp")
				var rh := 180.0 * float(rt.get_height()) / float(rt.get_width())
				ci.draw_texture_rect(rt, Rect2(sx - 90.0, fl + 6.0 - rh, 180.0, rh), false)
			"grass":
				ico(ci, "grass", Vector2(sx, fl - 36.0), 84.0)
				if s.home.grass > 0:
					ico(ci, "basket", Vector2(sx + 78.0, fl - 32.0), 108.0)
			"dew":
				ico(ci, "leaf", Vector2(sx, fl - 24.0), 108.0)
				if s.home.dew > 0:
					ico(ci, "bottle", Vector2(sx + 82.0, fl - 42.0), 92.0)
		var my := fl - 150.0 + 5.0 * sin(s.now / 220.0)
		_box(ci, Rect2(sx - 18.0, my - 18.0, 36.0, 36.0), 18, Color("993d22"))
		_text(ci, font, "!", Vector2(sx, my), 25)


## Thanh tiến độ khi đang hái, và số "+n" bay lên sau khi nhận.
static func _home_effects(ci: CanvasItem, font: Font, s: VillageSim) -> void:
	if s.room != "home":
		return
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
	# Hàng trên giữ đúng bố cục bộ asset: vật phẩm, tên phòng, bản đồ, túi, tạm nghỉ.
	_box(ci, Rect2(22, 22, 259, 66), 32, NAVY)
	_pic(ci, "props/clover.png", Vector2(61, 55), 69.0)
	_text(ci, font, Lang.tf("v_items", [s.collected(), VillageSim.NEED]), Vector2(177, 56), 23)
	_box(ci, Rect2(493, 22, 294, 59), 29, NAVY)
	_text(ci, font, Lang.t("room_%s" % s.room), Vector2(640, 53), 29)
	ico(ci, "medal", Vector2(886, 59), 84.0)
	hits.append({"rect": Rect2(842, 12, 88, 96), "id": "badges"})
	_button(ci, hits, held, "map", Vector2(1008, 59), 109.0)
	_button(ci, hits, held, "bag", Vector2(1111, 59), 109.0)
	_button(ci, hits, held, "pause", Vector2(1214, 59), 109.0)
	# Hàng phụ (thêm từ mẫu giao diện): cấp, kho cỏ, kho sương, ghi "có / sức chứa".
	var cap := float(h.cap())
	var lv := Rect2(22, 100, 106, 36)
	_pill(ci, lv)
	_text(ci, font, Lang.tf("h_level", [h.level()]), lv.get_center(), 20)
	ico(ci, "grass", Vector2(158, 118), 38.0)
	_bar(ci, Rect2(182, 106, 150, 26), float(h.grass) / cap, Color("6fae3c"), "%d/%d" % [h.grass, h.cap()], font)
	ico(ci, "drop", Vector2(364, 118), 36.0)
	_bar(ci, Rect2(386, 106, 150, 26), float(h.dew) / cap, Color("4aa3d8"), "%d/%d" % [h.dew, h.cap()], font)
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
		hint = Lang.tf("v_take", [Lang.t({"grass": "h_grass", "dew": "h_dew", "exit": "h_out", "duel": "h_duel"}[spot])])
	elif s.item_visible() and s.near_item():
		hint = Lang.tf("v_take", [Lang.t("item_%s" % r["item"])])
	if hint != "" and s.climb == 0:
		_box(ci, Rect2(314, 524, 652, 50), 25, NAVY)
		_text(ci, font, hint, Vector2(640, 550), 23)
		# Chạm vào dòng gợi ý cũng như bấm nút bàn tay (đỡ phải với tới nút ở góc).
		hits.append({"rect": Rect2(314, 524, 652, 50), "id": "hand"})


static func _badges(ci: CanvasItem, font: Font, s: VillageSim, hits: Array) -> void:
	_box(ci, Rect2(160, 110, 960, 480), 32, NAVY)
	_text(ci, font, Lang.t("h_badges"), Vector2(640, 168), 40)
	var tints := [Color(0.34, 0.32, 0.3, 0.6), Color("d29a6a"), Color("b4c0da"), Color.WHITE]
	var n := Chapters.count()
	for i in n:
		var cx := 640.0 + (float(i) - float(n - 1) * 0.5) * 180.0
		var st := s.stars[i] if i < s.stars.size() else 0
		ico(ci, "medal", Vector2(cx, 290), 150.0, tints[clampi(st, 0, 3)])
		var nm := Lang.t("ch%d_name" % (i + 1))
		ci.draw_multiline_string(font, Vector2(cx - 80.0, 392.0), nm, HORIZONTAL_ALIGNMENT_CENTER, 160.0, 20, 2, Color("fff1ca") if st > 0 else Color("fff1ca99"))
		for k in 3:
			Art.star(ci, Vector2(cx + (k - 1) * 30.0, 462), 12.0, Color("f7d24a") if k < st else Color(1, 1, 1, 0.18))
	_text(ci, font, Lang.t("h_badge_hint"), Vector2(640, 546), 20, Color("fff1ca"))


static func _modal(ci: CanvasItem, font: Font, s: VillageSim, held: Dictionary, hits: Array, sound_on: bool) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color("141528ad"))
	if s.mode == "badges":
		_badges(ci, font, s, hits)
		_button(ci, hits, held, "close", Vector2(1218, 58), 110.0)
		return
	if s.mode == "map":
		ci.draw_texture_rect(tex("bg/village.webp"), Rect2(0, 0, W, H), false)
		for id in s.rooms():
			var room: Dictionary = s.rooms()[id]
			var pin: Array = room["pin"]
			var c := Vector2(float(pin[0]), float(pin[1]))
			var done: bool = s.bag.has(room["item"]) or (id == "cellar" and s.won)
			_box(ci, Rect2(c.x - 101.0, c.y - 26.0, 202.0, 52.0), 22, Color("993f22") if id == s.room else Color("212237"))
			_text(ci, font, Lang.t("room_%s" % id) + ("  ✓" if done else ""), c, 23)
			hits.append({"rect": Rect2(c.x - 104.0, c.y - 33.0, 208.0, 66.0), "id": "go-" + id})
		_box(ci, Rect2(426, 16, 428, 52), 26, Color("202335f5"))
		_text(ci, font, Lang.t("v_pick"), Vector2(640, 43), 25)
		var b := Rect2(900, 648, 344, 56)
		_box(ci, b, 28, Color("8e3d24"))
		_text(ci, font, Lang.t("v_adventure"), b.get_center(), 26)
		hits.append({"rect": b, "id": "adventure"})
	else:
		_box(ci, Rect2(270, 144, 740, 432), 32, Color("202335f5"))
		var titles := {"pause": "v_paused", "bag": "v_bag", "win": "v_win"}
		_text(ci, font, Lang.t(titles[s.mode]), Vector2(640, 212), 42)
		if s.mode == "pause":
			for k in 2:
				var bx := Rect2(448.0 + k * 208.0, 244.0, 176.0, 52.0)
				_box(ci, bx, 26, Color("212237"))
				_text(ci, font, Lang.CODES[Lang.current].to_upper() if k == 0 else Lang.t("v_sound_on" if sound_on else "v_sound_off"), bx.get_center(), 23)
				hits.append({"rect": bx, "id": "lang" if k == 0 else "sound"})
		if s.mode == "pause":
			var hb := Rect2(488, 330, 304, 60)
			_box(ci, hb, 30, Color("212237"))
			_text(ci, font, Lang.t("h_home"), hb.get_center(), 26)
			hits.append({"rect": hb, "id": "home"})
		if s.mode == "bag":
			var j := 0
			for id in s.rooms():
				var room: Dictionary = s.rooms()[id]
				if room["item"] == "chest" or room["item"] == "":
					continue
				var u := 440.0 + j * 200.0
				j += 1
				_box(ci, Rect2(u - 66.0, 260.0, 132.0, 132.0), 18, Color("ffe6b8"))
				_pic(ci, "props/%s.png" % room["item"], Vector2(u, 326), 126.0, 1.0 if s.bag.has(room["item"]) else 0.23)
				_text(ci, font, Lang.t("item_%s" % room["item"]), Vector2(u, 427), 23)
			_text(ci, font, Lang.t("v_bag_done" if s.collected() >= VillageSim.NEED else "v_bag_todo"), Vector2(640, 508), 25)
		else:
			var big := s.mode == "win"
			if s.mode != "pause":
				_pic(ci, "props/lamp.png" if big else "props/clover.png", Vector2(640, 332), 162.0)
			var b := Rect2(488, 447, 304, 72)
			_box(ci, b, 30, Color("8e3d24"))
			_text(ci, font, Lang.t("v_again" if s.mode == "win" else "resume"), b.get_center(), 30)
			hits.append({"rect": b, "id": "restart" if s.mode == "win" else "check"})
	_button(ci, hits, held, "close", Vector2(1218, 58), 110.0)
