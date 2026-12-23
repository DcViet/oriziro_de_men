class_name ChaseView
## Vẽ đoạn đuổi bắt (hệ 1280 x 720), chuyển từ mã vẽ trong kit của họa sĩ (Goc_Da_Parallax_Kit:
## flight.js; nền đường và cánh đồng theo Cho_La_V2_Kit: parallax.js): đường Gốc Đa ba dải trượt khác
## tốc độ, cảnh Lão Chả gắp khăn, hang
## rễ đa, màn mở chương II. Nút và chữ dùng chung với võ đài (DuelView).
##
## `hits` nhận {id, rect}; nút nằm sau đè nút nằm trước. Ảnh cuộn có phần tràn ra ngoài khung,
## nơi gọi phủ viền đen sau khi vẽ.

const W := 1280.0
const H := 720.0
const DIM := Color("10282ff5")
const GROUND_Y := 514.0
## Cánh đồng sáng dần từ đen trong bấy nhiêu giây.
const FIELD_FADE_IN := 0.9
## Tốc độ dải xa và dải cỏ gần so với mặt đường (parallax.js của kit).
const FAR := 0.105
const NEAR := 1.15
## Đầu mỏ dưới trên ô ảnh chim 744 x 608 và khớp mỏ để há ra.
const BIRD_CELL := Vector2(744, 608)
## Lão Chả ở đoạn rượt: to hơn (ngang tỉ lệ với Dế Mèn cao ~197) và bay cao hơn một chút.
const BIRD_K := 1.4
const BIRD_LIFT := 62.0
const JAW: Array[Vector2] = [Vector2(573, 305), Vector2(733, 305), Vector2(733, 331), Vector2(591, 320)]
const HINGE := Vector2(579, 305)
## Điểm khăn nằm trong mỏ: mọi phép xoay, phóng của cảnh gắp quay quanh đây.
const BILL := Vector2(694, 306)
## Bốn tư thế đung đưa (dangle.png 2 x 2), thứ tự đổi và chỗ khăn trong từng ô 627 x 627.
const SWING: Array[int] = [0, 0, 1, 2, 1, 3, 2, 1, 2, 3, 0, 2]
const KNOT_X: Array[float] = [63.0, 41.0, 60.0, 40.0]

## Kích cỡ vẽ (điểm ảnh màn hình trên điểm ảnh gốc của ô 512): người chạy cao khoảng 150, ong rộng khoảng 137.
## Dế Mèn cùng cỡ ở mọi màn 2D: ô 512 vẽ 0,45 (đứng cao khoảng 197), như ở Đồi cỏ; người chạy cao khoảng 176. Ong và gai nhân cùng hệ số.
const SPRINT_SCALE := 0.45
const WASP_SCALE := 0.345 * ChaseSim.RUN_K
## Bề rộng gai trên đường và độ cao ong bay so với mặt đường.
const BURR_W := 121.0 * ChaseSim.RUN_K
const WASP_AT := 107.0 * ChaseSim.RUN_K
## Quãng đường (điểm ảnh) cho một vòng chân tám ô: 35 điểm ảnh mỗi ô, khoảng 11 tới 16 ô mỗi giây khi đường chạy tăng tốc (bản đầu 20 điểm ảnh mỗi ô nhanh quá, 15 tới 28 ô mỗi giây).
const SPRINT_STRIDE := 280.0 * ChaseSim.RUN_K
## Đứng nghỉ cao khoảng 465 điểm ảnh gốc (kể cả râu), nhỏ hơn một chút để cân với dáng chạy.
const IDLE_SCALE := 0.45
## Hạ người 85 ms, đứng lên 115 ms; chạy cúi đổi ô mỗi 24 đơn vị đường; ong cách dưới 300 thì khỏi hạ người.
const DIP_DOWN := 0.085
const DIP_UP := 0.115
const LOW_STRIDE := 34.0 * ChaseSim.RUN_K
## Nhịp vỗ cánh của Lão Chả và ong so với nhịp gốc của họa sĩ (24 và 30 ô mỗi giây): chậm lại cho đỡ rối mắt.
const WING_SPEED := 0.75
const BUZZ_SPEED := 0.65
## Chạy trong hang: cỡ vẽ ô sprint cho cân với dáng đi cũ (cao khoảng 116), quãng đường mỗi vòng chân tám ô.
const CAVE_RUN_SCALE := 0.3
const CAVE_IDLE_SCALE := 0.252
const CAVE_HERO_W := 116.0
const CAVE_STRIDE := 280.0
const WASP_NEAR := 300.0

static var _cache := {}


static func tex(file: String) -> Texture2D:
	if not _cache.has(file):
		_cache[file] = load("res://art/chase/" + file)
	return _cache[file]


static func draw(ci: CanvasItem, font: Font, s: ChaseSim, held: Dictionary, hits: Array, xform: Transform2D) -> void:
	DuelView.begin(xform)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	match s.mode:
		"snatch":
			_capture(ci, s, xform)
		"fall", "climb", "thrown":
			_cave(ci, font, s, held, hits)
		"sunrise":
			# Về đích: cảnh vừa xong, thêm một nhịp rồi sang cánh đồng, không tối màn.
			if s.from_cave:
				_cave(ci, font, s, {}, [])
			else:
				_road(ci, font, s, {}, [])
		"field":
			_field(ci, font, s, held, hits)
		"free", "alert", "swoop":
			_prelude(ci, font, s, held, hits)
		"escape":
			_escape(ci, font, s, hits)
		_:
			_road(ci, font, s, held, hits)
	if not s.playing():
		return
	_pause_button(ci, hits)
	if s.paused:
		ci.draw_rect(Rect2(0, 0, W, H), Color("06191fc2"))
		hits.clear()
		DuelView._text(ci, font, Lang.t("duel_pause"), 640, 248, 34, DuelView.GOLD)
		DuelView._btn(ci, font, hits, "resume", Lang.t("duel_resume"), 640, 335, 260, true)
		DuelView._btn(ci, font, hits, "leave", Lang.t("road_back_field"), 640, 425, 260)
		if s.replay:
			DuelView._btn(ci, font, hits, "ending", Lang.t("end_replay"), 640, 515, 260)


# ---------------------------------------------------------------- đường Gốc Đa

## Một dải cắt từ ảnh (x0..x1, y0..y1 theo tỉ lệ ảnh), lát ngang từ quãng đã trượt d; ô lẻ lật
## gương cho hai mép khớp nhau.
static func _band(ci: CanvasItem, file: String, x0: float, x1: float, y0: float, y1: float, y: float, h: float, w: float, d: float) -> void:
	var a := tex(file)
	var src := Rect2(a.get_width() * x0, a.get_height() * y0, a.get_width() * (x1 - x0), a.get_height() * (y1 - y0))
	var j := int(floor(d / w))
	while j * w - d < W:
		# Bề rộng âm là lật ngang, mép trái giữ nguyên.
		var flip := -1.0 if posmod(j, 2) == 1 else 1.0
		ci.draw_texture_rect_region(a, Rect2(j * w - d, y, (w + 1.0) * flip, h + 1.0), src)
		j += 1


## Cảnh đường theo quãng đã chạy d: đồi xa trượt chậm, đường đất theo chân, cỏ gần trượt nhanh.
static func _scroll(ci: CanvasItem, s: ChaseSim, d: float) -> void:
	_band(ci, "hill.webp", 0.0, 1.0, 0.0, 0.635, 0.0, 475.0, 1590.0, d * FAR)
	_band(ci, "hill.webp", 0.32, 0.79, 0.635, 0.707, 475.0, 69.0, 650.0, d)
	_band(ci, "hill.webp", 0.0, 1.0, 0.707, 1.0, 544.0, 176.0, 1230.0, d * NEAR)
	# Lá rơi và đốm nắng bay ngược chiều chạy.
	for i in 14:
		var x := fposmod(i * 291.0 - d * 0.54 - s.t * 24.0, 1500.0) - 80.0
		var y := fposmod(i * 53.0 + s.t * (13.0 + i % 5), 650.0)
		if i % 3 == 0:
			DuelView._petal(ci, x, y, sin(s.t * 2.0 + i) + i, 7.0, Color(Color("ba9a29"), 0.7))
		else:
			DuelView._ellipse(ci, x, y, 2.6, 2.6, Color(Color("fff3ae"), 0.7))


static func _obstacles(ci: CanvasItem, s: ChaseSim, d: float, right: float, bob: bool) -> void:
	for i in ChaseSim.PATTERN.length():
		var x := ChaseSim.obstacle_x(i) - d
		if x > right or x < -80.0:
			continue
		if bob:
			DuelView._ellipse(ci, x, GROUND_Y, 49.0 * ChaseSim.RUN_K, 9, Color("56371842"))
		if ChaseSim.is_high(i):
			Clip.draw_pos(ci, tex("buzz.png"), "buzz", Clip.pos_time("buzz", s.t + i * 0.13, BUZZ_SPEED), Vector2(x, GROUND_Y - WASP_AT + (4.0 * sin(s.t * 8.0) if bob else 0.0)), WASP_SCALE)
		else:
			_sprite(ci, "burr.png", x, 518.0, BURR_W)


static func _road(ci: CanvasItem, font: Font, s: ChaseSim, held: Dictionary, hits: Array) -> void:
	_scroll(ci, s, s.d + s.base)
	_obstacles(ci, s, s.d, 1360.0, true)
	DuelView._ellipse(ci, ChaseSim.HERO_X, GROUND_Y, 55.0 * VillageView.HERO_W / VillageView.BASE_W, 8.0 * VillageView.HERO_W / VillageView.BASE_W, Color("4e210d55"))
	# Lão Chả bay phía sau, mỗi lần vấp lại sát hơn.
	var tip := 309.0 + mini(2, s.miss) * 37.0 + sin(s.t * 4.0) * 8.0
	_bird(ci, s, tip, 336.0 - BIRD_LIFT + sin(s.t * 5.0) * 19.0, 284.0 * BIRD_K)
	_hero_run(ci, s, Vector2(ChaseSim.HERO_X, GROUND_Y - s.y))
	if s.flash > 0.0:
		ci.draw_rect(Rect2(0, 0, W, H), Color(0.92, 0.26, 0.04, s.flash * 0.38))
		_cap(ci, font, Lang.t("chase_trip"), 406, 249, 170)
	DuelView._rect(ci, 243, 57, 412, 78, 24)
	DuelView._text(ci, font, Lang.t("chase_road"), 64, 40, 22, DuelView.IVORY, -1)
	DuelView._text(ci, font, "%d%%" % roundi(minf(1.0, s.d / ChaseSim.FINISH) * 100.0), 421, 40, 21, DuelView.GOLD, 1)
	DuelView._bar(ci, 63, 76, 356, 12, s.d / ChaseSim.FINISH, DuelView.MINT)
	DuelView._rect(ci, 995, 54, 291, 65, 25)
	DuelView._text(ci, font, Lang.t("chase_miss"), 935, 54, 20)
	for j in ChaseSim.MISSES:
		DuelView._ellipse(ci, 1028.0 + j * 39.0, 54, 13, 13, DuelView.RED if j < s.miss else DuelView.NAVY, DuelView.GOLD)
	hits.append({"id": "duck", "rect": Rect2(0, 130, 580, 590)})
	hits.append({"id": "jump", "rect": Rect2(580, 130, 700, 590)})
	PadView.draw_in(ci, "down", "left", s.duck or bool(held.get("down", false)))
	PadView.draw(ci, "up", not s.ground)
	var i := s.next_obstacle()
	if i >= 0 and ChaseSim.obstacle_x(i) - s.d > 352.0 and ChaseSim.obstacle_x(i) - s.d < 815.0:
		_cap(ci, font, Lang.t("chase_hint_duck" if ChaseSim.is_high(i) else "chase_hint_jump"), 640, 632, 207)


## Đoạn mở đầu: Dế Mèn đứng một chỗ trên màn hình còn nền trượt theo bước chân (như lúc chạy). Người ở chợ nói vọng theo, rồi
## Lão Chả mới xuất hiện, bay vòng trên trời; thấy Dế Mèn thì sững lại, rồi sà xuống và cuộc chạy bắt đầu.
static func _prelude(ci: CanvasItem, font: Font, s: ChaseSim, held: Dictionary, hits: Array) -> void:
	_scroll(ci, s, s.base)
	var at := Vector2(ChaseSim.HERO_X, GROUND_Y)
	DuelView._ellipse(ci, at.x, GROUND_Y, 55.0 * VillageView.HERO_W / VillageView.BASE_W, 8.0 * VillageView.HERO_W / VillageView.BASE_W, Color("4e210d55"))
	var b := _prelude_bird(s)
	# Đứng yên thì Mèn quay mặt theo hướng Lão Chả bay.
	var gaze := s.face
	if b[0] and absf((b[1] as Vector2).x - at.x) > 40.0:
		gaze = 1 if (b[1] as Vector2).x > at.x else -1
	if s.moving:
		_walker(ci, at, VillageView.HERO_W, s.odo, s.face)
	else:
		_idle(ci, at, IDLE_SCALE, s.t, gaze)
	if b[0]:
		_bird(ci, s, (b[1] as Vector2).x, (b[1] as Vector2).y, float(b[2]), bool(b[3]), at + Vector2(0.0, -130.0))
		if s.mode == "alert":
			# Lão thấy Dế Mèn: dấu chấm than trên đầu Lão.
			var bob := 5.0 * sin(s.t * 14.0)
			var m := (b[1] as Vector2) + Vector2(150.0 if bool(b[3]) else -150.0, -126.0 + bob)
			DuelView._ellipse(ci, m.x, m.y, 22, 22, Color("ffda46"), Color("5a3a12"), 3.0)
			DuelView._text(ci, font, "!", m.x, m.y, 28, Color("4a2a08"))
	var ln := s.warn_line()
	if not ln.is_empty():
		_line_hits(ci, font, hits, _warn_bubble(ci, font, Lang.t(String(ln[0])), Lang.t(String(ln[1]))))
	elif s.mode == "free" and s.warn.is_empty():
		_cap(ci, font, Lang.t("chase_free"), 640, 150, 520)
	_cap(ci, font, Lang.t("chase_road"), 208, 55, 342)
	_walk_buttons(ci, held, hits)


## Lão Chả ở đoạn mở đầu: [có hiện không, vị trí mỏ, bề rộng, quay mặt sang trái?]. Chưa tới giờ thì chưa hiện.
static func _prelude_bird(s: ChaseSim) -> Array:
	var hover := Vector2(260.0, 190.0)
	match s.mode:
		"free":
			var tt := s.time - s.bird_in()
			if tt < 0.0:
				return [false, Vector2.ZERO, 230.0 * BIRD_K, false]
			var o := _orbit_in(tt)
			return [true, o[0], 230.0 * BIRD_K, o[1]]
		"alert":
			var tt := s.free_time() - s.bird_in()
			var o := _orbit_in(tt)
			var e := _ease(s.time / ChaseSim.ALERT_TIME)
			return [true, (o[0] as Vector2).lerp(hover, e), 230.0 * BIRD_K, bool(o[1]) and e < 0.5]
		_:
			# Lão sà xuống chỗ Dế Mèn chạy.
			var e := _ease(s.time / ChaseSim.SWOOP_TIME)
			var to := Vector2(309.0, 336.0 - BIRD_LIFT)
			return [true, Vector2(lerpf(hover.x, to.x, e), lerpf(hover.y, to.y, e) + sin(s.t * 5.0) * 10.0 * e), lerpf(230.0, 284.0, e) * BIRD_K, false]


## Hết chặng: Dế Mèn tự cúi chạy vào vòm lúa tiền cảnh (lớp lúa che), Lão Chả không theo được, bay đi; rồi sang cánh đồng.
static func _escape(ci: CanvasItem, font: Font, s: ChaseSim, hits: Array) -> void:
	var T := s.time
	_scroll(ci, s, s.d + s.base)
	# Nền cuối đường (hàng lúa xa, vệt bóng râm trên đất) hiện dần và trượt nhẹ vào, vòm lúa tiền cảnh phủ lên.
	var arrive := _ease(T / ChaseSim.ESC_STOP)
	_field_end(ci, arrive)
	# Mèn chạy ở chỗ cũ, tới ESC_STOP thì nền dừng và Mèn chạy dần vào vòm lúa.
	var go := _ease((T - ChaseSim.ESC_STOP) / (ChaseSim.ESC_IN - ChaseSim.ESC_STOP))
	var hx := lerpf(ChaseSim.HERO_X, ChaseSim.ESC_HOLE_STOP, go)
	var at := Vector2(hx, GROUND_Y)
	var fade := clampf(1.0 - (T - (ChaseSim.ESC_IN - 0.4)) / 0.4, 0.0, 1.0)
	DuelView._ellipse(ci, at.x, GROUND_Y, 55.0 * VillageView.HERO_W / VillageView.BASE_W, 8.0 * VillageView.HERO_W / VillageView.BASE_W, Color(Color("4e210d"), 0.33 * fade))
	if fade > 0.0:
		# Vào bóng vòm lúa thì Mèn tối dần.
		var shade := lerpf(1.0, 0.6, clampf((hx - 900.0) / 260.0, 0.0, 1.0))
		var tint := Color(shade, shade, shade * 0.96, fade)
		if T < ChaseSim.ESC_DUCK:
			Clip.draw_pos(ci, tex("sprint.png"), "sprint", Clip.pos_phase("sprint", s.d / SPRINT_STRIDE), at, SPRINT_SCALE, false, tint)
		elif T < ChaseSim.ESC_DUCK + DIP_DOWN:
			Clip.draw(ci, tex("dip.png"), "dip", 0, at, SPRINT_SCALE, false, tint)
		else:
			Clip.draw_pos(ci, tex("low.png"), "low", Clip.pos_phase("low", (s.d + hx - ChaseSim.HERO_X) / LOW_STRIDE / 6.0), at, SPRINT_SCALE, false, tint)
	# Bóng râm dưới vòm lúa (tối dần về phía gốc lúa), rồi vòm lúa tiền cảnh trượt vào từ mép phải, phủ lên Mèn: vào tới đâu khuất tới đó.
	_vom_shade(ci, arrive)
	_vom(ci, 1.0 - arrive)
	# Lão Chả bám theo sau Mèn, rồi bay lên lượn vòng trên vòm lúa, nói lời đe, rồi bay đi.
	var tip := Vector2(hx - 97.0 + sin(s.t * 4.0) * 8.0, 336.0 - BIRD_LIFT + sin(s.t * 5.0) * 19.0)
	var flip := false
	var wid := 284.0 * BIRD_K
	if T > ChaseSim.ESC_BIRD:
		var a := (s.orbit_t - ChaseSim.ESC_BIRD) * 1.1 + 2.2
		var orb := Vector2(ChaseSim.ESC_BIRD_X + 260.0 * cos(a), 262.0 + 32.0 * sin(a * 2.0))
		var w := _ease((T - ChaseSim.ESC_BIRD) / 0.8)
		tip = tip.lerp(orb, w)
		flip = sin(a) > 0.0 and w > 0.6
		wid = lerpf(284.0, 240.0, w) * BIRD_K
		if T > ChaseSim.ESC_LEAVE:
			var u := _ease((T - ChaseSim.ESC_LEAVE) / (ChaseSim.ESCAPE_TIME - ChaseSim.ESC_LEAVE))
			tip = orb.lerp(Vector2(1560.0, -120.0), u)
			flip = false
	# Lão dõi theo Mèn (rồi dõi theo chỗ Mèn vừa chui vào) cho tới khi bay đi.
	var eye := Vector2(hx, GROUND_Y - 100.0)
	_bird(ci, s, tip.x, tip.y, wid, flip, eye if T <= ChaseSim.ESC_LEAVE else Vector2.INF)
	var ln := s.esc_line()
	if not ln.is_empty():
		_line_hits(ci, font, hits, _warn_bubble(ci, font, Lang.t(String(ln[0])), Lang.t(String(ln[1])), 24.0))


# Vòm lúa của họa sĩ (art/chase/vomlua.png, nền trong suốt, 740 x 740): lớp tiền cảnh neo góc dưới phải, cao bằng 740/793 chiều cao cảnh;
# Dế Mèn chạy vào sau vòm lúa, Lão Chả không theo được.
const VOM_H := 720.0 * 740.0 / 793.0
## Nền cuối đường của họa sĩ (art/chase/donglua.webp, 1983 x 793): neo mép phải, cao bằng màn hình.
const END_W := 1983.0 * 720.0 / 793.0


## Nền cuối đường hiện dần (a 0..1) và trượt vào một quãng ngắn từ mép phải.
static func _field_end(ci: CanvasItem, a: float) -> void:
	ci.draw_texture_rect(tex("donglua.webp"), Rect2(W - END_W + (1.0 - a) * 170.0, 0.0, END_W, H), false, Color(1, 1, 1, a))


## Bóng dưới vòm: vài lớp bầu dục xanh sẫm chồng nhau, đậm nhất ở góc dưới phải, và vệt bóng trên mặt đường.
static func _vom_shade(ci: CanvasItem, a: float) -> void:
	for i in 9:
		var k := 1.0 - i * 0.1
		DuelView._ellipse(ci, 1175.0, 470.0, 330.0 * k, 190.0 * k, Color(0.07, 0.16, 0.03, 0.055 * a))
	DuelView._ellipse(ci, 1120.0, GROUND_Y + 6.0, 210.0, 22.0, Color(0.12, 0.1, 0.03, 0.26 * a))


## `off` (0..1): vòm còn cách chỗ cuối bao nhiêu (1 là nằm ngoài mép phải).
static func _vom(ci: CanvasItem, off: float) -> void:
	ci.draw_texture_rect(tex("vomlua.png"), Rect2(W - VOM_H + off * (VOM_H + 40.0), H - VOM_H, VOM_H, VOM_H), false)


## Lão Chả bay vòng trên trời: [vị trí mỏ, quay mặt sang trái?]; lúc mới tới (tt = 0) bay vào từ mép phải màn hình.
static func _orbit_in(tt: float) -> Array:
	var a := tt * 0.95 + 3.6
	var p := Vector2(640.0 + 470.0 * cos(a), 215.0 + 40.0 * sin(a * 2.0) + 25.0 * sin(a))
	var w := _ease(tt / 1.6)
	return [Vector2(1560.0, 175.0).lerp(p, w), sin(a) > 0.0 and w > 0.6]


# ---------------------------------------------------------------- cảnh gắp

static func _ease(v: float) -> float:
	v = clampf(v, 0.0, 1.0)
	return v * v * (3.0 - 2.0 * v)


## Lão Chả sà xuống, há mỏ kẹp khăn, nhấc Dế Mèn bay đi rồi cảnh mờ sang hang; máy quay phóng gần.
static func _capture(ci: CanvasItem, s: ChaseSim, xform: Transform2D) -> void:
	var time := s.time
	var close := ChaseSim.GRAB_AT
	var rise := _ease((time - 0.61) / 1.03)
	var away := _ease((time - 1.35) / 1.73)
	var dive := _ease(time / 0.5)
	var fade := _ease((time - 2.42) / 0.62)
	var zoom := 1.0 + 0.34 * _ease(time / 0.78) - 0.34 * fade
	var at := Vector2(
		344.0 + 46.0 * dive + 217.0 * rise - 37.0 * away,
		313.0 - 64.0 * sin(PI * dive) + 51.0 * dive - 102.0 * rise - 112.0 * away + 10.0 * sin(10.0 * time) * rise * (1.0 - away))
	var w := 284.0 + 78.0 * rise - 48.0 * away
	var angle := 0.32 * sin(PI * dive) - 0.14 * rise + 0.18 * away
	var opening := 0.54 * _ease((time - 0.09) / 0.19) * (1.0 - _ease((time - 0.40) / 0.13)) + 0.41 * _ease((time - 3.18) / 0.16)
	var camera := xform * Transform2D(0.0, Vector2(zoom, zoom), 0.0, Vector2(518, 362) * (1.0 - zoom))
	DuelView.begin(camera)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	var d := s.d + time * 310.0
	_scroll(ci, s, d + s.base)
	_obstacles(ci, s, d, 1450.0, false)
	if fade > 0.0:
		var cave := tex("cave.webp")
		ci.draw_texture_rect_region(cave, Rect2(0, 0, W, H), Rect2(0, 0, cave.get_width(), H * cave.get_height() / 2100.0), Color(1, 1, 1, fade))
	if time < close:
		var x := ChaseSim.HERO_X + 35.0 * dive
		DuelView._ellipse(ci, x, GROUND_Y, 43, 8, Color("35211958"))
		_sprint(ci, Vector2(x, GROUND_Y - s.y * (1.0 - dive)), time * 310.0 / SPRINT_STRIDE)
	_grip(ci, at, w, angle, opening, time, time >= close)
	if time >= close and time < 0.76:
		var v := (time - close) / 0.23
		for j in 5:
			var a := 3.7 + j * 0.58
			DuelView._burst(ci, at + Vector2(cos(a), sin(a)) * (20.0 + 33.0 * v), 10.0 * (1.0 - v), Color("ffed89"), 4)
	DuelView.begin(xform)
	DuelView._set_local(ci, Transform2D.IDENTITY)


## Một mảnh của ảnh chim (tọa độ theo ô 744 x 608).
static func _piece(ci: CanvasItem, a: Texture2D, points: PackedVector2Array) -> void:
	var uvs := PackedVector2Array()
	for p in points:
		uvs.append(p / BIRD_CELL)
	ci.draw_colored_polygon(points, Color.WHITE, uvs, a)


## Chim đang ngậm: mỏ dưới tách riêng để há; khi đã kẹp thì treo Dế Mèn dưới mỏ rồi vẽ đè mỏ trên.
## `size` thu nhỏ hình Dế Mèn đang treo (trong hang cậu nhỏ hơn ngoài đường).
static func _grip(ci: CanvasItem, at: Vector2, w: float, angle: float, opening: float, phase: float, carry: bool, size: float = 1.0) -> void:
	var a := tex("up.png" if sin(phase * 15.0) > 0.0 else "down.png")
	var k := w / BIRD_CELL.x
	var pose := Transform2D(angle, at) * Transform2D(0.0, Vector2(k, k), 0.0, Vector2.ZERO) * Transform2D(0.0, -BILL)
	DuelView._set_local(ci, pose)
	# Cả con chim trừ mỏ dưới.
	_piece(ci, a, PackedVector2Array([Vector2.ZERO, Vector2(BIRD_CELL.x, 0), Vector2(BIRD_CELL.x, JAW[0].y), Vector2(0, JAW[0].y)]))
	_piece(ci, a, PackedVector2Array([Vector2(0, JAW[0].y), JAW[0], JAW[3], Vector2(JAW[3].x, BIRD_CELL.y), Vector2(0, BIRD_CELL.y)]))
	_piece(ci, a, PackedVector2Array([JAW[3], JAW[2], Vector2(JAW[2].x, BIRD_CELL.y), Vector2(JAW[3].x, BIRD_CELL.y)]))
	_piece(ci, a, PackedVector2Array([JAW[1], Vector2(BIRD_CELL.x, JAW[1].y), BIRD_CELL, Vector2(JAW[2].x, BIRD_CELL.y)]))
	DuelView._set_local(ci, pose * Transform2D(0.0, HINGE) * Transform2D(opening, Vector2.ZERO) * Transform2D(0.0, -HINGE))
	_piece(ci, a, PackedVector2Array(JAW))
	DuelView._set_local(ci, Transform2D.IDENTITY)
	if not carry:
		return
	var f := SWING[int(floor(maxf(0.0, phase - 0.53) * 7.0)) % SWING.size()]
	var scale := (0.249 + 0.044 * _ease((phase - 0.56) / 0.7)) * size
	var dangle := tex("dangle.png")
	var cell := dangle.get_width() * 0.5
	DuelView._set_local(ci, Transform2D(0.18 + 0.21 * sin(phase * 5.3), at) * Transform2D(0.0, Vector2(scale, scale), 0.0, Vector2.ZERO))
	ci.draw_texture_rect_region(dangle, Rect2(-KNOT_X[f], -18, 627, 627), Rect2((f % 2) * cell, (f >> 1) * cell, cell, cell))
	DuelView._set_local(ci, pose)
	_piece(ci, a, PackedVector2Array([Vector2(644, 279), Vector2(734, 279), Vector2(734, 306), Vector2(644, 306)]))
	DuelView._set_local(ci, Transform2D.IDENTITY)


# ---------------------------------------------------------------- Hang Rễ Đa

static func _cave(ci: CanvasItem, font: Font, s: ChaseSim, held: Dictionary, hits: Array) -> void:
	var falling := s.mode == "fall"
	var thrown := s.mode == "thrown"
	var cam := 0.0 if falling else clampf(s.y - 120.0, 0.0, ChaseSim.TOP - 340.0)
	# Vừa bị thả: cảnh trượt từ miệng hang xuống đáy.
	var settle := _ease(s.time / 0.65) if falling else 1.0
	# Tranh hang trải cao 2100; chỉ lấy đúng phần đang nằm trong khung.
	var cave := tex("cave.webp")
	var top := -1380.0 * settle if falling else H - 2100.0 + cam / (ChaseSim.TOP - 340.0) * 1380.0
	var k := cave.get_height() / 2100.0
	ci.draw_texture_rect_region(cave, Rect2(0, 0, W, H), Rect2(0, -top * k, cave.get_width(), H * k))
	for i in ChaseSim.STEPS.size():
		var py := 564.0 - i * ChaseSim.RISE + cam + 1380.0 * (1.0 - settle)
		if py < -50.0 or py >= 736.0:
			continue
		_ledge(ci, font, s, i, py)
	var hero := Vector2(s.x, 564.0 - s.y + cam)
	if thrown:
		_throw(ci, s, hero)
	else:
		if s.ground and not s.moving:
			_idle(ci, hero, CAVE_IDLE_SCALE, s.t, s.face)
		else:
			if s.ground:
				# Hang đi nhanh (392 điểm ảnh mỗi giây): bước đi nhỏ phải đổi chân hơn sáu lần mỗi giây nên trượt; dùng dáng chạy.
				Clip.draw(ci, tex("sprint.png"), "sprint", Clip.at_phase("sprint", s.odo / CAVE_STRIDE), hero, CAVE_RUN_SCALE, s.face < 0)
			else:
				_runner(ci, hero, CAVE_HERO_W, "jump", 2 if s.v > 0.0 else 4, s.face)
	if falling:
		# Lão Chả nhả khăn rồi bay đi.
		var away := Vector2(570.0 - 300.0 * s.time, 150.0 - 420.0 * s.time)
		_grip(ci, away, 314.0, 0.04, 0.41 * (1.0 - _ease(s.time / 0.3)), ChaseSim.SNATCH_TIME + s.time, false)
		return
	if thrown:
		_cap(ci, font, Lang.tf("chase_thrown", [s.checkpoint]), 640, 650, 480)
		return
	_nest_bird(ci, s)
	_cap(ci, font, Lang.tf("chase_cave", [s.level]), 208, 55, 342)
	_cap(ci, font, Lang.tf("chase_mark", [s.checkpoint]), 985, 55, 213)
	_bird_clock(ci, font, s)
	_walk_buttons(ci, held, hits)
	hits.append({"id": "jump", "rect": Rect2(480, 130, 800, 590)})
	PadView.draw(ci, "up", not s.ground)
	if s.highest == 0:
		_cap(ci, font, Lang.t("chase_tip"), 660, 650, 560)


## Một bậc đá. Bậc sụp ngả màu đất đỏ; bị đứng lên thì rung, mất đi còn bóng mờ rồi hiện lại.
static func _ledge(ci: CanvasItem, font: Font, s: ChaseSim, i: int, py: float) -> void:
	var px := s.ledge_x(i)
	var tint := Color.WHITE
	if ChaseSim.CRUMBLY.has(i):
		tint = Color(1.0, 0.62, 0.45)
		var at := s.crumbled[i]
		if at >= 0.0:
			var age := s.t - at
			if age < ChaseSim.CRUMBLE_HOLD:
				# Càng gần sụp rung càng mạnh.
				px += sin(s.t * 55.0) * (1.0 + 4.0 * age / ChaseSim.CRUMBLE_HOLD)
				py += 2.0 * age
			else:
				var back := (age - ChaseSim.CRUMBLE_HOLD) / ChaseSim.CRUMBLE_GONE
				tint.a = 0.22 + 0.35 * _ease((back - 0.75) / 0.25)
	ci.draw_texture_rect(tex("platform.png"), Rect2(px - 125.0, py - 8.0, 250, 40), false, tint)
	if i % 4 == 0:
		DuelView._ellipse(ci, px, py + 17.0, 13, 13, DuelView.NAVY, DuelView.GOLD)
		DuelView._text(ci, font, str(i) if i > 0 else "·", px, py + 17.0, 15, DuelView.GOLD)


## Lão Chả nhìn từ đáy hang: bay về từ bên phải, lượn trên đầu khi ở nhà, rồi bay vút đi.
static func _nest_bird(ci: CanvasItem, s: ChaseSim) -> void:
	var hover := Vector2(640.0 + 330.0 * sin(s.t * 1.1), 175.0 + 10.0 * sin(s.t * 3.0))
	var left := cos(s.t * 1.1) < 0.0
	var at := hover
	match s.bird:
		"warn":
			var k := _ease(1.0 - s.bird_left / ChaseSim.BIRD_WARN)
			at = Vector2(1520, 40).lerp(hover, k)
			left = true
			ci.draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.02, 0.05, 0.22 * k))
		"home":
			ci.draw_rect(Rect2(0, 0, W, H), Color(0.55, 0.06, 0.04, 0.2))
		"away":
			var gone: float = ChaseSim.BIRD_AWAY[s.bird_round % ChaseSim.BIRD_AWAY.size()] - s.bird_left
			if s.bird_round == 0 or gone > 0.6:
				return
			at = hover.lerp(Vector2(-260, -60), _ease(gone / 0.6))
			left = true
	# Ảnh chim nhìn sang phải; bay sang trái thì lật quanh đầu mỏ.
	DuelView._set_local(ci, Transform2D(0.0, Vector2(-1.0 if left else 1.0, 1.0), 0.0, at))
	_bird(ci, s, 0.0, 0.0, 250.0)
	DuelView._set_local(ci, Transform2D.IDENTITY)


## Đồng hồ Lão Chả: còn bao lâu nữa Lão về, hay còn bao lâu nữa Lão đi.
static func _bird_clock(ci: CanvasItem, font: Font, s: ChaseSim) -> void:
	var label := "chase_bird_away"
	var col := DuelView.MINT
	var full: float = ChaseSim.BIRD_AWAY[s.bird_round % ChaseSim.BIRD_AWAY.size()] + ChaseSim.BIRD_WARN
	var left := s.time_to_home()
	if s.bird == "warn":
		label = "chase_bird_warn"
		col = DuelView.GOLD if fmod(s.t * 6.0, 2.0) < 1.0 else DuelView.RED
	elif s.bird == "home":
		label = "chase_bird_home"
		col = DuelView.RED
		full = ChaseSim.BIRD_HOME[s.bird_round % ChaseSim.BIRD_HOME.size()]
		left = s.bird_left
	DuelView._rect(ci, 640, 58, 380, 76, 24, DIM, col, 3)
	DuelView._text(ci, font, Lang.t(label), 640, 44, 22, col)
	DuelView._bar(ci, 475, 77, 330, 10, left / full, col)


## Bị tóm: Lão sà xuống kẹp khăn rồi tha Dế Mèn về mốc lưu.
static func _throw(ci: CanvasItem, s: ChaseSim, hero: Vector2) -> void:
	var knot := hero + Vector2(-32, -96)
	var time := s.time
	var grabbed := time >= ChaseSim.THROW_GRAB
	var at := knot
	if not grabbed:
		at = Vector2(150, -90).lerp(knot, _ease(time / ChaseSim.THROW_GRAB))
		_runner(ci, hero, CAVE_HERO_W, "jump", 4, s.face)
	var opening := 0.54 * _ease((time - 0.05) / 0.2) * (1.0 - _ease((time - 0.36) / 0.12))
	_grip(ci, at, 270.0, 0.3 * sin(PI * clampf(time / ChaseSim.THROW_GRAB, 0.0, 1.0)), opening, s.t, grabbed, 0.72)


# ---------------------------------------------------------------- cánh đồng về Gốc Đa

## Máy quay ở Cánh đồng: dừng sớm để Mèn đứng cách Dế đồng một quãng.
static func _field_cam(s: ChaseSim) -> float:
	return clampf(s.x - 480.0, 0.0, ChaseSim.FIELD_END - 860.0)


## Chân Dế đồng ở cuối cánh đồng (hệ màn hình).
static func cricket_pos(s: ChaseSim) -> Vector2:
	return Vector2(ChaseSim.FIELD_END + 260.0 - _field_cam(s), 510.0)


## Đỉnh đầu Dế đồng, chỗ bong bóng trò chuyện nằm trên.
static func cricket_head(s: ChaseSim) -> Vector2:
	var p := cricket_pos(s)
	return Vector2(p.x, p.y - 215.0)


static func _field(ci: CanvasItem, font: Font, s: ChaseSim, held: Dictionary, hits: Array) -> void:
	# Cuối đường Dế đồng đứng chờ báo tin: máy quay dừng sớm để Mèn đứng cách cậu một quãng.
	var cam := _field_cam(s)
	var a := tex("field.webp")
	# Trời, đồi và ruộng bậc thang trượt chậm; đường đất theo chân; cỏ gần trượt nhanh.
	ci.draw_texture_rect_region(a, Rect2(-cam * 0.1, -75.0, 1470.0, 555.0), Rect2(0, 0, a.get_width(), a.get_height() * 0.665))
	_band(ci, "field.webp", 0.32, 0.79, 0.665, 0.74, 479.0, 54.0, 650.0, cam)
	_band(ci, "field.webp", 0.0, 1.0, 0.74, 1.0, 532.0, 188.0, 1230.0, cam * NEAR)
	var cricket := cricket_pos(s)
	if cricket.x < W + 160.0:
		DuelView._ellipse(ci, cricket.x, cricket.y, 62, 9, Color(0.31, 0.14, 0.04, 0.33))
		var f := 1 if sin(s.t * 3.7) > 0.4 else 0
		ci.draw_texture_rect_region(VillageView.tex_duel("anim0.webp"), Rect2(cricket.x - VillageView.RIVAL_D * 0.5, cricket.y - VillageView.RIVAL_D * 438.0 / 480.0, VillageView.RIVAL_D, VillageView.RIVAL_D), Rect2(480.0 * f, 0, 480, 480))
	# Dế Mèn vẽ đúng cỡ ở Cánh đồng của làng (cùng cỡ với Dế đồng, đứng cạnh nhau không lệch).
	var hw := VillageView.HERO_W
	DuelView._ellipse(ci, s.x - cam, 510.0, 55.0 * hw / VillageView.BASE_W, 8.0 * hw / VillageView.BASE_W, Color(0.31, 0.14, 0.04, 0.33))
	if s.moving:
		_walker(ci, Vector2(s.x - cam, 510.0), hw, s.odo, s.face)
	else:
		_idle(ci, Vector2(s.x - cam, 510.0), VillageView.IDLE_SCALE, s.t, s.face)
	DuelView._rect(ci, 243, 57, 412, 78, 24)
	DuelView._text(ci, font, Lang.t("field_name"), 64, 40, 22, DuelView.IVORY, -1)
	var done := (s.x - ChaseSim.FIELD_START) / (ChaseSim.FIELD_END - ChaseSim.FIELD_START)
	DuelView._bar(ci, 63, 76, 356, 12, done, DuelView.MINT)
	var line := "field_1" if done < 0.4 else ("field_2" if done < 0.72 else "field_3")
	# Đang nói chuyện với Dế đồng thì ẩn dòng dẫn, khỏi chồng lên bong bóng lời thoại.
	if not ChatView.active:
		DuelView._rect(ci, 640, 160, 640, 60, 26, DIM, DuelView.GOLD)
		DuelView._text(ci, font, Lang.t(line), 640, 160, 22)
	# Vừa tới từ cảnh trước: sáng dần từ đen; lần đầu vượt qua thì báo XP.
	if s.time < FIELD_FADE_IN:
		ci.draw_rect(Rect2(0, 0, W, H), Color(0.02, 0.015, 0.01, 1.0 - s.time / FIELD_FADE_IN))
	if s.first_win and s.time > 0.6 and s.time < 4.5:
		_cap(ci, font, Lang.t("road_xp"), 640, 250, 380)
	# Tới cuối đường thì tối dần, chuyển sang trận thủ thành.
	if s.field_done == 0.0:
		_walk_buttons(ci, held, hits)
		if s.x >= ChaseSim.FIELD_END - 60.0:
			# Tới chỗ Dế đồng: chạm vào cậu để nói chuyện (cậu báo tin, rồi chọn chiến hay mặc kệ).
			hits.append({"id": "talk", "rect": Rect2(cricket.x - 130.0, cricket.y - 300.0, 260.0, 320.0)})
			if not ChatView.active:
				var bob := 6.0 * sin(s.t * 4.5)
				DuelView._ellipse(ci, cricket.x, cricket.y - 290.0 + bob, 22, 22, Color("ffda46"), Color("5a3a12"), 3.0)
				DuelView._text(ci, font, "!", cricket.x, cricket.y - 290.0 + bob, 28, Color("4a2a08"))
			RoadView.talk_prompt(ci, font, hits, held, not ChatView.active, Lang.t("road_talk_cricket"))
		else:
			RoadView.talk_prompt(ci, font, hits, held, false, "")
	if s.field_done > 0.0:
		ci.draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, minf(1.0, s.field_done / ChaseSim.FIELD_LEAVE)))


# ---------------------------------------------------------------- hình dùng chung

## Ảnh đứng trên điểm (x, y): tâm ngang, chân ở đáy.
static func _sprite(ci: CanvasItem, file: String, x: float, y: float, w: float) -> void:
	var a := tex(file)
	var h := w * a.get_height() / float(a.get_width())
	ci.draw_texture_rect(a, Rect2(x - w * 0.5, y - h, w, h), false)


## Lão Chả, neo theo đầu mỏ (727, 306 trên ô 744 x 608 của kit).
static func _bird(ci: CanvasItem, s: ChaseSim, tip: float, y: float, w: float, flip: bool = false, look: Vector2 = Vector2.INF) -> void:
	# Atlas wing: mỏ ở điểm neo, cả thân dài khoảng 463 điểm ảnh gốc (kit cũ: 727 / 744 bề rộng ô).
	var at := Vector2(tip, y)
	var scale := w * 0.977 / 463.0
	if look.is_finite():
		# Lão dõi theo Dế Mèn: quay mặt về phía Mèn, ngoẹo đầu (xoay quanh mỏ) cho mỏ chĩa đúng hướng Mèn.
		flip = at.x > look.x
		var d := look - at
		var ang := clampf(atan2(d.y, absf(d.x)), -0.6, 0.6)
		DuelView._set_local(ci, Transform2D(-ang if flip else ang, at))
		Clip.draw_pos(ci, tex("wing.png"), "wing", Clip.pos_time("wing", s.t, WING_SPEED), Vector2.ZERO, scale, flip)
		DuelView._set_local(ci, Transform2D.IDENTITY)
		return
	Clip.draw_pos(ci, tex("wing.png"), "wing", Clip.pos_time("wing", s.t, WING_SPEED), at, scale, flip)


## Lời chờ người chơi: chạm thẻ thoại (hay Enter, Space) để sang câu sau, kèm nút Bỏ qua.
static func _line_hits(ci: CanvasItem, font: Font, hits: Array, r: Rect2) -> void:
	hits.append({"id": "next", "rect": r})
	ci.draw_string(font, Vector2(r.position.x + 32.0, r.end.y - 18.0), Lang.t("end_tap"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.62, 0.3, 0.08, 0.8))
	DuelView._btn(ci, font, hits, "skip", Lang.t("end_skip"), r.end.x - 90.0, r.end.y + 44.0, 170.0)


## Lời người ở chợ cảnh báo: thẻ giấy kem có tên người nói, hiện trên trời giữa màn hình, không tối màn.
static func _warn_bubble(ci: CanvasItem, font: Font, who: String, say: String, y: float = 96.0) -> Rect2:
	var fs := 24
	var bw := 620.0
	var inner := bw - 64.0
	var sz := font.get_multiline_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, inner, fs)
	var bh := sz.y + 100.0
	var r := Rect2(640.0 - bw * 0.5, y, bw, bh)
	Kit.plate(ci, r)
	ci.draw_string(font, Vector2(r.position.x + 32.0, r.position.y + 20.0 + font.get_ascent(20)), who, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.62, 0.3, 0.08))
	ci.draw_multiline_string(font, Vector2(r.position.x + 32.0, r.position.y + 48.0 + font.get_ascent(fs)), say, HORIZONTAL_ALIGNMENT_LEFT, inner, fs, 4, Color(0.42, 0.25, 0.11))
	Kit.on_button = false
	return r


## Dế Mèn trên đường chạy: chờ ở màn giới thiệu thì đứng nghỉ (idle); nhảy dùng ảnh cũ; giữ cúi thì hạ người
## (dip, 85 ms) rồi chạy cúi (low, đổi ô theo quãng đường); thả cúi thì đứng lên (dip, 115 ms) rồi chạy thẳng.
## Ong đã ở sát khi vừa bấm cúi thì vào thẳng thế thấp, khỏi chờ hạ người.
static func _hero_run(ci: CanvasItem, s: ChaseSim, at: Vector2) -> void:
	if not s.ground:
		var frame := 1 if s.v > 400.0 * ChaseSim.RUN_K else (2 if s.v > 0.0 else (3 if s.v > -460.0 * ChaseSim.RUN_K else 4))
		_runner(ci, at, VillageView.HERO_W, "jump", frame)
	elif s.duck:
		if s.duck_t < DIP_DOWN and not _wasp_close(s):
			Clip.draw(ci, tex("dip.png"), "dip", mini(1, int(s.duck_t / DIP_DOWN * 2.0)), at, SPRINT_SCALE)
		else:
			Clip.draw_pos(ci, tex("low.png"), "low", Clip.pos_phase("low", s.d / LOW_STRIDE / 6.0), at, SPRINT_SCALE)
	elif s.rise_t < DIP_UP:
		Clip.draw(ci, tex("dip.png"), "dip", 1 - mini(1, int(s.rise_t / DIP_UP * 2.0)), at, SPRINT_SCALE)
	else:
		_sprint(ci, at, s.d / SPRINT_STRIDE)


static func _wasp_close(s: ChaseSim) -> bool:
	var i := s.next_obstacle()
	return i >= 0 and ChaseSim.is_high(i) and ChaseSim.obstacle_x(i) - s.d < WASP_NEAR


## Dế Mèn đứng nghỉ (idle V4, quay mặt phải; dir -1 thì lật), chân ở `at`.
static func _idle(ci: CanvasItem, at: Vector2, scale: float, t: float, dir: int = 1) -> void:
	Clip.draw_idle(ci, tex("idle.png"), at, scale, t, dir < 0)


## Dế Mèn chạy bằng atlas sprint; `phase` tính theo quãng đường (một vòng chân = 1,0).
static func _sprint(ci: CanvasItem, at: Vector2, phase: float) -> void:
	Clip.draw_pos(ci, tex("sprint.png"), "sprint", Clip.pos_phase("sprint", phase), at, SPRINT_SCALE)


## Dế Mèn đi bộ (ô 320, ba tư thế mỗi bước); `dist` là quãng đường đã đi, nhịp chân tính theo đó nên không trượt.
static func _walker(ci: CanvasItem, at: Vector2, size: float, dist: float, dir: int = 1) -> void:
	_walker_steps(ci, at, size, dist / (VillageView.STEP_FRAC * size), dir)


## Như _walker nhưng nhận thẳng số bước đã đi (lẻ), cho màn mà cỡ vẽ đổi theo độ sâu: chia quãng đường tổng cho cỡ hiện tại
## thì mỗi lần cỡ đổi một chút nhịp chân nhảy cả bước.
static func _walker_steps(ci: CanvasItem, at: Vector2, size: float, steps: float, dir: int = 1) -> void:
	DuelView._set_local(ci, Transform2D(0.0, Vector2(dir, 1.0), 0.0, at))
	VillageView.walk_draw(ci, VillageView.tex("hero/walk_right.webp"), steps, Rect2(-size * 0.5, -size * 0.96, size, size))
	DuelView._set_local(ci, Transform2D.IDENTITY)


static func _runner(ci: CanvasItem, at: Vector2, size: float, pose: String, frame: int, dir: int = 1) -> void:
	DuelView._set_local(ci, Transform2D(0.0, Vector2(dir, 1.0), 0.0, at))
	ci.draw_texture_rect_region(VillageView.tex("hero/%s_right.webp" % pose), Rect2(-size * 0.5, -size * 0.96, size, size), Rect2(320.0 * float(frame % 3), 320.0 * float(frame / 3), 320, 320))
	DuelView._set_local(ci, Transform2D.IDENTITY)


static func _cap(ci: CanvasItem, font: Font, label: String, x: float, y: float, w: float) -> void:
	DuelView._rect(ci, x, y, w, 52, 24)
	DuelView._text(ci, font, label, x, y, 21)


## Hai mũi tên đi trái, phải (trong hang và trên cánh đồng).
static func _walk_buttons(ci: CanvasItem, held: Dictionary, hits: Array) -> void:
	hits.append({"id": "left", "rect": Rect2(0, 130, 146, 590)})
	hits.append({"id": "right", "rect": Rect2(146, 130, 334, 590)})
	PadView.draw(ci, "left", held.get("left", false))
	PadView.draw(ci, "right", held.get("right", false))


static func _pause_button(ci: CanvasItem, hits: Array) -> void:
	PadView.draw(ci, "pause")
	hits.append({"id": "pause", "rect": PadView.rect("pause").grow(20.0)})
