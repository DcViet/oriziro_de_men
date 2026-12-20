extends SceneTree
## Chụp bộ vật phẩm màu nước (V2): Bãi Cỏ Sương và kho thức ăn trong hang.
##   godot --path godot --resolution 1280x720 -s tests/shot_kit2.gd -- <thư-mục-xuất>

var main: Node
var out_dir := "."
var names := ["x0", "pasture", "pantry", "hud", "arena"]
var at := -1
var t := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	main.save.persist = false
	root.add_child(main)


func _set_up(n: String) -> void:
	match n:
		"pasture":
			main._open_pasture()
			main.pasture.pos = Vector2(420, 400)
		"pantry":
			main.screen = main.Scr.VILLAGE
			main.village.home.grass = 14.0
			main.village.home.dew = 12.0
			main.village.enter("pantry")
		"arena":
			main.duel.open_arena(0)
			main.screen = main.Scr.DUEL
			main.duel.press("start")
		"hud":
			main.village.enter("bedroom")
			main.village.msg = "v_start"
			main.village.until = main.village.now + 1.0e9


func _process(delta: float) -> bool:
	t += delta
	if t < 0.4:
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
