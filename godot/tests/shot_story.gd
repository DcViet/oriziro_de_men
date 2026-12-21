extends SceneTree
## Chụp cảnh hội thoại: godot --path godot --resolution 1280x720 -s tests/shot_story.gd -- <thư mục ra> [mã cảnh ...] --nosave
## Mỗi cảnh chụp dòng đầu, rồi dòng hai (st_<cảnh>_1.png, st_<cảnh>_2.png).
var main: Node
var n := 0
var out := ""
var ids: Array[String] = []
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0] if a.size() > 0 and not String(a[0]).begins_with("--") else OS.get_environment("TEMP")
	for i in range(1, a.size()):
		if not String(a[i]).begins_with("--"):
			ids.append(String(a[i]))
	if ids.is_empty():
		ids = ["market_end"]
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)
func _process(delta: float) -> bool:
	n += 1
	var k := (n - 5) / 60
	var ph := (n - 5) % 60
	if n < 5:
		return false
	if k >= ids.size():
		quit()
		return false
	var id := ids[k]
	if ph == 0:
		main.story.open(id)
		main.screen = main.Scr.STORY
	if ph == 30:
		root.get_texture().get_image().save_png("%s/st_%s_1.png" % [out, id])
		main.story.t = 1.0
		main.story.press("next")
	if ph == 55:
		root.get_texture().get_image().save_png("%s/st_%s_2.png" % [out, id])
	return false
