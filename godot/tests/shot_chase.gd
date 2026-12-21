extends SceneTree
## Chụp các cảnh của đoạn đuổi bắt: nút ở chợ, bảng thắng, hướng dẫn, chạy, cúi, vấp, cảnh gắp,
## cảnh gắp, rơi, leo hang, tạm dừng, chương II.
##   godot --path godot --resolution 1280x720 -s tests/shot_chase.gd -- <thư-mục-xuất> --nosave

const STILL := 0.25

var main: Node
var out_dir := "."
var names := ["market", "won", "free", "alert", "swoop", "run", "duck", "trip", "far", "dive", "grab", "lift", "away", "fade", "fall", "climb", "warn", "home", "crumble", "thrown", "pause", "esc1", "esc2", "esc3", "esc4", "field"]
var at := -1
var t := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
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
		"free":
			c.open("market_end")
			main.screen = main.Scr.CHASE
			_run(1.5, {"right": true})
		"alert":
			# Lời người ở chợ do người chơi bấm tiếp: đọc hết rồi Lão Chả mới tới.
			c.warn_i = c.warn.size()
			_run(c.free_time() - 1.5 + 0.3)
		"swoop":
			_run(ChaseSim.ALERT_TIME - 0.55 + 0.7)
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
		"warn":
			# Đứng trên bậc 2, Lão Chả đang bay về.
			c.level = 2
			c.highest = 2
			c.x = c.ledge_x(2)
			c.y = 2.0 * ChaseSim.RISE
			c.v = 0.0
			c.ground = true
			c.bird = "warn"
			c.bird_left = 0.5
			_run(0.02)
		"home":
			_run(1.2)
		"crumble":
			# Đứng trên bậc sụp 3, bậc 6 đã mất.
			c.bird = "away"
			c.bird_left = 4.0
			c.level = 3
			c.highest = 3
			c.x = c.ledge_x(3)
			c.y = 3.0 * ChaseSim.RISE
			c.crumbled[3] = c.t - 1.4
			c.crumbled[6] = c.t - 3.0
			_run(0.02)
		"thrown":
			c.crumbled.fill(-1.0)
			c.level = 6
			c.checkpoint = 4
			c.y = 6.0 * ChaseSim.RISE
			c.x = c.ledge_x(6)
			c.bird = "home"
			c.bird_left = 2.0
			c.press("jump")
			_run(0.8)
		"pause":
			c.mode = "climb"
			c.ground = true
			c.press("pause")
		"esc1":
			c.press("resume")
			c.mode = "escape"
			c.from_cave = false
			c.d = ChaseSim.FINISH
			c.time = 0.0
			_run(1.0)
		"esc2":
			_run(1.2)
		"esc3":
			_run(1.4)
		"esc4":
			c.line_age = 1.0
			c.press("next")
			_run(0.4)
		"field":
			c.first_win = true
			_run(1.0)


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
