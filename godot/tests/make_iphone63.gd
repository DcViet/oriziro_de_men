extends SceneTree
## Ảnh chụp iPhone 6,3 inch (2556x1179) cho App Store Connect, thu từ bộ 6,5 inch (2778x1284) đã ghép sẵn:
##   godot --headless --path godot -s tests/make_iphone63.gd -- ../store
## App Store Connect (từ cuối 2026) lấy ô "iPhone with Dynamic Island" làm ô chính và chỉ nhận 2556x1179 hoặc 2622x1206.
## Hai tỉ lệ khung chỉ lệch nhau 0,2% nên thu thẳng, không cắt.


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.is_empty():
		push_error("thiếu tham số: <thư mục store>")
		quit(1)
		return
	var src := a[0] + "/apple/iphone_6.5"
	var out := a[0] + "/apple/iphone_6.3"
	DirAccess.make_dir_recursive_absolute(out)
	var n := 0
	for f in DirAccess.get_files_at(src):
		if not f.ends_with(".jpg"):
			continue
		var im := Image.load_from_file(src + "/" + f)
		if im == null:
			push_error("không đọc được " + f)
			continue
		im.resize(2556, 1179, Image.INTERPOLATE_LANCZOS)
		im.save_jpg(out + "/" + f, 0.93)
		n += 1
	print("xong: %d ảnh vào %s" % [n, out])
	quit()
