class_name TitleView
## Vẽ màn mở đầu và trang nhật ký trượt từ phải. Hệ tọa độ 1280 x 720 như làng.
## Hình nền, giấy nhật ký, băng dính là hình TẠM (ảnh sẵn có và vẽ bằng code) đến khi họa sĩ giao bộ thật.

const W := 1280.0
const H := 720.0
## Chữ viết tay của nhật ký (Patrick Hand, giấy phép OFL, có đủ dấu tiếng Việt).
static var hand: Font = preload("res://ui/PatrickHand-Regular.ttf")
## Chữ tiêu đề game (Barriecito) và chữ tiêu đề trang, nút bấm (Bangers); cả hai giấy phép OFL, đủ dấu tiếng Việt.
static var display: Font = preload("res://ui/Barriecito-Regular.ttf")
static var head: Font = preload("res://ui/Bangers-Regular.ttf")
const INK := Color("4a2f17")
const PAPER := Color("f7e9c6")
const PAPER_LINE := Color("e2cf9f")
const ORANGE := Color("bb471c")
const GOLD := Color("e7b762")
## Bề ngang trang nhật ký khi đã mở.
const PAGE_W := 440.0
## Trang web của studio (mở khi bấm mục Oriziro Studio).
const STUDIO_URL := "https://orizirostudio.com"
## Ảnh nền được kéo sang trái bấy nhiêu khi trang mở, để Dế Mèn và giọt sương vẫn lọt trong phần còn thấy.
const PAN := 300.0


static var _cover: Texture2D


static func tex_cover() -> Texture2D:
	if _cover == null:
		_cover = load("res://art/title/cover.webp") as Texture2D
	return _cover


static func _ease_x(s: TitleSim) -> float:
	return W - PAGE_W * s.eased()


## Chữ canh giữa theo `c`, có viền tối cho dễ đọc trên ảnh.
static func _shadow_text(ci: CanvasItem, f: Font, s: String, c: Vector2, size: int, col: Color = Color("fff1ca"), outline: int = 8) -> void:
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := Vector2(c.x - w * 0.5, c.y + (f.get_ascent(size) - f.get_descent(size)) * 0.5)
	ci.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(0.12, 0.07, 0.03, 0.85))
	ci.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


static func _ink(ci: CanvasItem, s: String, c: Vector2, size: int, col: Color = INK, f: Font = null) -> void:
	var ft: Font = f if f != null else hand
	var w := ft.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(ft, Vector2(c.x - w * 0.5, c.y + (ft.get_ascent(size) - ft.get_descent(size)) * 0.5), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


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
	_ink(ci, label, rr.get_center() + Vector2(18.0 if icon != "" else 0.0, 0.0), 38, col, head)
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


## Chữ tên game dạng logo: dòng nhỏ Bangers phía trên, "MÈN GIÓ" Barriecito cỡ lớn nhiều lớp (bóng, viền tối, viền vàng, ánh sáng mép trên, ruột cam).
static func _logo(ci: CanvasItem) -> void:
	var c1 := Vector2(300.0, 52.0)
	_shadow_text(ci, head, Lang.t("t_logo_1"), c1, 44, Color("fff1ca"), 9)
	var big := Lang.t("t_logo_2")
	var size := 118
	var w := display.get_string_size(big, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := Vector2(300.0 - w * 0.5, 150.0 + (display.get_ascent(size) - display.get_descent(size)) * 0.5)
	# bóng đổ xuống dưới
	ci.draw_string_outline(display, p + Vector2(0, 9), big, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 22, Color(0.1, 0.05, 0.02, 0.55))
	# viền tối, rồi viền vàng mỏng bên trong
	ci.draw_string_outline(display, p, big, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 18, Color("2a1608"))
	ci.draw_string_outline(display, p, big, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 9, Color("e7b762"))
	# ánh sáng mép trên rồi ruột chữ
	ci.draw_string(display, p + Vector2(-2, -4), big, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("fff0a8"))
	ci.draw_string(display, p, big, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("e9852a"))


static func _menu(ci: CanvasItem, hits: Array, held: Dictionary, s: TitleSim, x: float) -> void:
	_ink(ci, Lang.t("t_diary_title"), Vector2(x + PAGE_W * 0.5 + 8.0, 78.0), 50, INK, head)
	var cx := x + 64.0
	var w := PAGE_W - 104.0
	_row(ci, hits, held.get("play", false), "play", Rect2(cx, 152.0, w, 88.0), Lang.t("t_continue" if s.has_progress else "t_start"), true, "leaf")
	_row(ci, hits, held.get("diary", false), "diary", Rect2(cx, 258.0, w, 76.0), Lang.t("t_diary"), false, "medal")
	_row(ci, hits, held.get("settings", false), "settings", Rect2(cx, 350.0, w, 76.0), Lang.t("t_settings"), false, "bottle")
	_row(ci, hits, held.get("policy", false), "policy", Rect2(cx, 442.0, w, 76.0), Lang.t("t_policy"), false)
	_link(ci, hits, held, x, 624.0)


## Dòng liên kết tới trang web của studio (không nhắc truyện gốc).
static func _link(ci: CanvasItem, hits: Array, held: Dictionary, x: float, y: float) -> void:
	var r := Rect2(x + 64.0, y, PAGE_W - 104.0, 56.0)
	_ink(ci, "Oriziro Studio · orizirostudio.com", r.get_center(), 28, Color("9a4a1a") if not held.get("studio", false) else ORANGE)
	ci.draw_line(Vector2(r.position.x + 24.0, r.end.y - 6.0), Vector2(r.end.x - 24.0, r.end.y - 6.0), Color("9a4a1a99"), 2.0)
	hits.append({"rect": r, "id": "studio"})


static func _policy(ci: CanvasItem, hits: Array, held: Dictionary, x: float) -> void:
	_ink(ci, Lang.t("t_policy_title"), Vector2(x + PAGE_W * 0.5 + 8.0, 78.0), 46, INK, head)
	var y := 150.0
	for i in 3:
		var txt := Lang.t("t_policy_%d" % (i + 1))
		ci.draw_multiline_string(hand, Vector2(x + 64.0, y), txt, HORIZONTAL_ALIGNMENT_LEFT, PAGE_W - 96.0, 28, 4, INK)
		y += hand.get_multiline_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, PAGE_W - 96.0, 28).y + 26.0
	_link(ci, hits, held, x, 520.0)
	_back(ci, hits, held, x)


static func _diary(ci: CanvasItem, hits: Array, held: Dictionary, s: TitleSim, x: float, stars: Array) -> void:
	_ink(ci, Lang.t("h_badges"), Vector2(x + PAGE_W * 0.5 + 8.0, 78.0), 50, INK, head)
	var tints := [Color(0.34, 0.32, 0.3, 0.6), Color("d29a6a"), Color("b4c0da"), Color.WHITE]
	var n := Chapters.count()
	for i in n:
		var cy := 168.0 + i * 70.0
		var st := int(stars[i]) if i < stars.size() else 0
		VillageView.ico(ci, "medal", Vector2(x + 84.0, cy), 56.0, tints[clampi(st, 0, 3)])
		var nm := Lang.t("ch%d_name" % (i + 1))
		var fs := 30
		while fs > 20 and hand.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 190.0:
			fs -= 2
		_ink(ci, nm, Vector2(x + 200.0, cy), fs, INK if st > 0 else Color("4a2f1799"))
		for k in 3:
			Art.star(ci, Vector2(x + PAGE_W - 110.0 + k * 34.0, cy), 13.0, Color("e0a416") if k < st else Color(0.4, 0.28, 0.12, 0.2))
	_back(ci, hits, held, x)


static func _settings(ci: CanvasItem, hits: Array, held: Dictionary, x: float, sound_on: bool) -> void:
	_ink(ci, Lang.t("t_settings"), Vector2(x + PAGE_W * 0.5 + 8.0, 78.0), 50, INK, head)
	var cx := x + 64.0
	var w := PAGE_W - 104.0
	_row(ci, hits, held.get("sound", false), "sound", Rect2(cx, 168.0, w, 84.0), Lang.t("v_sound_on" if sound_on else "v_sound_off"), false)
	_row(ci, hits, held.get("lang", false), "lang", Rect2(cx, 276.0, w, 84.0), Lang.NAMES[Lang.current], false)
	_back(ci, hits, held, x)


static func _back(ci: CanvasItem, hits: Array, held: Dictionary, x: float) -> void:
	_row(ci, hits, held.get("back", false), "back", Rect2(x + 64.0, 608.0, PAGE_W - 104.0, 72.0), Lang.t("t_back"), false)


## Vẽ cả màn. `hits` nhận vùng chạm {rect, id} (chỉ khi trang đã mở xong); `held` là các nút đang giữ.
static func draw(ci: CanvasItem, font: Font, s: TitleSim, held: Dictionary, hits: Array, sound_on: bool, stars: Array) -> void:
	# Nền: ảnh bìa, phóng chậm; khi trang nhật ký mở thì ảnh trượt sang trái nhường chỗ.
	var zoom := 1.0 + 0.04 * minf(s.t / 12.0, 1.0)
	var pan := PAN * s.eased()
	ci.draw_texture_rect(tex_cover(), Rect2(Vector2(-pan, 0.0) - (zoom - 1.0) * Vector2(W, H) * 0.5, Vector2(W, H) * zoom), false)
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.08, 0.06, 0.02, 0.05 + 0.1 * s.eased()))
	_logo(ci)
	_shadow_text(ci, hand, "Oriziro Studio · orizirostudio.com", Vector2(260.0, 692.0), 24, Color("fff1ca"), 5)
	if not s.open:
		var a := 0.55 + 0.45 * sin(s.t * 3.0)
		_shadow_text(ci, head, Lang.t("t_tap"), Vector2(330.0, 628.0), 38, Color(1, 0.95, 0.8, a), 6)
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
		"policy":
			_policy(ci, live, held, x)
