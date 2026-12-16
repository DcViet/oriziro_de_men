extends SceneTree
## Chụp màn Hang của tôi và bảng huy hiệu.
##   godot --path godot --resolution 1280x720 -s tests/shot_home.gd -- <thư-mục-xuất>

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


func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out_dir, n])


func _process(delta: float) -> bool:
	t += delta
	var h: HomeSim = main.home
	match step:
		0:
			if t > 0.6:
				h.xp = 300
				h.grass = 12
				h.dew = 8
				main.save.stars[0] = 3
				main.save.stars[1] = 2
				main.save.stars[2] = 1
				_shot("h0_home")
				main._home_action("grass")
				step = 1
				t = 0.0
		1:
			if t > 0.5:
				_shot("h1_grass")
				step = 2
				t = 0.0
		2:
			if t > 0.8:
				_shot("h2_after")
				main._home_action("badges")
				step = 3
				t = 0.0
		3:
			if t > 0.3:
				_shot("h3_badges")
				quit()
	return false
