extends SceneTree
## Chụp các màn của võ đài: sân, chọn đối thủ, đang đấu, ba chiêu, tạm dừng, kết quả.
##   godot --path godot --resolution 1280x720 -s tests/shot_duel.gd -- <thư-mục-xuất> --nosave

const STILL := {"ready": 0.4, "pick": 0.3, "tele": 0.3, "wind": 0.42, "wave": 0.5, "storm": 0.95, "pause": 0.3, "result": 0.4, "lack": 0.4}

var main: Node
var out_dir := "."
var names := STILL.keys()
var at := -1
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


func _fight(gap: float) -> void:
	var d: DuelSim = main.duel
	d.sel = 2
	d.press("start")
	d.foe = d.pos + Vector2(gap, 0)
	d.delay = 99.0


func _set_up(n: String) -> void:
	var d: DuelSim = main.duel
	match n:
		"ready":
			main.save.persist = false
			main.village.home.xp = 320
			main.village.home.grass = 12
			main.village.home.dew = 6
			d.level = main.village.home.level()
			main.screen = main.Scr.DUEL
			d.open_arena()
		"pick":
			d.won[0] = true
			d.sel = 2
			d.press("pick")
		"tele":
			_fight(130.0)
			d.delay = 0.0
		"wind":
			_fight(330.0)
			d.press("s0")
		"wave":
			_fight(200.0)
			d.press("s1")
		"storm":
			_fight(200.0)
			d.charge = 100
			d.press("s2")
		"pause":
			_fight(250.0)
			d.press("pause")
		"result":
			_fight(150.0)
			d.ehp = 1
			d.press("punch")
		"lack":
			main.village.home.grass = 1
			main.village.home.dew = 0
			d.have = [1, 0]
			d.press("ready")
			d.press("start")


func _process(delta: float) -> bool:
	t += delta
	if at < 0:
		if t > 0.5:
			at = 0
			t = 0.0
			_set_up(names[0])
		return false
	if t > float(STILL[names[at]]):
		_shot(names[at])
		at += 1
		t = 0.0
		if at >= names.size():
			quit()
			return false
		_set_up(names[at])
	return false
