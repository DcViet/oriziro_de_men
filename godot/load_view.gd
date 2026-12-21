class_name LoadView
## Màn tải lúc mở game: tranh nền cũ (art/ui/loading_bg.webp, ảnh riêng, không lấy từ tranh bìa màn mở đầu) và logo đặt ở LOGO, Dế Mèn chạy dọc thanh tải từ 0 đến 100%.
## Việc tải thật là nạp trước các ảnh dùng ngay ở màn mở đầu và làng (nạp dần qua các khung hình, mỗi khung một ngân sách thời gian).
## Hệ tọa độ 1280 x 720.

## Logo ở màn tải: nằm giữa khoảng tối bên trái, thấp hơn tranh bìa (chỉnh ở đây, rồi chạy tests/make_splash.gd để ảnh khởi động khớp).
const LOGO := Rect2(36.0, 262.0, 400.0, 175.0)
const W := 1280.0
const H := 720.0
## Thanh tải: tâm ngang, hàng chạy và bề rộng.
const BAR := Rect2(320.0, 664.0, 640.0, 16.0)
## Cỡ vẽ ô sprint (ô gốc 512): Dế Mèn cao khoảng 120 điểm, chân đứng trên mép thanh tải (thanh là mặt đường).
const HERO_SCALE := 0.4
## Tốc độ hiển thị tối đa (phần/giây) để Dế Mèn kịp chạy hết thanh dù tải rất nhanh.
const MAX_SPEED := 0.62
## Ngân sách mỗi khung hình cho việc nạp (giây).
const BUDGET := 0.012
const DIRS := ["res://art/kit/plates", "res://art/kit/panels", "res://art/kit/nav", "res://art/kit/buttons", "res://art/kit/hud",
	"res://art/kit/signs", "res://art/kit/slots", "res://art/kit/actions", "res://art/kit/extra", "res://art/village/bg", "res://art/chase"]
const EXT := ["png", "webp"]

static var _cover: Texture2D


## Các tệp ảnh cần nạp trước (bỏ hậu tố .import, .remap của bản xuất ra).
static func files() -> Array[String]:
	var out: Array[String] = []
	for d in DIRS:
		var names := DirAccess.get_files_at(d)
		names.sort()
		for n in names:
			var f := n.trim_suffix(".import").trim_suffix(".remap")
			if EXT.has(f.get_extension()) and not out.has(d + "/" + f):
				out.append(d + "/" + f)
	return out


static func draw(ci: CanvasItem, p: float, t: float) -> void:
	if _cover == null:
		_cover = load("res://art/ui/loading_bg.webp") as Texture2D
	ci.draw_texture_rect(_cover, Rect2(0, 0, W, H), false)
	ci.draw_texture_rect(TitleView.tex("logo.png"), LOGO, false)
	# Đường chạy: tối dần phía dưới cho thanh nổi trên tranh.
	ci.draw_rect(BAR.grow(5.0), Color(1.0, 0.94, 0.78, 0.88), true)
	ci.draw_rect(BAR.grow(2.0), Color(0.08, 0.15, 0.05, 0.85), true)
	var fill := Rect2(BAR.position, Vector2(BAR.size.x * clampf(p, 0.0, 1.0), BAR.size.y))
	ci.draw_rect(fill, Color("f6a62c"), true)
	ci.draw_rect(Rect2(fill.position, Vector2(fill.size.x, fill.size.y * 0.45)), Color(1.0, 0.86, 0.4, 0.8), true)
	var hero := Vector2(BAR.position.x + BAR.size.x * clampf(p, 0.0, 1.0), BAR.position.y - 4.0)
	Art.ellipse(ci, hero + Vector2(0, 2), 40.0, 4.0, Color(0, 0, 0, 0.35), 0.0, 20)
	Clip.draw_pos(ci, ChaseView.tex("sprint.png"), "sprint", Clip.pos_time("sprint", t), hero, HERO_SCALE)
	TitleView._label(ci, TitleView.head, "%d%%" % int(round(clampf(p, 0.0, 1.0) * 100.0)), Vector2(W * 0.5, BAR.end.y + 22.0), 26)
