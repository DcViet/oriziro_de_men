extends SceneTree
## Chụp toàn bộ màn hình của game vào một thư mục để gửi họa sĩ (docs/reference/screens).
##   godot --path godot --resolution 1280x720 -s tests/shot_screens.gd -- <thư-mục-xuất>
## Đặt sẵn trạng thái (cấp, kho, huy hiệu) cho ảnh đẹp; không ghi file lưu.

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


func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out_dir, n])


func _go(s: int, wait: float = 0.35) -> void:
	step = s
	t = -wait


func _process(delta: float) -> bool:
	t += delta
	if t < 0.0:
		return false
	var v: VillageSim = main.village
	var d: DuelSim = main.duel
	match step:
		0:
			if t > 0.6:
				v.home.xp = 300
				v.home.grass = 9
				v.home.dew = 5
				main.save.stars[0] = 3
				main.save.stars[1] = 2
				main.save.stars[2] = 1
				v.enter("meadow", 225.0)
				v.mode = ""
				_go(1)
		1:
			_shot("06_lang_doi_co")
			v.x = v.spot_x("duel0")
			_go(2, 0.5)
		2:
			_shot("07_lang_hai_co")
			v.mode = "badges"
			_go(3)
		3:
			_shot("09_nhat_ky_huy_hieu")
			v.mode = "map"
			_go(4)
		4:
			_shot("08_nhat_ky_ban_do")
			v.mode = "bag"
			_go(5)
		5:
			_shot("10_nhat_ky_tui_do")
			v.mode = "pause"
			_go(6)
		6:
			_shot("11_nhat_ky_cai_dat")
			v.mode = ""
			v.enter("music", 600.0)
			_go(7)
		7:
			_shot("12_phong_nhac")
			main.duel.won.assign([true, false, false, false])
			main.screen = main.Scr.DUEL
			d.level = v.home.level()
			d.open_arena()
			d.press("pick")
			_go(8)
		8:
			_shot("13_dau_chon_doi_thu")
			d.press("r1")
			d.press("start")
			d.foe = d.pos + Vector2(130, 0)
			d.delay = 0.0
			_go(9, 0.3)
		9:
			_shot("14_dau_tran")
			d.ehp = 1
			d.press("punch")
			_go(10, 1.2)
		10:
			_shot("15_dau_ket_qua")
			main.screen = main.Scr.MAP
			_go(11)
		11:
			_shot("16_ban_do_chuong")
			main._on_key(KEY_F2)
			_go(12, 0.3)
		12:
			_shot("17_gioi_thieu_chuong")
			main._on_key(KEY_SPACE)
			_go(13, 2.0)
		13:
			_shot("18_chay")
			main.screen = main.Scr.PAUSE
			_go(14)
		14:
			_shot("19_chay_tam_nghi")
			main.screen = main.Scr.PLAY
			main.sim.status = RunSim.Status.WON
			main._finish_run()
			main.screen = main.Scr.END
			_go(15)
		15:
			_shot("20_chay_ket_thuc")
			quit()
	return false
