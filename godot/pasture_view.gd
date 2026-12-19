class_name PastureView
## Vẽ Bãi Cỏ Sương (hệ 1280 x 720), chuyển từ mã vẽ trong Bai_Co_Suong_Kit của họa sĩ (meadow.js).
## Nền 2.5D, cỏ non và giọt sương xếp theo chiều sâu (thấp hơn vẽ sau để đè lên). Nút và chữ dùng chung với võ đài.
## `hits` nhận {id, rect}; chạm ngoài nút là chạm vào mặt đất (PastureSim.tap).

const W := 1280.0
const H := 720.0
const PANEL := Color("122f30fa")
const HINT := Color("112e2bf2")
const SPARK := Color("fffce3")
const DEW_COL := Color("8eeaff")
const GRASS_COL := Color("bdeb79")
## Dế Mèn đứng nghỉ: tỉ lệ vẽ theo cỡ ô đi bộ (ô idle cao khoảng 437 điểm ảnh gốc, dáng đi chiếm khoảng 0,95 ô).
const IDLE_PER_SIZE := 0.00217

static var _cache := {}


static func tex(file: String) -> Texture2D:
	if not _cache.has(file):
		_cache[file] = load("res://art/pasture/" + file)
	return _cache[file]


## Hình cỏ, sương dùng bộ icon cũ (art/ui): bản của kit Bãi Cỏ Sương vẽ lệch phong cách nên không dùng.
## Ngoài bảng số liệu: cỏ non và giọt sương; trên mặt đất: bụi cỏ và lá đọng sương (như Đồi cỏ trước đây).
static func kind_icon(k: int) -> Texture2D:
	return ui("drop" if k == 1 else "grass")


static func ground_pic(k: int) -> Texture2D:
	return ui("leaf" if k == 1 else "grass")


static func ui(name: String) -> Texture2D:
	var key := "ui/" + name
	if not _cache.has(key):
		_cache[key] = load("res://art/ui/%s.png" % name)
	return _cache[key]


static func draw(ci: CanvasItem, font: Font, s: PastureSim, hits: Array, xform: Transform2D) -> void:
	DuelView.begin(xform)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	ci.draw_texture_rect(tex("meadow.webp"), Rect2(0, 0, W, H), false)
	# Ánh nắng lấp lánh trên dòng suối.
	for i in 13:
		var u := fposmod(s.age * 0.4 + float(i) * 0.213, 1.0)
		_shine(ci, 941.0 + 24.0 * sin(float(i) * 34.0) + u * 8.0, 355.0 + u * 315.0, 3.0 * sin(PI * u))
	if not s.route.is_empty():
		_route(ci, s)
	# Xếp theo chiều sâu: y nhỏ (xa) vẽ trước.
	var order: Array = []
	for i in PastureSim.SITES.size():
		if not s.flags.has(i):
			order.append([float(PastureSim.SITES[i][2]), i])
	order.append([s.pos.y, -1])
	order.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for o in order:
		if int(o[1]) < 0:
			_hero(ci, s)
		else:
			_item(ci, s, int(o[1]))
	for z in s.fx:
		_pop(ci, font, s, z)
	_hud(ci, font, s, hits)
	if s.done:
		_done(ci, font, s, hits)


## Vẽ hình vừa trong ô vuông cạnh d, tâm c (giữ tỉ lệ).
static func _icon(ci: CanvasItem, t: Texture2D, c: Vector2, d: float, col: Color = Color.WHITE) -> void:
	var k := d / float(maxi(t.get_width(), t.get_height()))
	var sz := Vector2(t.get_width(), t.get_height()) * k
	ci.draw_texture_rect(t, Rect2(c - sz * 0.5, sz), false, col)


static func _shine(ci: CanvasItem, x: float, y: float, r: float) -> void:
	if r < 0.8:
		return
	ci.draw_circle(Vector2(x, y), r * 1.5, Color(1.0, 0.93, 0.44, 0.18))
	# Sao tám cánh vẽ bằng tám tam giác quanh tâm (đa giác lõm dễ lỗi khi nhỏ).
	var c := Vector2(x, y)
	var pts: Array[Vector2] = []
	for i in 8:
		var ang := float(i) * PI / 4.0
		var k := r * 0.23 if i % 2 == 1 else r
		pts.append(Vector2(x + cos(ang) * k, y + sin(ang) * k * 1.23))
	for i in 8:
		ci.draw_colored_polygon(PackedVector2Array([c, pts[i], pts[(i + 1) % 8]]), SPARK)


static func _route(ci: CanvasItem, s: PastureSim) -> void:
	var last := s.pos
	for q in s.route:
		var l := PastureSim.gap(last, q)
		var n := 16.0
		while n < l:
			var p := last + (q - last) * (n / l)
			DuelView._ellipse(ci, p.x, p.y, 3.2, 2.3, Color("fffee2"), Color("79421880"), 1.0)
			n += 20.0
		last = q
	DuelView._ellipse(ci, last.x, last.y, 22.0, 10.0, Color("fffd9d30"), DuelView.IVORY, 2.0)


static func _item(ci: CanvasItem, s: PastureSim, i: int) -> void:
	var site: Array = PastureSim.SITES[i]
	var k := int(site[0])
	var x := float(site[1])
	var y := float(site[2])
	var sc := 0.81 + y * 0.00054
	var w := (84.0 if k == 1 else 82.0) * sc
	var t := ground_pic(k)
	var h := w * float(t.get_height()) / float(t.get_width())
	DuelView._ellipse(ci, x, y, w * 0.43, 8.0, Color("49381650"))
	DuelView._set_local(ci, Transform2D(0.042 * sin(s.age * 2.0 + float(i)), Vector2.ONE, 0.0, Vector2(x, y + 1.0)))
	ci.draw_texture_rect(t, Rect2(-w * 0.5, -h, w, h), false)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	_shine(ci, x + w * 0.26, y - h * 0.89, 5.0 + 3.0 * sin(s.age * 4.0 + float(i) * 3.0))


static func _hero(ci: CanvasItem, s: PastureSim) -> void:
	var d := PastureSim.body_size(s.pos.y)
	DuelView._ellipse(ci, s.pos.x, s.pos.y, d * 0.24, 9.0, Color("51300f55"))
	if s.walking:
		ChaseView._walker(ci, s.pos, d, s.dist, s.dir)
	else:
		Clip.draw_idle(ci, ChaseView.tex("idle.png"), s.pos, d * IDLE_PER_SIZE, s.age, s.dir < 0)


## Dấu "+1" bay lên khi nhặt xong một món.
static func _pop(ci: CanvasItem, font: Font, s: PastureSim, z: Dictionary) -> void:
	var f := (s.age - float(z["start"])) / PastureSim.FX_TIME
	var x := float(z["x"])
	var y := float(z["y"])
	for i in 6:
		var a := float(i) * PI / 3.0
		_shine(ci, x + cos(a) * f * 54.0, y - 40.0 + sin(a) * f * 36.0, 6.0 * (1.0 - f))
	var top := y - 66.0 - f * 70.0
	var al := 1.0 - f * f
	DuelView._rect(ci, x, top, 90, 42, 20, Color(DuelView.NAVY, al), Color(DuelView.GOLD, al))
	_icon(ci, kind_icon(int(z["k"])), Vector2(x - 19.0, top), 34.0, Color(1, 1, 1, al))
	DuelView._text(ci, font, "+1", x + 17.0, top, 21, Color(DuelView.GOLD, al))


static func _hud(ci: CanvasItem, font: Font, s: PastureSim, hits: Array) -> void:
	DuelView._rect(ci, 167, 48, 292, 62, 30)
	DuelView._text(ci, font, Lang.t("pa_name"), 167, 49, 27, DuelView.GOLD)
	for k in 2:
		var x := 455.0 + 218.0 * float(k)
		DuelView._rect(ci, x, 48, 207, 60, 28)
		_icon(ci, kind_icon(k), Vector2(x - 71.0, 48.0), 44.0)
		DuelView._text(ci, font, Lang.t("pa_dew" if k == 1 else "pa_grass"), x - 14.0, 49, 18)
		DuelView._text(ci, font, "%d/5" % s.stock(k), x + 62.0, 49, 21, DEW_COL if k == 1 else GRASS_COL)
	# Kho ở hang: chứa tối đa bấy nhiêu, đầy thì không nhặt thêm.
	var hm := s.home
	DuelView._rect(ci, 564, 104, 425, 34, 16)
	DuelView._text(ci, font, Lang.tf("pa_stock", [hm.grass, hm.dew, hm.cap()]), 564, 105, 16)
	DuelView._btn(ci, font, hits, "leave", Lang.t("pa_leave"), 1159, 48, 194)
	if not s.done:
		DuelView._rect(ci, 640, 670, 560, 53, 25, HINT)
		DuelView._text(ci, font, Lang.t(s.msg) if s.msg_left > 0.0 else Lang.t("pa_hint"), 640, 671, 18)


static func _done(ci: CanvasItem, font: Font, s: PastureSim, hits: Array) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color("0e271d77"))
	DuelView._rect(ci, 640, 360, 662, 346, 36, PANEL, DuelView.GOLD, 3)
	DuelView._text(ci, font, Lang.t("pa_full"), 640, 249, 38, DuelView.GOLD)
	for k in 2:
		var x := 514.0 + 249.0 * float(k)
		_icon(ci, kind_icon(k), Vector2(x - 51.0, 321.0), 66.0)
		DuelView._text(ci, font, Lang.t("pa_plus_dew" if k == 1 else "pa_plus_grass"), x + 32.0, 325, 21)
	DuelView._text(ci, font, Lang.tf("pa_total", [s.home.grass, s.home.dew]), 640, 387, 21, DuelView.MINT)
	DuelView._btn(ci, font, hits, "again", Lang.t("pa_again"), 502, 460, 235)
	DuelView._btn(ci, font, hits, "leave", Lang.t("pa_back"), 776, 460, 235, true)
