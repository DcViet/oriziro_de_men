extends SceneTree
## Chụp cảnh hội thoại: godot --path godot --resolution 1280x720 -s tests/shot_story.gd -- <thư mục ra> --nosave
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
	if n == 5:
		main.story.open("cricket_friend")
		main.screen = main.Scr.STORY
	if n == 60:
		main.story.t = 1.0
		main.story.press("next")
	if n == 90:
		root.get_texture().get_image().save_png(out + "/story1.png")
		main.story.t = 1.0
		main.story.press("next")
	if n == 100:
		root.get_texture().get_image().save_png(out + "/story2.png")
		quit()
	return false
