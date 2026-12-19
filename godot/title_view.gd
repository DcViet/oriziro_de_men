class_name TitleView
## Vẽ màn mở đầu và trang nhật ký trượt từ phải. Hệ tọa độ 1280 x 720 như làng.
## Hình nền, giấy nhật ký, băng dính là hình TẠM (ảnh sẵn có và vẽ bằng code) đến khi họa sĩ giao bộ thật.

const W := 1280.0
const H := 720.0
## Chữ viết tay của nhật ký (Patrick Hand, giấy phép OFL, có đủ dấu tiếng Việt).
static var hand: Font = preload("res://ui/PatrickHand-Regular.ttf")
const INK := Color("4a2f17")
const PAPER := Color("f7e9c6")
const PAPER_LINE := Color("e2cf9f")
const ORANGE := Color("bb471c")
const GOLD := Color("e7b762")
## Bề ngang trang nhật ký khi đã mở.
const PAGE_W := 480.0


static func _ease_x(s: TitleSim) -> float:
	return W - PAGE_W * s.eased()


## Chữ canh giữa theo `c`, có viền tối cho dễ đọc trên ảnh.
static func _shadow_text(ci: CanvasItem, f: Font, s: String, c: Vector2, size: int, col: Color = Color("fff1ca"), outline: int = 8) -> void:
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := Vector2(c.x - w * 0.5, c.y + (f.get_ascent(size) - f.get_descent(size)) * 0.5)
	ci.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(0.12, 0.07, 0.03, 0.85))
	ci.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func _ink(ci: CanvasItem, s: String, c: Vector2, size: int, col: Color = INK) -> void:
	var w := hand.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(hand, Vector2(c.x - w * 0.5, c.y + (hand.get_ascent(size) - hand.get_descent(size)) * 0.5), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func _row(ci: CanvasItem, hits: Array, held: bool, id: String, r: Rect2, label: String, primary: bool, icon: String = "") -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = ORANGE if primary else Color("ecd9a8")
	sb.border_color = Color("8a5a24") if not primary else Color("6e2a0e")
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(int(r.size.y * 0.5))
	sb.shadow_color = Color(0.25, 0.14, 0.04, 0.35)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 3)
	var rr := r.grow(-3.0) if held else r
	ci.draw_style_box(sb, rr)
	var col := Color("fff1ca") if primary else INK
	if icon != "":
		VillageView.ico(ci, icon, Vector2(rr.position.x + 46.0, rr.get_center().y), 46.0)
	_ink(ci, label, rr.get_center() + Vector2(18.0 if icon != "" else 0.0, 0.0), 36, col)
	hits.append({"rect": r, "id": id})


## Khung giấy: nền kem, kẻ dòng mờ, gáy lò xo ở mép trái, hai miếng băng dính.
static func _paper(ci: CanvasItem, x: float) -> void:
	# bóng đổ sang trái cho trang nổi lên khỏi ảnh nền
	for k in 6:
		ci.draw_rect(Rect2(x - 8.0 - k * 7.0, 0, 8.0 + k * 7.0, H), Color(0.05, 0.03, 0.01, 0.07))
	ci.draw_rect(Rect2(x, 0, W - x + 4.0, H), PAPER)
	var y := 120.0
	while y < H - 20.0:
		ci.draw_line(Vector2(x + 34.0, y), Vector2(W, y), PAPER_LINE, 2.0)
		y += 46.0
	ci.draw_line(Vector2(x + 30.0, 0), Vector2(x + 30.0, H), Color("e9a19a"), 2.0)
	var yy := 34.0
	while yy < H:
		ci.draw_circle(Vector2(x + 14.0, yy), 9.0, Color("8a5a24"))
		ci.draw_circle(Vector2(x + 14.0, yy), 4.0, Color("3a2410"))
		yy += 64.0
	ci.draw_rect(Rect2(x + 84.0, 4.0, 150.0, 30.0), Color(0.55, 0.78, 0.62, 0.55))
	ci.draw_rect(Rect2(x + PAGE_W - 150.0, H - 30.0, 120.0, 26.0), Color(0.95, 0.76, 0.55, 0.6))


static func _menu(ci: CanvasItem, hits: Array, held: Dictionary, s: TitleSim, x: float) -> void:
	_ink(ci, Lang.t("t_diary_title"), Vector2(x + PAGE_W * 0.5 + 8.0, 78.0), 50)
	var cx := x + 64.0
	var w := PAGE_W - 104.0
	_row(ci, hits, held.get("play", false), "play", Rect2(cx, 168.0, w, 92.0), Lang.t("t_continue" if s.has_progress else "t_start"), true, "leaf")
	_row(ci, hits, held.get("diary", false), "diary", Rect2(cx, 290.0, w, 84.0), Lang.t("t_diary"), false, "medal")
	_row(ci, hits, held.get("settings", false), "settings", Rect2(cx, 396.0, w, 84.0), Lang.t("t_settings"), false, "bottle")
	_ink(ci, Lang.t("t_quote"), Vector2(x + PAGE_W * 0.5 + 12.0, 590.0), 30, Color("7a5a36"))


static func _diary(ci: CanvasItem, hits: Array, held: Dictionary, s: TitleSim, x: float, stars: Array) -> void:
	_ink(ci, Lang.t("h_badges"), Vector2(x + PAGE_W * 0.5 + 8.0, 78.0), 50)
	var tints := [Color(0.34, 0.32, 0.3, 0.6), Color("d29a6a"), Color("b4c0da"), Color.WHITE]
	var n := Chapters.count()
	for i in n:
		var cy := 168.0 + i * 70.0
		var st := int(stars[i]) if i < stars.size() else 0
		VillageView.ico(ci, "medal", Vector2(x + 84.0, cy), 56.0, tints[clampi(st, 0, 3)])
		_ink(ci, Lang.t("ch%d_name" % (i + 1)), Vector2(x + 220.0, cy), 30, INK if st > 0 else Color("4a2f1799"))
		for k in 3:
			Art.star(ci, Vector2(x + PAGE_W - 110.0 + k * 34.0, cy), 13.0, Color("e0a416") if k < st else Color(0.4, 0.28, 0.12, 0.2))
	_back(ci, hits, held, x)


static func _settings(ci: CanvasItem, hits: Array, held: Dictionary, x: float, sound_on: bool) -> void:
	_ink(ci, Lang.t("t_settings"), Vector2(x + PAGE_W * 0.5 + 8.0, 78.0), 50)
	var cx := x + 64.0
	var w := PAGE_W - 104.0
	_row(ci, hits, held.get("sound", false), "sound", Rect2(cx, 168.0, w, 84.0), Lang.t("v_sound_on" if sound_on else "v_sound_off"), false)
	_row(ci, hits, held.get("lang", false), "lang", Rect2(cx, 276.0, w, 84.0), Lang.NAMES[Lang.current], false)
	_back(ci, hits, held, x)


static func _back(ci: CanvasItem, hits: Array, held: Dictionary, x: float) -> void:
	_row(ci, hits, held.get("back", false), "back", Rect2(x + 64.0, 608.0, PAGE_W - 104.0, 72.0), Lang.t("t_back"), false)


## Vẽ cả màn. `hits` nhận vùng chạm {rect, id} (chỉ khi trang đã mở xong); `held` là các nút đang giữ.
static func draw(ci: CanvasItem, font: Font, s: TitleSim, held: Dictionary, hits: Array, sound_on: bool, stars: Array) -> void:
	# Nền: ảnh phóng chậm vào phía trái (nơi Dế Mèn đứng).
	var zoom := 1.0 + 0.06 * minf(s.t / 12.0, 1.0)
	var tl := Vector2(W * 0.28, H * 0.78)
	ci.draw_texture_rect(VillageView.tex("bg/meadow.webp"), Rect2(tl - Vector2(W, H) * zoom * Vector2(0.28, 0.78), Vector2(W, H) * zoom), false)
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.08, 0.06, 0.02, 0.12 + 0.18 * s.eased()))
	# Dế Mèn đứng nghỉ bên trái.
	Clip.draw_idle(ci, ChaseView.tex("idle.png"), Vector2(330.0, 640.0), 0.78, s.t)
	# Tên game.
	_shadow_text(ci, hand, Lang.t("title"), Vector2(330.0, 118.0), 96)
	_shadow_text(ci, hand, Lang.t("subtitle"), Vector2(330.0, 190.0), 32, Color("fff1ca"), 6)
	_shadow_text(ci, hand, "Oriziro Studio", Vector2(130.0, 690.0), 24, Color("fff1ca"), 5)
	if not s.open:
		var a := 0.55 + 0.45 * sin(s.t * 3.0)
		_shadow_text(ci, hand, Lang.t("t_tap"), Vector2(700.0, 640.0), 36, Color(1, 0.95, 0.8, a), 6)
	if s.slide <= 0.0:
		return
	var x := _ease_x(s)
	_paper(ci, x)
	var live: Array = hits if s.ready() else []
	match s.page:
		"menu":
			_menu(ci, live, held, s, x)
		"diary":
			_diary(ci, live, held, s, x, stars)
		"settings":
			_settings(ci, live, held, x, sound_on)
