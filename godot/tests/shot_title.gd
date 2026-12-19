extends SceneTree
## Chụp màn mở đầu: ảnh bìa, trang menu, Nhật ký (huy hiệu), Cài đặt, Chính sách.
##   godot --path godot --resolution 1280x720 -s tests/shot_title.gd -- <thư-mục-xuất> --nosave

var main: Node
var out_dir := "."
var step := 0
var t := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.save.persist = false
	main.save.duel_won[0] = true
	main.save.duel_won[1] = true
	main.save.road_open = true


func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out_dir, n])


func _go(s: int, wait: float) -> void:
	step = s
	t = -wait


func _process(delta: float) -> bool:
	t += delta
	if t < 0.0:
		return false
	match step:
		0:
			if t > 0.5:
				_shot("01_man_mo_dau_bia")
				main.title.press("tap")
				_go(1, 1.6)
		1:
			_shot("02_man_mo_dau_menu")
			main.title.press("diary")
			_go(2, 0.3)
		2:
			_shot("03_man_mo_dau_nhat_ky")
			main.title.press("back")
			main.title.press("settings")
			_go(3, 0.3)
		3:
			_shot("04_man_mo_dau_cai_dat")
			main.title.press("back")
			main.title.press("policy")
			_go(4, 0.3)
		4:
			_shot("05_man_mo_dau_chinh_sach")
			quit()
	return false
