extends SceneTree
## Chụp màn tải và chuyển sang bìa: godot --path godot --resolution 1280x720 -s tests/shot_load.gd -- <thư mục ra> --nosave
## Ảnh: load_15/50/90 trong lúc tải, xfade_a/b/c lúc ảnh tải mờ dần sang bìa, title khi xong.
var main: Node
var n := 0
var out := ""
var shots := [0.15, 0.5, 0.9]
var fade_shots := ["xfade_a", "xfade_b", "xfade_c"]
var fade_at := [0.75, 0.45, 0.15]
var done_frames := 0
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0] if a.size() > 0 else OS.get_environment("TEMP")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(delta: float) -> bool:
	n += 1
	if n == 3:
		main.begin_load()
		print("tệp cần nạp: ", main._load_files.size())
	if n > 3 and not shots.is_empty() and main._load_p >= shots[0] and main.screen == main.Scr.LOAD:
		root.get_texture().get_image().save_png(out + "/load_%d.png" % int(shots[0] * 100))
		shots.pop_front()
	if n > 3 and main.screen == main.Scr.TITLE:
		if not fade_shots.is_empty() and main._load_xfade <= fade_at[0]:
			root.get_texture().get_image().save_png(out + "/%s.png" % fade_shots[0])
			fade_shots.pop_front()
			fade_at.pop_front()
		if main._load_xfade <= 0.0:
			done_frames += 1
			if done_frames == 8:
				root.get_texture().get_image().save_png(out + "/title.png")
				print("xong ở khung ", n, ", đã nạp ", main._loaded.size(), " ảnh")
				quit()
	if n > 900:
		print("SAI: quá lâu")
		quit()
	return false
