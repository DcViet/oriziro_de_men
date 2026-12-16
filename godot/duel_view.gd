class_name DuelView
## Vẽ màn Dế Mèn giao đấu theo bản mẫu của họa sĩ (hệ 1280 x 720): chọn đối thủ, trận đấu với thanh
## máu, năng lượng, ba chiêu, và bảng kết quả. Đối thủ là bảng 4 x 3 ô 480 (art/duel/anim0..3).

const W := 1280.0
const H := 720.0
const INK := Color("222339")
const CREAM := Color("fff1ca")
const GOLDTXT := Color("ebba63")
const RED := Color("9a3a24")
const NAVY := Color("202335f5")
const CELL := 480.0
const RIVAL_D := 394.0
const HERO_W := 316.0


static func _c(cx: float, cy: float, w: float, h: float) -> Rect2:
	return Rect2(cx - w * 0.5, cy - h * 0.5, w, h)


static func _t(ci: CanvasItem, font: Font, s: String, x: float, y: float, size: int, col: Color = CREAM) -> void:
	VillageView._text(ci, font, s, Vector2(x, y), size, col)


static func _bar(ci: CanvasItem, cx: float, cy: float, w: float, frac: float, col: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("542e22")
	sb.border_color = VillageView.GOLD
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	ci.draw_style_box(sb, _c(cx, cy, w, 20.0))
	if frac > 0.0:
		var f := StyleBoxFlat.new()
		f.bg_color = col
		f.set_corner_radius_all(7)
		ci.draw_style_box(f, Rect2(cx - w * 0.5 + 3.0, cy - 7.5, maxf(14.0, (w - 6.0) * clampf(frac, 0.0, 1.0)), 15.0))


static func _button(ci: CanvasItem, font: Font, hits: Array, id: String, label: String, cx: float, cy: float, w: float, fill: Color = NAVY) -> void:
	VillageView._box(ci, _c(cx, cy, w, 74.0), 35, fill)
	_t(ci, font, label, cx, cy, 26)
	hits.append({"rect": _c(cx, cy, w, 78.0), "id": id})


static func _circle(ci: CanvasItem, hits: Array, held: Dictionary, id: String, cx: float, cy: float, w: float) -> void:
	VillageView._button(ci, hits, held, id, Vector2(cx, cy), w)


static func _rival(ci: CanvasItem, i: int, f: int, x: float, y: float, d: float) -> void:
	var tx := VillageView.tex_duel("anim%d.webp" % i)
	ci.draw_texture_rect_region(tx, Rect2(x - d * 0.5, y - d * 438.0 / 480.0, d, d), Rect2(CELL * float(f % 4), CELL * float(f / 4), CELL, CELL))


static func _hero(ci: CanvasItem, sheet: String, f: int, x: float, y: float, w: float, lift: float = 0.0) -> void:
	VillageView.hero_at(ci, sheet, f, x, y - lift, true, y, w)


## Vẽ theo trang hiện tại; `hits` nhận {rect, id}.
static func draw(ci: CanvasItem, font: Font, d: DuelSim, held: Dictionary, hits: Array) -> void:
	ci.draw_texture_rect(VillageView.tex("bg/meadow.webp"), Rect2(0, 0, W, H), false)
	match d.page:
		"pick":
			_pick(ci, font, d, hits)
		"fight":
			_fight(ci, font, d, held, hits)
		"result":
			_result(ci, font, d, hits)
	if d.t < d.msg_until:
		VillageView._box(ci, _c(640, 155, 680, 55), 27, NAVY)
		_t(ci, font, Lang.t(d.msg), 640, 155, 23)


static func _pick(ci: CanvasItem, font: Font, d: DuelSim, hits: Array) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.106, 0.07, 0.12, 0.54))
	_t(ci, font, Lang.t("duel_title"), 640, 54, 40)
	_t(ci, font, Lang.tf("duel_you", [d.level, d.my_power()]), 640, 110, 26)
	for i in 4:
		var x := 187.0 + float(i) * 302.0
		var a := d.sel == i
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("ffedc5") if a else Color("eddbb8")
		sb.border_color = Color("ffad29") if a else Color("a78152")
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(24)
		ci.draw_style_box(sb, _c(x, 338, 276, 386))
		_t(ci, font, Lang.t("duel_n%d" % i), x, 182, 29, INK)
		var pt := VillageView.tex_duel("r%d.webp" % i)
		ci.draw_texture_rect(pt, _c(x, 297, 188, 188.0 * float(pt.get_height()) / float(pt.get_width())), false)
		_t(ci, font, Lang.tf("duel_card", [DuelSim.LEVELS[i], DuelSim.POWER[i]]), x, 412, 21, INK)
		var ratio := float(DuelSim.POWER[i]) / float(d.my_power())
		var dk := "duel_vhard" if ratio > 1.55 else ("duel_hard" if ratio > 1.15 else ("duel_easy" if ratio < 0.9 else "duel_fair"))
		var col := RED if ratio > 1.15 else (Color("496332") if ratio < 0.9 else Color("305768"))
		var chip := StyleBoxFlat.new()
		chip.bg_color = col
		chip.set_corner_radius_all(20)
		ci.draw_style_box(chip, _c(x, 461, 214, 42))
		_t(ci, font, Lang.t(dk), x, 462, 22)
		if d.won[i]:
			VillageView.ico(ci, "medal", Vector2(x + 100.0, 231.0), 52.0)
		hits.append({"rect": _c(x, 338, 276, 386), "id": "r%d" % i})
	var diff: int = int(DuelSim.POWER[d.sel]) - d.my_power()
	_t(ci, font, Lang.tf("duel_hint_hard", [diff]) if diff > 0 else Lang.t("duel_hint_lose"), 640, 568, 24, Color("ffdea1"))
	_button(ci, font, hits, "home", Lang.t("duel_back"), 156, 650, 234)
	VillageView._box(ci, _c(1114, 58, 230, 61), 30, NAVY)
	_t(ci, font, Lang.t("duel_practice"), 1114, 58, 24)
	hits.append({"rect": _c(1114, 58, 230, 65), "id": "practice"})
	VillageView.ico(ci, "grass", Vector2(373, 648), 60.0)
	_t(ci, font, "+%d" % DuelSim.LOOT[d.sel][0], 442, 650, 26)
	VillageView.ico(ci, "drop", Vector2(527, 648), 56.0)
	_t(ci, font, "+%d" % DuelSim.LOOT[d.sel][1], 591, 650, 26)
	VillageView.ico(ci, "medal", Vector2(687, 648), 56.0)
	_t(ci, font, Lang.t("duel_have") if d.won[d.sel] else Lang.t("duel_first"), 792, 650, 22)
	_button(ci, font, hits, "fight", Lang.t("duel_fight"), 1070, 650, 325, RED)


static func _fight(ci: CanvasItem, font: Font, d: DuelSim, held: Dictionary, hits: Array) -> void:
	if d.sp == 2:
		ci.draw_rect(Rect2(0, 0, W, H), Color(0.106, 0.07, 0.12, 0.35 * sin(PI * d.age / 1680.0)))
	for i in 2:
		var x := 988.0 if i == 1 else 292.0
		VillageView._box(ci, _c(x, 64, 503, 94), 22, NAVY)
		if i == 1:
			_t(ci, font, "%s  ·  %d %s" % [Lang.t("duel_n%d" % d.sel), DuelSim.POWER[d.sel], Lang.t("duel_pow")], x, 47, 25)
			_bar(ci, x, 83, 430, float(d.ehp) / float(DuelSim.POWER[d.sel]), Color("e77445"))
		else:
			_t(ci, font, "%s  ·  %d %s" % [Lang.t("duel_me"), d.my_power(), Lang.t("duel_pow")], x, 47, 25)
			_bar(ci, x, 83, 430, float(d.hp) / float(d.my_power()), Color("94bb4b"))
	VillageView._box(ci, _c(640, 64, 142, 85), 30, NAVY)
	_t(ci, font, Lang.t("duel_trial") if d.practice else str(ceili(d.secs)), 640, 64, 28)
	var rp := d.rival_pose()
	_rival(ci, d.sel, int(rp[0]), d.enemy + float(rp[1]), DuelSim.FLOOR_Y + float(rp[2]), RIVAL_D)
	if d.sp >= 0:
		var sk := d.skill_pose()
		_fx(ci, d)
		_hero(ci, String(sk[0]), int(sk[1]), d.player, DuelSim.FLOOR_Y, HERO_W, float(sk[2]))
		VillageView._box(ci, _c(640, 149, 320, 51), 25, RED if d.sp == 2 else NAVY)
		_t(ci, font, Lang.t("duel_sk%d" % d.sp), 640, 149, 26)
	else:
		var hp_ := d.hero_pose(held)
		_hero(ci, String(hp_[0]), int(hp_[1]), d.player, DuelSim.FLOOR_Y, HERO_W)
	if not d.practice and d.next - d.t < DuelSim.WARN and d.ehp > 0:
		var wy := 164.0 if d.sp < 0 else 214.0
		VillageView._box(ci, _c(d.enemy, wy, 165, 47), 23, RED)
		_t(ci, font, Lang.t("duel_soon"), d.enemy, wy + 1.0, 21)
	if d.guarding(held):
		VillageView._box(ci, _c(d.player, 213, 135, 43), 21, Color("265c66"))
		_t(ci, font, Lang.t("duel_guarding"), d.player, 214, 19)
	if d.practice:
		VillageView._box(ci, _c(156, 149, 232, 51), 25, NAVY)
		_t(ci, font, Lang.t("duel_enter"), 156, 149, 23)
		hits.append({"rect": _c(156, 149, 236, 66), "id": "leave"})
		VillageView._box(ci, _c(1110, 153, 229, 61), 30, NAVY)
		_t(ci, font, Lang.t("duel_swap"), 1110, 153, 24)
		hits.append({"rect": _c(1110, 153, 233, 65), "id": "swap"})
	else:
		_bar(ci, 191, 137, 220, float(d.energy) / 100.0, Color("ffb039"))
		_t(ci, font, "%d%%" % d.energy, 343, 138, 20, INK)
	_circle(ci, hits, held, "left", 79, 630, 145)
	_circle(ci, hits, held, "right", 216, 630, 145)
	for i in 3:
		var x := 373.0 + float(i) * 151.0
		var ready := d.energy >= 100 if i == 2 else d.cd[i] <= 0.0
		var ic := VillageView.tex_duel("skill%d.png" % i)
		ci.draw_texture_rect(ic, _c(x, 604, 117, 117), false, Color(1, 1, 1, 1.0 if ready else 0.55))
		if not ready:
			VillageView._box(ci, _c(x, 604, 93, 44), 22, NAVY)
			_t(ci, font, "%d%%" % d.energy if i == 2 else "%ds" % ceili(d.cd[i]), x, 604, 22)
		VillageView._box(ci, _c(x, 681, 146, 39), 19, NAVY)
		_t(ci, font, "%s · %s" % [DuelSim.SKILLS[i]["key"], Lang.t("duel_sk%d" % i)], x, 682, 16)
		hits.append({"rect": _c(x, 617, 141, 170), "id": "s%d" % i})
	VillageView._box(ci, _c(862, 632, 165, 74), 35, Color("2b5160") if not held.get("guard", false) else Color("3d7a8c"))
	_t(ci, font, Lang.t("duel_guard"), 862, 632, 26)
	hits.append({"rect": _c(862, 632, 165, 78), "id": "guard"})
	_circle(ci, hits, held, "punch", 1027, 631, 144)
	_circle(ci, hits, held, "kick", 1180, 631, 154)


## Hiệu ứng chiêu đơn giản: vệt sáng quanh Dế Mèn và tia nổ ở các mốc trúng đòn.
static func _fx(ci: CanvasItem, d: DuelSim) -> void:
	var a: Dictionary = DuelSim.SKILLS[d.sp]
	var u := clampf(d.age / float(a["total"]), 0.0, 1.0)
	var tint: Color = [Color("69c73d"), Color("55e4ff"), Color("ff9124")][d.sp]
	var glow := sin(PI * u)
	ci.draw_circle(Vector2(d.player + 40.0, DuelSim.FLOOR_Y - 150.0), 110.0 * (0.6 + 0.4 * glow), Color(tint.r, tint.g, tint.b, 0.18 * glow))
	var hits_: Array = a["hits"]
	for i in hits_.size():
		var k := (d.age - float(hits_[i])) / 210.0
		if k < 0.0 or k >= 1.0:
			continue
		var c := Vector2(d.player + 138.0, DuelSim.FLOOR_Y - 239.0 + (60.0 if d.sp == 2 else 0.0))
		var r := (105.0 if d.sp == 2 and i == 2 else 76.0) * (1.0 + k * 0.54)
		_burst(ci, c, r, Color(tint.r, tint.g, tint.b, 1.0 - k))
		_burst(ci, c, r * 0.76, Color(1.0, 0.99, 0.89, 1.0 - k))


static func _burst(ci: CanvasItem, c: Vector2, r: float, col: Color, n: int = 12) -> void:
	var pts := PackedVector2Array()
	for i in n * 2:
		var ang := float(i) * PI / float(n)
		var dist := r * (0.26 if i % 2 == 1 else 1.0 - 0.37 * absf(sin(float(i) * 135.0)))
		pts.append(c + Vector2(cos(ang), sin(ang)) * dist)
	ci.draw_colored_polygon(pts, col)


static func _result(ci: CanvasItem, font: Font, d: DuelSim, hits: Array) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.106, 0.07, 0.12, 0.63))
	VillageView._box(ci, _c(640, 355, 806, 550), 36, NAVY)
	_t(ci, font, Lang.t("duel_r_" + d.summary), 640, 160, 43)
	var win := d.summary == "win"
	if not win:
		_rival(ci, d.sel, DuelSim.clip_frame("victory", d.t * 1000.0), 640, 380, 221)
	else:
		if bool(d.earn[2]):
			VillageView.ico(ci, "medal", Vector2(640, 294), 163.0)
		else:
			var pt := VillageView.tex_duel("r%d.webp" % d.sel)
			ci.draw_texture_rect(pt, _c(640, 294, 163, 163.0 * float(pt.get_height()) / float(pt.get_width())), false)
	for k in 2:
		var bx := 538.0 + 204.0 * float(k)
		VillageView._box(ci, _c(bx, 425, 134, 62), 31, NAVY)
		VillageView.ico(ci, "grass" if k == 0 else "drop", Vector2(bx - 34.0, 425), 48.0)
		_t(ci, font, "+%d" % int(d.earn[k]), bx + 21.0, 425, 26)
	var line := Lang.t("duel_r_stock")
	if win and bool(d.earn[2]):
		line = Lang.tf("duel_r_badge", [Lang.t("duel_n%d" % d.sel)])
	elif d.summary == "lose":
		line = Lang.t("duel_r_none")
	elif d.summary == "time":
		line = Lang.t("duel_r_timeout")
	_t(ci, font, line, 640, 501, 23)
	_button(ci, font, hits, "home", Lang.t("duel_back"), 468, 567, 265)
	_button(ci, font, hits, "pick", Lang.t("duel_retry"), 811, 567, 265, RED)
