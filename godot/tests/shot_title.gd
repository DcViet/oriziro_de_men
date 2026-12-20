extends SceneTree
## Chụp màn mở đầu: godot --path godot --resolution 1280x720 -s tests/shot_title.gd -- <thư mục ra> --nosave
var main: Node
var n := 0
var out := ""
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0] if a.size() > 0 else OS.get_environment("TEMP")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(delta: float) -> bool:
	n += 1
	if n == 90:
		root.get_texture().get_image().save_png(out + "/title_new.png")
		main.title.has_progress = true
	if n == 100:
		root.get_texture().get_image().save_png(out + "/title_cont.png")
		main.title.press("settings") if main.title.has_method("press") else null
	if n == 200:
		root.get_texture().get_image().save_png(out + "/title_page.png")
		quit()
	return false
