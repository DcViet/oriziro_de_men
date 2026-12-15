extends Node2D
## Lớp tĩnh của bản đồ du ký. Chỉ vẽ một lần: Godot giữ lại lệnh vẽ nên mỗi khung
## hình không phải dựng lại hàng nghìn đa giác. Phần động (đèn, nút, Dế Mèn đi)
## do main.gd vẽ phía trên.


func _draw() -> void:
	MapArt.draw_static(self)
