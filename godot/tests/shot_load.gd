extends SceneTree
## Chụp màn tải: godot --path godot --resolution 1280x720 -s tests/shot_load.gd -- <thư mục ra> --nosave
var main: Node
var n := 0
var out := ""
var shots := [0.15, 0.5, 0.9]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0] if a.size() > 0 else OS.get_environment("TEMP")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(delta: float) -> bool:
	n += 1
	if n == 3:
		main.begin_load()
		print("tệp cần nạp: ", main._load_files.size())
	if n > 3 and not shots.is_empty() and main._load_p >= shots[0]:
		root.get_texture().get_image().save_png(out + "/load_%d.png" % int(shots[0] * 100))
		shots.pop_front()
	if n > 3 and main.screen == main.Scr.TITLE:
		print("xong ở khung ", n, ", đã nạp ", main._loaded.size(), " ảnh")
		quit()
	if n > 600:
		print("SAI: quá lâu")
		quit()
	return false
