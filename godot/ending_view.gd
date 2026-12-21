class_name EndingView
## Vẽ đoạn kết (hệ 1280 x 720). Bối cảnh ăn mừng là cây đa trong hill.webp; thành phố dưới đất là
## bản đồ 2,5D của họa sĩ (art/ending/city.webp). art/ending/termite.png là ảnh tạm (kiến trinh sát
## nhuộm trắng ngà) cho tới khi họa sĩ vẽ chú mối. Vết nứt, mảnh bản đồ rách không vẽ bằng code:
## chờ tranh của họa sĩ.

const W := 1280.0
const H := 720.0
## Chỗ chú mối trồi lên, dưới rễ cây đa.
const TERMITE_AT := Vector2(432, 602)

## Giữ tham chiếu ảnh: nạp trong lúc vẽ rồi buông thì ảnh bị giải phóng, chỉ còn mảng trắng.
static var _cache := {}


static func tex(file: String) -> Texture2D:
	if not _cache.has(file):
		_cache[file] = load("res://art/ending/" + file)
	return _cache[file]


static func draw(ci: CanvasItem, font: Font, e: EndingSim, hits: Array, xform: Transform2D) -> void:
	DuelView.begin(xform)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	match e.step:
		"credits":
			_party(ci, font, e, Vector2.ZERO)
			_credits(ci, font, e, hits)
		"city", "title", "soon":
			_city(ci, font, e, hits)
		_:
			_village(ci, font, e)
	# Nhịp có lời không tự chạy: chạm để tiếp tục, hoặc Bỏ qua.
	if e.step in EndingSim.WAIT_TAP:
		hits.append({"id": "next", "rect": Rect2(0, 0, W, H)})
		if e.t >= e.tap_need():
			DuelView._text(ci, font, Lang.t("end_tap"), 640, 142, 18, DuelView.MINT)
		DuelView._btn(ci, font, hits, "skip", Lang.t("end_skip"), 1140, 640, 200)


# ---------------------------------------------------------------- ăn mừng, rung chuyển, chú mối

static func _village(ci: CanvasItem, font: Font, e: EndingSim) -> void:
	var shake := Vector2.ZERO
	if e.step == "quake":
		var power := 11.0 * minf(1.0, e.t / 0.6)
		shake = Vector2(sin(e.elapsed * 61.0), cos(e.elapsed * 47.0)) * power
	_party(ci, font, e, shake)
	match e.step:
		"party":
			_caption(ci, font, "end_party", clampf(e.t * 2.0, 0.0, 1.0))
		"quake":
			_caption(ci, font, "end_quake" if e.t < 1.7 else "end_crack", 1.0)
		"termite":
			_caption(ci, font, "end_crack", 1.0)
		"plea":
			DuelView._rect(ci, 640, 140, 940, 128, 28, Color("102630f7"), DuelView.GOLD, 3)
			DuelView._rect(ci, 312, 76, 270, 40, 18, Color("83362c"), DuelView.GOLD)
			DuelView._text(ci, font, Lang.t("end_who"), 312, 76, 19)
			DuelView._text(ci, font, Lang.t("end_plea"), 640, 134, 28)
			DuelView._text(ci, font, Lang.t("end_tap"), 640, 182, 16, DuelView.MINT)


static func _caption(ci: CanvasItem, font: Font, key: String, a: float) -> void:
	if a <= 0.0:
		return
	DuelView._rect(ci, 640, 92, 700, 62, 26, Color(0.06, 0.15, 0.19, 0.95 * a), Color(DuelView.GOLD, a))
	DuelView._text(ci, font, Lang.t(key), 640, 92, 25, Color(DuelView.IVORY, a))


## Cả làng trên đường dưới gốc đa. Trước khi đất rung thì nhảy mừng, sau đó đứng sững.
static func _party(ci: CanvasItem, font: Font, e: EndingSim, shake: Vector2) -> void:
	var happy := e.step in ["credits", "party"]
	ci.draw_texture_rect(ChaseView.tex("hill.webp"), Rect2(shake - Vector2(16, 9), Vector2(W + 32, H + 18)), false)
	var hop := func(i: int, high: float) -> float:
		return -high * absf(sin(e.elapsed * 4.2 + i * 1.3)) if happy else 0.0
	var walkers := [["moth", 668.0, 508.0, 108.0], ["ant", 1096.0, 512.0, 118.0], ["bee", 1188.0, 542.0, 110.0], ["lady", 990.0, 548.0, 116.0]]
	var i := 0
	for w in walkers:
		var a := RoadView.tex("%s.png" % w[0])
		var h: float = w[3]
		var wide := h * a.get_width() / float(a.get_height())
		var at := Vector2(w[1], w[2]) + shake
		DuelView._ellipse(ci, at.x, at.y, 30, 9, Color("31182345"))
		DuelView._set_local(ci, Transform2D(0.0, at + Vector2(0, hop.call(i, 20.0))))
		ci.draw_texture_rect(a, Rect2(-wide * 0.5, -h, wide, h), false)
		DuelView._set_local(ci, Transform2D.IDENTITY)
		i += 1
	# Dế Mèn, Dế Chũi, Xén Tóc.
	var hero := Vector2(575, 556) + shake
	DuelView._ellipse(ci, hero.x, hero.y, 46, 11, Color("31182355"))
	var frame := int(e.elapsed * 9.0) % 6 if happy else 0
	ci.draw_texture_rect_region(VillageView.tex("hero/%s_right.webp" % ("jump" if happy else "walk")), Rect2(hero.x - 104, hero.y - 200 + hop.call(5, 30.0), 208, 208), Rect2(320.0 * (frame % 3), 320.0 * (frame / 3), 320, 320))
	for k in 2:
		var at := Vector2([790.0, 885.0][k], [552.0, 516.0][k]) + shake
		var d: float = [205.0, 215.0][k]
		DuelView._ellipse(ci, at.x, at.y, 44, 11, Color("31182355"))
		var f := int(e.elapsed * 6.0 + k * 3) % 4 if happy else 0
		ci.draw_texture_rect_region(VillageView.tex_duel("anim%d.webp" % [1, 3][k]), Rect2(at.x - d * 0.5, at.y - d * 0.91 + hop.call(6 + k, 16.0), d, d), Rect2(480.0 * f, 0, 480, 480))
	if happy:
		# Hoa giấy lá rơi.
		for n in 46:
			var x := fposmod(n * 173.0 + sin(e.elapsed * 1.7 + n) * 40.0, W)
			var y := fposmod(n * 97.0 + e.elapsed * (60.0 + n % 7 * 12.0), H)
			var col: Color = [Color("ffd45a"), Color("ff7b5a"), Color("7ee8c4"), Color("fff6da")][n % 4]
			DuelView._set_local(ci, Transform2D(e.elapsed * 3.0 + n, Vector2(x, y)))
			ci.draw_rect(Rect2(-5, -3, 10, 6), col)
		DuelView._set_local(ci, Transform2D.IDENTITY)
	elif e.step == "quake":
		VillageView._tag(ci, font, "!", hero + Vector2(0, -206))
	if e.step == "termite" or e.step == "plea":
		_termite(ci, e, shake)


## Chú mối trồi lên từ dưới đất.
static func _termite(ci: CanvasItem, e: EndingSim, shake: Vector2) -> void:
	var up := clampf(e.t / 2.0, 0.0, 1.0) if e.step == "termite" else 1.0
	var at := TERMITE_AT + shake
	DuelView._ellipse(ci, at.x, at.y, 62, 13, Color("31182366"))
	var a := tex("termite.png")
	var h := 170.0
	var wide := h * a.get_width() / float(a.get_height())
	var seen := 0.25 + 0.75 * up
	var sway := 0.0 if e.step == "plea" else sin(e.t * 9.0) * 0.06
	DuelView._set_local(ci, Transform2D(0.1 + sway, at))
	ci.draw_texture_rect_region(a, Rect2(-wide * 0.5, -h * seen, wide, h * seen), Rect2(0, 0, a.get_width(), a.get_height() * seen), Color(1, 1, 1, clampf(up * 3.0, 0.0, 1.0)))
	DuelView._set_local(ci, Transform2D.IDENTITY)


# ---------------------------------------------------------------- chữ cuối game

static func _credits(ci: CanvasItem, font: Font, e: EndingSim, hits: Array) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.03, 0.08, 0.1, 0.78 * clampf(e.t * 1.5, 0.0, 1.0)))
	# Chữ trôi lên rồi dừng ở giữa màn.
	var lines := [["end_cr1", 54, DuelView.GOLD, 0.0], ["end_cr2", 28, DuelView.IVORY, 92.0], ["end_cr3", 24, DuelView.IVORY, 168.0], ["end_cr4", 24, DuelView.IVORY, 222.0], ["end_cr5", 28, DuelView.MINT, 318.0], ["end_cr6", 36, DuelView.GOLD, 410.0]]
	var top := maxf(150.0, 700.0 - e.t * 62.0)
	for l in lines:
		var y: float = top + l[3]
		if y < H + 40.0:
			DuelView._text(ci, font, Lang.t(l[0]), 640, y, l[1], l[2])
	DuelView._btn(ci, font, hits, "skip", Lang.t("end_skip"), 1140, 640, 200)


# ---------------------------------------------------------------- thành phố dưới đất, tên phần II

static func _city(ci: CanvasItem, font: Font, e: EndingSim, hits: Array) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color.BLACK)
	var since := e.t
	if e.step == "title":
		since += EndingSim.TIMES["city"]
	elif e.step == "soon":
		since += EndingSim.TIMES["city"] + EndingSim.TIMES["title"]
	var seen := clampf((since - 0.7) / 1.8, 0.0, 1.0)
	var zoom := 1.18 - 0.14 * clampf(since / 12.0, 0.0, 1.0)
	var dim := 1.0
	if e.step == "title":
		dim = 1.0 - 0.45 * clampf(e.t / 1.2, 0.0, 1.0)
	elif e.step == "soon":
		dim = 0.55
	var size := Vector2(W, H) * zoom
	ci.draw_texture_rect(tex("city.webp"), Rect2((Vector2(W, H) - size) * 0.5, size), false, Color(0.56 * dim, 0.46 * dim, 0.68 * dim, seen))
	# Đèn lồng trong thành và đốm sáng bay.
	for n in 40:
		var x := fposmod(n * 211.0 + sin(e.elapsed * 0.7 + n) * 30.0, W)
		var y := 130.0 + fposmod(n * 83.0 - e.elapsed * (8.0 + n % 5 * 3.0), 500.0)
		var glow := (0.35 + 0.3 * sin(e.elapsed * 2.0 + n)) * seen
		ci.draw_circle(Vector2(x, y), 7.0, Color(1.0, 0.72, 0.3, glow * 0.25))
		ci.draw_circle(Vector2(x, y), 2.2, Color(1.0, 0.86, 0.5, glow))
	match e.step:
		"city":
			_caption(ci, font, "end_deep", clampf((e.t - 2.2) * 1.5, 0.0, 1.0))
		"title", "soon":
			var a := 1.0 if e.step == "soon" else clampf((e.t - 0.3) * 1.2, 0.0, 1.0)
			DuelView._text(ci, font, Lang.t("end_title"), 640, 286, 60, Color(0.02, 0.01, 0.04, a * 0.9))
			DuelView._text(ci, font, Lang.t("end_title"), 640, 280, 60, Color(DuelView.GOLD, a))
			var b := 1.0 if e.step == "soon" else clampf((e.t - 1.6) * 1.2, 0.0, 1.0)
			DuelView._text(ci, font, Lang.t("end_begin"), 640, 362, 28, Color(DuelView.IVORY, b))
	if e.step == "soon":
		var c := clampf((e.t - 0.2) * 1.5, 0.0, 1.0)
		DuelView._text(ci, font, Lang.t("end_soon"), 640, 454, 36, Color(DuelView.MINT, c))
		if e.t > EndingSim.TAP_WAIT:
			DuelView._btn(ci, font, hits, "again", Lang.t("end_again"), 500, 590, 240)
			DuelView._btn(ci, font, hits, "leave", Lang.t("road_back"), 780, 590, 240, true)


