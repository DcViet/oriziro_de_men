extends SceneTree
## Chụp bảng tạm dừng thủ thành (có nút Về hang) và Đồi cỏ lúc trận đang nghỉ:
##   godot --path godot --resolution 1280x720 -s tests/shot_siege_hold.gd -- <thư mục ra> --nosave
var main: Node
var n := 0
var out := ""
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0] if a.size() > 0 and not String(a[0]).begins_with("--") else OS.get_environment("TEMP")
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)
func _process(_d: float) -> bool:
	n += 1
	if n == 5:
		main._open_siege()
		main.siege.press("pause")
	if n == 30:
		root.get_texture().get_image().save_png(out + "/siege_pause.png")
		main._siege_held = true
		main.screen = main.Scr.VILLAGE
		main.village.siege_wait = true
		main.village.enter("meadow", 500.0)
	if n == 60:
		root.get_texture().get_image().save_png(out + "/siege_meadow.png")
		quit()
	return false
