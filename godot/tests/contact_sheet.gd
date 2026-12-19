extends SceneTree
## Ghép ảnh chụp màn hình thành các tờ tổng hợp (4 cột, mỗi tờ tối đa 12 ảnh) để xem nhanh.
##   godot --headless --path godot -s tests/contact_sheet.gd -- <thư-mục-ảnh> <tiền-tố-tờ>

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var dir := a[0]
	var prefix := a[1]
	var files: Array = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".png") and not f.begins_with(prefix):
			files.append(f)
	files.sort()
	var tw := 480
	var th := 270
	var cols := 3
	var per := 9
	var sheets := int(ceil(files.size() / float(per)))
	for s in sheets:
		var n := mini(per, files.size() - s * per)
		var rows := int(ceil(n / float(cols)))
		var img := Image.create(cols * tw, rows * th, false, Image.FORMAT_RGB8)
		img.fill(Color.WHITE)
		for i in n:
			var im := Image.load_from_file("%s/%s" % [dir, files[s * per + i]])
			im.convert(Image.FORMAT_RGB8)
			im.resize(tw - 6, th - 6, Image.INTERPOLATE_LANCZOS)
			img.blit_rect(im, Rect2i(0, 0, tw - 6, th - 6), Vector2i((i % cols) * tw + 3, (i / cols) * th + 3))
		img.save_png("%s/%s%d.png" % [dir, prefix, s + 1])
	print("tờ: ", sheets, " ảnh: ", files.size())
	quit()
