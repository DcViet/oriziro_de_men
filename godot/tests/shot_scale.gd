extends SceneTree
## Chụp các map 2,5D (Bãi Cỏ Sương, dốc Chợ Lá, võ đài) để so tỷ lệ nhân vật với cảnh.
##   godot --path godot --resolution 1280x720 -s tests/shot_scale.gd -- <thư-mục-xuất> --nosave

const STILL := 0.25

var main: Node
var out_dir := "."
var names := ["x0", "pasture_a", "pasture_b", "road_a", "road_b", "arena"]
var at := -1
var t := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)


func _set_up(n: String) -> void:
	match n:
		"pasture_a":
			main.save.persist = false
			main._open_pasture()
			main.pasture.pos = Vector2(560, 560)
		"pasture_b":
			main.pasture.pos = Vector2(600, 200)
		"road_a":
			main.road.open()
			main.screen = main.Scr.ROAD
			main.road.mode = "road"
			main.road.pos = RoadSim.SLOPE_START
		"road_b":
			main.road.pos = Vector2(700, 160)
		"arena":
			main.duel.open_arena(0)
			main.screen = main.Scr.DUEL


func _process(delta: float) -> bool:
	t += delta
	if t < STILL:
		return false
	t = 0.0
	if at >= 0:
		root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out_dir, names[at]])
	at += 1
	if at >= names.size():
		quit()
		return true
	_set_up(names[at])
	return false
