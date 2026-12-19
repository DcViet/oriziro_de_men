extends SceneTree
## Chụp đoạn cuối: màn chương II, đi qua cánh đồng, tới Gốc Đa, rồi trận thủ thành (sửa soạn,
## đang đánh, xem quân, trợ giúp, thắng, thua).
##   godot --path godot --resolution 1280x720 -s tests/shot_siege.gd -- <thư-mục-xuất> --nosave

const STILL := 0.25

var main: Node
var out_dir := "."
var names := ["brief", "chapter", "field", "field_far", "arrive", "plan", "fight", "boss", "upgrade", "help", "win", "loss"]
var at := -1
var t := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)


func _walk(secs: float) -> void:
	for i in int(secs / 0.02):
		main.chase.step(0.02, {"right": true})


func _fight(secs: float) -> void:
	for i in int(secs / 0.02):
		main.siege.step(0.02)
	main.siege.events.clear()


## Đánh cho hết các đợt tới đợt `wave`, xây thêm cây cho đủ sức.
func _until_wave(wave: int) -> void:
	var s: SiegeSim = main.siege
	while s.wave < wave - 1 and s.playing():
		if s.phase == "plan":
			s.cash += 200
			for m in [3, 6, 2, 8, 5]:
				if s.slots[m] == null:
					s.press("card5" if m != 3 else "card4")
					s.press("spot%d" % m)
					break
			s.press("wave")
		_fight(0.5)


func _set_up(n: String) -> void:
	var c: ChaseSim = main.chase
	var s: SiegeSim = main.siege
	match n:
		"brief":
			main.save.persist = false
			c.open()
			main.screen = main.Scr.CHASE
		"chapter":
			c.mode = "chapter"
			c.miss = 3
			c.first_win = true
		"field":
			c.press("walk")
			_walk(2.0)
		"field_far":
			_walk(4.0)
		"arrive":
			_walk(8.0)
		"plan":
			c.press("siege")
			main._chase_events()
			s.press("card3")
		"fight":
			s.press("spot2")
			s.press("card4")
			s.press("spot5")
			s.press("wave")
			_fight(7.0)
		"boss":
			_fight(20.0)
			_until_wave(5)
			s.cash += 200
			s.press("wave")
			_fight(17.0)
			s.press("storm")
			_fight(0.1)
		"upgrade":
			s.focus = 4
			s.card = -1
			s.msg_time = 0.0
		"help":
			s.press("help")
		"win":
			s.press("resume")
			s.phase = "win"
			s.first_win = true
			s.kills = 81
		"loss":
			s.phase = "loss"
			s.hp = 0
			s.kills = 23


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
