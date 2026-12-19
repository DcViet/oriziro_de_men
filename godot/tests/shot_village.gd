extends SceneTree
## Chụp Làng Dế: các phòng, bản đồ, túi đồ, tạm nghỉ.
##   godot --path godot --resolution 960x540 -s tests/shot_village.gd -- <thư-mục-xuất>

var main: Node
var out_dir := "."
var step := 0
var t := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)


func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out_dir, n])


func _process(delta: float) -> bool:
	t += delta
	var v: VillageSim = main.village
	match step:
		0:
			if t > 0.6:
				v.bag.clear()
				v.x = 640.0
				_shot("v0_music")
				v.x = float(v.cfg["rooms"]["music"]["x"])
				v.press("hand")
				step = 1
				t = 0.0
		1:
			if t > 0.4:
				_shot("v1_pickup")
				v.press("kick")
				step = 2
				t = 0.0
		2:
			if t > 0.22:
				_shot("v2_kick")
				v.mode = "map"
				step = 3
				t = 0.0
		3:
			if t > 0.3:
				_shot("v3_map")
				v.mode = "bag"
				step = 4
				t = 0.0
		4:
			if t > 0.3:
				_shot("v4_bag")
				v.mode = "pause"
				step = 5
				t = 0.0
		5:
			if t > 0.3:
				_shot("v5_pause")
				v.mode = ""
				v.enter("cellar", 298.0)
				step = 6
				t = 0.0
		6:
			if t > 0.4:
				_shot("v6_cellar")
				v.enter("meadow", 700.0)
				v.press("right")
				step = 7
				t = 0.0
		7:
			if t > 0.25:
				_shot("v7_meadow")
				quit()
	return false
