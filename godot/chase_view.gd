class_name ChaseView
## Vẽ đoạn đuổi bắt (hệ 1280 x 720), chuyển từ mã vẽ trong kit của họa sĩ (flight.js): đường Gốc
## Đa, hang rễ đa, màn mở chương II. Nút và chữ dùng chung với võ đài (DuelView).
##
## `hits` nhận {id, rect}; nút nằm sau đè nút nằm trước. Ảnh cuộn có phần tràn ra ngoài khung,
## nơi gọi phủ viền đen sau khi vẽ.

const W := 1280.0
const H := 720.0
const DIM := Color("10282ff5")
const GROUND_Y := 514.0

static var _cache := {}


static func tex(file: String) -> Texture2D:
	if not _cache.has(file):
		_cache[file] = load("res://art/chase/" + file)
	return _cache[file]


static func draw(ci: CanvasItem, font: Font, s: ChaseSim, held: Dictionary, hits: Array, xform: Transform2D) -> void:
	DuelView.begin(xform)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	match s.mode:
		"fall", "climb":
			_cave(ci, font, s, held, hits)
		"sunrise", "chapter":
			_chapter(ci, font, s, hits)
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

## Nền cuộn: ghép ảnh xuôi rồi ảnh lật để không lộ mối nối.
static func _scroll(ci: CanvasItem, s: ChaseSim) -> void:
	var track := tex("track.webp")
	var src := Rect2(202, 0, 1252, 940)
	var off := fmod(s.d * 0.18, 2560.0)
	ci.draw_texture_rect_region(track, Rect2(-off, 0, 1281, H), src)
	DuelView._set_local(ci, Transform2D(0.0, Vector2(-1, 1), 0.0, Vector2(2560.0 - off, 0)))
	ci.draw_texture_rect_region(track, Rect2(0, 0, 1281, H), src)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	if off > 1280.0:
		ci.draw_texture_rect_region(track, Rect2(2560.0 - off, 0, 1281, H), src)
	for i in 27:
		var at := fposmod(i * 177.0 - s.d, 1400.0) - 40.0
		DuelView._ellipse(ci, at, 465.0 + float((i * 133) % 90), 3.0 + i % 8, 1.7, Color("7b482342"))


static func _road(ci: CanvasItem, font: Font, s: ChaseSim, held: Dictionary, hits: Array) -> void:
	var brief := s.mode == "brief"
	if brief:
		ci.draw_texture_rect(tex("track.webp"), Rect2(0, 0, W, H), false)
	else:
		_scroll(ci, s)
	var caught := s.mode == "snatch"
	var a := clampf(s.time / 0.45, 0.0, 1.0) if caught else 0.0
	var lift := clampf((s.time - 0.45) / 1.2, 0.0, 1.0) if caught else 0.0
	var at := Vector2(ChaseSim.HERO_X + lift * 420.0, GROUND_Y - s.y * (1.0 - a) - lift * 580.0)
	if not brief:
		for i in ChaseSim.PATTERN.length():
			var ox := ChaseSim.obstacle_x(i) - s.d
			if ox > 1360.0 or ox < -80.0:
				continue
			DuelView._ellipse(ci, ox, GROUND_Y, 49, 9, Color("56371842"))
			if ChaseSim.is_high(i):
				_sprite(ci, "wasp.png", ox, 407.0 + 4.0 * sin(s.t * 8.0), 137.0)
			else:
				_sprite(ci, "burr.png", ox, 518.0, 121.0)
	DuelView._ellipse(ci, ChaseSim.HERO_X, GROUND_Y, 45, 9, Color("4e210d55"))
	# Lão Chả bay phía sau, mỗi lần vấp lại sát hơn; tới lúc gắp thì sà xuống.
	var tip := 309.0 + mini(2, s.miss) * 37.0 + sin(s.t * 4.0) * 8.0
	_bird(ci, s, lerpf(tip, at.x - 4.0, a), lerpf(336.0 + sin(s.t * 5.0) * 19.0, at.y - 112.0, a), 284.0)
	var pose := "walk"
	var frame := int(floor(s.d / 34.0)) % 6
	if caught or not s.ground:
		pose = "jump"
		frame = 2 if caught else (1 if s.v > 400.0 else (2 if s.v > 0.0 else (3 if s.v > -460.0 else 4)))
	elif s.duck:
		pose = "sit"
		frame = 4
	_runner(ci, at, 163.0, pose, frame)
	if caught:
		_cap(ci, font, Lang.t("chase_caught"), 640, 625, 460)
		return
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
	DuelView._btn(ci, font, hits, "practice", Lang.t("chase_practice"), 1018, 628, 245)


# ---------------------------------------------------------------- Hang Rễ Đa

static func _cave(ci: CanvasItem, font: Font, s: ChaseSim, held: Dictionary, hits: Array) -> void:
	var cam := 0.0 if s.mode == "fall" else clampf(s.y - 120.0, 0.0, ChaseSim.TOP - 340.0)
	# Tranh hang trải cao 2100; chỉ lấy đúng phần đang nằm trong khung.
	var cave := tex("cave.webp")
	var top := H - 2100.0 + cam / (ChaseSim.TOP - 340.0) * 1380.0
	var k := cave.get_height() / 2100.0
	ci.draw_texture_rect_region(cave, Rect2(0, 0, W, H), Rect2(0, -top * k, cave.get_width(), H * k))
	for i in ChaseSim.STEPS.size():
		var py := 564.0 - i * ChaseSim.RISE + cam
		if py < -50.0 or py >= 736.0:
			continue
		var px := ChaseSim.STEPS[i]
		ci.draw_texture_rect(tex("platform.png"), Rect2(px - 125.0, py - 8.0, 250, 40), false)
		if i % 4 == 0:
			DuelView._ellipse(ci, px, py + 17.0, 13, 13, DuelView.NAVY, DuelView.GOLD)
			DuelView._text(ci, font, str(i) if i > 0 else "·", px, py + 17.0, 15, DuelView.GOLD)
	var frame := 0
	if not s.ground:
		frame = 2 if s.v > 0.0 else 4
	elif s.moving:
		frame = int(floor(s.t * 10.0)) % 6
	_runner(ci, Vector2(s.x, 564.0 - s.y + cam), 116.0, "walk" if s.ground else "jump", frame, s.face)
	if s.mode == "fall":
		_bird(ci, s, 636.0 - 300.0 * s.time, 47.0 - 145.0 * s.time, 255.0)
		return
	_cap(ci, font, Lang.tf("chase_cave", [s.level]), 208, 55, 342)
	_cap(ci, font, Lang.tf("chase_mark", [s.checkpoint]), 985, 55, 213)
	hits.append({"id": "left", "rect": Rect2(0, 130, 181, 590)})
	hits.append({"id": "right", "rect": Rect2(181, 130, 299, 590)})
	hits.append({"id": "jump", "rect": Rect2(480, 130, 800, 590)})
	_arrow(ci, font, -1.0, "A", 100, 636, 132, bool(held.get("left", false)))
	_arrow(ci, font, 1.0, "D", 256, 636, 132, bool(held.get("right", false)))
	_control(ci, font, Lang.t("chase_jump"), Lang.t("chase_jump_key"), 1111, 633, 220, not s.ground)
	if s.highest == 0:
		_cap(ci, font, Lang.t("chase_tip"), 660, 650, 500)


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
	DuelView._btn(ci, font, hits, "leave", Lang.t("road_back"), 500, 623, 236)
	DuelView._btn(ci, font, hits, "again", Lang.t("road_again"), 780, 623, 236, true)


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
