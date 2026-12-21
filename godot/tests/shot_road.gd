extends SceneTree
## Chụp các cảnh của Lối về Chợ Lá: chợ, dốc, bẫy, nhện nhảy, đối thoại, đánh, nhện chúa, kết quả,
## và biển chỉ đường ở Gốc Đa.
##   godot --path godot --resolution 1280x720 -s tests/shot_road.gd -- <thư-mục-xuất> --nosave

const STILL := 0.25

var main: Node
var out_dir := "."
var names := ["banyan", "market", "walk", "gate", "road", "trap", "rush", "talk", "choice", "battle", "skill", "boss", "pause", "free", "freed", "cross", "won", "lost"]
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
	var r: RoadSim = main.road
	var n := int(secs / 0.02)
	for i in n:
		r.step(0.02, held)


func _walk(to: Vector2) -> void:
	var r: RoadSim = main.road
	var mode := r.mode
	for i in 900:
		if r.mode != mode or r.pos.distance_to(to) <= 12.0:
			return
		r.step(0.02, {"dir": (to - r.pos).normalized()})


func _set_up(n: String) -> void:
	var r: RoadSim = main.road
	match n:
		"banyan":
			main.save.persist = false
			main.village.enter("banyan", 1180.0)
			main.screen = main.Scr.VILLAGE
		"market":
			r.open()
			main.screen = main.Scr.ROAD
		"walk":
			_walk(Vector2(1060, RoadSim.MARKET_Y))
		"gate":
			r.asked = true
			_walk(Vector2(1060, RoadSim.MARKET_Y))
		"road":
			# Chị Phấn nhờ xong thì biển Dốc nhện mở: bấm biển để lên dốc.
			r.asked = true
			r.press("enter")
			_walk(Vector2(420, 470))
		"trap":
			_walk(RoadSim.KNOTS[0] + Vector2(-30, 10))
		"rush":
			for i in [0, 1, 2]:
				_walk(RoadSim.KNOTS[i])
				r.press("use")
			_run(0.45)
		"talk":
			_run(0.6)
		"choice":
			for i in 3:
				r.press("next")
		"battle":
			r.press("dare")
			r.press("next")
			r.press("next")
			_run(1.1, {"punch": true})
			r.press("s1")
			_run(0.5)
		"skill":
			r.action = -1
			r.charge = 100
			r.press("s2")
			_run(0.92)
		"boss":
			for u in r.enemies:
				u["hp"] = 0
			r.hp = r.hp_max
			_run(1.0)
		"pause":
			r.press("pause")
		"free":
			r.press("resume")
			for u in r.enemies:
				u["hp"] = 0
			_run(0.1)
			_walk(r.followers[3] + Vector2(75, 25))
		"freed":
			r.press("use")
		"cross":
			r.press("next")
			r.press("next")
			_walk(Vector2(880, 310))
		"won":
			_walk(Vector2(1040, 200))
			_walk(Vector2(1200, 90))
		"lost":
			r.press("again")
			r.open()
			r.mode = "talk"
			r.page = 0
			r.press("skip")
			r.hp = 0
			_run(0.05)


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
