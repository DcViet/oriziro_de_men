extends SceneTree
## Ghép ảnh thành một tấm để xem: godot -s tests/sheet.gd -- <ra.png> <cột> <ô> file1 file2 ...
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var cols := int(a[1])
	var cell := int(a[2])
	var files := a.slice(3)
	var rows := (files.size() + cols - 1) / cols
	var img := Image.create(cols * cell, rows * cell, false, Image.FORMAT_RGBA8)
	img.fill(Color("8a7a60"))
	for i in files.size():
		var im := Image.load_from_file(files[i])
		var k := minf(float(cell - 8) / im.get_width(), float(cell - 8) / im.get_height())
		im.resize(maxi(1, int(im.get_width() * k)), maxi(1, int(im.get_height() * k)), Image.INTERPOLATE_LANCZOS)
		img.blend_rect(im, Rect2i(0, 0, im.get_width(), im.get_height()), Vector2i((i % cols) * cell + 4, (i / cols) * cell + 4))
	img.save_png(a[0])
	quit()
