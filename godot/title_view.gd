class_name TitleView
## Vẽ màn mở đầu và trang nhật ký trượt từ phải. Hệ tọa độ 1280 x 720 như làng.
## Màn chính theo bộ giao diện 01 của họa sĩ (art/kit): tranh nền, logo, nút chính (khăn đỏ) và hai nút phụ. Trang nhật ký
## (giấy, băng dính) còn là hình TẠM vẽ bằng code đến khi họa sĩ giao bộ nhật ký.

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
# Tạm trỏ bản đăng trên GitHub Pages (workflow "Build playable" tự chép lên) vì trang
# orizirostudio.com/chinhsachriengtu/cuocphieuluucuamengio chưa có. Khi trang studio đã đăng thì đổi lại ở bản sau.
const POLICY_URL := "https://dcviet.github.io/oriziro_de_men/chinhsachriengtu/cuocphieuluucuamengio/"
## Ảnh nền được kéo sang trái bấy nhiêu khi trang mở, để Dế Mèn và giọt sương vẫn lọt trong phần còn thấy.
const PAN := 440.0


static var _cover: Texture2D
## Độ hiện của logo, nút và dòng studio (lúc ảnh tải mờ sang bìa thì hiện dần để khỏi chồng hai logo): 1 là hiện hết.
static var intro := 1.0

## Bố cục theo bộ giao diện màn mở đầu của họa sĩ (art/title, khung 1280 x 720): logo, nút chính và hai nút phụ. Ảnh nút đã có chữ và biểu tượng.
const LOGO_RECT := Rect2(29, 59, 477, 209)
const PRIMARY_RECT := Rect2(39, 318, 416, 129)
const SECOND_RECTS := [Rect2(49, 466, 182, 64), Rect2(247, 466, 182, 64)]
const CREAM := Color("fff0c7")
const SHADOW := Color("361e0d")


## Ảnh trong art/title (tranh nền, logo, nút).
static func tex(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = load("res://art/title/" + name)
	return _tex[name]


static var _tex := {}


static func tex_cover() -> Texture2D:
	return tex("scene.webp")


static func _ease_x(s: TitleSim) -> float:
	return W - PAGE_W * s.eased()


static func _shadow_text(ci: CanvasItem, f: Font, s: String, c: Vector2, size: int, col: Color = Color("fff1ca"), outline: int = 8) -> void:
	DiaryView.shadow_text(ci, f, s, c, size, col, outline)


static func _ink(ci: CanvasItem, s: String, c: Vector2, size: int, col: Color = INK, f: Font = null) -> void:
	DiaryView.ink(ci, s, c, size, col, f)


static func _row(ci: CanvasItem, hits: Array, held: bool, id: String, r: Rect2, label: String, primary: bool, icon: String = "") -> void:
	DiaryView.row(ci, hits, held, id, r, label, primary, icon)


static func _paper(ci: CanvasItem, x: float) -> void:
	DiaryView.paper(ci, x, PAGE_W, 0.0)


## Chữ có viền nâu, canh giữa theo c.
static func _label(ci: CanvasItem, f: Font, text: String, c: Vector2, size: int, a: float = 1.0) -> void:
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := Vector2(c.x - w * 0.5, c.y + (f.get_ascent(size) - f.get_descent(size)) * 0.5)
	ci.draw_string_outline(f, p + Vector2(0, 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, int(size * 0.22), Color(SHADOW, a))
	ci.draw_string(f, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(CREAM, a))


## Logo, nút chính (Tiếp tục) và hai nút phụ (Nhật ký, Cài đặt): ảnh của họa sĩ, vị trí theo khung 1280 x 720.
## Họa sĩ mới giao nút "Tiếp tục"; khi chưa có tiến trình thì dùng cùng tấm khối đỏ đó (bỏ chữ) và viết "Bắt đầu" lên, cho đến khi có nút "Bắt đầu".
static func _menu(ci: CanvasItem, hits: Array, held: Dictionary, s: TitleSim, a: float) -> void:
	var live := s.page == "menu" and s.ready()
	var white := Color(1, 1, 1, a)
	ci.draw_texture_rect(tex("logo.png"), LOGO_RECT, false, white)
	var on: bool = held.get("play", false)
	var pr := PRIMARY_RECT
	if s.has_progress:
		ci.draw_texture_rect(tex("continue_pressed.png" if on else "continue.png"), pr, false, white)
	else:
		# Tấm khối đỏ của họa sĩ (đã xoá chữ "Tiếp tục", xem tests/make_start_plate.gd) với chữ "Bắt đầu" viết lên.
		ci.draw_texture_rect(tex("continue_pressed_blank.png" if on else "continue_blank.png"), pr, false, white)
		var text := Lang.t("t_start").to_upper()
		var size := 52
		var tw := head.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var isz := 56.0
		var group := isz + 12.0 + tw
		var cx := pr.position.x + pr.size.x * 0.5
		var cy := pr.position.y + pr.size.y * 0.4
		VillageView.ico_kit(ci, "actions/play", Vector2(cx - group * 0.5 + isz * 0.5, cy), isz, white)
		_label(ci, head, text, Vector2(cx - group * 0.5 + isz + 12.0 + tw * 0.5, cy), size, a)
	if live:
		hits.append({"rect": pr, "id": "play"})
	var names := ["journal", "settings"]
	var ids := ["diary", "settings"]
	for i in 2:
		var r: Rect2 = SECOND_RECTS[i]
		var down: bool = held.get(ids[i], false)
		ci.draw_texture_rect(tex(names[i] + ("_pressed.png" if down else ".png")), r, false, white)
		if live:
			hits.append({"rect": r, "id": ids[i]})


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


static func _diary(ci: CanvasItem, hits: Array, held: Dictionary, s: TitleSim, x: float, badges: Array) -> void:
	_ink(ci, Lang.t("h_badges"), Vector2(x + PAGE_W * 0.5 + 8.0, 78.0), 50, INK, head)
	var n := Badges.count()
	for i in n:
		var cy := 168.0 + i * 72.0
		var have: bool = i < badges.size() and badges[i]
		VillageView.ico(ci, "medal", Vector2(x + 84.0, cy), 56.0, Color("d29a6a") if have else Color(0.34, 0.32, 0.3, 0.6))
		var nm := Lang.t(Badges.NAMES[i])
		var fs := 30
		while fs > 20 and hand.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 228.0:
			fs -= 2
		DiaryView.ink_left(ci, nm, Vector2(x + 132.0, cy), fs, INK if have else Color("4a2f1799"))
		if have:
			var t := Vector2(x + PAGE_W - 52.0, cy)
			ci.draw_polyline(PackedVector2Array([t + Vector2(-10, 0), t + Vector2(-3, 8), t + Vector2(11, -9)]), Color("3f7a22"), 5.0, true)
	_back(ci, hits, held, x)


static func _settings(ci: CanvasItem, hits: Array, held: Dictionary, x: float, sound_on: bool) -> void:
	_ink(ci, Lang.t("t_settings"), Vector2(x + PAGE_W * 0.5 + 8.0, 78.0), 50, INK, head)
	var cx := x + 64.0
	var w := PAGE_W - 104.0
	_row(ci, hits, held.get("sound", false), "sound", Rect2(cx, 168.0, w, 84.0), Lang.t("v_sound_on" if sound_on else "v_sound_off"), false)
	_row(ci, hits, held.get("lang", false), "lang", Rect2(cx, 276.0, w, 84.0), Lang.NAMES[Lang.current], false)
	_row(ci, hits, held.get("policy", false), "policy", Rect2(cx, 384.0, w, 84.0), Lang.t("t_policy"), false)
	_back(ci, hits, held, x)


static func _back(ci: CanvasItem, hits: Array, held: Dictionary, x: float) -> void:
	_row(ci, hits, held.get("back", false), "back", Rect2(x + 64.0, 608.0, PAGE_W - 104.0, 72.0), Lang.t("t_back"), false)


## Vẽ cả màn. `hits` nhận vùng chạm {rect, id} (chỉ khi đã sẵn sàng); `held` là các nút đang giữ.
static func draw(ci: CanvasItem, font: Font, s: TitleSim, held: Dictionary, hits: Array, sound_on: bool, badges: Array) -> void:
	# Nền: tranh của họa sĩ, phóng rất chậm; khi trang nhật ký mở thì tranh trượt sang trái nhường chỗ.
	var zoom := 1.0 + 0.03 * minf(s.t / 12.0, 1.0)
	var pan := PAN * s.eased()
	ci.draw_texture_rect(tex_cover(), Rect2(Vector2(-pan, 0.0) - (zoom - 1.0) * Vector2(W, H) * 0.5, Vector2(W, H) * zoom), false)
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.08, 0.06, 0.02, 0.12 * s.eased()))
	if s.eased() < 0.99:
		_menu(ci, hits, held, s, (1.0 - s.eased()) * intro)
	if intro >= 0.99:
		_shadow_text(ci, hand, "Oriziro Studio · orizirostudio.com", Vector2(246.0, 682.0), 20, Color("fff3ca"), 5)
	if s.slide <= 0.0:
		return
	var x := _ease_x(s)
	_paper(ci, x)
	var live: Array = hits if s.ready() and s.page != "menu" else []
	match s.shown:
		"diary":
			_diary(ci, live, held, s, x, badges)
		"settings":
			_settings(ci, live, held, x, sound_on)
		"policy":
			_policy(ci, live, held, x)
