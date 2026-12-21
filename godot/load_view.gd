class_name LoadView
## Màn tải lúc mở game: tranh nền riêng của họa sĩ (art/ui/loading_bg.webp, đã có logo), Dế Mèn chạy dọc thanh tải từ 0 đến 100%.
## Việc tải thật là nạp trước các ảnh dùng ngay ở màn mở đầu và làng (nạp dần qua các khung hình, mỗi khung một ngân sách thời gian).
## Hệ tọa độ 1280 x 720.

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


## `a` là độ đậm của cả màn (mờ dần sang màn mở đầu thì giảm về 0).
static func draw(ci: CanvasItem, p: float, t: float, a: float = 1.0) -> void:
	if _cover == null:
		_cover = load("res://art/ui/loading_bg.webp") as Texture2D
	ci.draw_texture_rect(_cover, Rect2(0, 0, W, H), false, Color(1, 1, 1, a))
	# Đường chạy: tối dần phía dưới cho thanh nổi trên tranh.
	ci.draw_rect(BAR.grow(5.0), Color(0.42, 0.25, 0.11, 0.92 * a), true)
	ci.draw_rect(BAR.grow(2.0), Color(0.08, 0.15, 0.05, 0.85 * a), true)
	var fill := Rect2(BAR.position, Vector2(BAR.size.x * clampf(p, 0.0, 1.0), BAR.size.y))
	ci.draw_rect(fill, Color(0.965, 0.651, 0.173, a), true)
	ci.draw_rect(Rect2(fill.position, Vector2(fill.size.x, fill.size.y * 0.45)), Color(1.0, 0.86, 0.4, 0.8 * a), true)
	var hero := Vector2(BAR.position.x + BAR.size.x * clampf(p, 0.0, 1.0), BAR.position.y - 4.0)
	Art.ellipse(ci, hero + Vector2(0, 2), 40.0, 4.0, Color(0, 0, 0, 0.35 * a), 0.0, 20)
	Clip.draw_pos(ci, ChaseView.tex("sprint.png"), "sprint", Clip.pos_time("sprint", t), hero, HERO_SCALE, false, Color(1, 1, 1, a))
	# Nền kem sáng: chữ nâu đậm viền kem.
	var txt := "%d%%" % int(round(clampf(p, 0.0, 1.0) * 100.0))
	var tf: Font = TitleView.head
	var tw := tf.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
	var tp := Vector2(W * 0.5 - tw * 0.5, BAR.end.y + 22.0 + (tf.get_ascent(26) - tf.get_descent(26)) * 0.5)
	ci.draw_string_outline(tf, tp, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, 6, Color(1.0, 0.95, 0.8, a))
	ci.draw_string(tf, tp, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.29, 0.16, 0.06, a))
