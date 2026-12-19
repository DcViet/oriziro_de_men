class_name ChapterView
## Trang chọn chương kiểu nhật ký: nền là ảnh Bãi Cỏ Sương của họa sĩ, bên phải là trang giấy liệt kê các chương.
## Thay cho bản đồ cắt ngang vẽ bằng code trước đây. Giấy và nút là hình tạm chờ họa sĩ.
## Tọa độ hệ 1280 x 720 như làng.

const W := 1280.0
const H := 720.0
const PAGE_W := 480.0
const PAGE_X := W - PAGE_W
const ROW_Y := 142.0
const ROW_STEP := 82.0

static var _bg: Texture2D


## Ảnh nền (Bãi Cỏ Sương) kèm lớp tối nhẹ để trang giấy nổi lên.
static func draw_bg(ci: CanvasItem) -> void:
	if _bg == null:
		_bg = load("res://art/pasture/meadow.webp") as Texture2D
	ci.draw_texture_rect(_bg, Rect2(0, 0, W, H), false)
	ci.draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.04, 0.02, 0.22))


## Hàng chương `i` (0 tới Chapters.count() - 1).
static func row_rect(i: int) -> Rect2:
	return Rect2(PAGE_X + 56.0, ROW_Y + i * ROW_STEP, PAGE_W - 92.0, 70.0)


static func draw(ci: CanvasItem, stars: Array, best: float, held: Dictionary, hits: Array) -> void:
	var tints := [Color(0.34, 0.32, 0.3, 0.6), Color("d29a6a"), Color("b4c0da"), Color.WHITE]
	DiaryView.paper(ci, PAGE_X, PAGE_W)
	DiaryView.ink(ci, Lang.t("v_adventure"), Vector2(PAGE_X + PAGE_W * 0.5 + 8.0, 78.0), 46, DiaryView.INK, DiaryView.head)
	var n := Chapters.count()
	for i in n:
		var r := row_rect(i)
		var open := i <= 0 or (i - 1 < stars.size() and int(stars[i - 1]) > 0)
		var st := int(stars[i]) if i < stars.size() else 0
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("ecd9a8") if open else Color(0.82, 0.76, 0.62, 0.7)
		sb.border_color = Color("8a5a24") if open else Color("a89a7c")
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(int(r.size.y * 0.5))
		sb.shadow_color = Color(0.25, 0.14, 0.04, 0.3 if open else 0.12)
		sb.shadow_size = 4
		sb.shadow_offset = Vector2(0, 3)
		ci.draw_style_box(sb, r.grow(-3.0) if held.get("ch%d" % i, false) else r)
		var cy := r.get_center().y
		VillageView.ico(ci, "medal", Vector2(r.position.x + 40.0, cy), 46.0, tints[clampi(st, 0, 3)] if open else Color(0.5, 0.5, 0.5, 0.5))
		var nm := Lang.t("ch%d_name" % (i + 1))
		var fs := 30
		while fs > 20 and DiaryView.hand.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 190.0:
			fs -= 2
		DiaryView.ink_left(ci, nm, Vector2(r.position.x + 78.0, cy), fs, DiaryView.INK if open else Color("4a2f1788"))
		if Chapters.is_endless(i):
			if open and best > 0.0:
				DiaryView.ink(ci, "%d m" % int(best), Vector2(r.end.x - 52.0, cy), 24, Color("8a5a24"))
		else:
			for k in 3:
				Art.star(ci, Vector2(r.end.x - 86.0 + k * 30.0, cy), 12.0, Color("e0a416") if k < st else Color(0.4, 0.28, 0.12, 0.2))
		hits.append({"rect": r, "id": "ch%d" % i})
	DiaryView.row(ci, hits, held.get("home", false), "home", Rect2(PAGE_X + 56.0, 612.0, PAGE_W - 92.0, 76.0), Lang.t("h_home"), false)
