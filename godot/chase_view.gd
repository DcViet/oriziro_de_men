class_name ChaseView
## Vẽ đoạn đuổi bắt (hệ 1280 x 720), chuyển từ mã vẽ trong kit của họa sĩ (Goc_Da_Parallax_Kit:
## flight.js, parallax.js): đường Gốc Đa nhiều lớp trượt khác tốc độ, cảnh Lão Chả gắp khăn, hang
## rễ đa, màn mở chương II. Nút và chữ dùng chung với võ đài (DuelView).
##
## `hits` nhận {id, rect}; nút nằm sau đè nút nằm trước. Ảnh cuộn có phần tràn ra ngoài khung,
## nơi gọi phủ viền đen sau khi vẽ.

const W := 1280.0
const H := 720.0
const DIM := Color("10282ff5")
const GROUND_Y := 514.0
## Tốc độ từng lớp so với mặt đường (parallax.js của kit).
const RATIOS := {"valley": 0.032, "paddies": 0.084, "flowers": 0.28, "banyan": 0.44, "flags": 0.65, "path": 1.0, "leaves": 1.16}
## Đầu mỏ dưới trên ô ảnh chim 744 x 608 và khớp mỏ để há ra.
const BIRD_CELL := Vector2(744, 608)
const JAW: Array[Vector2] = [Vector2(573, 305), Vector2(733, 305), Vector2(733, 331), Vector2(591, 320)]
const HINGE := Vector2(579, 305)
## Điểm khăn nằm trong mỏ: mọi phép xoay, phóng của cảnh gắp quay quanh đây.
const BILL := Vector2(694, 306)
## Bốn tư thế đung đưa (dangle.png 2 x 2), thứ tự đổi và chỗ khăn trong từng ô 627 x 627.
const SWING: Array[int] = [0, 0, 1, 2, 1, 3, 2, 1, 2, 3, 0, 2]
const KNOT_X: Array[float] = [63.0, 41.0, 60.0, 40.0]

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
		"sunrise", "chapter":
			_chapter(ci, font, s, hits)
		"field":
			_field(ci, font, s, held, hits)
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
		DuelView._btn(ci, font, hits, "leave", Lang.t("road_back"), 640, 425, 260)


# ---------------------------------------------------------------- đường Gốc Đa

## Một dải ảnh lát ngang; x là quãng đã trượt.
static func _strip(ci: CanvasItem, file: String, x: float, y: float, w: float, h: float) -> void:
	var a := tex(file)
	var pos := -fposmod(x, w)
	while pos < W:
		ci.draw_texture_rect(a, Rect2(pos, y, w + 0.65, h), false)
		pos += w


## Cảnh đường theo quãng đã chạy d: xa trượt chậm, gần trượt nhanh.
static func _scroll(ci: CanvasItem, s: ChaseSim, d: float) -> void:
	ci.draw_texture_rect(tex("valley.webp"), Rect2(-d * RATIOS["valley"], -107, 1800, 900), false)
	_strip(ci, "paddies.webp", d * RATIOS["paddies"], 332, 1650, 252)
	_strip(ci, "flowers.webp", d * RATIOS["flowers"], 309, 1220, 137)
	if d < 2100.0:
		ci.draw_texture_rect(tex("banyan.webp"), Rect2(-224.0 - d * RATIOS["banyan"], -61, 1100, 528), false)
	# Nấm và cờ đuôi nheo rải dọc đường, cờ phấp phới.
	for j in 12:
		var x: float = 90.0 + j * 942.0 + sin(j * 2.0) * 154.0 - d * RATIOS["flags"]
		if x < -220.0 or x > 1300.0:
			continue
		ci.draw_texture_rect(tex("fungi.webp"), Rect2(x + 128.0, 394, 70, 52), false)
		DuelView._set_local(ci, Transform2D(0.022 * sin(3.0 * s.t + j), Vector2(x, 447)))
		ci.draw_texture_rect(tex("redFlag.webp" if j % 2 == 1 else "tealFlag.webp"), Rect2(-22, -145, 132, 145), false)
		DuelView._set_local(ci, Transform2D.IDENTITY)
	ci.draw_rect(Rect2(0, 580, W, 140), Color("103937"))
	_strip(ci, "path.webp", d * RATIOS["path"], 429, 1230, 181)
	for i in 31:
		var at := fposmod(i * 177.0 - d, 1400.0) - 40.0
		DuelView._ellipse(ci, at, 465.0 + float((i * 131) % 90), 3.0 + i % 8, 1.7, Color("7b482342"))
	_strip(ci, "leaves.webp", d * RATIOS["leaves"] + 178.0, 581, 1170, 161)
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
			DuelView._ellipse(ci, x, GROUND_Y, 49, 9, Color("56371842"))
		if ChaseSim.is_high(i):
			_sprite(ci, "wasp.png", x, 407.0 + (4.0 * sin(s.t * 8.0) if bob else 0.0), 137.0)
		else:
			_sprite(ci, "burr.png", x, 518.0, 121.0)


static func _road(ci: CanvasItem, font: Font, s: ChaseSim, held: Dictionary, hits: Array) -> void:
	var brief := s.mode == "brief"
	_scroll(ci, s, s.d)
	if not brief:
		_obstacles(ci, s, s.d, 1360.0, true)
	DuelView._ellipse(ci, ChaseSim.HERO_X, GROUND_Y, 45, 9, Color("4e210d55"))
	# Lão Chả bay phía sau, mỗi lần vấp lại sát hơn.
	var tip := 309.0 + mini(2, s.miss) * 37.0 + sin(s.t * 4.0) * 8.0
	_bird(ci, s, tip, 336.0 + sin(s.t * 5.0) * 19.0, 284.0)
	var pose := "walk"
	var frame := int(floor(s.d / 34.0)) % 6
	if not s.ground:
		pose = "jump"
		frame = 1 if s.v > 400.0 else (2 if s.v > 0.0 else (3 if s.v > -460.0 else 4))
	elif s.duck:
		pose = "sit"
		frame = 4
	_runner(ci, Vector2(ChaseSim.HERO_X, GROUND_Y - s.y), 163.0, pose, frame)
	if s.flash > 0.0:
		ci.draw_rect(Rect2(0, 0, W, H), Color(0.92, 0.26, 0.04, s.flash * 0.38))
		_cap(ci, font, Lang.t("chase_trip"), 406, 249, 170)
	if brief:
		_brief(ci, font, hits)
		return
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
	_control(ci, font, Lang.t("chase_duck"), Lang.t("chase_duck_key"), 172, 630, 225, s.duck or bool(held.get("down", false)))
	_control(ci, font, Lang.t("chase_jump"), Lang.t("chase_jump_key"), 1108, 630, 225, not s.ground)
	var i := s.next_obstacle()
	if i >= 0 and ChaseSim.obstacle_x(i) - s.d > 352.0 and ChaseSim.obstacle_x(i) - s.d < 815.0:
		_cap(ci, font, Lang.t("chase_hint_duck" if ChaseSim.is_high(i) else "chase_hint_jump"), 640, 632, 207)


static func _brief(ci: CanvasItem, font: Font, hits: Array) -> void:
	DuelView._rect(ci, 640, 113, 800, 173, 29, DIM, DuelView.GOLD)
	DuelView._text(ci, font, Lang.t("chase_title"), 640, 68, 37, DuelView.GOLD)
	DuelView._text(ci, font, Lang.t("chase_rule1"), 640, 119, 24)
	DuelView._text(ci, font, Lang.t("chase_rule2"), 640, 158, 19)
	_sprite(ci, "burr.png", 750, 515, 120.0)
	_sprite(ci, "wasp.png", 1055, 402, 135.0)
	DuelView._btn(ci, font, hits, "leave", Lang.t("road_back"), 258, 628, 220)
	DuelView._btn(ci, font, hits, "run", Lang.t("chase_run"), 640, 628, 259, true)
	DuelView._btn(ci, font, hits, "watch", Lang.t("chase_watch"), 1018, 628, 245)
	DuelView._btn(ci, font, hits, "siege", Lang.t("td_button"), 640, 248, 340)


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
	_scroll(ci, s, d)
	_obstacles(ci, s, d, 1450.0, false)
	if fade > 0.0:
		var cave := tex("cave.webp")
		ci.draw_texture_rect_region(cave, Rect2(0, 0, W, H), Rect2(0, 0, cave.get_width(), H * cave.get_height() / 2100.0), Color(1, 1, 1, fade))
	if time < close:
		var x := ChaseSim.HERO_X + 35.0 * dive
		DuelView._ellipse(ci, x, GROUND_Y, 43, 8, Color("35211958"))
		_runner(ci, Vector2(x, GROUND_Y - s.y * (1.0 - dive)), 163.0, "walk", int(floor(time * 12.0)) % 6)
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
		var frame := 0
		if not s.ground:
			frame = 2 if s.v > 0.0 else 4
		elif s.moving:
			frame = int(floor(s.t * 10.0)) % 6
		_runner(ci, hero, 116.0, "walk" if s.ground else "jump", frame, s.face)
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
	hits.append({"id": "left", "rect": Rect2(0, 130, 181, 590)})
	hits.append({"id": "right", "rect": Rect2(181, 130, 299, 590)})
	hits.append({"id": "jump", "rect": Rect2(480, 130, 800, 590)})
	_arrow(ci, font, -1.0, "A", 100, 636, 132, bool(held.get("left", false)))
	_arrow(ci, font, 1.0, "D", 256, 636, 132, bool(held.get("right", false)))
	_control(ci, font, Lang.t("chase_jump"), Lang.t("chase_jump_key"), 1111, 633, 220, not s.ground)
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
		_runner(ci, hero, 116.0, "jump", 4, s.face)
	var opening := 0.54 * _ease((time - 0.05) / 0.2) * (1.0 - _ease((time - 0.36) / 0.12))
	_grip(ci, at, 270.0, 0.3 * sin(PI * clampf(time / ChaseSim.THROW_GRAB, 0.0, 1.0)), opening, s.t, grabbed, 0.72)


# ---------------------------------------------------------------- chương II

static func _chapter(ci: CanvasItem, font: Font, s: ChaseSim, hits: Array) -> void:
	ci.draw_texture_rect(tex("field.webp"), Rect2(0, 0, W, H), false)
	var walking := s.mode == "sunrise"
	var at := 160.0 + (minf(s.time * 193.0, 310.0) if walking else 310.0)
	_runner(ci, Vector2(at, 505), 160.0, "walk", int(floor(s.time * 12.0)) % 6 if walking else 0)
	if walking:
		return
	DuelView._rect(ci, 640, 156, 668, 181, 30, DIM, DuelView.GOLD)
	DuelView._text(ci, font, Lang.t("chase_ch2"), 640, 111, 22, DuelView.GOLD)
	DuelView._text(ci, font, Lang.t("chase_valley"), 640, 163, 41)
	DuelView._text(ci, font, Lang.t("chase_out_cave" if s.miss >= ChaseSim.MISSES else "chase_out_road"), 640, 211, 21, DuelView.MINT)
	if s.first_win:
		_cap(ci, font, Lang.t("road_xp"), 640, 280, 380)
	_cap(ci, font, Lang.t("chase_spore"), 640, 554, 300)
	DuelView._btn(ci, font, hits, "leave", Lang.t("road_back"), 320, 623, 220)
	DuelView._btn(ci, font, hits, "again", Lang.t("road_again"), 570, 623, 220)
	DuelView._btn(ci, font, hits, "walk", Lang.t("chase_walk"), 890, 623, 330, true)


# ---------------------------------------------------------------- cánh đồng về Gốc Đa

## Phần dưới (lúa, cỏ, đất) của field.webp trượt cùng bước chân: lấy khúc giữa ảnh, lát xen kẽ
## lật gương cho khỏi lộ mối; mép trên mờ dần vào nền trời trượt chậm.
static func _paddy_front(ci: CanvasItem, cam: float) -> void:
	var a := tex("field.webp")
	var w := 1010.0 * W / 1672.0
	var left := 330.0 / 1672.0
	var right := 1340.0 / 1672.0
	var i := int(floor(cam / w))
	while i * w - cam < W:
		var x := i * w - cam
		var u0 := left if i % 2 == 0 else right
		var u1 := right if i % 2 == 0 else left
		for band in [[405.0, 455.0, 0.0, 1.0], [455.0, H, 1.0, 1.0]]:
			var pts := PackedVector2Array([Vector2(x, band[0]), Vector2(x + w + 0.6, band[0]), Vector2(x + w + 0.6, band[1]), Vector2(x, band[1])])
			var cols := PackedColorArray([Color(1, 1, 1, band[2]), Color(1, 1, 1, band[2]), Color(1, 1, 1, band[3]), Color(1, 1, 1, band[3])])
			var uvs := PackedVector2Array([Vector2(u0, band[0] / H), Vector2(u1, band[0] / H), Vector2(u1, band[1] / H), Vector2(u0, band[1] / H)])
			ci.draw_polygon(pts, cols, uvs, a)
		i += 1


static func _field(ci: CanvasItem, font: Font, s: ChaseSim, held: Dictionary, hits: Array) -> void:
	var cam := clampf(s.x - 480.0, 0.0, ChaseSim.FIELD_END - 800.0)
	var ground := 505.0
	ci.draw_texture_rect(tex("field.webp"), Rect2(-cam * 0.1, 0, 1470, 827), false)
	_paddy_front(ci, cam)
	# Gốc Đa ở cuối đường, cửa hang ngay chỗ Dế Mèn dừng lại.
	var door := ChaseSim.FIELD_END + 70.0 - cam
	if door < W + 500.0:
		ci.draw_texture_rect(tex("banyan.webp"), Rect2(door - 1140.0 * 925.0 / 1774.0, ground + 6.0 - 570.0 * 845.0 / 887.0, 1140, 570), false)
	for j in 4:
		var x := 620.0 + j * 520.0 - cam
		if x < -100.0 or x > W + 100.0:
			continue
		DuelView._set_local(ci, Transform2D(0.02 * sin(3.0 * s.t + j), Vector2(x, ground)))
		ci.draw_texture_rect(tex("redFlag.webp" if j % 2 == 1 else "tealFlag.webp"), Rect2(-15, -100, 92, 100), false)
		DuelView._set_local(ci, Transform2D.IDENTITY)
	_runner(ci, Vector2(s.x - cam, ground), 160.0, "walk", int(floor(s.t * 10.0)) % 6 if s.moving else 0, s.face)
	DuelView._rect(ci, 243, 57, 412, 78, 24)
	DuelView._text(ci, font, Lang.t("field_name"), 64, 40, 22, DuelView.IVORY, -1)
	var done := (s.x - ChaseSim.FIELD_START) / (ChaseSim.FIELD_END - ChaseSim.FIELD_START)
	DuelView._bar(ci, 63, 76, 356, 12, done, DuelView.MINT)
	var line := "field_1" if done < 0.45 else ("field_2" if done < 1.0 else "field_3")
	DuelView._rect(ci, 640, 160, 640, 60, 26, DIM, DuelView.GOLD)
	DuelView._text(ci, font, Lang.t(line), 640, 160, 22)
	if s.arrived():
		DuelView._btn(ci, font, hits, "siege", Lang.t("field_go"), 890, 630, 340, true)
	else:
		hits.append({"id": "left", "rect": Rect2(0, 130, 181, 590)})
		hits.append({"id": "right", "rect": Rect2(181, 130, 299, 590)})
		_arrow(ci, font, -1.0, "A", 100, 636, 130, held.get("left", false))
		_arrow(ci, font, 1.0, "D", 256, 636, 130, held.get("right", false))


# ---------------------------------------------------------------- hình dùng chung

## Ảnh đứng trên điểm (x, y): tâm ngang, chân ở đáy.
static func _sprite(ci: CanvasItem, file: String, x: float, y: float, w: float) -> void:
	var a := tex(file)
	var h := w * a.get_height() / float(a.get_width())
	ci.draw_texture_rect(a, Rect2(x - w * 0.5, y - h, w, h), false)


## Lão Chả, neo theo đầu mỏ (727, 306 trên ô 744 x 608 của kit).
static func _bird(ci: CanvasItem, s: ChaseSim, tip: float, y: float, w: float) -> void:
	var a := tex("up.png" if sin(s.t * 16.0) > 0.0 else "down.png")
	var h := w * a.get_height() / float(a.get_width())
	ci.draw_texture_rect(a, Rect2(tip - w * 727.0 / 744.0, y - h * 306.0 / 608.0, w, h), false)


static func _runner(ci: CanvasItem, at: Vector2, size: float, pose: String, frame: int, dir: int = 1) -> void:
	DuelView._set_local(ci, Transform2D(0.0, Vector2(dir, 1.0), 0.0, at))
	ci.draw_texture_rect_region(VillageView.tex("hero/%s_right.webp" % pose), Rect2(-size * 0.5, -size * 0.96, size, size), Rect2(320.0 * float(frame % 3), 320.0 * float(frame / 3), 320, 320))
	DuelView._set_local(ci, Transform2D.IDENTITY)


static func _cap(ci: CanvasItem, font: Font, label: String, x: float, y: float, w: float) -> void:
	DuelView._rect(ci, x, y, w, 52, 24)
	DuelView._text(ci, font, label, x, y, 21)


## Nút lớn hai dòng: tên và phím.
static func _control(ci: CanvasItem, font: Font, label: String, key: String, x: float, y: float, w: float, on: bool) -> void:
	DuelView._rect(ci, x, y + 5.0, w, 72, 32, Color("332314"), DuelView.GOLD)
	DuelView._rect(ci, x, y, w, 72, 32, Color("bd5024") if on else Color("103b40"), DuelView.GOLD, 3)
	DuelView._text(ci, font, label, x, y - 9.0, 23)
	DuelView._text(ci, font, key, x, y + 16.0, 15, DuelView.GOLD)


static func _arrow(ci: CanvasItem, font: Font, dir: float, key: String, x: float, y: float, w: float, on: bool) -> void:
	_control(ci, font, "", key, x, y, w, on)
	var tip := Vector2(x + dir * 13.0, y - 9.0)
	ci.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-dir * 24.0, -13.0), tip + Vector2(-dir * 24.0, 13.0)]), DuelView.IVORY)


static func _pause_button(ci: CanvasItem, hits: Array) -> void:
	DuelView._rect(ci, 1201, 54, 75, 52, 24)
	for x in [1190.0, 1205.0]:
		DuelView._rect(ci, x + 3.0, 54, 7, 22, 2, DuelView.IVORY, Color.TRANSPARENT)
	hits.append({"id": "pause", "rect": Rect2(1160, 18, 90, 72)})
