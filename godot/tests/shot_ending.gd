extends SceneTree
## Chụp đoạn kết: chữ cuối game, ăn mừng, đất rung, chú mối, thành phố dưới đất, tên phần II.
##   godot --path godot --resolution 1280x720 -s tests/shot_ending.gd -- <thư-mục-xuất> --nosave

const STILL := 0.25

var main: Node
var out_dir := "."
## [tên, nhịp, giây trong nhịp]
var shots := [["credits", "credits", 11.0], ["party", "party", 1.4], ["quake", "quake", 2.6], ["termite", "termite", 0.9], ["plea", "plea", 1.0], ["city", "city", 4.4], ["title", "title", 3.4], ["soon", "soon", 2.0]]
var at := -1
var t := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)


func _process(delta: float) -> bool:
	t += delta
	if t < STILL:
		return false
	t = 0.0
	if at >= 0:
		root.get_texture().get_image().save_png("%s/%s.png" % [out_dir, shots[at][0]])
	at += 1
	if at >= shots.size():
		quit()
		return false
	main.save.persist = false
	var e: EndingSim = main.ending
	e.open()
	e.step = shots[at][1]
	e.t = shots[at][2]
	e.elapsed = 3.1 + at
	main.screen = main.Scr.ENDING
	# Đứng hình mô phỏng để chụp đúng cảnh đã dựng.
	main.set_process(false)
	main.queue_redraw()
	return false
