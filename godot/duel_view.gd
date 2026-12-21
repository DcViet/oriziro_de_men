class_name DuelView
## Vẽ Võ đài Gốc Đa (hệ 1280 x 720), chuyển từ mã vẽ trong kit của họa sĩ (arena.js, skills.js):
## thanh máu hai bên, đồng hồ, cần điều khiển, nút đánh, đỡ, ba chiêu và các bảng chọn đối thủ,
## cách chơi, tạm dừng, kết quả.
##
## `hits` nhận {id, rect} cho nút chữ và {id, circle, r} cho nút tròn và cần điều khiển.

const W := 1280.0
const H := 720.0
const GOLD := Color("ecc173")
const IVORY := Color("fff4ce")
const NAVY := Color("10282f")
const MINT := Color("4aebca")
const RED := Color("ff7359")
const STICK := Vector2(149, 566)
## Cần điều khiển: chạm trong vòng STICK_GRAB quanh STICK thì cần đứng yên ở góc (kéo từ đó); chạm ở chỗ trống trong
## STICK_ZONE thì cần hiện ngay dưới ngón tay (cần nổi), khỏi phải mò đúng vòng tròn. Kéo xa hơn STICK_FOLLOW thì tâm cần
## trôi theo ngón, nên đổi hướng lúc nào cũng chỉ cần nhích ngón, không phải kéo ngược về giữa.
const STICK_GRAB := 126.0
const STICK_ZONE := Rect2(0, 170, 600, 550)
## Quãng kéo (điểm ảnh) ứng với mép vòng: knob chạy tới đây là hết vòng.
const STICK_REACH := 52.0
const STICK_FOLLOW := 84.0
## Cần kéo được một phần STICK_REACH / STICK_BOOST là đã đi hết tốc độ (đẩy nhẹ vẫn đi nhanh, không phải kéo hết cỡ).
const STICK_BOOST := 1.35
## Nút: tâm x, y, bán kính, tên, phím.
const CONTROLS := [
	[959, 613, 48, "s0", "Q"],
	[1024, 502, 48, "s1", "E"],
	[1143, 422, 52, "s2", "R"],
	[1157, 592, 76, "punch", "J"],
	[819, 633, 40, "guard", "K"],
]
const ICONS := {"s0": "skill0.png", "s1": "skill1.png", "s2": "skill2.png", "punch": "punch.png"}

static var _bold: FontVariation
## Phép biến đổi của màn (co vào giữa cửa sổ), để vẽ nhân vật theo tọa độ riêng rồi trả lại.
static var _screen := Transform2D.IDENTITY


static func _font(base: Font) -> Font:
	if _bold == null:
		_bold = FontVariation.new()
		_bold.base_font = base
		_bold.variation_embolden = 0.55
	return _bold


## Màn khác (Lối về Chợ Lá) gọi trước khi dùng lại nút và hiệu ứng chiêu ở đây.
static func begin(xform: Transform2D) -> void:
	_screen = xform


static func _set_local(ci: CanvasItem, local: Transform2D) -> void:
	ci.draw_set_transform_matrix(_screen * local)


# ---------------------------------------------------------------- hình cơ bản

static func _rect(ci: CanvasItem, x: float, y: float, w: float, h: float, r: int = 12, fill: Color = NAVY, line: Color = GOLD, lw: int = 2) -> void:
	# Hộp có viền là khung giao diện: dùng khung của họa sĩ (Kit). Hộp không viền (thanh, vạch) vẫn vẽ phẳng.
	if line.a > 0.0 and lw > 0 and fill.a > 0.0:
		Kit.frame(ci, Rect2(x - w * 0.5, y - h * 0.5, w, h), fill, minf(1.0, line.a))
		return
	Kit.light = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_corner_radius_all(r)
	if line.a > 0.0 and lw > 0:
		sb.border_color = line
		sb.set_border_width_all(lw)
	ci.draw_style_box(sb, Rect2(x - w * 0.5, y - h * 0.5, w, h))


static func _oval(x: float, y: float, rx: float, ry: float, n: int = 48) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / float(n)
		pts.append(Vector2(x + cos(a) * rx, y + sin(a) * ry))
	return pts


static func _ellipse(ci: CanvasItem, x: float, y: float, rx: float, ry: float, fill: Color, line: Color = Color.TRANSPARENT, lw: float = 2.0) -> void:
	var pts := _oval(x, y, rx, ry)
	if fill.a > 0.0:
		ci.draw_colored_polygon(pts, fill)
	if line.a > 0.0:
		pts.append(pts[0])
		ci.draw_polyline(pts, line, lw, true)


## align: -1 canh trái, 0 giữa, 1 canh phải.
static func _text(ci: CanvasItem, font: Font, s: String, x: float, y: float, size: int = 21, col: Color = IVORY, align: int = 0) -> void:
	var f := _font(font)
	col = Kit.ink(col)
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var left := x - w * 0.5
	if align < 0:
		left = x
	elif align > 0:
		left = x - w
	var base := y + (f.get_ascent(size) - f.get_descent(size)) * 0.5
	ci.draw_string(f, Vector2(left, base), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func _img(ci: CanvasItem, name: String, x: float, y: float, d: float) -> void:
	ci.draw_texture_rect(VillageView.tex_duel(name), Rect2(x - d * 0.5, y - d * 0.5, d, d), false)


static func _btn(ci: CanvasItem, font: Font, hits: Array, id: String, label: String, x: float, y: float, w: float, hot: bool = false) -> void:
	Kit.button(ci, Rect2(x - w * 0.5, y - 28.0, w, 56.0), hot)
	_text(ci, font, label, x, y - 1.0, 22, Kit.label_color(hot))
	Kit.on_button = false
	hits.append({"id": id, "rect": Rect2(x - w * 0.5, y - 33.0, w, 68.0)})


## Thanh ngang; x là mép trái, y là giữa thanh.
static func _bar(ci: CanvasItem, x: float, y: float, w: float, h: float, v: float, col: Color) -> void:
	_rect(ci, x + w * 0.5, y, w, h, 5, Color("07181e"), Color.TRANSPARENT)
	var k := clampf(v, 0.0, 1.0)
	if k > 0.0:
		_rect(ci, x + w * k * 0.5, y, w * k, h, 4, col, Color.TRANSPARENT)
		_rect(ci, x + w * k * 0.5, y - h * 0.26, w * k, h * 0.25, 3, Color(1, 1, 1, 0.27), Color.TRANSPARENT)


## Vẽ một vùng của ảnh vào hình tròn (ảnh đại diện). `src` của ảnh được trải lên `dest`.
static func _disc(ci: CanvasItem, tx: Texture2D, src: Rect2, dest: Rect2, c: Vector2, r: float) -> void:
	var pts := _oval(c.x, c.y, r, r)
	var uvs := PackedVector2Array()
	for p in pts:
		uvs.append((src.position + (p - dest.position) / dest.size * src.size) / tx.get_size())
	ci.draw_colored_polygon(pts, Color.WHITE, uvs, tx)


static func _petal(ci: CanvasItem, x: float, y: float, a: float, r: float, col: Color) -> void:
	if r < 1.5:
		return
	var at := Transform2D(a, Vector2(r, r), 0.0, Vector2(x, y))
	var pts := PackedVector2Array()
	for i in 13:
		pts.append(at * _quad(Vector2(-1, 0), Vector2(0, -0.96), Vector2(1, 0), float(i) / 12.0))
	for i in range(1, 12):
		pts.append(at * _quad(Vector2(1, 0), Vector2(0.05, 0.72), Vector2(-1, 0), float(i) / 12.0))
	ci.draw_colored_polygon(pts, col)
	ci.draw_line(at * Vector2(-0.86, 0), at * Vector2(0.63, -0.06), Color(Color("fff2a1"), col.a), maxf(1.0, r * 0.075), true)


static func _quad(a: Vector2, b: Vector2, c: Vector2, u: float) -> Vector2:
	return a.lerp(b, u).lerp(b.lerp(c, u), u)


# ---------------------------------------------------------------- khung màn hình

## `xform` là phép biến đổi bên gọi đang dùng cho hệ 1280 x 720.
static func draw(ci: CanvasItem, font: Font, d: DuelSim, held: Dictionary, hits: Array, xform: Transform2D) -> void:
	_screen = xform
	_set_local(ci, Transform2D.IDENTITY)
	ci.draw_texture_rect(VillageView.tex_duel("arena.webp"), Rect2(0, 0, W, H), false)
	var dark := Color("001e27bb")
	var clear := Color(dark, 0.0)
	ci.draw_polygon(PackedVector2Array([Vector2(0, 530), Vector2(W, 530), Vector2(W, H), Vector2(0, H)]),
		PackedColorArray([clear, clear, dark, dark]))
	if not d.zone.is_empty():
		var z: Vector2 = d.zone["pos"]
		var zr: float = d.zone["r"]
		_ellipse(ci, z.x, z.y, zr, zr / 1.45, Color("fc341941"), Color("ef3c12"), 4.0)
	if d.action >= 0:
		var reach: float = DuelSim.SKILLS[d.action]["range"]
		_ellipse(ci, d.pos.x, d.pos.y, reach, reach / 1.45, Color("2beed014"), Color("21887388"))
	if d.pos.y <= d.foe.y:
		_hero(ci, d)
		_foe(ci, d)
	else:
		_foe(ci, d)
		_hero(ci, d)
	for f in d.fx:
		var age: float = d.t - float(f["t"])
		var at: Vector2 = f["pos"]
		if age < 0.15:
			_burst(ci, at, 56.0, Color("fffbab"))
		var col := GOLD if bool(f["foe"]) else RED
		_rect(ci, at.x, at.y - 55.0 - age * 72.0, 64.0, 34.0, 14, NAVY, col)
		_text(ci, font, "-%d" % int(f["n"]), at.x, at.y - 55.0 - age * 72.0, 23, col)
	_top(ci, font, d, false)
	_top(ci, font, d, true)
	_rect(ci, 640, 46, 150, 69, 24, NAVY)
	var secs := ceili(d.clock)
	_text(ci, font, "%02d:%02d" % [secs / 60, secs % 60], 640, 47, 34)
	if d.page == "fight":
		_controls(ci, font, d.cd, d.charge, d.energy, held, hits)
		_fight_extras(ci, font, d, hits)
	elif d.page == "ready":
		_controls(ci, font, d.cd, d.charge, d.energy, held, hits)
		_ready(ci, font, hits)
		_cost_note(ci, font, d, 204.0, true)
		var c := HomeSim.duel_cost(d.sel)
		if int(d.have[0]) < int(c[0]) or int(d.have[1]) < int(c[1]):
			_recover(ci, font, d, hits, 424.0, 474.0)
	else:
		_panel(ci, font, d, hits)
		if d.page in ["help", "result"]:
			var low := d.page == "result" and not d.won_fight and bool(d.recover["can"])
			_cost_note(ci, font, d, 690.0 if low else (516.0 if d.page == "result" else 496.0), false)
	_lack_warn(ci, font, d)


## Chi phí trận sắp vào, đỏ khi kho không đủ.
static func _cost_note(ci: CanvasItem, font: Font, d: DuelSim, y: float, pill: bool) -> void:
	var c := HomeSim.duel_cost(d.sel)
	var short := int(d.have[0]) < int(c[0]) or int(d.have[1]) < int(c[1])
	if pill:
		_rect(ci, 640, y, 420, 38, 17, NAVY)
	# Trên bảng thưởng vàng (thắng) chữ phải là mực nâu.
	Kit.on_button = false
	if not pill:
		Kit.light = d.page == "result" and d.won_fight
	_text(ci, font, Lang.cost_text(c), 640, y, 19, Color("ff8c7a") if short else GOLD)


## Hồi sức sau khi thua: dòng nhắc rồi hai nút, xem quảng cáo (bản thử: bấm là nhận) hoặc chờ (đếm ngược, đủ giờ thì nhận).
static func _recover(ci: CanvasItem, font: Font, d: DuelSim, hits: Array, note_y: float, row_y: float) -> void:
	if not bool(d.recover["can"]):
		return
	Kit.on_button = false
	Kit.light = false
	_text(ci, font, Lang.tf("rec_note", [int(d.recover["goal"]), int(d.recover["cap"])]), 640, note_y, 19, GOLD)
	var left: float = float(d.recover["left"])
	var wait_label := Lang.tf("rec_wait", [_clock(HomeSim.RECOVER_WAIT)])
	if left > 0.0:
		wait_label = Lang.tf("rec_left", [_clock(left)])
	elif left == 0.0:
		wait_label = Lang.t("rec_claim")
	_btn(ci, font, hits, "ad", Lang.t("rec_ad"), 470, row_y, 330, true)
	_btn(ci, font, hits, "wait", wait_label, 820, row_y, 330, left == 0.0)


static func _clock(secs: float) -> String:
	var s := ceili(secs)
	return "%d:%02d" % [s / 60, s % 60]


## Báo thiếu cỏ, sương sau khi bấm vào trận mà kho không đủ.
static func _lack_warn(ci: CanvasItem, font: Font, d: DuelSim) -> void:
	if d.warn_left <= 0.0 or d.page == "fight":
		return
	var s := Lang.lack_text(d.warn, HomeSim.duel_cost(d.sel), int(d.have[0]), int(d.have[1]))
	var w := minf(1100.0, maxf(420.0, _font(font).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 48.0))
	_rect(ci, 640, 332, w, 48, 20, Color("8f281c"))
	_text(ci, font, s, 640, 332, 20)


static func _fight_extras(ci: CanvasItem, font: Font, d: DuelSim, hits: Array) -> void:
	VillageView.kit_button(ci, "pause", Vector2(640, 118), 100.0)
	hits.append({"id": "pause", "circle": Vector2(640, 118), "r": 36.0})
	if not d.zone.is_empty() and float(d.zone["age"]) < DuelSim.WARN:
		var y := maxf(160.0, d.foe.y - 271.0)
		_rect(ci, d.foe.x, y, 183, 40, 15, Color("8f281c"))
		_text(ci, font, Lang.t("duel_mv%d" % d.sel), d.foe.x, y, 18)
	if d.msg_until > d.t:
		var s := Lang.t(d.msg)
		var w := maxf(316.0, _font(font).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 40.0)
		_rect(ci, 640, 527, w, 42)
		_text(ci, font, s, 640, 527, 19)


static func _ready(ci: CanvasItem, font: Font, hits: Array) -> void:
	_rect(ci, 640, 142, 349, 54, 26, NAVY)
	_text(ci, font, Lang.t("duel_arena"), 640, 143, 25, GOLD)
	_btn(ci, font, hits, "pick", Lang.t("duel_swap"), 435, 633, 193)
	_btn(ci, font, hits, "start", Lang.t("duel_fight"), 650, 633, 194, true)
	_btn(ci, font, hits, "help", Lang.t("duel_how"), 546, 555, 188)
	_btn(ci, font, hits, "home", Lang.t("duel_back"), 124, 160, 172)


## Thanh trạng thái một bên: tên và cấp, thanh máu (khung và phần màu của họa sĩ), nộ (hoặc nhịp ra đòn) và chân dung trong vòng khăn.
static func _top(ci: CanvasItem, font: Font, d: DuelSim, right: bool) -> void:
	var x := 752.0 if right else 109.0
	var col := RED if right else MINT
	var hx := 1199.0 if right else 81.0
	var life := d.ehp if right else d.hp
	var full := d.ehp_max if right else d.hp_max
	_rect(ci, x + 210.0, 61, 440, 94, 18, Color("0b252cee"))
	var who := Lang.t("duel_n%d" % d.sel) if right else Lang.t("duel_me")
	var lv: int = DuelSim.LEVELS[d.sel] if right else d.level
	_text(ci, font, "%s · %s" % [who, Lang.tf("h_level", [lv])], 1144.0 if right else 136.0, 33, 22, IVORY, 1 if right else -1)
	var bar := Rect2(824.0 if right else 136.0, 42, 320, 57)
	VillageView.res_bar(ci, bar, float(life) / float(full), "fills/fill_hp", "%d / %d" % [life, full], _font(font), "plates/health", 19)
	var second := clampf(1.0 - d.delay / 2.0, 0.0, 1.0) if right else float(d.charge) / 100.0
	_bar(ci, bar.position.x + 12.0, 103, 296, 6, second, Color("fca559") if right else Color("ffc338"))
	var tx: Texture2D
	var src: Rect2
	if right:
		tx = VillageView.tex_duel("r%d.webp" % d.sel)
		src = Rect2(90, 30, 274, 274)
	else:
		tx = ChaseView.tex("idle.png")
		src = VillageView.HEAD_SHOT
	VillageView._portrait(ci, "slots/portrait_blue" if right else "slots/portrait_red", Vector2(hx, 58), 112.0, tx, src)


static func _controls(ci: CanvasItem, font: Font, cd: Array, charge: int, energy: float, held: Dictionary, hits: Array) -> void:
	_stick(ci, held, hits)
	_buttons(ci, font, cd, charge, energy, held, hits)


## Cần điều khiển ở góc dưới bên trái.
static func _stick(ci: CanvasItem, held: Dictionary, hits: Array) -> void:
	var at: Vector2 = held.get("joy_at", STICK)
	_ellipse(ci, at.x, at.y, 100, 100, Color("0b2d32a8"), Color("ffe3a4cc"), 3.0)
	_ellipse(ci, at.x, at.y, 77, 77, Color("ffffff0d"), Color("fff4db78"))
	for a in 4:
		var rot := Transform2D(float(a) * PI * 0.5, at)
		ci.draw_colored_polygon(PackedVector2Array([rot * Vector2(0, -93), rot * Vector2(-8, -82), rot * Vector2(8, -82)]), IVORY)
	# Knob nằm đúng chỗ ngón tay (trong vòng), không phải theo tốc độ đã nhân.
	var knob: Vector2 = at + (held.get("knob", Vector2.ZERO) as Vector2) * 59.0
	_ellipse(ci, knob.x, knob.y, 41, 41, NAVY, GOLD, 3.0)
	_ellipse(ci, knob.x, knob.y, 34, 34, Color("24625f"), MINT)
	_petal(ci, knob.x, knob.y, -0.76, 24.0, Color("d7e88b"))
	# Vùng nền (cần nổi) đặt trước vòng góc để nút khác và vòng góc được ưu tiên.
	hits.append({"id": "joyzone", "rect": STICK_ZONE})
	hits.append({"id": "joy", "circle": STICK, "r": STICK_GRAB})


## Nút đánh, đỡ và ba chiêu.
static func _buttons(ci: CanvasItem, font: Font, cd: Array, charge: int, energy: float, held: Dictionary, hits: Array) -> void:
	for i in CONTROLS.size():
		var b: Array = CONTROLS[i]
		var x := float(b[0])
		var y := float(b[1])
		var r := float(b[2])
		var id := String(b[3])
		# Nút kiểu khối: đĩa xanh đen viền vàng, biểu tượng chiêu và đấm lớn bằng đĩa, đỡ là cái khiên vẽ nét.
		_ellipse(ci, x, y, r, r, Color("142528"), GOLD, 3.0)
		if id != "guard":
			_img(ci, ICONS[id], x, y, r * (2.25 if id == "punch" else 2.13))
		else:
			var shield := PackedVector2Array()
			for p in [Vector2(0, -23), Vector2(20, -15), Vector2(17, 8), Vector2(0, 25), Vector2(-17, 8), Vector2(-20, -15), Vector2(0, -23)]:
				shield.append(Vector2(x, y) + p)
			ci.draw_polyline(shield, IVORY, 4.0, true)
			_petal(ci, x, y, -1.25, 14.0, MINT)
		if id == "guard":
			_bar(ci, x - 29.0, y + 51.0, 58, 6, energy / 100.0, MINT)
		var locked: bool = (i == 2 and charge < 100) or (i < 3 and float(cd[i]) > 0.0)
		if locked:
			_ellipse(ci, x, y, r - 2.0, r - 2.0, Color("071422b8"))
			_text(ci, font, "%d%%" % charge if i == 2 else "%.1f" % float(cd[i]), x, y, 24)
		elif i == 2:
			_ellipse(ci, x, y, r + 4.0, r + 4.0, Color.TRANSPARENT, Color("ffda46"), 5.0)
		if bool(held.get(id, false)):
			_ellipse(ci, x, y, r, r, Color(1, 1, 1, 0.16), Color.WHITE, 3.0)
		_ellipse(ci, x + r * 0.67, y + r * 0.72, 15, 15, NAVY, GOLD)
		_text(ci, font, String(b[4]), x + r * 0.67, y + r * 0.72, 16)
		hits.append({"id": id, "circle": Vector2(x, y), "r": r + 8.0})


# ---------------------------------------------------------------- hai đấu thủ

## Trong trận đấu cả hai cao khoảng 220: Dế Mèn ô 320 vẽ 238 (cao 295 nên được 219), đối thủ ô 480 vẽ 318 (cao khoảng 332 nên được 220).
const FIGHT_HERO_W := 238.0
const FIGHT_FOE_W := 318.0


static func _foe(ci: CanvasItem, d: DuelSim) -> void:
	var u := d.foe
	_ellipse(ci, u.x, u.y, 79, 23, Color("31192244"), RED, 3.0)
	var f := d.foe_frame()
	_set_local(ci, Transform2D(0.0, Vector2(-1.0 if d.flipped() else 1.0, 1.0), 0.0, u))
	var fw := FIGHT_FOE_W
	ci.draw_texture_rect_region(VillageView.tex_duel("anim%d.webp" % d.sel), Rect2(-fw * 0.5, -fw * 438.0 / 480.0, fw, fw), Rect2(480.0 * float(f % 4), 480.0 * float(f / 4), 480, 480))
	_set_local(ci, Transform2D.IDENTITY)
	if d.shield > 0.0:
		_ellipse(ci, u.x, u.y - 100.0, 91, 111, Color("5addff35"), Color("c3ffff"), 4.0)


static func _hero(ci: CanvasItem, d: DuelSim) -> void:
	var u := d.pos
	_ellipse(ci, u.x, u.y, 79, 23, Color("31192244"), MINT, 3.0)
	var base := Transform2D(0.0, Vector2(-1.0 if d.flipped() else 1.0, 1.0), 0.0, u)
	if d.action >= 0 and d.action < 3:
		_set_local(ci, base * Transform2D(0.0, Vector2(0.74, 0.74) * FIGHT_HERO_W / 230.0, 0.0, Vector2.ZERO))
		_skill(ci, d.action, d.action_ms)
	else:
		_set_local(ci, base)
		var p := d.hero_pose()
		var f := int(p[1])
		var hw := FIGHT_HERO_W
		ci.draw_texture_rect_region(VillageView.tex("hero/%s.webp" % p[0]), Rect2(-hw * 0.5, -hw * 221.0 / 230.0 + 2.0 * sin(d.t * 4.0), hw, hw), Rect2(320.0 * float(f % 3), 320.0 * float(f / 3), 320, 320))
	_set_local(ci, Transform2D.IDENTITY)
	if d.guard:
		_ellipse(ci, u.x, u.y - 100.0, 91, 111, Color("5addff35"), Color("c3ffff"), 4.0)


# ---------------------------------------------------------------- hiệu ứng chiêu

static func _burst(ci: CanvasItem, c: Vector2, r: float, col: Color, n: int = 12) -> void:
	if r < 1.5:
		return
	var pts := PackedVector2Array()
	for i in n * 2:
		var a := float(i) * PI / float(n)
		var dist := r * (0.26 if i % 2 == 1 else 1.0 - 0.37 * absf(sin(float(i) * 135.0)))
		pts.append(c + Vector2(cos(a), sin(a)) * dist)
	ci.draw_colored_polygon(pts, col)


## Dải lụa thon hai đầu chạy theo đường cong fn(0..1).
static func _ribbon(ci: CanvasItem, fn: Callable, w: float, col: Color, n: int = 32) -> void:
	if w < 0.8:
		return
	var up := PackedVector2Array()
	var down := PackedVector2Array()
	for i in n + 1:
		var f := float(i) / float(n)
		var a: Vector2 = fn.call(f)
		var b: Vector2 = fn.call(f + 0.002)
		var side := (b - a).orthogonal().normalized() * w * pow(maxf(0.0, sin(f * PI)), 0.8)
		up.append(a - side)
		down.append(a + side)
	for i in n:
		var quad := PackedVector2Array([up[i], up[i + 1], down[i + 1], down[i]])
		if not Geometry2D.triangulate_polygon(quad).is_empty():
			ci.draw_colored_polygon(quad, col)


## Chiêu Q, E, R: dáng Dế Mèn cùng gió lá, sóng nước, bão lá vàng (theo skills.js của kit).
## Vẽ trong tọa độ riêng của Dế Mèn (gốc ở chân, quay mặt sang phải).
static func _skill(ci: CanvasItem, id: int, ms: float) -> void:
	var sk: Dictionary = DuelSim.SKILLS[id]
	var u := clampf(ms / float(sk["total"]), 0.0, 0.99999)
	var pose := DuelSim.pose_of(id, ms)
	var f := int(pose[1])
	var lift := float(pose[2])
	var s := sin(PI * u)
	if id == 0:
		var a := maxf(0.0, sin(PI * (u - 0.15) / 0.72))
		for i in 6:
			var gust := func(q: float) -> Vector2:
				return Vector2(-188.0 + q * 292.0, -34.0 - i * 32.0 + 17.0 * sin(4.0 * q + u * 8.0 + i * 0.45) - 32.0 * q)
			_ribbon(ci, gust, a * (6.0 if i % 2 == 1 else 11.0), Color("ffffc5") if i % 2 == 1 else Color("379858"))
		for i in 13:
			var b := fmod(u * 1.5 + i * 0.618, 1.0)
			_petal(ci, 52.0 - b * 230.0, -23.0 - i * 16.0 + 19.0 * sin(i + u * 8.0), i + u * 9.0, a * 13.0, Color("adce33") if i % 2 == 1 else Color("529a4c"))
	if id == 2:
		var a := maxf(0.0, sin(PI * (u - 0.08) / 0.9))
		for i in 6:
			ci.draw_circle(Vector2(32, -149), 176.0 * (1.0 - i / 6.0), Color(1.0, 0.75, 0.15, 0.075 * a))
		for l in 4:
			var twist := func(q: float) -> Vector2:
				var z := q * 4.8 + u * 19.0 + l * 1.7
				return Vector2(30.0 + (120.0 + l * 15.0) * a * cos(z), -24.0 - l * 68.0 - q * 82.0 + 29.0 * sin(z))
			_ribbon(ci, twist, a * 12.0, Color("ff9c16") if l % 2 == 1 else Color("fff4a1"), 44)
	ci.draw_texture_rect_region(VillageView.tex("hero/%s.webp" % pose[0]), Rect2(-158, -303.66 - lift, 316, 316), Rect2(320.0 * float(f % 3), 320.0 * float(f / 3), 320, 320))
	if id == 1 and u > 0.20 and u < 0.87:
		var a := (u - 0.2) / 0.67
		var amp := sin(a * PI)
		var widths := [26.0, 13.0, 9.0, 5.0]
		var waves := [Color("127587"), Color("5de6de"), Color("fcffec"), Color("0fa7bd")]
		for i in 4:
			var wave := func(q: float) -> Vector2:
				var z := 2.05 - a * 2.45 - q * (1.3 + amp) + i * 0.12
				return Vector2(59.0 + (142.0 - i * 11.0) * cos(z), -184.0 + (181.0 - i * 9.0) * sin(z))
			_ribbon(ci, wave, amp * float(widths[i]), waves[i])
		for i in 19:
			var z := 2.3 - a * 3.0 - i * 0.105
			var drop := Vector2(61.0 + (148.0 + i % 4 * 14) * cos(z), -185.0 + (177.0 + i % 3 * 14) * sin(z))
			if amp > 0.05:
				ci.draw_circle(drop, amp * (3 + i % 5), Color("47cbdc") if i % 2 == 1 else Color("ffffdc"))
	if id == 2:
		var leaves := [Color("f68926"), Color("f2bf24"), Color("fff093")]
		for i in 32:
			var z := i * 2.4 + u * 17.0
			var r := (123.0 + i % 6 * 14) * s
			_petal(ci, 33.0 + cos(z) * r, -34.0 - fmod(i * 51.0 + u * 423.0, 320.0) + 28.0 * sin(z), z * 1.6, (6 + i % 8) * s, leaves[i % 3])
		for i in 3:
			var ring := func(q: float) -> Vector2:
				var z := q * 3.3 + u * 15.0 + i * 2.1
				return Vector2(44.0 + (110.0 + i * 20.0) * s * cos(z), -22.0 - i * 39.0 - q * 75.0 + 18.0 * sin(z))
			_ribbon(ci, ring, s * 7.0, Color("ff9821") if i == 1 else Color("fff498"))
	var tints := [Color("69c73d"), Color("55e4ff"), Color("ff9124")]
	var marks: Array = sk["hits"]
	for i in marks.size():
		var k := (ms - float(marks[i])) / 210.0
		if k < 0.0 or k >= 1.0:
			continue
		var big := id == 2 and i == 2
		var at := Vector2(119.0 if big else (145.0 if id == 1 else 138.0), -53.0 if big else (-202.0 if id == 0 else -239.0))
		var r := (105.0 if big else 76.0) * (1.0 + k * 0.54)
		var fade := 1.0 - k
		var tint: Color = tints[id]
		_burst(ci, at, r, Color(tint, fade))
		_burst(ci, at, r * 0.76, Color(Color("fffde2"), fade), 8)
		for j in 10:
			var z := j * TAU / 10.0
			_burst(ci, at + Vector2(cos(z) * r * 0.99, sin(z) * r * 0.86), 9.0, Color(Color("fffaba"), fade), 4)


# ---------------------------------------------------------------- bảng

static func _panel(ci: CanvasItem, font: Font, d: DuelSim, hits: Array) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color("09162485"))
	# Thắng: bảng thưởng vàng; thua: bảng đỏ; còn lại bảng xanh.
	var mood := "paper"
	if d.page == "result":
		mood = "reward" if d.won_fight else "defeat"
	Kit.panel(ci, Rect2(640 - 462, 360 - 258.5, 924, 517), mood)
	Kit.on_gold = mood == "reward"
	_panel_body(ci, font, d, hits)
	Kit.on_gold = false


static func _panel_body(ci: CanvasItem, font: Font, d: DuelSim, hits: Array) -> void:
	var title := "duel_how"
	match d.page:
		"pick":
			title = "duel_pick"
		"pause":
			title = "duel_pause"
		"result":
			title = d.result_key()
	_text(ci, font, Lang.t(title), 640, 165, 39, GOLD)
	match d.page:
		"pick":
			_pick(ci, font, d, hits)
		"result":
			_result(ci, font, d, hits)
		_:
			for i in 5:
				_text(ci, font, Lang.t("duel_h%d" % i), 640, 244.0 + i * 54.0, 21, GOLD if i == 2 else IVORY)
			_btn(ci, font, hits, "ready", Lang.t("duel_to_ring"), 483, 550, 214)
			if d.page == "pause":
				_btn(ci, font, hits, "resume", Lang.t("duel_resume"), 787, 550, 214, true)
			else:
				_btn(ci, font, hits, "start", Lang.t("duel_fight"), 787, 550, 214, true)


static func _pick(ci: CanvasItem, font: Font, d: DuelSim, hits: Array) -> void:
	for i in 4:
		var x := 325.0 + i * 210.0
		var on := d.sel == i
		_rect(ci, x, 372, 194, 296, 21, Color("226459") if on else Color("163842"), GOLD if on else Color("447070"))
		_img(ci, "r%d.webp" % i, x, 320, 162)
		_text(ci, font, Lang.t("duel_n%d" % i), x, 424, 24)
		_text(ci, font, Lang.tf("duel_card", [DuelSim.LEVELS[i], DuelSim.VITAL[i]]), x, 461, 17, GOLD)
		var dk := DuelSim.difficulty_of(i, d.level)
		_text(ci, font, Lang.t(dk), x, 485, 18, MINT if dk in ["duel_easy", "duel_fair"] else RED)
		var cc := HomeSim.duel_cost(i)
		_text(ci, font, Lang.tf("cost_short", [cc[0], cc[1]]), x, 506, 15, IVORY)
		if d.won[i]:
			VillageView.ico(ci, "medal", Vector2(x + 68.0, 254.0), 44.0)
		hits.append({"id": "r%d" % i, "rect": Rect2(x - 97.0, 224, 194, 296)})
	_btn(ci, font, hits, "ready", Lang.t("duel_return"), 640, 566, 192)


static func _result(ci: CanvasItem, font: Font, d: DuelSim, hits: Array) -> void:
	var rival := Lang.t("duel_n%d" % d.sel)
	var line := Lang.t("duel_no_reward")
	var gift: bool = bool(d.stock.get("gift", false))
	if d.won_fight:
		line = Lang.tf("duel_r_badge" if bool(d.earn[2]) else "duel_won_line", [rival])
	_text(ci, font, line, 640, 248, 23)
	var icons := ["i0.webp", "i1.webp", "i3.webp"]
	var labels := ["duel_grass", "duel_dew", "duel_badges"]
	var counts := ["%d/%d" % [d.stock["grass"], d.stock["cap"]], "%d/%d" % [d.stock["dew"], d.stock["cap"]], "%d/4" % d.won.count(true)]
	var gains := [int(d.stock["got_grass"]), int(d.stock["got_dew"]), 1 if bool(d.earn[2]) else 0]
	for i in 3:
		var x := 440.0 + i * 200.0
		_img(ci, icons[i], x, 342, 106)
		_text(ci, font, Lang.t(labels[i]), x, 423, 20)
		var s: String = counts[i]
		if (d.won_fight or gift) and gains[i] > 0:
			s += "  +%d" % gains[i]
		_text(ci, font, s, x, 459, 26, GOLD)
	var rec := not d.won_fight and bool(d.recover["can"])
	var by := 628.0 if rec else 556.0
	if rec:
		_recover(ci, font, d, hits, 500.0, 556.0)
	_btn(ci, font, hits, "pick", Lang.t("duel_swap"), 373, by, 226)
	_btn(ci, font, hits, "start", Lang.t("duel_again"), 640, by, 226, true)
	_btn(ci, font, hits, "home", Lang.t("duel_back"), 907, by, 226)
