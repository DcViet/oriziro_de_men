extends Node2D
## Lớp tĩnh của bản đồ du ký. Chỉ vẽ một lần: Godot giữ lại lệnh vẽ nên mỗi khung
## hình không phải dựng lại hàng nghìn đa giác. Phần động (đèn, nút, Dế Mèn đi)
## do main.gd vẽ phía trên.
##
## Nếu họa sĩ giao `res://art/map/map_bg.png` thì dùng ảnh đó; chưa có thì dùng
## bản vẽ tạm bằng code trong map_art.gd. Quy ước khung ảnh ở docs/ART_SPEC.md.

## Khung thế giới mà ảnh nền phủ lên (chừa lề ngoài khung 1600x900 cho màn hình rộng).
const BG_BOX := Rect2(-300.0, -150.0, 2200.0, 1200.0)
const BG_PATH := "res://art/map/map_bg.png"


func _draw() -> void:
	if ResourceLoader.exists(BG_PATH):
		_draw_painted(load(BG_PATH) as Texture2D)
	else:
		MapArt.draw_static(self)


func _draw_painted(tex: Texture2D) -> void:
	var ext := 4000.0
	var b := BG_BOX
	var tw := float(tex.get_width())
	var th := float(tex.get_height())
	# Ảnh chính.
	draw_texture_rect(tex, b, false)
	# Phần lề vượt ra ngoài ảnh: kéo giãn hàng/cột điểm ảnh ngoài cùng cho liền màu.
	var l := Rect2(b.position.x - ext, b.position.y, ext, b.size.y)
	var r := Rect2(b.end.x, b.position.y, ext, b.size.y)
	var u := Rect2(b.position.x, b.position.y - ext, b.size.x, ext)
	var d := Rect2(b.position.x, b.end.y, b.size.x, ext)
	draw_texture_rect_region(tex, l, Rect2(0.0, 0.0, 2.0, th))
	draw_texture_rect_region(tex, r, Rect2(tw - 2.0, 0.0, 2.0, th))
	draw_texture_rect_region(tex, u, Rect2(0.0, 0.0, tw, 2.0))
	draw_texture_rect_region(tex, d, Rect2(0.0, th - 2.0, tw, 2.0))
	# Bốn góc.
	draw_texture_rect_region(tex, Rect2(b.position.x - ext, b.position.y - ext, ext, ext), Rect2(0.0, 0.0, 2.0, 2.0))
	draw_texture_rect_region(tex, Rect2(b.end.x, b.position.y - ext, ext, ext), Rect2(tw - 2.0, 0.0, 2.0, 2.0))
	draw_texture_rect_region(tex, Rect2(b.position.x - ext, b.end.y, ext, ext), Rect2(0.0, th - 2.0, 2.0, 2.0))
	draw_texture_rect_region(tex, Rect2(b.end.x, b.end.y, ext, ext), Rect2(tw - 2.0, th - 2.0, 2.0, 2.0))
