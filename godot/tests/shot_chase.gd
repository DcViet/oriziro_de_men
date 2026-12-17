extends SceneTree
## Chụp các cảnh của đoạn đuổi bắt: nút ở chợ, bảng thắng, hướng dẫn, chạy, cúi, vấp, cảnh gắp,
## cảnh gắp, rơi, leo hang, tạm dừng, chương II.
##   godot --path godot --resolution 1280x720 -s tests/shot_chase.gd -- <thư-mục-xuất> --nosave

const STILL := 0.25

var main: Node
var out_dir := "."
var names := ["market", "won", "brief", "run", "duck", "trip", "far", "dive", "grab", "lift", "away", "fade", "fall", "climb", "pause", "chapter"]
var at := -1
var t := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func _run(secs: float, held: Dictionary = {}) -> void:
	var c: ChaseSim = main.chase
	for i in int(secs / 0.02):
		c.step(0.02, held)


func _set_up(n: String) -> void:
	var r: RoadSim = main.road
	var c: ChaseSim = main.chase
	match n:
		"market":
			main.save.persist = false
			r.passed = true
			r.open()
			main.screen = main.Scr.ROAD
		"won":
			r.mode = "won"
			r.pos = Vector2(1180, 110)
		"brief":
			c.open()
			main.screen = main.Scr.CHASE
		"run":
			c.press("run")
			c.d = 640.0
			_run(0.3)
		"duck":
			c.d = ChaseSim.obstacle_x(1) - ChaseSim.HERO_X - 90.0
			c.passed[0] = true
			_run(0.06, {"down": true})
		"trip":
			c.d = ChaseSim.obstacle_x(2) - ChaseSim.HERO_X - 40.0
			c.passed[1] = true
			_run(0.1)
		"far":
			# Quãng giữa đường: cây đa đã khuất, thấy đủ lớp nền, cờ và nấm.
			c.miss = 0
			c.d = 6100.0
			c.passed.fill(true)
			_run(0.3)
		"dive":
			# Vấp lần ba rồi xem cảnh gắp ở bốn nhịp.
			c.miss = 2
			c.passed.fill(false)
			for i in 9:
				c.passed[i] = true
			c.d = ChaseSim.obstacle_x(9) - ChaseSim.HERO_X - 40.0
			_run(0.3)
		"grab":
			_run(0.34)
		"lift":
			_run(0.7)
		"away":
			_run(0.9)
		"fade":
			_run(0.6)
		"fall":
			_run(0.85)
		"climb":
			_run(1.6)
			c.press("jump")
			_run(0.3, {"right": true})
		"pause":
			c.press("pause")
		"chapter":
			c.press("resume")
			c.mode = "sunrise"
			c.time = 0.0
			c.first_win = true
			_run(1.8)


func _process(delta: float) -> bool:
	t += delta
	if t < STILL:
		return false
	t = 0.0
	if at >= 0:
		root.get_texture().get_image().save_png("%s/%s.png" % [out_dir, names[at]])
	at += 1
	if at >= names.size():
		quit()
		return false
	_set_up(names[at])
	# Đứng hình mô phỏng để chụp đúng cảnh đã dựng.
	main.set_process(false)
	main.queue_redraw()
	return false
