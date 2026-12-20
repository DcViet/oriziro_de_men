extends SceneTree
## Chụp làng ở hai thời điểm để thấy biển nhún: godot --path godot --resolution 1280x720 -s tests/shot_bob.gd -- <thư mục ra> --nosave
var main: Node
var n := 0
var out := ""
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0] if a.size() > 0 else OS.get_environment("TEMP")
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)
func _process(delta: float) -> bool:
	n += 1
	if n == 20:
		root.get_texture().get_image().save_png(out + "/bob_a.png")
		main.village.now += 270.0
	if n == 24:
		root.get_texture().get_image().save_png(out + "/bob_b.png")
		quit()
	return false
