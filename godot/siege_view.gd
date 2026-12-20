class_name SiegeView
## Vẽ trận thủ thành Gốc Đa (hệ 1280 x 720), chuyển từ mã vẽ trong kit của họa sĩ
## (Thu_Thanh_Goc_Da_Kit: fort.js). Nút và chữ dùng chung với võ đài (DuelView).
## `hits` nhận {id, rect}; nút nằm sau đè nút nằm trước.

const W := 1280.0
const H := 720.0
const PANEL := Color("10282ff5")
const FX_COLORS: Array[Color] = [Color("ffeb83"), Color("fffccc"), Color("ffc66b"), Color("b8ff6a"), Color("79efff"), Color("ff9329"), Color("fff3a3")]
const PLANTS: Array[String] = ["thorn.png", "dewbell.png", "spore.png"]
## Atlas đi bộ (Men_Animation_V3) của ba loại kiến, tỉ lệ vẽ, và bề rộng, chiều cao hình khi vẽ (cho bóng, thanh máu).
const MARCH: Array[String] = ["march0", "march1", "march2"]
const ANT_SCALE: Array[float] = [0.135, 0.165, 0.225]
const ANT_W: Array[float] = [48.0, 53.0, 96.0]
const ANT_H: Array[float] = [1.1, 1.25, 0.93]
## Quãng đường kiến đi cho một vòng chân (bốn ô).
const ANT_STRIDE := 52.0
const BAR_Y := 667.0

static var _cache := {}


static func tex(file: String) -> Texture2D:
	if not _cache.has(file):
		_cache[file] = load("res://art/siege/" + file)
	return _cache[file]


static func unit_name(k: int) -> String:
	return Lang.t(["td_k0", "duel_n1", "duel_n3", "td_k3", "td_k4", "td_k5"][k])


static func draw(ci: CanvasItem, font: Font, s: SiegeSim, hits: Array, xform: Transform2D) -> void:
	DuelView.begin(xform)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	ci.draw_texture_rect(tex("fort.webp"), Rect2(0, 0, W, H), false)
	if s.focus >= 0 and s.slots[s.focus] != null:
		var r := s.range_of(s.slots[s.focus])
		var c := SiegeSim.SPOTS[s.focus]
		DuelView._ellipse(ci, c.x, c.y, r, r, Color("36ecca25"), Color("f9fff5cc"))
	if s.phase == "plan":
		_route(ci, s)
	for i in SiegeSim.SPOTS.size():
		_pad(ci, font, s, i)
	# Con ở thấp hơn vẽ sau để đè lên con phía trên.
	var ants := s.army.duplicate()
	ants.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a["pos"] as Vector2).y < (b["pos"] as Vector2).y)
	for v in ants:
		_ant(ci, v)
	for z in s.fx:
		var col := FX_COLORS[z["k"]]
		col.a = minf(1.0, float(z["t"]) * 6.0)
		ci.draw_line(z["from"], z["to"], col, 3.0, true)
		DuelView._burst(ci, z["to"], 48.0 if int(z["k"]) == 6 else 16.0, col, 8)
	_hud(ci, font, s, hits)
	_bar(ci, font, s, hits)
	if not s.playing():
		_overlay(ci, font, s, hits)
	elif s.wave == 0 and s.time < 0.6:
		ci.draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 1.0 - s.time / 0.6))


## Mũi tên chỉ đường kiến đi, hiện lúc đang sửa soạn.
static func _route(ci: CanvasItem, s: SiegeSim) -> void:
	var total := s.length()
	var i := 0.0
	while i < total:
		var d := fposmod(i + s.time * 43.0, total)
		var a: Vector2 = s.at(d)[0]
		var b: Vector2 = s.at(d + 3.0)[0]
		DuelView._set_local(ci, Transform2D((b - a).angle(), a))
		ci.draw_polyline(PackedVector2Array([Vector2(-6, -7), Vector2(4, 0), Vector2(-6, 7)]), Color("a3531fb3"), 4.0, true)
		i += 137.0
	DuelView._set_local(ci, Transform2D.IDENTITY)


## Hình một quân, chân tại (x, y), rộng w; frame là khung đánh (đồng minh).
static func _figure(ci: CanvasItem, k: int, x: float, y: float, w: float, frame: int, dir: int) -> void:
	# Ảnh Dế Chũi và Xén Tóc vẽ quay sang trái nên lật thêm một lần.
	var flip := float(dir) * (-1.0 if k == 1 or k == 2 else 1.0)
	DuelView._set_local(ci, Transform2D(0.0, Vector2(flip, 1.0), 0.0, Vector2(x, y)))
	if k == 0:
		ci.draw_texture_rect_region(VillageView.tex("hero/punch_right.webp"), Rect2(-w * 0.5, -w * 0.96, w, w), Rect2(320.0 * (frame % 3), 320.0 * (frame / 3), 320, 320))
	elif k < 3:
		var d := w * 1.23
		ci.draw_texture_rect_region(VillageView.tex_duel("anim%d.webp" % (1 if k == 1 else 3)), Rect2(-d * 0.5, -d * 0.91, d, d), Rect2(480.0 * (frame % 4), 480.0 * (frame >> 2), 480, 480))
	else:
		var a := tex(PLANTS[k - 3])
		var pw := w * 0.92
		var h := pw * a.get_height() / float(a.get_width())
		# Vẽ hai lần như kit cho nét đậm.
		for n in 2:
			ci.draw_texture_rect(a, Rect2(-pw * 0.5, -h, pw, h), false)
	DuelView._set_local(ci, Transform2D.IDENTITY)


static func _pad(ci: CanvasItem, font: Font, s: SiegeSim, i: int) -> void:
	var c := SiegeSim.SPOTS[i]
	var u: Variant = s.slots[i]
	if u == null:
		DuelView._ellipse(ci, c.x, c.y, 33, 20, Color("344e2fbb"), Color("ffef9e") if s.card >= 0 else Color("fce9a799"))
		ci.draw_rect(Rect2(c.x - 9.0, c.y - 2.5, 18, 4), DuelView.IVORY)
		ci.draw_rect(Rect2(c.x - 2.0, c.y - 9.5, 4, 18), DuelView.IVORY)
		return
	DuelView._ellipse(ci, c.x, c.y, 37, 14, Color("49342066"), DuelView.IVORY if s.focus == i else DuelView.GOLD)
	var k: int = u["k"]
	var frame := (3 if k == 0 else 6) if s.time - float(u["fired"]) < 0.24 else 0
	_figure(ci, k, c.x, c.y, 80.0 + 3.0 * int(u["lv"]), frame, u["dir"])
	if int(u["lv"]) > 1:
		DuelView._ellipse(ci, c.x + 29.0, c.y - 5.0, 12, 12, DuelView.NAVY, DuelView.GOLD)
		DuelView._text(ci, font, str(u["lv"]), c.x + 29.0, c.y - 5.0, 15)


static func _ant(ci: CanvasItem, v: Dictionary) -> void:
	var k: int = v["k"]
	var w := ANT_W[k]
	var h := w * ANT_H[k]
	var p: Vector2 = v["pos"]
	DuelView._ellipse(ci, p.x, p.y, w * 0.4, 7, Color("28191166"))
	var id := MARCH[k]
	var pos := Clip.pos_phase(id, float(v["d"]) / ANT_STRIDE)
	DuelView._set_local(ci, Transform2D(0.0, Vector2(int(v["dir"]), 1.0), 0.0, p))
	Clip.draw_pos(ci, tex(id + ".png"), id, pos, Vector2.ZERO, ANT_SCALE[k], false, Color(1.6, 1.5, 1.1) if float(v["hit"]) > 0.0 else Color.WHITE)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	DuelView._bar(ci, p.x - w * 0.43, p.y - h - 6.0, w * 0.86, 6, float(v["hp"]) / float(v["max"]), Color("63deff") if float(v["slow"]) > 0.0 else Color("ff6240"))


## Một nút chữ nhật; `on` là nút đang bấm được và nên bấm.
static func _button(ci: CanvasItem, font: Font, hits: Array, id: String, label: String, x: float, y: float, w: float, h: float = 49.0, hot: bool = false, size: int = 19) -> void:
	DuelView._rect(ci, x, y, w, h, 15, Color("9e391e") if hot else DuelView.NAVY, DuelView.GOLD)
	DuelView._text(ci, font, label, x, y, size)
	hits.append({"id": id, "rect": Rect2(x - w * 0.5, y - h * 0.5 - 6.0, w, h + 12.0)})


## Nút tròn viền vàng cho chức năng bộ kit chưa có hình (trợ giúp, tốc độ).
static func _round(ci: CanvasItem, font: Font, hits: Array, id: String, label: String, x: float, hot: bool) -> void:
	DuelView._ellipse(ci, x, 38, 30, 30, Color("9e391e") if hot else DuelView.NAVY, DuelView.GOLD, 3.0)
	DuelView._text(ci, font, label, x, 38, 22)
	hits.append({"id": id, "rect": Rect2(x - 34.0, 4, 68, 68)})


static func _hud(ci: CanvasItem, font: Font, s: SiegeSim, hits: Array) -> void:
	DuelView._rect(ci, 174, 38, 312, 55, 18)
	DuelView._text(ci, font, Lang.tf("td_gate", [s.hp]), 99, 38, 22)
	DuelView._text(ci, font, Lang.tf("td_cash", [s.cash]), 249, 38, 22, DuelView.GOLD)
	DuelView._rect(ci, 642, 36, 332, 51, 20)
	DuelView._text(ci, font, Lang.tf("td_wave", [maxi(1, mini(5, s.wave + (1 if s.phase == "plan" else 0)))]), 642, 36, 20, DuelView.GOLD)
	_round(ci, font, hits, "help", "?", 1046, false)
	VillageView.kit_button(ci, "pause", Vector2(1130, 38), 100.0)
	hits.append({"id": "pause", "rect": Rect2(1096, 4, 68, 68)})
	_round(ci, font, hits, "speed", "×%d" % s.speed, 1214, s.speed > 1)


## Thanh dưới: sáu thẻ quân, rồi Bão lá và Gọi đợt (hoặc Nâng cấp và Đổi chỗ / Bán).
static func _bar(ci: CanvasItem, font: Font, s: SiegeSim, hits: Array) -> void:
	for i in SiegeSim.SPOTS.size():
		var c := SiegeSim.SPOTS[i]
		var up := 35.0 if s.slots[i] == null else 78.0
		hits.append({"id": "spot%d" % i, "rect": Rect2(c.x - 49.0, c.y - up, 98, up + 31.0)})
	DuelView._rect(ci, 640, 671, 1300, 118, 0, Color("0a232bf7"), DuelView.GOLD)
	for i in 6:
		var x := 78.0 + 146.0 * i
		var on := i == s.card
		DuelView._rect(ci, x, BAR_Y, 137, 91, 13, Color("236757") if on else Color("133640"), DuelView.IVORY if on else Color("977f49"), 3 if on else 1)
		_figure(ci, i, x - 35.0, 676.0, 52.0, 0, 1)
		DuelView._text(ci, font, unit_name(i), x, 697, 18)
		var tag := Lang.t("td_move") if i < 3 else (Lang.tf("td_price", [s.price(i)]) if s.price(i) > 0 else Lang.t("td_free"))
		DuelView._text(ci, font, tag, x + 24.0, 648, 15, DuelView.MINT if i < 3 or s.price(i) == 0 else DuelView.GOLD)
		hits.append({"id": "card%d" % i, "rect": Rect2(x - 73.0, 613, 146, 107)})
	var u: Variant = s.slots[s.focus] if s.focus >= 0 else null
	if u != null:
		var maxed := int(u["lv"]) >= SiegeSim.MAX_LEVEL
		_button(ci, font, hits, "up", Lang.t("td_max") if maxed else Lang.tf("td_up", [SiegeSim.upgrade_cost(u)]), 966, BAR_Y, 160, 68, not maxed)
		_button(ci, font, hits, "alt", Lang.t("td_move") if int(u["k"]) < 3 else Lang.tf("td_sell", [SiegeSim.sell_value(u)]), 1158, BAR_Y, 180, 68)
	else:
		var run := s.phase == "fight"
		var waiting := Lang.tf("td_storm_wait", [ceili(s.storm_wait)])
		_button(ci, font, hits, "storm", waiting if s.storm_wait > 0.0 else Lang.t("td_storm"), 959, BAR_Y, 140, 74, run and s.storm_wait <= 0.0, 21)
		_button(ci, font, hits, "wave", Lang.tf("td_left", [s.left()]) if run else Lang.tf("td_call", [mini(5, s.wave + 1)]), 1152, BAR_Y, 192, 74, not run, 22)
	if s.msg_time > 0.0 or u != null or s.card >= 0:
		var k: int = u["k"] if u != null else s.card
		var label := ""
		if s.msg_time > 0.0:
			label = Lang.tf(s.msg, [s.msg_arg]) if s.msg == "td_cleared" else Lang.t(s.msg)
		elif u != null:
			label = Lang.tf("td_sel_lv", [unit_name(k), Lang.t("td_r%d" % k), u["lv"]])
		else:
			label = Lang.tf("td_sel", [unit_name(k), Lang.t("td_r%d" % k)])
		DuelView._rect(ci, 609, 584, 516, 42, 20, Color("0d292ef2"))
		DuelView._text(ci, font, label, 609, 584, 19)


static func _overlay(ci: CanvasItem, font: Font, s: SiegeSim, hits: Array) -> void:
	var win := s.phase == "win"
	var fail := s.phase == "loss"
	var help := s.phase == "help"
	hits.clear()
	ci.draw_rect(Rect2(0, 0, W, H), Color("061b28aa"))
	Kit.panel(ci, Rect2(640 - 442, 355 - 248, 884, 496), "reward" if win else ("defeat" if fail else "inventory"))
	Kit.on_gold = win
	_overlay_body(ci, font, s, hits, win, fail, help)
	Kit.on_gold = false


static func _overlay_body(ci: CanvasItem, font: Font, s: SiegeSim, hits: Array, win: bool, fail: bool, help: bool) -> void:
	var title := "td_win" if win else ("td_loss" if fail else ("td_help_title" if help else "duel_pause"))
	DuelView._text(ci, font, Lang.t(title), 640, 165, 39, DuelView.GOLD)
	if win or fail:
		if win:
			ci.draw_texture_rect(VillageView.tex_duel("i3.webp"), Rect2(585, 208, 110, 110), false)
		else:
			var a := tex("chief.png")
			var h := 127.0 * a.get_height() / float(a.get_width())
			ci.draw_texture_rect(a, Rect2(576.5, 320.0 - h, 127, h), false)
		DuelView._text(ci, font, Lang.t("td_win_line" if win else "td_loss_line"), 640, 354, 22)
		DuelView._text(ci, font, Lang.tf("td_stats", [s.kills, s.hp]), 640, 402, 21, DuelView.MINT)
		if win:
			DuelView._text(ci, font, Lang.t("td_end"), 640, 450, 24, DuelView.GOLD)
			if s.first_win:
				DuelView._text(ci, font, Lang.t("td_xp"), 640, 486, 19, DuelView.MINT)
		if win:
			DuelView._btn(ci, font, hits, "leave", Lang.t("road_back"), 392, 545, 220)
			DuelView._btn(ci, font, hits, "again", Lang.t("td_again"), 640, 545, 220)
			DuelView._btn(ci, font, hits, "ending", Lang.t("td_next"), 888, 545, 220, true)
			return
		DuelView._btn(ci, font, hits, "leave", Lang.t("road_back"), 500, 545, 240)
		DuelView._btn(ci, font, hits, "again", Lang.t("td_again"), 780, 545, 240, true)
		return
	for i in 6:
		DuelView._text(ci, font, Lang.t("td_h%d" % (i + 1)), 640, 235 + i * 43, 20, DuelView.GOLD if i == 3 else DuelView.IVORY)
	if help:
		DuelView._btn(ci, font, hits, "resume", Lang.t("duel_resume"), 640, 541, 260, true)
		return
	DuelView._btn(ci, font, hits, "leave", Lang.t("road_back"), 392, 541, 220)
	DuelView._btn(ci, font, hits, "again", Lang.t("td_again"), 640, 541, 220)
	DuelView._btn(ci, font, hits, "resume", Lang.t("duel_resume"), 888, 541, 220, true)
