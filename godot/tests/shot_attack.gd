extends SceneTree
## Chụp màn đánh: đặt một vật cản vào tầm đánh rồi ra đòn. Chạy như tests/shot.gd.
##   godot --path godot --resolution 960x540 -s tests/shot_attack.gd -- <thư-mục-xuất> [kind]
## kind: số kiểu vật cản (0 đá, 1 gai, 3 chuồn chuồn, 4 mạng nhện); mặc định 0.

var main: Node
var out_dir := "."
var kind := 0
var step := 0
var t := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	if args.size() > 1:
		kind = int(args[1])
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)


func _shot(name: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out_dir, name])


func _process(delta: float) -> bool:
	t += delta
	match step:
		0:
			if t > 0.5:
				main._on_key(KEY_F1)
				step = 1
				t = 0.0
		1:
			if t > 0.8:
				var s: RunSim = main.sim
				s.obstacles.clear()
				s.pickups.clear()
				var b := RunSim.box_of(kind)
				s.obstacles.append({"kind": kind, "x": s.scroll + RunSim.PLAYER_X + 150.0, "w": b["w"], "y0": b["y0"], "y1": b["y1"], "hit": false})
				_shot("a0_ready")
				main._attack_flag = true
				step = 2
				t = 0.0
		2:
			if t > 0.16:
				_shot("a1_strike")
				step = 3
				t = 0.0
		3:
			if t > 0.12:
				_shot("a2_after")
				step = 4
				t = 0.0
		4:
			if t > 0.1:
				_shot("a3_cooldown")
				print("smashed=%d hits=%d kind=%s" % [main.sim.smashed, main.sim.hits, main.sim.attack_kind])
				quit()
	return false
