class_name TitleView
## Vẽ màn mở đầu và trang nhật ký trượt từ phải. Hệ tọa độ 1280 x 720 như làng.
## Hình nền, giấy nhật ký, băng dính là hình TẠM (ảnh sẵn có và vẽ bằng code) đến khi họa sĩ giao bộ thật.

const W := 1280.0
const H := 720.0
static var hand: Font = DiaryView.hand
static var display: Font = DiaryView.display
static var head: Font = DiaryView.head
const INK := DiaryView.INK
const PAPER := DiaryView.PAPER
const PAPER_LINE := DiaryView.PAPER_LINE
const ORANGE := DiaryView.ORANGE
const GOLD := DiaryView.GOLD
## Bề ngang trang nhật ký khi đã mở.
const PAGE_W := 440.0
## Trang web của studio (mở khi bấm mục Oriziro Studio).
const STUDIO_URL := "https://orizirostudio.com"
## Trang chính sách riêng tư đầy đủ (nằm trên trang chủ studio).
const POLICY_URL := "https://orizirostudio.com/chinhsachriengtu/cuocphieuluucuamengio"
## Ảnh nền được kéo sang trái bấy nhiêu khi trang mở, để Dế Mèn và giọt sương vẫn lọt trong phần còn thấy.
const PAN := 300.0


static var _cover: Texture2D


static func tex_cover() -> Texture2D:
	if _cover == null:
		_cover = load("res://art/title/cover.webp") as Texture2D
	return _cover


static func _ease_x(s: TitleSim) -> float:
	return W - PAGE_W * s.eased()


static func _shadow_text(ci: CanvasItem, f: Font, s: String, c: Vector2, size: int, col: Color = Color("fff1ca"), outline: int = 8) -> void:
	DiaryView.shadow_text(ci, f, s, c, size, col, outline)


static func _ink(ci: CanvasItem, s: String, c: Vector2, size: int, col: Color = INK, f: Font = null) -> void:
	DiaryView.ink(ci, s, c, size, col, f)


static func _row(ci: CanvasItem, hits: Array, held: bool, id: String, r: Rect2, label: String, primary: bool, icon: String = "") -> void:
	DiaryView.row(ci, hits, held, id, r, label, primary, icon)


static func _paper(ci: CanvasItem, x: float) -> void:
	DiaryView.paper(ci, x, PAGE_W)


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


## Dòng liên kết tới trang chính sách riêng tư đầy đủ.
static func _policy_link(ci: CanvasItem, hits: Array, held: Dictionary, x: float, y: float) -> void:
	var r := Rect2(x + 64.0, y, PAGE_W - 104.0, 56.0)
	_ink(ci, Lang.t("t_policy_full"), r.get_center(), 26, Color("9a4a1a") if not held.get("policy_web", false) else ORANGE)
	ci.draw_line(Vector2(r.position.x + 24.0, r.end.y - 6.0), Vector2(r.end.x - 24.0, r.end.y - 6.0), Color("9a4a1a99"), 2.0)
	hits.append({"rect": r, "id": "policy_web"})


static func _policy(ci: CanvasItem, hits: Array, held: Dictionary, x: float) -> void:
	_ink(ci, Lang.t("t_policy_title"), Vector2(x + PAGE_W * 0.5 + 8.0, 78.0), 46, INK, head)
	var y := 150.0
	for i in 3:
		var txt := Lang.t("t_policy_%d" % (i + 1))
		ci.draw_multiline_string(hand, Vector2(x + 64.0, y), txt, HORIZONTAL_ALIGNMENT_LEFT, PAGE_W - 96.0, 28, 4, INK)
		y += hand.get_multiline_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, PAGE_W - 96.0, 28).y + 26.0
	_policy_link(ci, hits, held, x, 490.0)
	_link(ci, hits, held, x, 542.0)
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
