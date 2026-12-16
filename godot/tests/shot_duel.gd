extends SceneTree
## Chụp màn giao đấu: chọn đối thủ, đang đấu, chiêu cuối, kết quả.
##   godot --path godot --resolution 1280x720 -s tests/shot_duel.gd -- <thư-mục-xuất>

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
	var d: DuelSim = main.duel
	match step:
		0:
			if t > 0.5:
				main.village.home.xp = 300
				main.screen = main.Scr.DUEL
				d.open_pick()
				d.won[0] = true
				d.sel = 2
				step = 1
				t = 0.0
		1:
			if t > 0.3:
				_shot("d0_pick")
				d.press("fight")
				d.next = t + 0.5 + d.t
				step = 2
				t = 0.0
		2:
			if t > 0.4:
				_shot("d1_telegraph")
				step = 3
				t = 0.0
		3:
			if t > 0.9:
				d.energy = 100
				d.player = d.enemy - 220.0
				d.press("s2")
				step = 4
				t = 0.0
		4:
			if t > 0.75:
				_shot("d2_storm")
				step = 5
				t = 0.0
		5:
			if t > 1.6:
				d.ehp = 1
				d.player = d.enemy - 160.0
				d.press("punch")
				step = 6
				t = 0.0
		6:
			if t > 1.2:
				_shot("d3_result")
				quit()
	return false
