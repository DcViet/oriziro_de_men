extends SceneTree
## Chụp chỗ hái cỏ, hứng sương ở Đồi cỏ: đứng yên, đang hái cỏ, huy hiệu.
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
				v.home.xp = 300
				v.home.grass = 12
				v.home.dew = 8
				main.save.duel_won[0] = true
				main.save.duel_won[1] = true
				main.save.road_open = true
				v.enter("meadow", 225.0)
				_shot("h0_idle")
				v.x = v.spot_x("cave")
				step = 1
				t = 0.0
		1:
			if t > 0.5:
				_shot("h1_grass")
				step = 2
				t = 0.0
		2:
			if t > 0.8:
				v.x = v.spot_x("duel0")
				_shot("h2_after")
				v.press("badges")
				step = 3
				t = 0.0
		3:
			if t > 0.3:
				_shot("h3_badges")
				quit()
	return false
