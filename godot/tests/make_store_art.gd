extends SceneTree
## Ghép ảnh cửa hàng từ ảnh chụp thô (tests/shot_*.gd, chụp ở 1872x1053 hoặc 1920x1080):
##   godot --headless --path godot -s tests/make_store_art.gd -- <thư mục ảnh thô> <thư mục ra, ví dụ ../store>
## Ra (JPG, không trong suốt): play/phone (1920x1080), play/feature_graphic_1024x500.png, apple/iphone_6.5 (2778x1284), apple/ipad_13 (2752x2064).
## Ảnh Apple: ảnh game đặt giữa, hai bên (hay trên dưới) là chính ảnh đó phóng to rồi làm mờ, vì game cố định 16:9.

## [tên ảnh thô, tên tệp ra]
const PICKS := [
	["title_new", "01_man_mo_dau"], ["v7_meadow", "02_lang_de"], ["wave", "03_vo_dai"], ["road_market", "04_cho_la"],
	["battle", "05_dau_nhen"], ["run", "06_chay_tron"], ["fight", "07_thu_thanh"], ["diary_map", "08_nhat_ky"],
]
const COVER := "res://art/ui/loading_bg.webp"


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 2:
		push_error("thiếu tham số: <thư mục ảnh thô> <thư mục ra>")
		quit(1)
		return
	var src := a[0]
	var out := a[1]
	for d in ["play/phone", "apple/iphone_6.5", "apple/ipad_13"]:
		DirAccess.make_dir_recursive_absolute(out + "/" + d)
	for p in PICKS:
		var im := Image.load_from_file("%s/%s.png" % [src, p[0]])
		if im == null:
			push_error("không có ảnh " + String(p[0]))
			continue
		im.convert(Image.FORMAT_RGB8)
		var n := String(p[1])
		var phone := im.duplicate() as Image
		phone.resize(1920, 1080, Image.INTERPOLATE_LANCZOS)
		phone.save_jpg("%s/play/phone/%s.jpg" % [out, n], 0.92)
		_framed(im, 2778, 1284).save_jpg("%s/apple/iphone_6.5/%s.jpg" % [out, n], 0.92)
		_framed(im, 2752, 2064).save_jpg("%s/apple/ipad_13/%s.jpg" % [out, n], 0.92)
	# Ảnh đại diện Play: tranh bìa đặt cả khung hình, hai bên là chính nó làm mờ.
	var cover := Image.load_from_file(COVER)
	cover.convert(Image.FORMAT_RGB8)
	_framed(cover, 1024, 500).save_jpg(out + "/play/feature_graphic_1024x500.jpg", 0.93)
	print("xong: ", out)
	quit()


## Ảnh `im` đặt vừa khung W x H (giữ tỉ lệ, ở giữa); phần thừa là chính ảnh phóng to phủ kín rồi làm mờ, hơi tối.
func _framed(im: Image, w: int, h: int) -> Image:
	var fw := im.get_width()
	var fh := im.get_height()
	var cover_k := maxf(float(w) / fw, float(h) / fh)
	var bg := im.duplicate() as Image
	bg.resize(int(ceil(fw * cover_k)), int(ceil(fh * cover_k)), Image.INTERPOLATE_BILINEAR)
	var crop := Rect2i((bg.get_width() - w) / 2, (bg.get_height() - h) / 2, w, h)
	bg = bg.get_region(crop)
	# Thu nhỏ rồi phóng lại từng bậc gấp đôi cho mịn (phóng một phát thì ra ô vuông).
	bg.resize(maxi(8, w / 32), maxi(8, h / 32), Image.INTERPOLATE_BILINEAR)
	while bg.get_width() < w or bg.get_height() < h:
		bg.resize(mini(w, bg.get_width() * 2), mini(h, bg.get_height() * 2), Image.INTERPOLATE_BILINEAR)
	for y in h:
		for x in w:
			var c := bg.get_pixel(x, y)
			bg.set_pixel(x, y, Color(c.r * 0.82, c.g * 0.82, c.b * 0.82))
	var fit_k := minf(float(w) / fw, float(h) / fh)
	var fg := im.duplicate() as Image
	fg.resize(int(round(fw * fit_k)), int(round(fh * fit_k)), Image.INTERPOLATE_LANCZOS)
	bg.blit_rect(fg, Rect2i(0, 0, fg.get_width(), fg.get_height()), Vector2i((w - fg.get_width()) / 2, (h - fg.get_height()) / 2))
	return bg
