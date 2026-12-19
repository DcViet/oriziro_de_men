extends SceneTree
## Chụp vài khung hình của màn chơi để xem bằng mắt (không phải kiểm thử tự động).
## Cách chạy (cần cửa sổ, không dùng --headless):
##   godot --path godot --resolution 960x540 -s tests/shot.gd -- <thư-mục-xuất>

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


func _shot(name: String) -> void:
	var img := root.get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [out_dir, name])


func _process(delta: float) -> bool:
	t += delta
	match step:
		0:
			if t > 0.6:
				_shot("map")
				main._on_key(KEY_F4)
				step = 1
				t = 0.0
		1:
			if t > 1.6:
				_shot("run")
				main._jump_flag = true
				step = 2
				t = 0.0
		2:
			if t > 0.16:
				_shot("jump_up")
				step = 3
				t = 0.0
		3:
			if t > 0.28:
				_shot("jump_down")
				step = 4
				t = 0.0
		4:
			if t > 0.7:
				main._touches[7] = "duck"
				step = 5
				t = 0.0
		5:
			if t > 0.45:
				_shot("duck")
				quit()
	return false
