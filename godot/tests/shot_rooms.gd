extends SceneTree
## Chụp Dế Mèn ở từng phòng để xem tỉ lệ nhân vật so với đồ đạc.
##   godot --path godot --resolution 1280x720 -s tests/shot_rooms.gd -- <thư-mục-xuất>

var main: Node
var out_dir := "."
var rooms := ["home", "music", "workshop", "tea", "private", "bedroom", "study", "pantry", "cellar", "meadow", "banyan"]
var i := 0
var phase := 0
var t := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)


func _process(delta: float) -> bool:
	t += delta
	if t < 0.5:
		return false
	var v: VillageSim = main.village
	if phase == 0:
		v.mode = ""
		v.enter(rooms[i], 420.0)
		phase = 1
		t = 0.0
	elif phase == 1 and t > 0.3:
		root.get_viewport().get_texture().get_image().save_png("%s/room_%s.png" % [out_dir, rooms[i]])
		i += 1
		phase = 0
		t = 0.0
		if i >= rooms.size():
			quit()
	return false
