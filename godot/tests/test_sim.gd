extends SceneTree
## Kiểm thử lõi mô phỏng. Chạy:
##   godot --headless --path godot -s tests/test_sim.gd
## Thoát với mã 1 nếu có ca sai.

const DT := 1.0 / 120.0

var _fails := 0
var _checks := 0


func _init() -> void:
	_test_lang()
	_test_save_roundtrip()
	_test_sprites()
	_test_demen_frames()
	_test_village()
	_test_home()
	_test_costs()
	_test_pantry()
	_test_secret()
	_test_gift()
	_test_story()
	_test_siege_hold()
	_test_chat()
	_test_market_pad()
	_test_gates()
	_test_spots()
	_test_clips()
	_test_pasture()
	_test_stage()
	_test_title()
	_test_book()
	_test_journal()
	_test_store()
	_test_duel()
	_test_road()
	_test_chase()
	_test_field()
	_test_siege()
	_test_ending()
	print("Kiểm thử: %d ca, %d sai" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)


func _check(ok: bool, what: String) -> void:
	_checks += 1
	if not ok:
		_fails += 1
		printerr("SAI: " + what)


func _test_lang() -> void:
	var font: Font = load("res://ui/Exo2.ttf")
	var missing := {}
	for key in Lang.TEXT:
		var row: Array = Lang.TEXT[key]
		_check(row.size() == Lang.CODES.size(), "khóa '%s' đủ %d ngôn ngữ" % [key, Lang.CODES.size()])
		for text in row:
			for ch in String(text):
				if ch == " " or ch == "\n" or ch == "%":
					continue
				if not font.has_char(ch.unicode_at(0)):
					missing[ch] = true
	_check(missing.is_empty(), "font Exo2 có đủ ký tự (thiếu: %s)" % ", ".join(missing.keys()))
	for key in Badges.NAMES:
		_check(Lang.TEXT.has(key), "huy hiệu %s có tên" % key)


func _test_save_roundtrip() -> void:
	var s := SaveData.new()
	s.persist = false
	_check(not Badges.earned(s).has(true), "lúc đầu chưa có huy hiệu nào")
	s.duel_won[1] = true
	s.road_open = true
	var b := Badges.earned(s)
	_check(b.size() == Badges.count() and b[1] and b[4] and not b[0] and not b[5], "huy hiệu theo đối thủ đã thắng và đường Chợ Lá")
	s.siege_won = true
	_check(Badges.earned(s)[5], "thắng thủ thành thì có huy hiệu Vệ binh Gốc Đa")


## Mọi sprite trong hợp đồng phải có file PNG, tỉ lệ khung đúng (sai số 3%) và điểm neo nằm trong ảnh.
func _test_sprites() -> void:
	for name in SpriteSpec.SPECS:
		var sp: Dictionary = SpriteSpec.SPECS[name]
		var path := "res://art/%s.png" % name
		_check(ResourceLoader.exists(path), "có file %s" % path)
		if not ResourceLoader.exists(path):
			continue
		var t := load(path) as Texture2D
		var ratio := float(t.get_width()) / float(t.get_height())
		_check(absf(ratio / float(sp["ratio"]) - 1.0) < 0.03, "%s đúng tỉ lệ khung (%.3f, cần %.3f)" % [name, ratio, float(sp["ratio"])])
		_check(float(sp["ax"]) >= 0.0 and float(sp["ax"]) <= 1.0 and float(sp["ay"]) >= 0.0 and float(sp["ay"]) <= 1.0, "%s: điểm neo trong ảnh" % name)


## Mọi khung hình hoạt ảnh Dế Mèn phải có file và là khung vuông như họa sĩ giao.
func _test_demen_frames() -> void:
	for anim in SpriteSpec.DEMEN_ANIMS:
		var ms: Array = SpriteSpec.DEMEN_ANIMS[anim]["ms"]
		for i in ms.size():
			var path := "res://art/demen/%s/%02d.png" % [anim, i]
			_check(ResourceLoader.exists(path), "có file %s" % path)
			if ResourceLoader.exists(path):
				var tx := load(path) as Texture2D
				_check(tx.get_width() == tx.get_height(), "%s là khung vuông" % path)


## Đi bộ n giây với các nút giữ cho trước.
func _walk(v: VillageSim, secs: float, held: Dictionary) -> void:
	var el := 0.0
	while el < secs:
		v.step(DT, held)
		el += DT


func _test_village() -> void:
	var v := _vs()
	var cfg: Dictionary = v.cfg
	_check(v.room == "home" and v.mode == "", "làng bắt đầu ở Hang của tôi")
	_check(cfg["rooms"].size() == 14, "mười bốn phòng: chín trong hang, hai hang trống, ba ngoài hang (Đồi cỏ, Cánh đồng, Gốc Đa)")
	for id in cfg["rooms"]:
		var rm: Dictionary = cfg["rooms"][id]
		for side in ["left", "right"]:
			_check(String(rm[side]) == "" or cfg["rooms"].has(rm[side]), "%s: lối %s dẫn tới phòng có thật" % [id, side])
		_check(Lang.has_key("room_%s" % id), "%s có tên phòng" % id)
	# Bốn đối thủ mỗi người một nơi: Dế đồng ở Đồi cỏ, Dế chũi ở hang trống, Bọ ngựa ở Quán trà, Xén tóc ở Gốc Đa.
	var met := {}
	for id in cfg["rooms"]:
		for sp in (cfg["rooms"][id] as Dictionary).get("spots", []):
			if String(sp["id"]).begins_with("duel"):
				met[sp["id"]] = id
	_check(met.size() == 4 and met.get("duel0") == "meadow" and met.get("duel1") == "tunnel2" and met.get("duel2") == "tea" and met.get("duel3") == "banyan", "Dế đồng ở Đồi cỏ, Dế chũi ở hang trống, Bọ ngựa ở Quán trà, Xén tóc ở Gốc Đa (%s)" % str(met))
	# Đồi cỏ có hai cửa xuống: Hang của tôi và Quán trà; lối bí mật (hang giả) dẫn tới Bãi Cỏ Sương.
	var vv := _vs()
	vv.enter("meadow")
	vv.x = vv.spot_x("tea")
	vv.press("hand")
	_check(vv.room == "tea" and vv.events.has("room"), "cửa ở Đồi cỏ xuống Quán trà")
	vv.x = vv.spot_x("leave_tea")
	vv.press("hand")
	_check(vv.room == "meadow" and vv.spot_near() == "", "từ Quán trà lên lại Đồi cỏ, đứng ngoài tầm với của cửa")
	vv.enter("meadow")
	vv.x = vv.spot_x("hole")
	vv.press("hand")
	_check(vv.room == "tunnel1" and vv.events.has("room"), "hang giả ở Đồi cỏ dẫn vào hang trống")
	vv.x = vv.spot_x("out")
	vv.press("hand")
	_check(vv.room == "meadow" and vv.spot_near() == "", "hang trống có lối quay ra Đồi cỏ")
	vv.enter("tunnel1", 350.0)
	var steps := 0
	while vv.room != "tunnel2" and steps < 4000:
		vv.step(1.0 / 60.0, {"right": true})
		steps += 1
	_check(vv.room == "tunnel2" and steps > 150, "đi hết hang trống thứ nhất sang hang thứ hai (%d bước)" % steps)
	vv.x = vv.spot_x("duel1")
	vv.press("hand")
	_check(vv.events.has("talk") and vv.talk_id.begins_with("mole_") and vv.rival == 1, "Dế chũi đứng trong hang trống thứ hai, nói trước khi đấu")
	vv.x = vv.spot_x("pasture")
	vv.press("hand")
	_check(vv.events.has("pasture"), "cuối hang trống là lối lên Bãi Cỏ Sương")
	vv.enter("meadow")
	vv.x = vv.spot_x("cave")
	vv.press("hand")
	_check(vv.room == "home", "cửa hang thật vào Hang của tôi")
	# Gốc Đa là đấu trường riêng: Quán trà và Phòng đọc không có lối lên, Gốc Đa cũng không có lối xuống Quán trà.
	for from in ["study", "tea", "banyan"]:
		var ids := []
		for sp in VillageSim.EXTRA_ROOMS[from].get("spots", []):
			ids.append(sp["id"])
		_check(not ids.has("surface") and not ids.has("den"), "%s: không có lối lên/xuống Gốc Đa" % from)
	_check(not VillageSim.DOORS.has("surface") and not VillageSim.DOORS.has("den"), "không còn cửa nối Gốc Đa với Quán trà")
	# Đi từ Hang của tôi sang phải qua hết các phòng trong hang tới phòng đọc, cuối là vách.
	var path: Array[String] = ["music"]
	while String(cfg["rooms"][path[-1]]["right"]) != "" and path.size() < 12:
		path.append(String(cfg["rooms"][path[-1]]["right"]))
	_check(path == ["music", "workshop", "bedroom", "study"], "chuỗi phòng trong hang bí mật (%s)" % str(path))
	var priv: Array[String] = ["tea"]
	while String(cfg["rooms"][priv[-1]]["right"]) != "" and priv.size() < 12:
		priv.append(String(cfg["rooms"][priv[-1]]["right"]))
	_check(priv == ["tea", "private"], "Quán trà chỉ có một lối sang Phòng riêng (%s)" % str(priv))
	v.enter("study", 1200.0)
	_walk(v, 0.5, {"right": true})
	_check(v.room == "study" and v.x <= 1242.0, "tới vách thì dừng")
	v.enter("study", 640.0)
	v.press("hand")
	_check(v.mode == "journal", "phòng đọc: mở sổ Nhật ký")
	v.press("close")
	v.enter("music")
	# Mọi ảnh và hoạt ảnh trong manifest có file thật; sheet 960 x 640 chia 3 cột.
	for id in v.anim:
		var a: Dictionary = v.anim[id]
		_check(ResourceLoader.exists("res://art/village/" + String(a["file"])), "có file hoạt ảnh %s" % id)
		_check((a["ms"] as Array).size() >= int(a["count"]), "%s: đủ thời lượng cho %d ô" % [id, int(a["count"])])
		if ResourceLoader.exists("res://art/village/" + String(a["file"])):
			var tx := load("res://art/village/" + String(a["file"])) as Texture2D
			_check(tx.get_width() == 960 and tx.get_height() == 640, "%s là sheet 960x640" % id)
	for key in VillageSim.data()["assets"]:
		_check(ResourceLoader.exists("res://art/village/" + String(VillageSim.data()["assets"][key])), "có asset %s" % key)
	# Nút điều khiển kiểu cũ (art/village/ui) và bộ giao diện 01 của họa sĩ (art/kit): icon, khung dùng trong game đều có file.
	for id in ["left", "right", "down", "up", "punch", "kick", "pause", "close", "hand", "check", "map", "bag"]:
		_check(ResourceLoader.exists("res://art/village/ui/%s.png" % id), "có nút điều khiển %s" % id)
	var kit_files: Array[String] = []
	kit_files.append_array(Array(VillageView.KIT_ICON.values(), TYPE_STRING, "", null))
	kit_files.append_array(JournalView.TAB_ICON)
	kit_files.append_array(VillageView.BAG_KIT.values())
	kit_files.append_array(["actions/play", "nav/journal", "plates/primary", "plates/primary_pressed", "plates/secondary", "plates/resource"])
	for f in kit_files:
		_check(ResourceLoader.exists("res://art/kit/%s.png" % f), "có file bộ giao diện 01: %s" % f)
	_check(ResourceLoader.exists("res://art/title/scene.webp"), "có tranh nền màn mở đầu")

	# Chưa đứng gần vật phẩm: bị nhắc đến gần hơn.
	v.x = 200.0
	v.press("hand")
	_check(v.msg == "v_far" and v.bag.is_empty(), "xa vật phẩm thì không nhặt được")
	# Đứng gần sáo thì nhặt được, nhặt lần hai chỉ nhắc đã có.
	v.x = float(cfg["rooms"]["music"]["x"])
	v.press("hand")
	_check(v.bag.has("flute") and v.events.has("pickup"), "nhặt được sáo")
	v.press("hand")
	_check(v.msg == "v_have" and v.bag.size() == 1, "nhặt lần hai không thêm")

	# Đi tới mép phải thì sang phòng bên phải, mép trái thì quay lại.
	v.x = 1230.0
	var leave_x := 0.0
	while v.room == "music":
		leave_x = v.x
		v.step(DT, {"right": true})
	_check(v.room == "workshop" and v.x < 200.0 and absf((v.x + 1280.0) - (leave_x + 280.0 * DT)) < 20.0, "sang phòng bên cạnh đúng chỗ nối tiếp, ảnh không nhảy (rời x %.0f, vào x %.0f)" % [leave_x, v.x])
	_check(v.room == "workshop" and v.x < 200.0, "ra mép phải sang xưởng may (phòng %s, x %.0f)" % [v.room, v.x])
	_walk(v, 0.8, {"left": true})
	_check(v.room == "music", "ra mép trái quay về phòng nhạc (phòng %s)" % v.room)

	# Chấm Bãi Cỏ Sương trên bản đồ: chọn thì sang màn bãi, không đổi phòng.
	v.press("map")
	var room_before := v.room
	v.press("go-pasture")
	_check(v.events.has("pasture") and v.mode == "" and v.room == room_before, "chọn Bãi Cỏ Sương trên bản đồ thì sang bãi")
	v.events.clear()

	# Rương chưa mở được khi chưa đủ ba món; đủ rồi thì thắng.
	v.press("map")
	_check(v.mode == "map", "bấm M mở bản đồ")
	v.press("go-cellar")
	_check(v.room == "cellar" and v.mode == "", "chọn điểm trên bản đồ thì sang hầm đèn")
	v.x = float(cfg["rooms"]["cellar"]["x"])
	v.press("hand")
	_check(not v.won and v.msg == "v_need_all", "thiếu đồ thì rương không mở")
	v.bag["thread"] = true
	v.bag["dew"] = true
	v.press("hand")
	_check(v.won and v.mode == "win" and v.events.has("win"), "đủ ba món thì mở rương, thắng")
	_check(not v.item_visible(), "rương biến mất sau khi mở")
	v.press("restart")
	_check(not v.won and v.bag.is_empty() and v.room == "home", "chơi lại: xóa túi, về hang")

	# Thang: từ phòng nhạc leo xuống hầm đèn trong 1,5 giây.
	v = _vs()
	v.enter("music")
	v.x = float(cfg["ladderX"])
	v.press("hand")
	_check(v.climb == 1, "đứng ở thang thì leo")
	_walk(v, 0.8, {})
	_check(v.climb == 2 and v.room == "cellar", "nửa đường leo đã đổi sang hầm đèn")
	_walk(v, 0.8, {})
	_check(v.climb == 0 and v.room == "cellar" and absf(v.x - float(cfg["ladderX"])) < 0.5, "leo xong đứng ở chân thang hầm")
	_check(v.hero_pose()[0] == "sit_right", "đứng yên dùng khung sit_right")

	# Hành động: nhảy xong tự hết; ngồi giữ khi còn giữ nút xuống rồi đứng dậy.
	v.press("up")
	_check(v.action == "jump", "bấm lên là nhảy")
	_walk(v, 1.0, {})
	_check(v.action == "", "nhảy xong thì hết hành động")
	v.press("punch")
	_check(v.action == "punch" and v.events.has("swing"), "đấm chỉ là hoạt ảnh trình diễn")

	# Tiến độ lưu và đọc lại.
	var s := SaveData.new()
	s.persist = false
	_check(s.village_bag.is_empty() and not s.village_won, "save mới chưa có tiến độ làng")


func _test_home() -> void:
	# Cấp theo XP: 0, 30, 90, 180, 300 là các mốc cấp 1 đến 5.
	_check(Progress.level_of(0) == 1 and Progress.level_of(29) == 1 and Progress.level_of(30) == 2, "cấp 2 ở 30 XP")
	_check(Progress.level_of(300) == 5 and Progress.level_of(449) == 5 and Progress.level_of(450) == 6, "cấp 5 ở 300 XP, cấp 6 ở 450")
	
	_check(absf(Progress.fraction(135) - 0.5) < 0.001, "135 XP là nửa đường từ cấp 3 (90) tới cấp 4 (180)")

	var h := HomeSim.new()
	_check(h.level() == 1 and h.cap() == 12, "mới vào: cấp 1, kho chứa 12")
	_check(h.start("grass") and h.busy == "grass", "bắt đầu hái cỏ")
	_check(not h.start("dew"), "đang bận thì không làm việc khác")
	var el := 0.0
	while el < 1.1:
		h.step(DT)
		el += DT
	_check(h.grass == 2 and h.busy == "" and h.xp == 2 and h.events.size() >= 0, "hái xong được 2 cỏ, 2 XP (cỏ %d, XP %d)" % [h.grass, h.xp])
	_check(h.start("dew"), "hứng sương")
	el = 0.0
	var got := false
	while el < 2.2:
		h.step(DT)
		got = got or h.events.has("dew")
		el += DT
	_check(got and h.dew == 1 and h.xp == 5, "hứng xong được 1 sương, thêm 3 XP (sương %d, XP %d)" % [h.dew, h.xp])

	# Kho đầy thì không làm tiếp, kèm thông báo.
	h.grass = h.cap()
	_check(not h.start("grass") and h.events.has("full") and h.msg == "h_full_grass", "kho cỏ đầy thì từ chối")
	# Gần đầy: chỉ nhận phần còn chứa được.
	h.grass = h.cap() - 1
	h.start("grass")
	el = 0.0
	while el < 1.1:
		h.step(DT)
		el += DT
	_check(h.grass == h.cap(), "chỉ lấy phần còn chỗ chứa")

	# Lên cấp phát sự kiện level khi XP qua mốc.
	h = HomeSim.new()
	h.xp = 29
	h.reward_siege()
	_check(h.level() == 2 and h.xp == 89 and h.events.has("level"), "giữ Gốc Đa +60 XP, qua mốc 30 là cấp 2")

	# Cỏ, sương lấy ở Bãi Cỏ Sương (đường mòn giữa Đồi cỏ và Gốc Đa), không còn hái ở làng.
	var v := _vs()
	for sp in v.spots():
		_check(not String(sp["id"]) in ["grass", "dew", "pasture", "road"], "trong hang không có chỗ hái cỏ, hứng sương, cửa màn riêng")
	var ex := v.spot_x("exit")
	v.x = ex
	v.press("hand")
	_check(v.room == "meadow" and v.events.has("room"), "đứng ở cửa ra bấm E thì ra đồi cỏ")
	_check(v.spot_near() == "", "vừa ra đồi cỏ không đứng sẵn chỗ nào")
	_check(v.spot_x("grass") < -9000.0 and v.spot_x("dew") < -9000.0, "đồi cỏ không còn bụi cỏ, lá sương")
	# Màn 2,5D là điểm đến riêng: vào qua cửa (chỗ bấm), không còn đường mòn xuyên qua; mép phòng là vách.
	_check(String(v.cfg["rooms"]["meadow"]["right"]) == "field" and String(v.cfg["rooms"]["field"]["left"]) == "meadow" and String(v.cfg["rooms"]["banyan"]["left"]) == "" and String(v.cfg["rooms"]["banyan"]["right"]) == "", "Đồi cỏ nối Cánh đồng; Gốc Đa là vách, không nối thẳng sang màn 2,5D")
	_check(v.spot_x("hole") > 0.0, "Đồi cỏ có hang giả")
	v.enter("tunnel2")
	v.x = v.spot_x("pasture")
	v.events.clear()
	v.press("hand")
	_check(v.events.has("pasture") and v.room == "tunnel2", "đứng ở lối cuối hang trống bấm tay thì sang Bãi Cỏ Sương")
	var was := v.beaten[0]
	v.beaten[0] = false
	v.enter("meadow", 1200.0)
	v.events.clear()
	v.until = 0.0
	for i in 120:
		v.step(1.0 / 60.0, {"right": true})
	_check(v.room == "meadow" and v.x <= 1242.0 and not v.events.has("pasture") and v.msg == "v_lock_field", "chưa thắng Dế đồng thì mép phải Đồi cỏ khóa, không tự sang bãi")
	v.beaten[0] = true
	for i in 120:
		v.step(1.0 / 60.0, {"right": true})
		if v.room != "meadow":
			break
	_check(v.room == "field" and v.x < 200.0 and not v.events.has("pasture"), "thắng Dế đồng thì đi hết Đồi cỏ sang Cánh đồng (x %.0f)" % v.x)
	_check(v.spot_near() == "", "vừa tới Cánh đồng không đứng sẵn chỗ nào")
	for i in 200:
		v.step(1.0 / 60.0, {"left": true})
		if v.room != "field":
			break
	_check(v.room == "meadow" and v.x > 1100.0 and v.spot_near() == "", "đi ngược về Đồi cỏ, không đứng sẵn chỗ nào (x %.0f)" % v.x)
	v.beaten[0] = was
	v.enter("banyan", 100.0)
	for i in 120:
		v.step(1.0 / 60.0, {"left": true})
	_check(v.room == "banyan" and v.x >= 38.0, "mép trái Gốc Đa là vách")
	var back_p: Array = VillageSim.RETURN_AT["pasture"]
	v.enter(String(back_p[0]), float(back_p[1]))
	_check(v.room == "tunnel2" and v.spot_near() == "" and absf(v.x - v.spot_x("pasture")) > 120.0 and absf(v.x - v.spot_x("pasture")) < 200.0, "về từ bãi thì đứng cạnh lối cuối hang trống, ngoài tầm với")
	v.enter(String(VillageSim.LEAD_AT[0]), float(VillageSim.LEAD_AT[1]))
	_check(v.room == "meadow" and v.spot_near() == "" and absf(v.x - v.spot_x("hole")) > 120.0 and absf(v.x - v.spot_x("hole")) < 200.0, "Dế đồng dẫn ra thì đứng cạnh hang giả, ngoài tầm với")
	v.enter("meadow")
	v.x = v.spot_x("cave")
	v.press("hand")
	_check(v.room == "home", "đứng ở cửa hang bấm E thì vào lại hang")
	v.enter("banyan")
	_check(v.spot_x("adventure") < -9000.0, "Gốc Đa không còn biển đi phiêu lưu")
	v.press("badges")
	_check(v.mode == "badges", "mở bảng huy hiệu")
	v.press("close")
	_check(v.mode == "", "đóng bảng huy hiệu")
	for n in ["grass", "drop", "basket", "medal", "leaf", "bottle"]:
		_check(ResourceLoader.exists("res://art/ui/%s.png" % n), "có icon %s" % n)


## Bãi Cỏ Sương (PastureSim): đường mòn, cần điều khiển, cầu, nhặt, kho đầy, lượt mới, lối vào và lối ra.
func _test_title() -> void:
	var t := TitleSim.new()
	t.step(0.1)
	_check(t.page == "menu" and t.slide == 0.0 and t.ready(), "mới vào: ba nút hiện ngay trên tranh, chưa có trang nhật ký")
	t.press("diary")
	_check(t.page == "diary" and not t.ready(), "bấm Nhật ký thì trang bắt đầu trượt, chưa nhận chạm mục")
	t.press("sound")
	_check(t.events.is_empty(), "trang đang trượt thì chưa nhận chạm mục")
	t.step(TitleSim.SLIDE_TIME)
	_check(t.ready() and is_equal_approx(t.eased(), 1.0), "trượt xong thì sẵn sàng")
	t.press("back")
	_check(t.page == "menu" and not t.ready(), "Quay lại thì trang gập lại")
	t.step(TitleSim.SLIDE_TIME)
	_check(t.ready() and t.slide == 0.0, "gập xong thì nhận chạm ba nút")
	t.press("settings")
	t.step(TitleSim.SLIDE_TIME)
	_check(t.page == "settings", "mở trang Cài đặt")
	t.press("sound")
	t.press("lang")
	_check(t.events == ["sound", "lang"], "bật tắt âm thanh, đổi ngôn ngữ báo cho main")
	t.events.clear()
	t.press("policy")
	_check(t.page == "policy", "mở trang Chính sách từ Cài đặt")
	t.press("studio")
	_check(t.events == ["studio"], "mở trang web studio")
	t.events.clear()
	t.press("policy_web")
	_check(t.events == ["policy_web"], "mở trang chính sách đầy đủ")
	_check(TitleView.POLICY_URL.begins_with("https://orizirostudio.com/chinhsachriengtu/"), "địa chỉ chính sách riêng tư")
	t.events.clear()
	t.press("back")
	_check(t.page == "settings", "Quay lại từ Chính sách thì về Cài đặt")
	t.press("back")
	t.step(TitleSim.SLIDE_TIME)
	t.press("play")
	_check(t.events == ["play"] and t.page == "menu", "Tiếp tục báo 'play'")
	for id in ["t_start", "t_continue", "t_diary", "t_settings", "t_back", "t_policy", "t_policy_title", "t_policy_1", "t_policy_2", "t_policy_3", "t_policy_full", "t_studio"]:
		_check(Lang.TEXT.has(id), "có chữ " + id)
	var miss := ""
	for fp in ["PatrickHand-Regular", "Barriecito-Regular", "Bangers-Regular"]:
		var f: FontFile = load("res://ui/%s.ttf" % fp)
		for key in Lang.TEXT:
			if not String(key).begins_with("t_") and key != "title" and key != "h_badges":
				continue
			for lang_i in Lang.CODES.size():
				for c in String(Lang.TEXT[key][lang_i]):
					if not f.has_char(c.unicode_at(0)):
						miss += "%s:%s " % [fp, c]
	_check(miss == "", "ba phông của màn mở đầu có đủ chữ tiếng Việt và tiếng Anh (thiếu: %s)" % miss)


## Sổ Nhật ký ở làng: năm tab (nhật ký, bản đồ, nhiệm vụ, túi, huy hiệu), nổi lên, chuyển tab, nhớ tab, bảng tạm dừng riêng.
func _test_book() -> void:
	var v := _vs()
	_check(not v.book_open() and v.book_t == 0.0, "sổ chưa mở lúc đầu")
	v.press("map")
	_check(v.mode == "map" and v.book_open() and not v.book_ready(), "bấm bản đồ thì sổ mở ở tab Bản đồ, chưa mở xong")
	v.step(0.1, {})
	_check(not v.book_ready() and v.book_eased() > 0.0 and v.book_eased() < 1.0, "sổ đang nổi lên")
	v.step(VillageSim.BOOK_TIME, {})
	_check(v.book_ready() and is_equal_approx(v.book_eased(), 1.0), "mở xong thì nhận chạm")
	v.press("bag")
	_check(v.mode == "bag" and v.last_tab == "bag" and v.book_ready(), "bấm tab Túi thì đổi tab, sổ không mở lại từ đầu")
	v.press("quest")
	_check(v.mode == "quest" and v.last_tab == "quest", "bấm tab Nhiệm vụ")
	v.press("badges")
	_check(v.mode == "badges" and v.last_tab == "badges", "bấm tab Huy hiệu")
	v.press("check")
	_check(v.mode == "" and not v.book_open(), "dấu tích đóng sổ")
	v.step(0.1, {})
	_check(v.book_t == 0.0, "đóng sổ thì về 0")
	v.press("book")
	_check(v.mode == "badges", "nút Nhật ký mở lại tab đã xem gần nhất")
	v.press("close")
	_check(v.mode == "", "nút đóng gập sổ")
	v.press("pause")
	_check(v.mode == "pause" and not v.book_open() and v.last_tab == "badges", "nút tạm nghỉ mở bảng Tạm dừng, không phải một tab của sổ")
	v.press("pause")
	_check(v.mode == "", "bấm tạm nghỉ lần nữa thì đóng")
	v.press("journal")
	var seen := []
	for i in 5:
		v.flip_tab(1)
		seen.append(v.mode)
	_check(seen == ["map", "quest", "bag", "badges", "journal"], "lật tab theo vòng: %s" % str(seen))
	v.flip_tab(-1)
	_check(v.mode == "badges", "lật lùi từ Nhật ký về Huy hiệu")
	var w := _vs()
	w.mode = "win"
	w.flip_tab(1)
	_check(w.mode == "win" and not w.book_open(), "bảng mở rương không phải một tab của sổ")
	w.step(0.5, {})
	_check(w.book_t == 0.0, "bảng mở rương không chạy hoạt ảnh sổ")
	# Chọn phòng trên bản đồ trong sổ: đi tới phòng và đóng sổ.
	# Mũi tên chỉ đường ở mép phòng: chạm là sang phòng bên cạnh, đứng đúng chỗ nối tiếp.
	var ed := _vs()
	_check(ed.room == "home" and String(ed.cur()["left"]) == "" and String(ed.cur()["right"]) == "", "Hang của tôi chỉ có một phòng: hai bên đều là vách")
	ed.press("edge-left")
	_check(ed.room == "home", "mép là vách thì chạm mũi tên trái không đi đâu")
	ed.press("edge-right")
	_check(ed.room == "home", "mép là vách thì chạm mũi tên phải không đi đâu")
	ed.enter("workshop", 70.0)
	ed.press("edge-left")
	_check(ed.room == "music" and absf(ed.x - 1210.0) < 0.01, "chạm mũi tên trái ở Xưởng may thì về Phòng nhạc, đứng ở mép phải")
	# Bản đồ hang: mọi phòng có chấm đều có trong ảnh làng, và chạm chấm thì đi thẳng tới phòng.
	var cave := _vs()
	var pins := 0
	for id in cave.rooms():
		if (cave.rooms()[id] as Dictionary).has("pin"):
			pins += 1
			var pin: Array = cave.rooms()[id]["pin"]
			_check(float(pin[0]) >= 0.0 and float(pin[0]) <= 1280.0 and float(pin[1]) >= 0.0 and float(pin[1]) <= 720.0, "chấm phòng %s nằm trong ảnh bản đồ hang" % id)
	_check(pins >= 8 and ResourceLoader.exists("res://art/village/bg/village.webp"), "bản đồ hang có ảnh và các chấm phòng (%d)" % pins)
	cave.press("map")
	cave.press("go-study")
	_check(cave.room == "study" and cave.mode == "", "chạm chấm Phòng đọc trên bản đồ hang thì đến phòng đó")
	var m := _vs()
	m.jr.save.duel_won.assign([true, true, true, true])
	m.press("map")
	m.press("jr-mp1")
	m.step(0.5, {})
	m.press("jr-go1")
	_check(m.mode == "" and m.events.has("pasture"), "nút Đến Bãi Cỏ Sương trong sổ thì vào Bãi")
	m = _vs()
	m.press("map")
	m.press("go-banyan")
	_check(m.room == "banyan" and m.mode == "", "chọn Gốc Đa trên bản đồ thì đến đó")
	# Chữ trên sổ dùng Patrick Hand và Bangers: đủ dấu.
	var miss := ""
	var keys: Array = ["t_shop", "jr_t_journal", "jr_t_quest", "jr_t_medal", "b_map", "v_bag", "h_badges", "t_settings", "h_badge_hint", "v_pick", "v_items", "v_bag_done", "v_bag_todo", "v_sound_on", "v_sound_off", "h_home", "resume", "h_pasture", "t_diary"]
	for k in Lang.TEXT:
		if String(k).begins_with("jr_") or String(k).begins_with("room_") or String(k).begins_with("item_") or String(k).begins_with("ch") and String(k).ends_with("_name"):
			keys.append(k)
	for fp in ["PatrickHand-Regular", "Bangers-Regular", "Nunito_700Bold_Italic"]:
		var f: FontFile = load("res://ui/%s.ttf" % fp)
		for key in keys:
			_check(Lang.TEXT.has(key), "có chữ " + String(key))
			for lang_i in Lang.CODES.size():
				for c in String(Lang.TEXT[key][lang_i]):
					if not f.has_char(c.unicode_at(0)):
						miss += "%s:%s " % [fp, c]
	for lang_i in Lang.CODES.size():
		for c in String(Lang.NAMES[lang_i]):
			if not (load("res://ui/PatrickHand-Regular.ttf") as FontFile).has_char(c.unicode_at(0)):
				miss += "tên ngôn ngữ:%s " % c
	_check(miss == "", "phông của sổ Nhật ký có đủ chữ tiếng Việt và tiếng Anh (thiếu: %s)" % miss)


## Sổ Nhật ký V8: nhiệm vụ nhận thưởng một lần, đồ sưu tầm, trang phục, trang theo chặng, lưu và đọc lại.
func _test_journal() -> void:
	# Cơ chế mặc/tháo thử khi mở khóa; phần khóa kiểm ở cuối _test_store.
	JournalSim.gear_locked = false
	var j := JournalSim.new()
	_check(j.chapter_open(0) and not j.chapter_open(1) and not j.chapter_open(2), "lúc đầu chỉ mở trang Đồi Cỏ")
	j.act("ch1")
	_check(j.chapter == 0 and j.notice == "jr_locked_page", "bấm trang chưa mở thì báo, không chuyển")
	j.visit("pasture")
	j.act("ch1")
	_check(j.chapter == 1 and j.notice == "", "đã đến Bãi Cỏ Sương thì mở trang 2")
	_check(j.progress(0) == 0 and not j.quest_ready(0) and not j.claim(0), "chưa đủ tiến độ thì không nhận thưởng")
	for i in 5:
		j.stat_add("pasture_grass")
	_check(j.progress(0) == 3 and j.quest_ready(0), "tiến độ không vượt mức cần")
	_check(j.act("qs0") == "click" and j.mission == 0, "chọn nhiệm vụ đầu")
	_check(j.act("qa") == "reward" and j.reward == 0 and j.count("honey") == 1, "nhận thưởng: nhận bình mật ong")
	j.act("rw")
	_check(j.reward == -1, "đóng bảng thưởng")
	_check(j.act("qa") == "" and j.count("honey") == 1 and not j.claim(0), "đã nhận thì không nhận thêm lần nữa")
	j.mission = 3
	_check(j.act("qa") == "map" and j.where == 0, "chưa đủ thì nút Đi tới mở bản đồ ở nơi làm nhiệm vụ")
	_check(j.bag_items().has("honey") and j.bag_items().has("basket") and not j.bag_items().has("lotus"), "túi chỉ hiện món đang có (kèm ba dụng cụ)")
	_check(j.gear_items().size() == 7 and not j.gear_items().has("bedroll"), "tủ có bảy món trang phục, túi ngủ chưa có")
	_check(j.is_worn("hat") and j.toggle_worn("hat") and not j.is_worn("hat") and j.toggle_worn("hat") and j.is_worn("hat"), "mặc và tháo trang phục")
	_check(not j.toggle_worn("bedroll"), "món chưa có thì không mặc được")
	# Trang bị kiểu Diablo: ô quanh Mèn, túi trang bị, chạm túi để mặc, chạm ô để tháo.
	_check(j.worn_in("head") == "hat" and j.worn_in("feet") == "boots" and j.gear_bag().is_empty(), "mặc sẵn bảy món: mỗi ô có món, túi trang bị trống")
	j.sub = "gear"
	_check(j.act("sl" + "head") == "click" and not j.is_worn("hat") and j.worn_in("head") == "" and j.gear_bag().size() == 1 and j.gear_bag()[0] == "hat", "chạm ô Đầu thì nón vào túi trang bị")
	_check(j.act("bihat") == "click" and j.is_worn("hat") and j.worn_in("head") == "hat" and j.gear_bag().is_empty(), "chạm nón trong túi thì mặc vào ô Đầu")
	_check(j.act("slbed") == "" and j.act("sleyes") == "click" and j.worn_in("eyes") == "", "ô trống thì chạm không làm gì; ô có kính thì tháo")
	j.act("bigoggles")
	for sl in JournalSim.DOLL_LEFT + JournalSim.DOLL_RIGHT:
		_check(JournalSim.SLOT.values().has(sl), "ô %s có món gắn vào" % sl)
	j.save.road_open = true
	j.mission = 4
	_check(j.act("qa") == "reward" and j.gear_items().has("bedroll"), "mở đường Chợ Lá thì nhận túi ngủ (trang phục)")
	# Lưu rồi đọc lại: tiến độ, thưởng, trang phục giữ nguyên.
	var s1 := SaveData.new()
	s1.persist = false
	s1.visited = ["pasture"]
	s1.stats = {"pasture_grass": 7}
	s1.claimed = ["grass"]
	s1.items = {"honey": 1}
	s1.worn = ["hat"]
	_check(s1.claimed.has("grass") and int(s1.items["honey"]) == 1, "SaveData giữ nhiệm vụ đã nhận và đồ")
	# Bấm trong sổ qua làng: hành động của sổ không đổi cờ làng.
	var v := _vs()
	v.press("quest")
	v.step(VillageSim.BOOK_TIME, {})
	v.press("jr-qs1")
	_check(v.jr.mission == 1 and v.mode == "quest", "bấm một việc trong danh sách thì chọn việc đó")
	v.press("journal")
	v.press("jr-keep")
	_check(v.mode == "bag", "bấm kỷ vật ở trang nhật ký thì mở túi")
	for k in ["pages/book", "pages/01_Doi_Co", "pages/05_Chim_Cha", "pages/meadow", "slots/key_red", "slots/key_green", "plates/title", "nav/quest", "nav/lock", "nav/star"]:
		_check(ResourceLoader.exists("res://art/kit/%s.png" % k) or ResourceLoader.exists("res://art/kit/%s.webp" % k), "có file sổ V8: %s" % k)
	for q in JournalSim.QUESTS:
		for key in q["reward"]:
			_check(ResourceLoader.exists("res://art/kit/items/%s.png" % key), "thưởng nhiệm vụ có icon %s" % key)
	for k in JournalSim.EQUIP + JournalSim.DECOR:
		var ar := JournalSim.art_of(k)
		var path := ("res://art/village/%s.png" if String(ar[0]).begins_with("props/") else "res://art/kit/%s.png") % ar[0]
		_check(ResourceLoader.exists(path), "món %s có hình (%s)" % [k, path])


## Cửa hàng ở chế độ thử: mua cấp đúng quyền lợi một lần, khôi phục, mặc cùng chỗ thì thay, đặt đồ trang trí, tắt chế độ thử thì không cấp.
func _test_store() -> void:
	var sv := SaveData.new()
	sv.persist = false
	# Các gói đang tạm khóa; phần dưới thử cơ chế mua khi mở, rồi kiểm khóa ở cuối.
	_check(not Store.packs_enabled and Store.purchase(sv, "noel_combo") == "disabled" and sv.purchased.is_empty(), "gói Noel tạm khóa: không mua được")
	Store.packs_enabled = true
	_check(Store.test_mode, "mặc định cửa hàng ở chế độ thử (không tính tiền)")
	_check(Store.price_text({"price": 59000}) == "59.000₫" and Store.price_text({"price": 1250000}) == "1.250.000₫", "định dạng giá")
	var combo := 0
	for q in Store.PRODUCTS:
		if String(q["id"]) == "noel_combo":
			combo = int(q["price"])
	var parts := 0
	for q in Store.PRODUCTS:
		if String(q["id"]) != "noel_combo":
			parts += int(q["price"])
	_check(combo > 0 and combo < parts, "gói combo rẻ hơn mua lẻ")
	Store.test_mode = false
	_check(Store.purchase(sv, "noel_combo") == "unavailable" and sv.purchased.is_empty() and sv.decor_owned.is_empty(), "tắt chế độ thử thì không cấp gì")
	Store.test_mode = true
	_check(Store.purchase(sv, "nope") == "unknown", "mã sản phẩm lạ")
	_check(Store.purchase(sv, "noel_combo") == "ok", "mua gói combo")
	_check(sv.owned.has("noel_hat") and sv.owned.has("noel_scarf") and sv.owned.has("noel_boots") and sv.decor_owned.size() == 3, "combo có ba trang phục và ba đồ trang trí")
	_check(Store.purchase(sv, "noel_combo") == "owned" and sv.decor_owned.size() == 3, "mua lại thì báo đã có, không nhân đôi")
	var before := sv.owned.size()
	Store.grant(sv, "noel_costume")
	_check(sv.owned.size() == before and sv.purchased.has("noel_costume"), "cấp quyền lợi trùng không nhân đôi")
	sv.owned.erase("noel_hat")
	sv.decor_owned.clear()
	_check(Store.restore(sv) == 2 and sv.owned.has("noel_hat") and sv.decor_owned.size() == 3, "khôi phục giao dịch cấp lại đồ đã mua")
	var j := JournalSim.new()
	j.save = sv
	j.act("gear")
	_check(j.gear and j.sub == "gear", "tab Trang bị")
	_check(j.is_worn("hat") and j.toggle_worn("noel_hat") and j.is_worn("noel_hat") and not j.is_worn("hat"), "mặc nón Noel thì nón rơm được tháo (cùng chỗ)")
	_check(j.is_worn("scarf") and j.toggle_worn("noel_scarf") and not j.is_worn("scarf") and j.is_worn("goggles"), "khăn Noel thay khăn đỏ, kính vẫn đeo")
	j.act("decor")
	_check(j.sub == "decor" and j.decor_items().size() == 3 and not j.is_placed("noel_tree"), "tab Trang trí hang có ba món, chưa đặt")
	j.detail = "noel_tree"
	_check(j.act("dp") == "click" and j.is_placed("noel_tree") and sv.decor_placed.has("noel_tree"), "đặt cây thông vào hang")
	_check(j.act("dp") == "click" and not j.is_placed("noel_tree"), "cất cây thông đi")
	Store.packs_enabled = false
	# Đang khóa trang bị: không mặc, tháo, đổi được; bản lưu cũ có đổi thì đọc lại vẫn là bộ mặc định.
	JournalSim.gear_locked = true
	j.act("gear")
	var worn0: Array[String] = sv.worn.duplicate()
	_check(not j.toggle_worn("hat") and not j.toggle_worn("noel_hat") and sv.worn == worn0, "trang bị khóa: không mặc/tháo/đổi")
	_check(j.act("slhead") == "click" and j.act("bw") == "" and sv.worn == worn0, "trang bị khóa: chạm ô hay nút Mặc không đổi gì")
	var lk := SaveData.new()
	lk.persist = false
	lk.worn = ["noel_hat"]
	lk.enforce_gear_lock()
	_check(lk.worn.size() == 7 and lk.worn.has("hat") and not lk.worn.has("noel_hat"), "đọc bản lưu cũ: luôn mặc bộ mặc định")
	# Luồng mua trong sổ: chọn gói, hỏi xác nhận, mua.
	# Bản đồ hang phóng to: giới hạn, giữ điểm đứng yên khi phóng, kéo, về tab Bản đồ.
	var mp := JournalSim.new()
	mp.map_open(Vector2(100, 100), 2.0)
	_check(mp.map_pan.x >= 320.0 and mp.map_pan.y >= 180.0, "mở bản đồ phóng to ở sát mép thì tâm bị kẹp trong ảnh")
	mp.map_open(Vector2(700, 400), 2.0)
	var at := Vector2(800, 450)
	var scr_before := (at - mp.map_pan) * mp.map_zoom
	mp.map_zoom_by(1.5, at)
	_check(absf(mp.map_zoom - 3.0) < 0.001 and absf(((at - mp.map_pan) * mp.map_zoom - scr_before).length()) < 0.01, "phóng quanh một điểm thì điểm đó đứng yên trên màn hình")
	mp.map_zoom_by(100.0)
	_check(mp.map_zoom == JournalSim.ZOOM_MAX, "phóng không vượt mức tối đa")
	mp.map_zoom_by(0.0001)
	_check(mp.map_zoom == JournalSim.ZOOM_MIN and mp.map_pan.is_equal_approx(JournalSim.MAP_SIZE * 0.5), "thu hết cỡ thì ảnh vừa khung, tâm về giữa")
	mp.map_open(Vector2(640, 360), 2.0)
	mp.map_drag(Vector2(-100, 0))
	_check(absf(mp.map_pan.x - 740.0) < 0.01, "kéo ảnh sang trái thì tâm đi sang phải")
	mp.map_drag(Vector2(-5000, 5000))
	_check(mp.map_pan.x == 960.0 and mp.map_pan.y == 180.0, "kéo quá thì dừng ở mép ảnh")
	var vz := _vs()
	vz.press("map")
	vz.step(VillageSim.BOOK_TIME, {})
	vz.press("jr-zoom")
	_check(vz.mode == "cavemap" and not vz.book_ready(), "chạm bản đồ nhỏ thì mở bản đồ hang phóng to")
	_check(vz.jr.map_zoom == 1.0 and vz.jr.map_pan.is_equal_approx(JournalSim.MAP_SIZE * 0.5), "mở ra mặc định 1× (vừa khung), không phóng sẵn")
	vz.step(VillageSim.BOOK_TIME, {})
	_check(vz.book_ready(), "mở xong thì nhận chạm")
	vz.press("mz+")
	_check(absf(vz.jr.map_zoom - 1.5) < 0.001, "nút + phóng 1,5 lần")
	vz.press("mz-")
	vz.press("mz1")
	_check(vz.jr.map_zoom == 1.0, "nút 1× về vừa khung")
	vz.press("close")
	_check(vz.mode == "map" and vz.book_ready(), "đóng bản đồ phóng to thì về tab Bản đồ, sổ vẫn mở")
	vz.press("jr-zoom")
	vz.step(1.0, {})
	vz.press("go-tea")
	_check(vz.mode == "" and vz.room == "tea", "chạm chấm trên bản đồ phóng to thì đến phòng đó")
	var j2 := JournalSim.new()
	j2.act("sp2")
	_check(j2.shop == 2 and not j2.shop_ask, "chọn gói trang trí")
	j2.act("buy")
	_check(not j2.shop_ask and j2.shop_note == "jr_buy_disabled", "gói tạm khóa: bấm Mua không hỏi")
	Store.packs_enabled = true
	j2.act("buy")
	_check(j2.shop_ask, "bấm Mua thì hỏi xác nhận")
	j2.act("buy_no")
	_check(not j2.shop_ask and j2.save.purchased.is_empty(), "để sau thì không mua")
	j2.act("buy")
	_check(j2.act("buy_yes") == "reward" and j2.save.purchased.has("noel_decor") and j2.shop_done == "noel_decor", "xác nhận thì mua và báo xong")
	_check(j2.act("ch1") == "" and j2.shop_done == "noel_decor", "đang báo xong thì chưa bấm được chỗ khác")
	j2.act("sd")
	_check(j2.shop_done == "", "đóng bảng đã mua")
	j2.act("buy")
	_check(not j2.shop_ask, "đã sở hữu thì không hỏi mua nữa")
	Store.packs_enabled = false
	# Gói đang khóa: không có cửa hàng (không bày giá cho món chưa mua được).
	var vlock := _vs()
	vlock.press("shop")
	_check(vlock.mode == "", "gói khóa thì nút Cửa hàng không mở gì")
	# Qua làng: nút Cửa hàng mở và đóng (khi các gói mở bán).
	Store.packs_enabled = true
	var v := _vs()
	v.press("shop")
	_check(v.mode == "shop" and not v.book_open() and not v.book_ready(), "nút Cửa hàng mở cửa hàng (không phải tab của sổ)")
	v.step(VillageSim.BOOK_TIME, {})
	_check(v.book_ready(), "cửa hàng mở xong thì nhận chạm")
	v.press("jr-sp1")
	_check(v.jr.shop == 1, "chọn gói trong cửa hàng qua làng")
	v.press("close")
	_check(v.mode == "", "đóng cửa hàng")
	Store.packs_enabled = false
	for k in ["nav/coin", "plates/title", "pages/book"]:
		_check(ResourceLoader.exists("res://art/kit/%s.png" % k), "có file cửa hàng: %s" % k)


## Tỷ lệ chung của các map 2,5D: cỡ Mèn theo độ sâu, tốc độ tính theo thân, cùng một nguồn ở Stage.
func _test_stage() -> void:
	_check(Stage.body_size(100.0) < Stage.body_size(400.0) and Stage.body_size(400.0) < Stage.body_size(650.0), "Stage: xa thì nhỏ, gần thì lớn")
	_check(absf(Stage.body_size(430.0) - 179.0) < 1.0, "Stage: cỡ Mèn giữa dốc Chợ Lá giữ nguyên (179)")
	_check(absf(PastureSim.body_size(300.0) - Stage.body_size(300.0)) < 0.001, "Bãi Cỏ Sương dùng cỡ Mèn của Stage")
	_check(Stage.body_size(120.0) > 140.0 and Stage.body_size(650.0) < 200.0, "Stage: cỡ Mèn trong khoảng hợp lý ở cả đỉnh và đáy màn")
	# Mèn đi ngang hết cỡ một giây: Bãi Cỏ Sương và dốc Chợ Lá đều đi cùng số thân dài (kể cả khi đổi độ sâu).
	for y in [200.0, 300.0, 420.0]:
		var p := PastureSim.new()
		p.pos = Vector2(450.0, y)
		var x0 := p.pos.x
		for i in 50:
			p.step(0.02, {"dir": Vector2(1, 0)})
		var bodies := (p.pos.x - x0) / Stage.body_size(y)
		if p.pos.x - x0 > 1.0:
			_check(absf(bodies - Stage.WALK_BODIES) < 0.35, "bãi: đi ngang %.2f thân/giây ở y %d (đích %.2f)" % [bodies, int(y), Stage.WALK_BODIES])
	var rd := RoadSim.new()
	rd.open()
	rd.mode = "free"
	rd.pos = Vector2(420.0, 400.0)
	var rx := rd.pos.x
	for i in 50:
		rd.step(0.02, {"dir": Vector2(1, 0)})
	_check(absf((rd.pos.x - rx) / Stage.body_size(400.0) - Stage.WALK_BODIES) < 0.35, "dốc Chợ Lá: đi ngang %.2f thân/giây (đích %.2f)" % [(rd.pos.x - rx) / Stage.body_size(400.0), Stage.WALK_BODIES])
	var pa := PastureSim.new()
	pa.pos = Vector2(300.0, 480.0)
	var s0 := pa.steps
	for i in 50:
		pa.step(0.02, {"dir": Vector2(1, 0)})
	_check(pa.steps - s0 < 2.8 and pa.steps - s0 > 1.8, "bãi: nhịp chân %.2f bước/giây (2-2,8)" % (pa.steps - s0))
	# Cần điều khiển: đẩy nhẹ vẫn đi, quá vùng chết mới nhúc nhích.
	_check(PastureSim.heading({"dir": Vector2(0.05, 0)}) == Vector2.ZERO and PastureSim.heading({"dir": Vector2(0.2, 0)}) != Vector2.ZERO, "cần điều khiển: vùng chết nhỏ")
	_check(DuelView.STICK_REACH / DuelView.STICK_BOOST < 45.0, "cần điều khiển: kéo dưới 45 điểm ảnh là đi hết tốc độ")


func _test_pasture() -> void:
	var p := PastureSim.new()
	p.open()
	_check(PastureSim.walkable(PastureSim.START) and p.pos == PastureSim.START, "chỗ vào đi được, vào là cầm lái ngay")
	_check(not PastureSim.BACK_EXIT.has_point(PastureSim.START), "chỗ vào không nằm sẵn trong vùng rời bãi")
	_check(PastureSim.walkable(Vector2(PastureSim.BACK_EXIT.get_center())), "lối ra nằm trên đường mòn")
	_check(PastureSim.START.distance_to(Vector2(150.0, 570.0)) > 110.0, "chỗ vào nằm ngoài vòng cần điều khiển ảo")
	_check(not PastureSim.walkable(Vector2(1180.0, 60.0)) and not PastureSim.walkable(Vector2(1240.0, 20.0)), "không còn đường mòn ra góc trên phải (Gốc Đa)")
	var kinds := [0, 0]
	for s in PastureSim.SITES:
		kinds[int(s[0])] += 1
		_check(PastureSim.walkable(Vector2(float(s[1]), float(s[2]))), "chỗ nhặt (%d, %d) nằm trên đường đi" % [s[1], s[2]])
	_check(kinds == [5, 5], "mỗi lượt có 5 cỏ và 5 sương")
	_check(not PastureSim.walkable(Vector2(5, 300)) and not PastureSim.walkable(Vector2(600, 700)), "ngoài đường mòn và bãi không đi được")
	_check(PastureSim.heading({"dir": Vector2(0.05, 0.05)}) == Vector2.ZERO and PastureSim.heading({"right": true}) == Vector2.RIGHT, "cần nghiêng nhẹ thì đứng yên, phím thì đi hết cỡ")
	_check(PastureSim.heading({"dir": Vector2(3, 4)}).length() <= 1.0001, "cần không vượt độ dài 1")
	# Cần điều khiển không đưa Mèn ra ngoài đường.
	var q := PastureSim.new()
	q.open()
	q.step(0.2, {"dir": Vector2(0.8, -0.2)})
	_check(q.pos.x > PastureSim.START.x, "vừa vào bãi là đi theo cần ngay")
	for i in 600:
		q.step(0.016, {"dir": Vector2(0.8, -0.5)})
		_check(PastureSim.walkable(q.pos), "đi bằng cần vẫn trong đường mòn và bãi")
	_check(q.dist > 50.0, "đẩy cần thì Mèn đi")
	var idle := PastureSim.new()
	idle.open()
	idle.step(0.1, {"dir": Vector2(0.05, 0.0)})
	_check(idle.pos == PastureSim.START and not idle.walking, "cần ở giữa thì đứng yên")
	# Nhịp chân mượt: đi dọc theo độ sâu (cỡ vẽ đổi) thì số bước tăng đều từng khung, không nhảy; cần rung ngang nhẹ thì không quay mặt.
	var sm := PastureSim.new()
	sm.open()
	sm.pos = Vector2(500.0, 520.0)
	sm.dir = 1
	var smooth := true
	var flips := 0
	var prev_steps := sm.steps
	for i in 300:
		var wob := 0.12 * sin(float(i) * 0.9)
		sm.step(DT, {"dir": Vector2(wob, -1.0 if i < 150 else 1.0)})
		var ds := sm.steps - prev_steps
		if ds < 0.0 or ds > 0.2:
			smooth = false
		prev_steps = sm.steps
		if sm.dir != 1:
			flips += 1
	_check(smooth and sm.steps > 3.0, "đi lên xuống thì số bước tăng đều từng khung (%.1f bước)" % sm.steps)
	_check(flips == 0, "cần rung ngang nhẹ khi đi thẳng thì không quay mặt")
	# Kẹt bờ: giữ dáng đi một chút rồi mới đứng nghỉ, không nháy.
	var wall := PastureSim.new()
	wall.open()
	wall.pos = Vector2(500.0, 140.0)
	var states := ""
	for i in 40:
		wall.step(DT, {"dir": Vector2(0.0, -1.0)})
		states += "1" if wall.walking else "0"
	_check(not states.contains("01"), "kẹt bờ thì dáng đi tắt một lần, không nháy (%s)" % states)
	# Nhặt đủ mười món, qua cầu: đi tới từng chỗ bằng cách đẩy cần về phía chỗ đó.
	var order := [1, 8, 3, 7, 0, 9, 2, 4, 6, 5]
	for i in order:
		var s: Array = PastureSim.SITES[i]
		var goal := Vector2(float(s[1]), float(s[2]))
		var n := 0
		while not p.flags.has(i) and n < 6000:
			p.step(0.016, {"dir": _steer(p.pos, goal)})
			n += 1
		_check(p.flags.has(i), "nhặt được chỗ %d" % i)
	_check(p.done and not p.events.has("back"), "nhặt đủ mười món thì đầy giỏ, không tự rời bãi")
	_check(p.home.grass == 5 and p.home.dew == 5 and p.home.xp == 5 * HomeSim.XP_PICK_GRASS + 5 * HomeSim.XP_PICK_DEW, "kho có 5 cỏ, 5 sương và đủ XP (cỏ %d, sương %d, XP %d)" % [p.home.grass, p.home.dew, p.home.xp])
	p.press("again")
	_check(not p.done and p.flags.is_empty(), "hái lượt mới thì bãi đầy lại")
	# Kho đầy thì để lại, báo đầy, không mất gì.
	p.home.grass = p.home.cap()
	var gs: Array = PastureSim.SITES[0]
	var goal0 := Vector2(float(gs[1]), float(gs[2]))
	for i in 1500:
		p.step(0.016, {"dir": _steer(p.pos, goal0)})
	_check(not p.flags.has(0) and p.home.grass == p.home.cap() and p.msg == "h_full_grass", "kho cỏ đầy thì không nhặt cỏ")
	# Mở lại: lượt dở dang giữ nguyên; lượt đã đầy thì vào lượt mới.
	var n_before: int = p.flags.size()
	p.open()
	_check(p.flags.size() == n_before and p.pos == PastureSim.START and p.dir == 1, "mở lại giữa chừng thì giữ phần đã nhặt")
	p.done = true
	p.open()
	_check(not p.done and p.flags.is_empty() and p.pos == PastureSim.START, "mở lại sau khi đầy thì vào lượt mới")
	# Lối ra duy nhất: đi dọc đường mòn ra góc dưới trái thì về Đồi cỏ.
	var out := PastureSim.new()
	out.open()
	var back := false
	for i in 3000:
		out.step(0.016, {"dir": _steer(out.pos, PastureSim.BACK_EXIT.get_center())})
		if out.events.has("back"):
			back = true
			break
	_check(back and PastureSim.BACK_EXIT.has_point(out.pos), "đi ra góc dưới trái thì về Đồi cỏ")
	out.open()
	out.press("leave")
	_check(out.events.has("back"), "Esc về Đồi cỏ")


## Hướng đẩy cần để đi từ `from` tới `to` (có tính độ dẹt phối cảnh): sang bờ khác thì đi qua hai đầu cầu,
## ra góc trên phải thì men theo đường mòn.
func _steer(from: Vector2, to: Vector2) -> Vector2:
	var goal := to
	if to.x < 835.0 and from.x >= 835.0:
		goal = Vector2(1028.0, 278.0) if from.x > 1032.0 else Vector2(828.0, 300.0)
	elif to.x > 1045.0 and from.x <= 1040.0:
		goal = Vector2(850.0, 300.0) if from.x < 840.0 else Vector2(1050.0, 278.0)
	elif to.y < 30.0 and to.x > 1100.0 and from.x > 1000.0:
		goal = Vector2(1090.0, 160.0) if from.y > 170.0 else (Vector2(1170.0, 70.0) if from.x < 1160.0 else to)
	var d := goal - from
	d.y *= PastureSim.SQUASH
	return d.normalized() if d.length() > 0.5 else Vector2.ZERO


## Atlas chuyển động V3 (Clip): có file, đúng kích cỡ ô, chuỗi ô hợp lệ, chạy theo quãng đường và theo giờ.
func _test_clips() -> void:
	var files := {"sprint": "chase", "wing": "chase", "buzz": "chase", "crawl0": "road", "crawl1": "road", "march0": "siege", "march1": "siege", "march2": "siege", "idle": "chase", "low": "chase", "dip": "chase"}
	_check(Clip.CLIPS.size() == files.size(), "đủ mười một bộ chuyển động")
	for id in files:
		var c: Dictionary = Clip.CLIPS[id]
		var path := "res://art/%s/%s.png" % [files[id], id]
		_check(ResourceLoader.exists(path), "có atlas %s" % id)
		if not ResourceLoader.exists(path):
			continue
		var tx := load(path) as Texture2D
		var cols: int = c["cols"]
		_check(tx.get_width() == cols * 512, "%s: rộng %d = %d cột x 512" % [id, tx.get_width(), cols])
		var cells := (tx.get_width() / 512) * (tx.get_height() / 512)
		for k in (c["seq"] as Array):
			_check(int(k) >= 0 and int(k) < cells, "%s: ô %d nằm trong atlas (%d ô)" % [id, int(k), cells])
		# Quãng đường một vòng lặp đi qua mọi ô theo thứ tự; theo giờ thì một vòng đúng bằng số ô / fps.
		var n := (c["seq"] as Array).size()
		_check(Clip.at_phase(id, 0.0) == int(c["seq"][0]) and Clip.at_phase(id, 1.0) == int(c["seq"][0]), "%s: pha 0 và 1 cùng một ô" % id)
		_check(Clip.at_phase(id, (n - 0.5) / n) == int(c["seq"][n - 1]), "%s: cuối vòng là ô cuối" % id)
		_check(Clip.at_time(id, float(n) / float(c["fps"])) == int(c["seq"][0]), "%s: hết một vòng quay lại ô đầu" % id)
		_check(Clip.at_phase(id, -0.25) >= 0, "%s: pha âm vẫn hợp lệ" % id)
		# Lật ngang: Godot vẽ từ mép trái position, nên điểm neo sau khi lật vẫn phải rơi đúng chỗ đặt (đi trái không trượt sang phải).
		var at := Vector2(700.0, 600.0)
		var fr := Clip.dest_rect(id, at, 0.4, false)
		var fl := Clip.dest_rect(id, at, 0.4, true)
		var pvx: float = (c["pivot"] as Vector2).x
		_check(absf((fr.position.x + pvx * 0.4) - at.x) < 0.001, "%s: không lật, điểm neo đúng chỗ" % id)
		_check(fl.size.x < 0.0 and absf((fl.position.x + (Clip.CELL - pvx) * 0.4) - at.x) < 0.001 and absf(fl.position.y - fr.position.y) < 0.001, "%s: lật ngang, điểm neo vẫn đúng chỗ" % id)
	# Chuyển ô mượt: vị trí liên tục, đứng nghỉ chậm hơn nhịp gốc, hoạt ảnh đi báo vị trí lẻ.
	_check(absf(Clip.pos_time("idle", 1.0, Clip.IDLE_SPEED) - 3.0) < 0.001, "idle chạy nửa nhịp gốc (1 giây = 3 ô)")
	_check(absf(Clip.pos_time("sprint", 0.0625) - 1.0) < 0.001 and absf(Clip.pos_phase("sprint", 0.5) - 4.0) < 0.001, "pos_time, pos_phase theo ô")
	# Dáng đi: nhịp theo quãng đường (một bước = ba tư thế, không chồng mờ), bước chậm hơn bản gốc.
	_check(absf(VillageSim.steps_in(1000.0) - VillageSim.WALK_SPEED / VillageSim.STEP_LEN) < 0.001 and VillageSim.WALK_SPEED / VillageSim.STEP_LEN < 2.6, "làng: dưới 2,6 bước mỗi giây")
	_check(ChaseSim.FIELD_SPEED / (VillageView.STEP_FRAC * VillageView.HERO_W) < 2.6, "cánh đồng: dưới 2,6 bước mỗi giây")
	_check(VillageView.walk_cell(0.0) == 0 and VillageView.walk_cell(0.4) == 1 and VillageView.walk_cell(0.7) == 2 and VillageView.walk_cell(1.0) == 0 and VillageView.walk_cell(-0.1) == 2, "walk_cell: ba ô lặp theo bước")
	var wv := _vs()
	var still: float = wv.hero_pose()[3]
	wv.step(0.05, {"right": true})
	var moving_pose := wv.hero_pose()
	_check(still < 0.0 and float(moving_pose[3]) >= 0.0 and String(moving_pose[0]) == "walk_right", "đang đi thì có vị trí lẻ, đứng yên thì không")
	# Đồng hồ cúi ở đường chạy: giữ cúi thì duck_t tăng, thả thì rise_t về 0 rồi tăng, nhảy thì không cúi.
	var cs := ChaseSim.new()
	cs.open()
	cs.press("run")
	for i in 10:
		cs.step(0.02, {"down": true})
	_check(cs.duck and absf(cs.duck_t - 0.2) < 0.001 and cs.rise_t > 1.0, "giữ cúi 0,2 giây (duck_t %.3f)" % cs.duck_t)
	cs.step(0.02, {})
	_check(not cs.duck and cs.duck_t == 0.0 and cs.rise_t < 0.03, "thả cúi thì rise_t về gần 0 (%.3f)" % cs.rise_t)
	cs.step(0.1, {})
	_check(cs.rise_t > 0.1 and cs.rise_t < 0.13, "rise_t tăng sau khi đứng lên (%.3f)" % cs.rise_t)


## Bố cục chỗ tương tác: đủ xa nhau, cách mép phòng, và chỗ vừa tới không chạm sẵn chỗ nào (khỏi bấm nhầm).
func _test_spots() -> void:
	var v := _vs()
	var reach := float(v.cfg["reach"])
	var rooms := v.rooms()
	# Chỗ đứng khi vừa tới mỗi phòng: qua phòng bên cạnh (mép trái 70, mép phải 1210), qua cửa hang, về từ Chợ Lá, nút Hang trên bản đồ.
	var arrive := {}
	for id in rooms:
		arrive[id] = []
	for id in rooms:
		var r: Dictionary = rooms[id]
		var right := String(r.get("right", ""))
		var left := String(r.get("left", ""))
		if right != "" and rooms.has(right):
			(arrive[right] as Array).append(70.0)
		if left != "" and rooms.has(left):
			(arrive[left] as Array).append(1210.0)
	for door in VillageSim.DOORS:
		(arrive[String(VillageSim.DOORS[door][0])] as Array).append(float(VillageSim.DOORS[door][1]))
	# Về từ màn riêng: đứng cạnh cửa đã vào (Bãi Cỏ Sương về Đồi cỏ, Chợ Lá và hang đuổi bắt về Gốc Đa).
	for k in VillageSim.RETURN_AT:
		(arrive[String(VillageSim.RETURN_AT[k][0])] as Array).append(float(VillageSim.RETURN_AT[k][1]))
	# Chọn phòng trên bản đồ (và nút Hang): chỗ đứng theo ENTRY, mặc định 350.
	for id in rooms:
		(arrive[id] as Array).append(float(VillageSim.ENTRY.get(id, VillageSim.ENTRY_DEFAULT)))
	var count := 0
	for id in rooms:
		var spots: Array = (rooms[id] as Dictionary).get("spots", [])
		for i in spots.size():
			var x := float(spots[i]["x"])
			count += 1
			_check(x >= VillageSim.EDGE_GAP and x <= 1280.0 - VillageSim.EDGE_GAP, "%s: chỗ %s cách mép phòng (x %.0f)" % [id, spots[i]["id"], x])
			for j in range(i + 1, spots.size()):
				_check(absf(x - float(spots[j]["x"])) >= VillageSim.MIN_GAP, "%s: %s và %s đủ xa nhau" % [id, spots[i]["id"], spots[j]["id"]])
			for ax in arrive[id]:
				_check(absf(float(ax) - x) > reach, "%s: vừa tới x %.0f không chạm sẵn chỗ %s" % [id, ax, spots[i]["id"]])
	_check(count == 14, "có 14 chỗ tương tác (%d)" % count)
	# Cửa Bãi Cỏ Sương nằm ở Đồi cỏ, không còn chỗ hái trong làng; vật nhặt không đè lên chỗ bấm nào trong cùng phòng.
	var has_gather := {}
	for id in rooms:
		var rm: Dictionary = rooms[id]
		for sp in rm.get("spots", []):
			if String(sp["id"]) in ["grass", "dew"]:
				has_gather[String(sp["id"])] = id
		if String(rm.get("item", "")) != "":
			for sp in rm.get("spots", []):
				_check(absf(float(rm["x"]) - float(sp["x"])) >= VillageSim.MIN_GAP, "%s: vật nhặt cách chỗ %s" % [id, sp["id"]])
	_check(has_gather.is_empty(), "làng không còn chỗ hái cỏ, hứng sương (%s)" % str(has_gather))
	_check(String((rooms["bedroom"] as Dictionary)["item"]) == "dew" and String((rooms["meadow"] as Dictionary)["item"]) == "", "giọt sương nhặt nằm ở Phòng ngủ (phòng khóa chờ bản cập nhật sau)")
	# Chỉ có một rương thật (ở Hầm đèn), phòng khác không bày rương giả.
	var chests := 0
	for id in rooms:
		if String((rooms[id] as Dictionary).get("item", "")) == "chest":
			chests += 1
	_check(chests == 1, "chỉ một rương thật")
	for room in VillageView.DECOR:
		for it in VillageView.DECOR[room]:
			_check(String(it[0]) != "chest", "%s: không bày rương giả" % room)


## Mỗi đối thủ là một nhiệm vụ mở một lối đi.
func _test_gates() -> void:
	var v := VillageSim.new()
	# Chưa thắng ai: Bãi Cỏ Sương, Quán trà, Gốc Đa, Chợ Lá đều khóa.
	v.enter("meadow")
	v.x = v.spot_x("hole")
	v.press("hand")
	_check(not v.events.has("pasture") and v.msg == "v_lock_pasture", "chưa thắng Dế đồng thì cửa Bãi Cỏ Sương khóa")
	v.press("map")
	v.press("go-pasture")
	_check(v.mode == "map" and not v.events.has("pasture") and v.jr.notice == "v_lock_pasture", "chọn Bãi Cỏ Sương trên bản đồ khi còn khóa thì ở lại")
	v.press("go-workshop")
	_check(v.room == "meadow" and v.jr.notice == "v_lock_secret", "Xưởng may nằm trong hang bí mật: chưa tìm ra lối ẩn thì khóa")
	v.jr.visit("secret")
	v.press("go-workshop")
	_check(v.room == "workshop", "tìm ra lối ẩn rồi thì chọn Xưởng may trên bản đồ đi được")
	v.enter("meadow")
	v.press("map")
	v.press("go-tea")
	_check(v.room == "tea", "Quán trà mở từ đầu, không cần thắng ai")
	v.enter("meadow")
	v.press("map")
	v.press("go-banyan")
	_check(v.room == "meadow" and v.jr.notice == "v_lock_banyan", "chấm Gốc Đa trên bản đồ còn khóa")
	v.press("close")
	v.press("close")
	v.enter("tea", 150.0)
	for i in 160:
		v.step(1.0 / 60.0, {"left": true})
	_check(v.room == "tea" and v.x <= 60.0, "Quán trà đi sang trái là vách, không có lối tới Xưởng may")
	v.enter("field", 1100.0)
	v.until = 0.0
	var crossed := false
	for i in 120:
		v.step(1.0 / 60.0, {"right": true})
		crossed = crossed or v.events.has("road")
	_check(not crossed and v.room == "field" and v.msg == "v_lock_road", "chưa thắng Dế đồng thì mép phải Cánh đồng khóa")
	# Thắng lần lượt: mỗi khóa mở đúng một lối.
	v.beaten[0] = true
	v.enter("meadow")
	v.x = v.spot_x("hole")
	v.press("hand")
	_check(v.room == "tunnel1", "thắng Dế đồng thì vào được hang giả")
	v.enter("tunnel2")
	v.x = v.spot_x("pasture")
	v.press("hand")
	_check(not v.events.has("pasture") and v.msg == "v_lock_tunnel", "chưa thắng Dế chũi thì lối lên Bãi Cỏ Sương khóa")
	v.beaten[1] = true
	v.press("hand")
	_check(v.events.has("pasture"), "thắng Dế chũi thì lên được Bãi Cỏ Sương ở cuối hang giả")
	v.beaten[1] = true
	v.beaten[2] = true
	v.enter("meadow")
	v.press("map")
	v.press("go-banyan")
	_check(v.room == "banyan", "thắng Bọ ngựa thì từ bản đồ tới được đấu trường Gốc Đa")
	v.enter("field", 1100.0)
	crossed = false
	for i in 120:
		v.step(1.0 / 60.0, {"right": true})
		crossed = crossed or v.events.has("road")
	_check(crossed, "thắng Dế đồng thì đi hết mép phải Cánh đồng là sang Chợ Lá")
	# Sổ: hàng Bãi Cỏ Sương và Gốc Đa mở theo nhiệm vụ đấu.
	var j := JournalSim.new()
	_check(j.place_open(0) and not j.place_open(1) and not j.place_open(2), "sổ: chưa thắng ai thì chỉ Đồi Cỏ mở")
	j.save.duel_won.assign([true, false, false, false])
	_check(j.place_open(1) and not j.place_open(2), "sổ: thắng Dế đồng thì Dế đồng dẫn tới Bãi Cỏ Sương (không cần chui hang)")
	j.save.duel_won.assign([true, true, true, false])
	_check(j.place_open(2), "sổ: thắng Bọ ngựa thì mở Gốc Đa")


## Cánh đồng: nhảy ba lần thì hiện lối ẩn xuống các phòng khóa; vào thì báo chờ bản cập nhật sau.
func _test_secret() -> void:
	var v := VillageSim.new()
	v.enter("field")
	for i in 2:
		v.press("up")
		v.step(0.9, {})
	_check(not v.secret_found() and v.spots().is_empty(), "nhảy hai lần chưa hiện lối ẩn")
	v.step(3.0, {})
	v.press("up")
	v.step(0.9, {})
	_check(not v.secret_found(), "nhảy cách quãng quá lâu thì đếm lại")
	for i in 2:
		v.press("up")
		v.step(0.9, {})
	_check(v.secret_found() and v.events.has("secret") or v.secret_found(), "nhảy ba lần liên tiếp thì hiện lối ẩn")
	_check(v.spot_x("secret") > 0.0, "lối ẩn là một chỗ bấm ở Cánh đồng")
	v.x = v.spot_x("secret")
	v.press("hand")
	_check(v.room == "workshop" and v.events.has("room"), "vào lối ẩn ở Cánh đồng thì xuống Xưởng may")
	_check(v.spot_near() == "" and absf(v.x - float(VillageSim.DOORS["secret"][1])) < 0.01, "vào xưởng may đứng ngoài tầm với cửa lên và cuộn chỉ")
	var rm := v.cur()
	_check(String(rm["right"]) == "bedroom" and String(rm["left"]) == "music", "Xưởng may: bên phải là Phòng ngủ, bên trái là Phòng nhạc")
	v.beaten[0] = true
	v.x = v.spot_x("leave_secret")
	v.press("hand")
	_check(v.room == "field" and v.spot_near() == "", "cửa trong xưởng may đưa về Cánh đồng, đứng ngoài tầm với lối ẩn")
	# Hang bí mật còn khóa tới khi tìm ra lối ẩn: bản đồ, đi bộ, cửa đều chặn.
	var u := VillageSim.new()
	u.enter("meadow")
	u.press("map")
	u.press("go-workshop")
	_check(u.room == "meadow" and u.jr.notice == "v_lock_secret", "chưa tìm ra lối ẩn thì chọn Xưởng may trên bản đồ vẫn khóa")
	for id in ["workshop", "music", "cellar", "pantry", "bedroom", "study"]:
		_check(u.room_locked(id) == "secret" and v.room_locked(id) == "", "%s nằm sau lối ẩn" % id)
	# Quán trà chỉ có một lối sang phòng riêng, không nối với hang bí mật.
	var tea: Dictionary = VillageSim.EXTRA_ROOMS["tea"]
	_check(String(tea["left"]) == "" and String(tea["right"]) == "private", "Quán trà: một lối duy nhất sang Phòng riêng")
	var w := VillageSim.new()
	w.enter("meadow")
	for i in 3:
		w.press("up")
		w.step(0.9, {})
	_check(not w.secret_found(), "nhảy ở nơi khác không hiện lối ẩn")


func _test_gift() -> void:
	var h := HomeSim.new()
	_check(h.cap() == 12 and h.recover_goal() == 6, "cấp 1 chứa 12, hồi tối đa 6 (một nửa)")
	h.grass = 3
	h.dew = 2
	_check(h.can_recover() and h.recover() and h.grass == 6 and h.dew == 6, "thua rồi, kho cạn thì hồi lên một nửa sức chứa")
	_check(not h.can_recover() and not h.recover(), "kho đã đủ một nửa thì không hồi thêm")
	h.grass = 9
	h.dew = 1
	_check(h.recover() and h.grass == 9 and h.dew == 6, "chỉ bù loại đang thiếu, không bớt loại đang nhiều")
	h.pantry = 2
	h.grass = 0
	h.dew = 0
	_check(h.recover() and h.grass == 15 and h.dew == 15, "kho lớn hơn thì một nửa sức chứa cũng lớn hơn (30/2)")
	# Chờ: -1 chưa bấm, đếm ngược, 0 là đủ giờ.
	_check(HomeSim.wait_left(0.0, 1000.0) == -1.0, "chưa bấm chờ thì chưa đếm")
	_check(HomeSim.wait_left(1000.0, 1000.0 + 60.0) == HomeSim.RECOVER_WAIT - 60.0, "đang chờ thì còn lại số giây")
	_check(HomeSim.wait_left(1000.0, 1000.0 + HomeSim.RECOVER_WAIT + 5.0) == 0.0, "đủ giờ thì nhận được")
	# Bảng đấu: nút xem quảng cáo, chờ chỉ báo sự kiện khi còn hồi được và đang ở bảng kết quả hoặc sân.
	var d := DuelSim.new()
	d.press("ad")
	_check(not d.events.has("ad"), "kho đủ thì nút quảng cáo không làm gì")
	d.recover = {"can": true, "goal": 6, "cap": 12, "left": -1.0}
	d.press("ad")
	d.press("wait")
	_check(d.events.has("ad") and d.events.has("wait"), "còn hồi được thì nút quảng cáo, nút chờ báo sự kiện")
	var sv := SaveData.new()
	_check(sv.recover_at == 0.0, "save mới: chưa chờ hồi sức")


func _test_pantry() -> void:
	# Kho thức ăn: nâng cấp bằng tài nguyên nhiệm vụ để chứa nhiều hơn; lên cấp Mèn cũng tăng sức chứa.
	for i in HomeSim.PANTRY_CAP.size() - 1:
		_check(int(HomeSim.PANTRY_CAP[i + 1]) > int(HomeSim.PANTRY_CAP[i]), "kho cấp %d chứa nhiều hơn cấp trước" % (i + 1))
	_check(JournalSim.PANTRY_COST.size() == HomeSim.PANTRY_CAP.size() - 1, "mỗi lần nâng kho có một bảng chi phí")
	# Tổng tài nguyên các chuỗi nhiệm vụ phải đủ nâng kho tới cấp cuối.
	var got := {}
	for chain in JournalSim.CHAINS:
		for id in chain:
			var q: Dictionary = JournalSim.QUESTS[JournalSim.new().quest_index(String(id))]
			for k in q["reward"]:
				got[k] = int(got.get(k, 0)) + int(q["reward"][k])
	var need := {}
	for c in JournalSim.PANTRY_COST:
		for k in c:
			need[k] = int(need.get(k, 0)) + int(c[k])
	for k in need:
		_check(int(got.get(k, 0)) >= int(need[k]), "nhiệm vụ cho đủ %s để nâng kho hết cấp (%d/%d)" % [k, int(got.get(k, 0)), int(need[k])])
	_check(SaveData.new().grass * 2 == HomeSim.PANTRY_CAP[0] and SaveData.new().dew * 2 == HomeSim.PANTRY_CAP[0], "lần đầu chơi kho đầy một nửa")
	var h := HomeSim.new()
	_check(h.cap() == 12 and h.pantry == 0 and not h.pantry_max(), "kho cấp 0, Mèn cấp 1 chứa 12")
	h.xp = Progress.level_xp(4)
	_check(h.level() == 4 and h.cap() == 15, "Mèn lên cấp 4 thì kho chứa thêm 3 (15)")
	h.xp = 0
	var j := JournalSim.new()
	j.home = h
	_check(not j.upgrade_pantry(h) and h.pantry == 0, "thiếu tài nguyên nhiệm vụ thì không nâng được")
	j.save.items["honey"] = 1
	j.save.items["strawberry"] = 1
	_check(j.upgrade_pantry(h) and h.pantry == 1 and h.cap() == 20, "đủ mật ong, dâu thì nâng lên cấp 1, chứa 20")
	_check(int(j.save.items["honey"]) == 0 and int(j.save.items["strawberry"]) == 0, "nâng kho trừ đúng tài nguyên")
	h.pantry = HomeSim.PANTRY_CAP.size() - 1
	_check(h.pantry_max() and j.pantry_cost(h).is_empty() and not j.upgrade_pantry(h), "kho tối đa thì không nâng nữa")
	# Nhiệm vụ cho XP: nhận thưởng cộng XP vào kho của Mèn.
	var j2 := JournalSim.new()
	var h2 := HomeSim.new()
	j2.home = h2
	j2.save.stats = {"pasture_grass": 3}
	_check(j2.claim(0) and h2.xp == 10 and int(j2.save.items.get("honey", 0)) == 1, "nhận nhiệm vụ cỏ: +1 mật ong, +10 XP")
	_check(j2.quest_list()[0] == j2.quest_index("grass2"), "nhận xong bậc 1 thì hiện bậc kế (hái 12 cỏ)")
	_check(not j2.claim(j2.quest_index("grass2")), "chưa đủ 12 cỏ thì chưa nhận bậc 2")
	# Qua làng: chạm chỗ nâng kho ở Kho thức ăn.
	var v := _vs()
	v.enter("pantry", 700.0)
	v.press("hand")
	_check(v.home.pantry == 0 and v.msg == "v_lack_pantry", "thiếu tài nguyên thì báo cần gì")
	v.jr.save.items["honey"] = 1
	v.jr.save.items["strawberry"] = 1
	v.press("hand")
	_check(v.home.pantry == 1 and v.events.has("upgrade") and v.msg == "v_pantry_up", "bàn tay ở chỗ nâng kho thì nâng kho")
	var sv := SaveData.new()
	sv.persist = false
	_check(sv.pantry == 0, "save mới: kho cấp 0")


## Đấu, chạy chương và đi Chợ Lá tiêu hao cỏ, sương; thiếu thì không đi, phải về hang nạp.
func _test_costs() -> void:
	# Bảng chi phí: tăng dần theo đối thủ và chương, luôn vừa kho đầy ở cấp 1.
	var cap1 := HomeSim.PANTRY_CAP[0]
	for i in 4:
		var c := HomeSim.duel_cost(i)
		_check(int(c[0]) >= 1 and int(c[1]) >= 1 and int(c[0]) <= cap1 and int(c[1]) <= cap1, "chi phí đấu đối thủ %d nằm trong sức chứa kho (%s)" % [i, str(c)])
		if i > 0:
			_check(int(c[0]) > int(HomeSim.duel_cost(i - 1)[0]) and int(c[1]) > int(HomeSim.duel_cost(i - 1)[1]), "đối thủ %d tốn nhiều hơn đối thủ trước" % i)
		_check(int(c[0]) < int(DuelSim.loot(i)[0]) and int(c[1]) < int(DuelSim.loot(i)[1]), "thắng đối thủ %d vẫn lời hơn chi phí vào trận" % i)
	_check(int(HomeSim.ROAD_COST[0]) <= cap1 and int(HomeSim.ROAD_COST[1]) <= cap1, "chi phí đi Chợ Lá nằm trong sức chứa kho")

	# Trả phí: đủ thì trừ, thiếu thì không trừ gì.
	var h := HomeSim.new()
	h.grass = 3
	h.dew = 1
	_check(h.can_pay([3, 1]) and not h.can_pay([4, 1]) and not h.can_pay([3, 2]), "đủ hay thiếu tính đúng")
	_check(h.lack([4, 1]) == "grass" and h.lack([3, 2]) == "dew" and h.lack([4, 2]) == "both" and h.lack([3, 1]) == "", "báo đúng thiếu gì")
	_check(not h.pay([4, 1]) and h.grass == 3 and h.dew == 1, "thiếu thì không trừ gì")
	_check(h.pay([2, 1]) and h.grass == 1 and h.dew == 0 and h.events.has("spend"), "đủ thì trừ cỏ, sương")
	_check(not h.pay([1, 1]) and h.grass == 1 and h.dew == 0, "kho không bao giờ âm")

	# Võ đài: thiếu thì không vào trận, đủ thì trả trước.
	var d := DuelSim.new()
	d.sel = 1
	d.have = [0, 0]
	d.press("start")
	_check(d.page == "ready" and d.events.has("lack") and not d.events.has("fight") and d.warn == "both" and d.warn_left > 0.0, "kho rỗng thì không vào trận")
	d.have = [HomeSim.duel_cost(1)[0], 0]
	d.press("start")
	_check(d.page == "ready" and d.warn == "dew", "thiếu sương thì báo thiếu sương")
	d.have = [20, 20]
	d.press("start")
	var want := HomeSim.duel_cost(1)
	_check(d.page == "fight" and d.events.has("fight") and d.paid == want and d.have == [20 - int(want[0]), 20 - int(want[1])], "đủ thì vào trận và trả trước (%s)" % str(d.paid))
	_check(d.warn == "", "vào trận thì xóa báo thiếu")

	# Cánh đồng sang Chợ Lá không tốn cỏ, sương, dù kho trống.
	var v := _vs()
	v.beaten[0] = true
	v.enter("field", 1100.0)
	v.home.grass = 0
	v.home.dew = 0
	var went := false
	for i in 120:
		v.step(1.0 / 60.0, {"right": true})
		went = went or v.events.has("road")
	_check(went and v.home.grass == 0 and v.home.dew == 0, "đi sang Chợ Lá không tốn cỏ, sương")
	v.enter("field", 1100.0)
	v.press("edge-right")
	_check(v.events.has("road"), "chạm mũi tên phải ở Cánh đồng cũng sang Chợ Lá")

	# Chữ báo thiếu có đủ hai thứ tiếng và không lỗi định dạng.
	for lang_i in Lang.CODES.size():
		Lang.current = lang_i
		for kind in ["grass", "dew", "both"]:
			_check(Lang.lack_text(kind, [3, 2], 1, 0) != "", "có câu báo thiếu %s (%s)" % [kind, Lang.CODES[lang_i]])
		_check(Lang.cost_text([2, 1]) != "" and Lang.tf("cost_short", [2, 1]) != "" and Lang.tf("have_fmt", [1, 2]) != "", "có chữ chi phí (%s)" % Lang.CODES[lang_i])
	Lang.current = 0


func _test_duel() -> void:
	for n in ["arena", "anim0", "anim1", "anim2", "anim3", "r0", "r1", "r2", "r3", "i0", "i1", "i3"]:
		_check(ResourceLoader.exists("res://art/duel/%s.webp" % n), "có ảnh võ đài %s" % n)
	for n in ["skill0", "skill1", "skill2", "punch"]:
		_check(ResourceLoader.exists("res://art/duel/%s.png" % n), "có icon nút %s" % n)

	var idle := {"dir": Vector2.ZERO, "punch": false, "guard": false}
	var d := DuelSim.new()
	d.level = 5
	d.open_arena()
	_check(d.page == "ready" and d.sel == 0, "vào võ đài, chọn sẵn đối thủ chưa thắng")
	d.press("pick")
	d.press("r2")
	_check(d.sel == 2 and d.page == "ready" and d.ehp == 135, "chọn Bọ ngựa 135 máu")
	d.won = [true, true, false, false]
	d.open_arena()
	_check(d.sel == 2, "bỏ qua đối thủ đã thắng")
	d.press("start")
	_check(d.page == "fight" and d.hp == 120 and d.clock == 60.0 and d.charge == 0, "cấp 5 vào trận: 120 máu, 60 giây, nộ 0")
	_check(DuelSim.hp_of(1) == 80 and DuelSim.hp_of(10) == 170, "máu Dế Mèn theo cấp")
	_check(DuelSim.difficulty_of(0, 5) == "duel_easy" and DuelSim.difficulty_of(1, 5) == "duel_fair" and DuelSim.difficulty_of(2, 5) == "duel_hard" and DuelSim.difficulty_of(3, 5) == "duel_vhard", "độ khó ở cấp 5 đúng như kit")

	# Đứng yên: đối thủ tiến lại, hiện vùng đỏ rồi đánh trúng.
	var el := 0.0
	while el < 8.0 and d.zone.is_empty():
		d.step(DT, idle)
		el += DT
	_check(not d.zone.is_empty() and d.hp == 120, "đối thủ báo đòn bằng vùng đỏ trước khi đánh")
	while el < 8.0 and d.hp == 120:
		d.step(DT, idle)
		el += DT
	_check(120 - d.hp == 24, "đứng trong vùng đỏ mất 24 máu (%d)" % (120 - d.hp))

	# Chạy ra khỏi vùng đỏ thì không mất máu.
	d = DuelSim.new()
	d.level = 5
	d.sel = 0
	d.press("start")
	el = 0.0
	while el < 8.0 and d.zone.is_empty():
		d.step(DT, idle)
		el += DT
	while el < 10.0 and not d.zone.is_empty():
		d.step(DT, {"dir": Vector2(-1, 0), "punch": false, "guard": false})
		el += DT
	_check(d.hp == 120, "né vùng đỏ thì không mất máu (%d)" % d.hp)

	# Đỡ đòn: còn 22 phần trăm sát thương, tốn thể lực.
	d = DuelSim.new()
	d.level = 5
	d.sel = 0
	d.press("start")
	d.foe = d.pos + Vector2(130, 0)
	d.delay = 0.0
	el = 0.0
	while el < 2.0 and d.hp == 120:
		d.step(DT, {"dir": Vector2.ZERO, "punch": false, "guard": true})
		el += DT
	_check(120 - d.hp == 4 and d.energy < 100.0, "đỡ đòn chỉ mất 4 máu, tốn thể lực")

	# Giữ nút đấm: đấm liên tiếp, trúng thì tích nộ.
	d = DuelSim.new()
	d.level = 5
	d.press("start")
	d.foe = d.pos + Vector2(150, 0)
	d.delay = 99.0
	var punch := {"dir": Vector2.ZERO, "punch": true, "guard": false}
	el = 0.0
	while el < 1.0:
		d.step(DT, punch)
		el += DT
	_check(d.combo >= 2 and d.ehp == 85 - 11 * 2 and d.charge == 50, "giữ J đấm liên tiếp (%d đòn, máu %d, nộ %d)" % [d.combo, d.ehp, d.charge])

	# Đi trên sân: cần điều khiển, không ra khỏi võ đài.
	d = DuelSim.new()
	d.level = 5
	d.press("start")
	d.delay = 99.0
	el = 0.0
	while el < 2.0:
		d.step(DT, {"dir": Vector2(-1, -1), "punch": false, "guard": false})
		el += DT
	_check(is_equal_approx(d.pos.y, 370.0) and d.pos.x >= 185.0 and d.pos.x < 260.0, "đi được lên xuống, dừng ở mép sân (%s)" % d.pos)

	# Bão Lá Vàng cần đủ 100 nộ; Lướt Gió lao tới và có hồi chiêu.
	d = DuelSim.new()
	d.level = 5
	d.press("start")
	d.delay = 99.0
	d.press("s2")
	_check(d.action == -1 and d.msg == "duel_need_energy", "chưa đủ nộ thì không tung chiêu cuối")
	d.charge = 100
	d.foe = d.pos + Vector2(200, 0)
	d.press("s2")
	_check(d.action == 2 and d.charge == 0, "đủ nộ tung chiêu cuối")
	el = 0.0
	while d.action == 2 and el < 3.0:
		d.step(DT, idle)
		el += DT
	_check(d.ehp < 85, "chiêu cuối gây sát thương (%d)" % d.ehp)
	d.foe = d.pos + Vector2(320, 0)
	var x0 := d.pos.x
	d.ehp = 85
	d.press("s0")
	el = 0.0
	while el < 0.45:
		d.step(DT, idle)
		el += DT
	_check(d.pos.x > x0 + 60.0 and d.ehp == 63 and d.cd[0] > 2.0, "Lướt Gió lao tới, trúng 22, hồi 3 giây (máu %d)" % d.ehp)

	# Tạm dừng thì đồng hồ đứng.
	d.press("pause")
	var c0 := d.clock
	d.step(0.5, idle)
	_check(d.page == "pause" and d.clock == c0, "tạm dừng thì đồng hồ đứng")
	d.press("resume")
	_check(d.page == "fight", "tiếp tục trận")

	# Hạ gục thì thắng, thưởng theo đối thủ, huy hiệu lần đầu.
	var w := DuelSim.new()
	w.level = 5
	for round_i in 2:
		w.sel = 1
		w.press("start")
		w.foe = w.pos + Vector2(150, 0)
		w.ehp = 1
		w.press("punch")
		el = 0.0
		while w.page == "fight" and el < 2.0:
			w.step(DT, idle)
			el += DT
		_check(w.page == "result" and w.won_fight and w.result_key() == "duel_r_win", "hạ gục đối thủ thì thắng (lượt %d)" % round_i)
		_check(w.earn[0] == 5 and w.earn[1] == 4 and w.earn[2] == (round_i == 0) and w.won[1], "thưởng cỏ, sương, huy hiệu chỉ lần đầu (lượt %d)" % round_i)

	# Hết giờ thì không có thưởng.
	var o := DuelSim.new()
	o.level = 5
	o.press("start")
	o.clock = 0.05
	o.step(0.1, idle)
	_check(o.page == "result" and o.result_key() == "duel_r_time" and o.earn[0] == 0, "hết giờ không có thưởng")

	# Thưởng vào kho hang.
	var hm := HomeSim.new()
	hm.reward_duel(3, 2, true)
	_check(hm.grass == 3 and hm.dew == 2 and hm.xp == 52, "thưởng đấu vào kho: cỏ, sương và 52 XP lần đầu")

	# Dế đồng ở Đồi cỏ: nói chuyện trước, chưa thắng thì bố láo thách thức, thắng rồi thì thân thiện.
	var dm := VillageSim.new()
	dm.enter("meadow")
	dm.x = dm.spot_x("duel0")
	dm.press("hand")
	_check(dm.events.has("talk") and dm.talk_id == "cricket_taunt" and not dm.events.has("duel"), "chưa thắng Dế đồng thì cậu nói chuyện thách thức, chưa vào đấu ngay")
	dm.events.clear()
	dm.beaten[0] = true
	dm.press("hand")
	_check(dm.events.has("talk") and dm.talk_id == "cricket_friend", "thắng rồi thì Dế đồng gọi là bạn, hỏi thăm")
	_check(dm.pasture_open(), "thắng Dế đồng thì Dế đồng dẫn thẳng tới Bãi Cỏ Sương, không cần Dế chũi")
	dm.press("map")
	dm.press("go-pasture")
	_check(dm.events.has("pasture"), "bản đồ: Bãi Cỏ Sương mở ngay khi thắng Dế đồng")

	# Gặp đối thủ ngoài hang thì vào võ đài với đúng đối thủ đó.
	var v := _vs()
	v.enter("banyan", 740.0)
	v.beaten[3] = false
	v.press("hand")
	_check(v.events.has("talk") and v.talk_id == "cutter_taunt" and v.rival == 3, "đứng trước Xén tóc bấm E thì Xén tóc nói rồi mới thách đấu")
	v.beaten[3] = true
	v.events.clear()
	v.press("hand")
	_check(v.talk_id == "cutter_friend", "thắng Xén tóc rồi thì cậu chào như bạn")
	v.beaten[3] = false
	var e := DuelSim.new()
	e.won = [false, false, false, true]
	e.open_arena(v.rival)
	_check(e.sel == 3 and e.ehp == 160, "vào võ đài đúng đối thủ vừa gặp, kể cả đã thắng")


## Đi về phía `to` như người giữ cần, tới khi còn cách `near` hoặc chế độ đổi.
func _road_go(r: RoadSim, to: Vector2, near: float = 40.0, limit: int = 600) -> void:
	var mode := r.mode
	for i in limit:
		if r.mode != mode or r.pos.distance_to(to) <= near:
			return
		r.step(0.02, {"dir": (to - r.pos).normalized()})


## Đi qua chợ, tới từng nút tơ và tháo.
func _road_to_talk(r: RoadSim) -> void:
	r.open()
	r.asked = true
	r.press("enter")
	_road_go(r, RoadSim.WEB_AT)
	for i in [1, 2, 0]:
		_road_go(r, RoadSim.KNOTS[i], 30.0)
		r.press("use")
	for i in 30:
		r.step(0.05, {})


func _road_fight(r: RoadSim) -> void:
	r.press("s0")
	var steps := 0
	while r.mode == "live" and steps < 5000:
		steps += 1
		if r.charge >= 100:
			r.press("s2")
		var near := r.nearest()
		if not near.is_empty() and r.distance(near["pos"]) < 240.0:
			r.press("s1")
		r.step(0.02, {"punch": true})


func _test_road() -> void:
	for n in ["market.webp", "road.webp", "moth.png", "bee.png", "ant.png", "lady.png", "spider.png", "leap.png", "queen.png"]:
		_check(ResourceLoader.exists("res://art/road/" + n), "có ảnh Lối về Chợ Lá %s" % n)

	# Chợ Lá nối Cánh đồng hai chiều: đi hết mép trái chợ thì về Cánh đồng.
	var back := RoadSim.new()
	back.open()
	var left_out := false
	for i in 300:
		back.step(1.0 / 60.0, {"dir": Vector2.LEFT})
		left_out = left_out or back.events.has("back")
	_check(left_out, "đi hết mép trái chợ thì về Cánh đồng")
	var bk: Array = VillageSim.RETURN_AT["road"]
	_check(String(bk[0]) == "field", "về từ Chợ Lá thì tới Cánh đồng")

	for choice in ["call", "dare"]:
		var r := RoadSim.new()
		_road_to_talk(r)
		_check(r.pos.distance_to(Vector2(479, 435)) < 1.0, "lúc đối thoại Dế Mèn lùi về chỗ thủ thế")
		_check(r.mode == "talk" and r.page == 0 and r.enemies.size() == 3, "tháo đủ ba nút thì nhện nhảy ra đối thoại (%s)" % r.mode)
		for i in 3:
			r.press("next")
		r.press("next")
		_check(r.page == 3, "trang chọn lời không bỏ qua bằng Tiếp theo")
		r.press(choice)
		r.press("next")
		r.press("next")
		_check(r.mode == "live" and r.enemies.size() == (2 if choice == "call" else 3), "%s: số lính đúng kit" % choice)
		_check(r.charge == (0 if choice == "call" else 50) and r.hp == 130, "%s: nộ và máu đầu trận" % choice)
		_road_fight(r)
		_check(r.mode == "free" and r.wave == 2, "%s: hạ băng nhện rồi tới Mụ Tơ Sắt (%s, lượt %d)" % [choice, r.mode, r.wave])
		r.press("use")
		if r.target() == "":
			_check(r.mode == "free", "%s: xa đoàn khách thì bấm không có gì xảy ra" % choice)
		_road_go(r, r.followers[3], 60.0)
		_check(r.target() == "report", "%s: lại gần đoàn khách thì báo tin được" % choice)
		r.press("use")
		_check(r.mode == "talk" and r.page == 6, "%s: báo tin" % choice)
		r.press("next")
		r.press("next")
		_check(r.mode == "cross", "%s: nhận thưởng xong thì dẫn đoàn đi" % choice)
		var start: Vector2 = r.followers[3]
		for i in 100:
			r.step(0.05, {})
		_check(r.mode == "cross", "%s: đứng yên thì chưa qua được" % choice)
		for way in [Vector2(900, 300), Vector2(1040, 200), Vector2(1200, 90)]:
			_road_go(r, way, 25.0)
		_check(r.mode == "won", "%s: đi hết lối trên thì xong (%s ở %s)" % [choice, r.mode, str(r.pos)])
		_check(r.followers[3].distance_to(start) > 200.0 and r.followers[0].distance_to(r.pos) < 420.0, "%s: đoàn khách đi theo" % choice)

	# Đi tự do: chỉ đi trên mặt đường, và phải đứng sát mới tháo được nút tơ.
	var w := RoadSim.new()
	w.open()
	for dir in [Vector2.UP, Vector2.DOWN]:
		for i in 50:
			w.step(0.02, {"dir": dir})
		_check(w.pos == RoadSim.MARKET_START and not w.walking, "ở chợ không đi lên xuống (%s)" % str(dir))
	for i in 300:
		w.step(0.02, {"dir": Vector2.LEFT})
	_check(w.pos == Vector2(RoadSim.MARKET_MIN, RoadSim.MARKET_Y) and w.face_left, "đi lùi tới mép trái thì dừng (%s)" % str(w.pos))
	w.step(0.02, {"dir": Vector2(1, -1).normalized()})
	_check(w.pos.y == RoadSim.MARKET_Y and w.walking and not w.face_left, "chân luôn ở trên đường đất")
	_check(Geometry2D.triangulate_polygon(PackedVector2Array(RoadSim.SLOPE_FLOOR)).size() > 0, "đa giác mặt đường dốc hợp lệ")
	w.open()
	_check(w.mode == "market" and not w.walking and not w.asked, "mở màn thì đứng chờ người chơi, chưa nhận việc")
	# Chị Phấn đứng cuối chợ: xa thì chạm không nói chuyện được, tới gần chạm vào chị thì nhận việc (không tự bắt buộc).
	w.press("talk")
	_check(w.mode == "market" and not w.asked and w.msg == "road_near_lady", "đứng xa chị Phấn thì chưa nói chuyện được")
	_road_go(w, Vector2(RoadSim.ASK_AT + 10.0, RoadSim.MARKET_Y), 2.0)
	_check(w.mode == "market" and not w.events.has("ask"), "đi tới gần chị Phấn cũng không tự bị chặn")
	w.press("enter")
	_check(w.mode == "market", "chưa nhận việc thì chưa có cổng dốc nhện")
	w.press("talk")
	_check(w.mode == "ask" and w.events.has("ask"), "tới gần chạm vào chị Phấn thì kể chuyện nhận việc")
	var ax := w.pos.x
	for i in 30:
		w.step(0.02, {"dir": Vector2.RIGHT})
	_check(w.mode == "ask" and w.pos.x == ax, "đang nhận việc thì không đi")
	w.accept()
	_check(w.mode == "market" and w.asked, "nhận việc xong thì đi tiếp được")
	w.press("enter")
	_check(w.mode == "road" and w.pos == RoadSim.SLOPE_START and w.events.has("scene"), "chạm cổng Dốc nhện của chị Phấn thì vào dốc")
	var nf := RoadSim.new()
	nf.open()
	_road_go(nf, Vector2(1400, RoadSim.MARKET_Y))
	_check(nf.mode == "exit" and nf.events.has("onward") and not nf.asked, "không giúp chị Phấn, đi hết chợ thì sang thẳng đoạn đuổi bắt (dốc nhện không bắt buộc)")
	_road_go(w, RoadSim.WEB_AT)
	_check(w.mode == "trap" and w.knots.size() == 3, "tới gần mạng tơ thì thấy bẫy")
	w.press("knot2")
	_check(w.knots.size() == 3 and w.msg == "road_near_knot", "đứng xa thì chưa tháo được")

	var lost := RoadSim.new()
	_road_to_talk(lost)
	lost.press("skip")
	_check(lost.mode == "live" and lost.peace and lost.enemies.size() == 2, "Bỏ qua thì theo nhánh gọi dân chợ")
	for i in 3900:
		lost.step(0.02, {})
	_check(lost.mode == "lost", "đứng yên thì thua")
	lost.press("retry")
	_check(lost.mode == "live" and lost.hp == lost.hp_max and lost.clock == RoadSim.TIME, "thua thì thử lại được từ đầu trận")
	lost.press("pause")
	var before := lost.clock
	lost.step(0.5, {})
	_check(lost.mode == "pause" and lost.clock == before, "tạm dừng thì đồng hồ đứng")

	_check(RoadSim.hp_of(1) == 130 and RoadSim.hp_of(10) == 170, "máu không thấp hơn kit, lên cấp thì tăng")
	var hm := HomeSim.new()
	hm.reward_road()
	_check(hm.xp == 40, "thông đường lần đầu được 40 XP")


const ClimbBot := preload("res://tests/climb_bot.gd")


## Chạy như người chơi giỏi: nhảy trước quả gai, giữ cúi trước ong.
func _chase_run(s: ChaseSim) -> Array[String]:
	var seen: Array[String] = []
	for i in 3000:
		if s.mode != "run":
			break
		var k := s.next_obstacle()
		var gap := ChaseSim.obstacle_x(k) - s.d - ChaseSim.HERO_X if k >= 0 else 2000.0
		var high := k >= 0 and ChaseSim.is_high(k)
		if k >= 0 and not high and gap > 0.0 and gap < 156.0:
			s.press("jump")
		s.step(1.0 / 60.0, {"down": high and gap < 211.0})
		seen.append_array(s.events)
	return seen


## Leo tới đỉnh bằng người leo giỏi; trả về {secs, caught, falls}.
func _chase_climb(s: ChaseSim) -> Dictionary:
	var goal := -1
	var out := {"secs": 0.0, "caught": 0, "falls": 0}
	for i in 60 * 240:
		if s.mode != "climb" and s.mode != "thrown":
			break
		var held := {}
		if s.mode == "climb":
			if s.ground:
				goal = -1
				if ClimbBot.can_jump(s, s.level + 1):
					goal = s.level + 1
					s.press("jump")
			held = ClimbBot.steer(s, goal if goal >= 0 else s.level)
		s.step(1.0 / 60.0, held)
		out["secs"] += 1.0 / 60.0
		out["caught"] += int(s.events.has("caught"))
		out["falls"] += int(s.events.has("respawn"))
	return out


func _test_chase() -> void:
	for n in ["hill.webp", "cave.webp", "field.webp", "up.png", "down.png", "dangle.png", "burr.png", "wasp.png", "platform.png", "vomlua.png", "donglua.webp"]:
		_check(ResourceLoader.exists("res://art/chase/" + n), "có ảnh đoạn đuổi bắt %s" % n)

	var s := ChaseSim.new()
	s.open()
	_check(s.mode == "free" and s.prelude(), "mở màn là Dế Mèn dạo tự do, không có bảng chọn")
	s.press("jump")
	_check(s.ground and s.mode == "free", "dạo tự do thì chưa nhảy")
	# Đi phải một lúc: Mèn đứng yên một chỗ, nền trượt, quãng chạy d vẫn 0.
	for i in 30:
		s.step(1.0 / 60.0, {"right": true})
	_check(is_equal_approx(s.x, ChaseSim.HERO_X) and s.base > 100.0 and s.d == 0.0 and s.moving, "dạo tự do: Mèn đứng một chỗ, nền trượt (x %.0f, nền %.0f)" % [s.x, s.base])
	# Tự chuyển: lời cảnh báo -> Lão xuất hiện, bay vòng -> thấy Mèn -> sà xuống -> chạy, không cần bấm gì.
	s.open("market_flee")
	var bird_seen := -1.0
	var phases: Array[String] = []
	var warned := false
	var said := 0
	var base_at_run := -1.0
	for i in 60 * 20:
		s.step(1.0 / 60.0, {"right": true} if s.mode == "free" else {})
		warned = warned or s.events.has("bird_warn")
		# Lời cảnh báo do người chơi bấm tiếp (không tự chạy): giờ đứng lại tới khi đọc xong.
		if s.mode == "free" and not s.warn_line().is_empty():
			said = maxi(said, s.warn_i + 1)
			_check(s.time == 0.0 and not ChaseView._prelude_bird(s)[0], "còn lời chờ thì Lão Chả chưa tới, giờ đứng yên")
			if s.line_age > ChaseSim.TAP_WAIT + 0.1:
				s.press("next")
		if phases.is_empty() or phases[-1] != s.mode:
			phases.append(s.mode)
		if s.mode == "free" and bird_seen < 0.0 and ChaseView._prelude_bird(s)[0]:
			bird_seen = s.time
		if s.mode == "run":
			base_at_run = s.base
			break
	_check(phases == ["free", "alert", "swoop", "run"] and warned, "dạo, Lão thấy Mèn, sà xuống rồi chạy (%s)" % str(phases))
	_check(said == 2 and bird_seen >= s.bird_in() - 0.02 and bird_seen < s.bird_in() + 0.5, "bấm tiếp hết hai câu cảnh báo rồi Lão mới xuất hiện (%d câu, Lão hiện lúc %.1f giây)" % [said, bird_seen])
	_check(is_equal_approx(s.x, ChaseSim.HERO_X) and s.d < 1.0 and base_at_run > 100.0, "vào cuộc chạy đúng chỗ, nền liền mạch (x %.0f)" % s.x)
	var first := ChaseSim.new()
	first.open("market_flee")
	_check(not ChaseView._prelude_bird(first)[0], "mới vào thì Lão Chả chưa xuất hiện")
	s.open()
	s.press("run")
	var seen := _chase_run(s)
	_check(s.miss == 0 and s.mode == "escape" and seen.has("won"), "né hết 16 vật cản thì tới đích (%s, vấp %d, %d)" % [s.mode, s.miss, int(s.d)])
	var d0 := s.d
	var spoken: Array[String] = []
	var stalled := true
	for i in 60 * 14:
		s.step(1.0 / 60.0, {})
		var ln := s.esc_line()
		if not ln.is_empty() and (spoken.is_empty() or spoken[-1] != String(ln[1])):
			spoken.append(String(ln[1]))
		# Lời Lão Chả chờ người chơi bấm tiếp: để yên thì đứng đó mãi (đợi 4 giây vẫn câu đầu); bấm sớm quá chưa ăn.
		if not ln.is_empty():
			if spoken.size() == 1 and s.line_age > 4.0:
				stalled = stalled and String(s.esc_line()[1]) == "ch_esc1" and s.mode == "escape"
				s.press("next")
			elif spoken.size() == 2 and s.line_age > ChaseSim.TAP_WAIT + 0.1:
				s.press("next")
		if s.mode == "field":
			break
	_check(spoken == ["ch_esc1", "ch_esc2"] and Lang.has_key("ch_esc1") and Lang.has_key("ch_esc2") and Lang.has_key("chase_n_bird"), "Lão Chả lượn trên vòm lúa, nói hai câu rồi bay đi (%s)" % str(spoken))
	_check(stalled, "lời Lão Chả không tự chạy: chờ người chơi bấm tiếp")
	_check(s.mode == "field" and s.playing() and s.d > d0, "đọc xong lời Lão Chả thì sang cánh đồng (%s)" % s.mode)
	s.open()
	_check(s.mode == "free" and s.d == 0.0 and s.miss == 0, "chơi lại từ đầu")
	s.press("run")

	# Đứng yên: vấp 3 lần, bị gắp xuống hang.
	s.press("run")
	for i in 700:
		s.step(0.02, {})
		if s.mode == "climb":
			break
	_check(s.miss == 3 and s.mode == "climb" and s.ground and s.level == 0, "vấp 3 lần thì xuống hang (%s, vấp %d)" % [s.mode, s.miss])
	# Nhịp chân theo quãng đường đã bước: đi phải hay đi trái đều tăng, không chạy ngược khi quay trái.
	var o0 := s.odo
	for i in 20:
		s.step(1.0 / 60.0, {"left": true})
	var o1 := s.odo
	for i in 20:
		s.step(1.0 / 60.0, {"right": true})
	_check(o1 > o0 and s.odo > o1, "đi trái hay phải trong hang thì nhịp chân đều tăng (%.0f, %.0f, %.0f)" % [o0, o1, s.odo])
	var run := _chase_climb(s)
	_check(s.mode == "sunrise" and s.checkpoint == 12, "leo đủ 12 bậc thì thoát (%s, bậc %d)" % [s.mode, s.level])
	_check(run["secs"] > 9.0 and run["secs"] < 90.0 and run["caught"] == 0, "người leo giỏi lên được mà không bị tóm (%.0f giây, bị tóm %d, ngã %d)" % [run["secs"], run["caught"], run["falls"]])
	print("  leo hang: %.1f giây, bị tóm %d, ngã %d" % [run["secs"], run["caught"], run["falls"]])
	_test_cave()

	# Cúi mới qua được ong; đứng hay nhảy đều vướng. Vật cản thứ hai là ong.
	for way in ["stand", "duck", "jump"]:
		var w := ChaseSim.new()
		w.open()
		w.press("run")
		w.d = ChaseSim.obstacle_x(1) - ChaseSim.HERO_X - 120.0
		w.passed[0] = true
		for i in 60:
			if way == "jump" and i == 0:
				w.press("jump")
			w.step(1.0 / 60.0, {"down": way == "duck"})
		_check(w.miss == (0 if way == "duck" else 1), "ong bay cao: %s (vấp %d)" % [way, w.miss])

	# Xem cảnh gắp: mỏ kẹp khăn, bay đi, thả xuống đáy hang.
	var c := ChaseSim.new()
	c.open()
	c.press("watch")
	_check(c.mode == "snatch" and c.miss == 3, "xem cảnh gắp vào thẳng cảnh phim")
	var grabbed := 0.0
	var dropped := 0.0
	for i in 300:
		c.step(0.02, {})
		if c.events.has("grab"):
			grabbed = c.time
		if c.events.has("fall"):
			dropped = (i + 1) * 0.02
			_check(c.y <= ChaseSim.DROP_HEIGHT and c.x == ChaseSim.STEPS[0], "nhả ở trên đáy hang")
	_check(absf(grabbed - ChaseSim.GRAB_AT) < 0.03 and absf(dropped - ChaseSim.SNATCH_TIME) < 0.05, "cảnh gắp đúng nhịp kit (kẹp %.2f, thả %.2f)" % [grabbed, dropped])
	_check(c.practice and c.mode == "climb" and c.ground, "rơi xong thì leo từ đáy hang")

	# Rơi khỏi mép thì về mốc; tạm dừng thì đứng yên.
	c.press("jump")
	for i in 80:
		c.step(0.02, {"right": true})
	_chase_climb_one(c)
	var fell := false
	for i in 150:
		c.step(0.02, {"left": true})
		fell = fell or c.events.has("respawn")
	_check(fell or c.ground, "rơi khỏi bậc thì không rơi mãi")
	c.press("pause")
	var at := Vector2(c.x, c.y)
	c.step(0.5, {"right": true})
	_check(c.paused and Vector2(c.x, c.y) == at, "tạm dừng thì đứng yên")
	c.press("resume")
	_check(not c.paused, "tiếp tục được")

	# Cửa vào từ Chợ Lá.
	var r := RoadSim.new()
	r.open()
	r.press("enter")
	_check(r.mode == "market", "chưa gặp chị Phấn thì chưa có lối vào dốc nhện")
	r.press("onward")
	_check(r.events.has("onward") and r.mode == "exit", "từ chợ sang thẳng đoạn đuổi bắt, không cần qua dốc nhện")
	r.passed = true
	r.open()
	r.asked = true
	r.press("enter")
	_check(r.mode == "road" and r.pos == RoadSim.SLOPE_START and r.events.has("scene"), "gặp chị Phấn xong chạm biển Dốc nhện thì vào dốc")
	var hm := HomeSim.new()
	hm.reward_chase()
	_check(hm.xp == 40, "thoát Lão Chả lần đầu được 40 XP")


## Sau cú nhảy giữ phải từ đáy hang phải đứng được trên một bậc.
func _chase_climb_one(c: ChaseSim) -> void:
	for i in 200:
		if c.ground:
			break
		c.step(0.02, {})
	_check(c.ground, "đáp xuống được một bậc")


## Đứng sẵn trên bậc `level` ở đầu một quãng Lão Chả đi vắng.
func _cave_at(level: int) -> ChaseSim:
	var c := ChaseSim.new()
	c.open()
	c.mode = "climb"
	c.level = level
	c.highest = level
	c.checkpoint = level - level % 4
	c.x = c.ledge_x(level)
	c.y = level * ChaseSim.RISE
	return c


func _test_cave() -> void:
	# Vào hang lúc nào thì bậc trượt cũng lệch nhịp khác nhau; lúc nào cũng phải leo được.
	var worst := 0.0
	for k in 12:
		var s := _cave_at(0)
		s.t = 1.37 * k
		var run := _chase_climb(s)
		worst = maxf(worst, run["secs"])
		_check(s.mode == "sunrise", "vào hang ở giây %.1f vẫn leo được (bậc %d)" % [1.37 * k, s.level])
	print("  leo hang, lượt lâu nhất: %.1f giây" % worst)

	# Bậc trượt: đi qua đi lại, đứng trên thì được chở theo.
	var m := _cave_at(5)
	var lo := INF
	var hi := -INF
	for i in 200:
		m.step(0.02, {})
		lo = minf(lo, m.ledge_x(5))
		hi = maxf(hi, m.ledge_x(5))
	_check(hi - lo > 150.0 and m.ground and absf(m.x - m.ledge_x(5)) < 1.0, "bậc trượt chở Dế Mèn theo (%.0f..%.0f)" % [lo, hi])
	for i in ChaseSim.STEPS.size():
		var reach := ChaseSim.STEPS[i] + ChaseSim.SLIDE[i]
		_check(reach <= 1034.0 and ChaseSim.STEPS[i] - ChaseSim.SLIDE[i] >= 246.0, "bậc %d không trượt ra khỏi chỗ đi được" % i)

	# Bậc sụp: đứng 2 giây thì mất, 3,5 giây sau hiện lại.
	var b := _cave_at(2)
	b.press("jump")
	for i in 90:
		b.step(1.0 / 60.0, ClimbBot.steer(b, 3))
		if b.ground:
			break
	_check(b.level == 3 and b.crumbled[3] >= 0.0 and b.solid(3), "đứng lên bậc sụp thì bắt đầu tính giờ (bậc %d)" % b.level)
	var stood := 0.0
	while b.ground and stood < 5.0:
		b.step(0.02, {})
		stood += 0.02
	_check(absf(stood - ChaseSim.CRUMBLE_HOLD) < 0.1 and not b.solid(3), "bậc sụp sau %.1f giây" % stood)
	b.crumbled[3] = b.t - ChaseSim.CRUMBLE_HOLD - ChaseSim.CRUMBLE_GONE
	b.step(0.02, {})
	_check(b.solid(3) and b.crumbled[3] < 0.0, "rồi hiện lại")

	# Lão Chả: đi vắng, báo, ở nhà, lại đi. Đứng yên thì không sao.
	var w := _cave_at(4)
	var seen: Array[String] = []
	for i in 600:
		w.step(0.02, {})
		seen.append_array(w.events)
	_check(seen == ["bird_warn", "bird_home", "bird_gone"] and w.mode == "climb" and w.ground, "Lão đi rồi về, đứng yên thì không bị tóm (%s)" % str(seen))

	# Nhảy lúc Lão ở nhà thì bị ném về mốc.
	var c := _cave_at(6)
	c.checkpoint = 4
	c.crumbled[6] = -1.0
	c.bird = "home"
	c.bird_left = 2.0
	c.press("jump")
	c.step(0.02, {})
	_check(c.mode == "thrown" and c.events.has("caught"), "nhảy lúc Lão ở nhà thì bị tóm (%s)" % c.mode)
	for i in 120:
		c.step(0.02, {})
	_check(c.mode == "climb" and c.ground and c.level == 4 and c.bird == "away", "bị ném về mốc 4, Lão lại đi (%s, bậc %d, %s)" % [c.mode, c.level, c.bird])

	# Đang ở trên không đúng lúc Lão về cũng bị tóm.
	var late := _cave_at(4)
	late.bird = "warn"
	late.bird_left = 0.2
	late.press("jump")
	for i in 20:
		late.step(0.02, {})
	_check(late.mode == "thrown", "nhảy trễ lúc Lão sắp về thì bị tóm (%s)" % late.mode)


func _test_field() -> void:
	var c := ChaseSim.new()
	c.open()
	_check(c.mode == "free", "mở màn chưa phải cánh đồng")
	# Về đích: tối dần ngắn rồi tự sang cánh đồng.
	c.mode = "sunrise"
	c.time = 0.0
	for i in 80:
		c.step(1.0 / 60.0, {})
	_check(c.mode == "field" and c.playing(), "tối dần xong tự ra cánh đồng")
	c.x = ChaseSim.FIELD_START
	c.press("jump")
	_check(c.ground, "trên cánh đồng chỉ đi, không nhảy")
	c.press("siege")
	_check(not c.events.has("siege"), "trên cánh đồng không có nút vào trận")
	# Không bấm thì Dế Mèn đứng yên; đi bằng mũi tên.
	for i in 60:
		c.step(1.0 / 60.0, {})
	_check(c.x == ChaseSim.FIELD_START and not c.moving, "trên cánh đồng đứng yên khi không bấm")
	for i in 60:
		c.step(1.0 / 60.0, {"right": true})
	_check(c.x > ChaseSim.FIELD_START + 200.0 and c.face == 1 and c.moving, "giữ mũi tên phải thì Dế Mèn đi tới (%d)" % int(c.x))
	for i in 30:
		c.step(1.0 / 60.0, {"left": true})
	_check(c.face == -1 and c.x < ChaseSim.FIELD_START + 3000.0, "đi lùi được")
	c.press("talk")
	_check(not c.events.has("talk") and c.field_done == 0.0, "đứng xa Dế đồng thì chưa nói chuyện được")
	var arrivals := 0
	var sieges := 0
	var secs := 0.0
	while secs < 30.0:
		c.step(1.0 / 60.0, {"right": true})
		if c.events.has("arrive"):
			arrivals += 1
		if c.events.has("siege"):
			sieges += 1
		secs += 1.0 / 60.0
	_check(c.arrived() and arrivals == 1 and c.x == ChaseSim.FIELD_END, "đi tới chỗ Dế đồng, báo tới nơi một lần (%d)" % arrivals)
	_check(sieges == 0 and c.field_done == 0.0, "tới nơi rồi vẫn không tự vào trận: Dế Mèn đứng chơi ở cánh đồng được")
	c.events.clear()
	c.press("talk")
	_check(c.events.has("talk") and c.field_done == 0.0, "tới gần Dế đồng, chạm cậu thì nói chuyện (chưa tự vào trận)")
	c.press("enter")
	_check(c.field_done > 0.0, "chọn Chiến thì bắt đầu tối dần")
	secs = 0.0
	var siege_at := 0.0
	while secs < 5.0:
		c.step(1.0 / 60.0, {"right": true})
		if c.events.has("siege"):
			sieges += 1
			siege_at = secs
		secs += 1.0 / 60.0
	_check(sieges == 1 and siege_at >= ChaseSim.FIELD_LEAVE - 0.05, "tối dần xong thì vào trận, đúng một lần (%d)" % sieges)



## Cách xây của kit (test.js): trồng thêm cây, mỗi đợt nâng cấp, tung bão khi đang đánh. Trả về
## pha cuối trận.
func _siege_play(s: SiegeSim, build: bool) -> String:
	if build:
		for p in [[3, 4], [6, 5], [2, 3]]:
			s.press("card%d" % p[1])
			s.press("spot%d" % p[0])
	for w in range(1, 6):
		if build and w > 1:
			s.press("card5")
			s.press("spot%d" % [0, 0, 8, 5, 0, 9][w])
			for m in [4, 7, 6, 1]:
				if s.cash < 55:
					break
				s.press("spot%d" % m)
				s.press("up")
				s.press("none")
		s.press("none")
		s.press("wave")
		for j in 4500:
			if s.phase != "fight":
				break
			s.step(0.02)
			if build and j % 1000 == 450:
				s.press("storm")
			s.events.clear()
		if s.phase == "loss":
			break
	return s.phase


func _test_ending() -> void:
	for n in ["art/ending/city.webp", "art/ending/termite.png", "art/ui/loading.png"]:
		_check(ResourceLoader.exists("res://" + n), "có ảnh %s" % n)
	_check(ProjectSettings.get_setting("application/boot_splash/image") == "res://art/ui/loading.png", "nền tải game là ảnh riêng (bản cũ)")

	var g := SiegeSim.new()
	g.open()
	g.press("ending")
	_check(not g.events.has("ending"), "chưa thắng thì không có đoạn kết")
	g.phase = "win"
	g.press("ending")
	_check(g.events.has("ending"), "thắng trận cuối thì sang đoạn kết")

	var e := EndingSim.new()
	e.open()
	e.press("next")
	_check(e.step == "credits", "vừa mở thì chạm chưa lướt qua")
	e.press("leave")
	_check(not e.events.has("leave"), "chưa tới màn cuối thì không rời được")
	e.advance(1.0)
	e.press("skip")
	_check(e.step == "party", "bỏ qua chữ cuối game thì vẫn xem cảnh bí mật")
	for i in 300:
		e.advance(0.02)
	_check(e.step == "party", "cảnh ăn mừng không tự chạy, chờ người chơi bấm tiếp (%s)" % e.step)
	var seen: Array[String] = []
	var said: Array[String] = []
	for i in 2000:
		e.events.clear()
		e.advance(0.02)
		if e.step in EndingSim.WAIT_TAP and e.t >= e.tap_need() + 0.1:
			e.press("next")
		said.append_array(e.events)
		if not seen.has(e.step):
			seen.append(e.step)
	_check(e.step == "plea" and said.has("rumble") and said.has("plea"), "đất rung, chú mối lên tiếng rồi đứng chờ (%s)" % e.step)
	e.press("next")
	for i in 700:
		e.events.clear()
		e.advance(0.02)
		if e.step == "city" and e.t >= e.tap_need() + 0.1:
			e.press("next")
		said.append_array(e.events)
	_check(e.step == "soon" and said.has("title"), "lộ thành phố, hiện tên phần II rồi dừng (%s)" % e.step)
	e.press("next")
	_check(e.step == "soon", "màn cuối chạm không đi đâu")
	e.press("again")
	_check(e.step == "party", "xem lại cảnh bí mật")
	e.open()
	for i in 1500:
		e.advance(0.02)
	_check(e.step == "party", "không chạm gì thì chữ cuối game tự qua, dừng ở cảnh ăn mừng chờ bấm (%s)" % e.step)
	e.advance(1.0)
	e.press("skip")
	_check(e.step == "plea", "bỏ qua cảnh ăn mừng thì tới lời cầu cứu")
	for i in 8:
		e.advance(1.0)
		e.press("next")
	e.events.clear()
	e.press("leave")
	_check(e.events.has("leave"), "màn cuối thì về Gốc Đa được")

	var c := ChaseSim.new()
	c.open()
	c.press("pause")
	c.press("ending")
	_check(not c.events.has("ending"), "chưa giữ được Gốc Đa thì chưa xem lại được đoạn kết")
	c.replay = true
	c.press("ending")
	_check(c.events.has("ending"), "giữ được rồi thì xem lại được từ bảng tạm dừng")


func _test_siege() -> void:
	for n in ["fort.webp", "scout.png", "shieldAnt.png", "chief.png", "thorn.png", "dewbell.png", "spore.png"]:
		_check(ResourceLoader.exists("res://art/siege/" + n), "có ảnh trận thủ thành %s" % n)
	var total := 0
	for w in SiegeSim.WAVES:
		total += w.length()
	_check(total == 81 and SiegeSim.WAVES.size() == 5, "5 đợt, 81 kiến (%d)" % total)

	var s := SiegeSim.new()
	s.open()
	_check(s.phase == "plan" and s.hp == 10 and s.cash == 115, "vào trận: cửa 10, 115 hạt")
	_check(s.slots[1]["k"] == 0 and s.slots[4]["k"] == 1 and s.slots[7]["k"] == 2, "ba đồng minh đứng sẵn")
	s.press("card0")
	s.press("spot0")
	_check(s.slots[0] != null and s.slots[1] == null and s.cash == 115, "đổi chỗ đồng minh không mất hạt")
	s.press("card3")
	s.press("spot2")
	_check(s.slots[2]["k"] == 3 and s.cash == 80, "trồng Gai dẻ tốn 35 hạt (còn %d)" % s.cash)
	s.press("spot2")
	s.press("up")
	_check(s.slots[2]["lv"] == 2 and s.cash == 45, "nâng cấp 2 tốn 35 hạt (còn %d)" % s.cash)
	s.press("alt")
	_check(s.slots[2] == null and s.cash == 94, "bán cây thu 70%% số đã trả (còn %d)" % s.cash)
	s.press("card5")
	s.cash = 10
	s.press("spot2")
	_check(s.slots[2] == null and s.msg == "td_poor", "thiếu hạt thì không trồng được")
	s.press("storm")
	_check(s.storm_wait == 0.0, "chưa đánh thì chưa tung bão")
	s.press("pause")
	s.step(1.0)
	_check(s.phase == "pause" and s.time == 0.0, "tạm dừng thì đứng yên")
	s.press("resume")
	_check(s.phase == "plan", "chơi tiếp")

	s.open([1, 1, 1])
	s.press("card4")
	s.press("spot0")
	_check(s.cash == 115 and s.stock == [1, 0, 1], "cây được tặng trồng miễn phí một lần")
	s.press("card4")
	s.press("spot2")
	_check(s.cash == 75, "cây thứ hai cùng loại phải trả hạt (còn %d)" % s.cash)

	s.open()
	_check(_siege_play(s, false) == "loss" and s.hp == 0, "không xây gì thì vỡ cửa (%s, cửa %d)" % [s.phase, s.hp])
	s.press("again")
	_check(s.phase == "plan" and s.hp == 10 and s.wave == 0 and s.army.is_empty(), "đấu lại từ đầu")
	_check(_siege_play(s, true) == "win", "xây đúng cách thì giữ được (%s, đợt %d, cửa %d)" % [s.phase, s.wave, s.hp])
	print("  thủ thành: thắng còn cửa %d, hạ %d kiến, dư %d hạt" % [s.hp, s.kills, s.cash])
	s.open([1, 1, 1])
	_check(_siege_play(s, true) == "win", "có cây tặng cũng thắng (%s, cửa %d)" % [s.phase, s.hp])



## Làng với mọi lối đã mở (đã thắng cả bốn đối thủ), cho các bài thử không liên quan tới khóa đường.
func _vs() -> VillageSim:
	var v := VillageSim.new()
	v.beaten.assign([true, true, true, true])
	v.jr.visit("secret")
	return v


## Về hang giữa trận thủ thành: chỉ ở bảng Tạm dừng; Đồi cỏ lúc đó không có Dế đồng mà có lối ra Gốc Đa.
func _test_siege_hold() -> void:
	print("về hang giữa trận thủ thành")
	var sg := SiegeSim.new()
	sg.open()
	sg.press("home")
	_check(not sg.events.has("home"), "đang chơi chưa có nút về hang")
	sg.press("pause")
	sg.press("home")
	_check(sg.events.has("home") and sg.phase == "pause", "bảng Tạm dừng có nút về hang, trận giữ nguyên")
	var v := _vs()
	v.siege_wait = true
	v.enter("meadow", 640.0)
	_check(v.msg == "v_siege_away", "về Đồi cỏ giữa trận thì game nhắc mọi người đã ra Gốc Đa")
	var ids: Array[String] = []
	for sp in v.spots():
		ids.append(String(sp["id"]))
	_check(ids.has("to_siege") and not ids.has("duel0"), "Đồi cỏ không còn Dế đồng, thay bằng lối ra Gốc Đa")
	v.press("hand")
	_check(v.events.has("siege") and not v.events.has("talk"), "bấm lối ra Gốc Đa thì quay lại trận")
	v.siege_wait = false
	v.enter("meadow", 640.0)
	ids.clear()
	for sp in v.spots():
		ids.append(String(sp["id"]))
	_check(ids.has("duel0") and not ids.has("to_siege"), "hết nghỉ thì Dế đồng trở lại Đồi cỏ")


func _test_story() -> void:
	print("hội thoại chen giữa các màn")
	for id in StorySim.SCENES:
		var s := StorySim.new()
		s.open(id)
		_check(s.lines().size() >= 1, "cảnh %s có thoại" % id)
		_check(ResourceLoader.exists("res://art/chase/" + s.bg()), "cảnh %s có ảnh nền" % id)
		for pair in s.lines():
			_check(Lang.has_key(String(pair[1])) and (String(pair[0]) == "" or Lang.has_key(String(pair[0]))), "cảnh %s đủ khóa lời" % id)
		# Mới vào dòng thì chạm chưa ăn; sau TAP_WAIT mới sang dòng sau; hết dòng cuối thì "done".
		s.press("next")
		_check(s.line == 0, "chạm quá sớm thì chưa sang dòng")
		var n := s.lines().size()
		for i in n:
			s.step(StorySim.TAP_WAIT + 0.05)
			s.press("next")
		_check(s.events.has("done"), "cảnh %s hết thoại thì báo done" % id)
		var k := StorySim.new()
		k.open(id)
		k.press("skip")
		_check(k.events.has("done"), "bỏ qua cảnh %s" % id)


## Lời NPC nói ngắn trên đầu, kèm nút chọn nhỏ.
func _test_market_pad() -> void:
	var r := RoadSim.new()
	r.open()
	r.press("up")
	_check(r.hop == 0.0, "Chợ Lá: nút nhảy bắt đầu cú nhảy")
	var n := 0
	while r.hop >= 0.0 and n < 200:
		r.step(0.016, {})
		n += 1
	_check(r.hop < 0.0 and n > 20 and n < 80, "Chợ Lá: cú nhảy kết thúc sau chừng nửa giây")
	var x := r.pos.x
	for i in 10:
		r.step(0.016, {"down": true, "dir": Vector2(1, 0)})
	_check(r.sit_t > 0.0 and is_equal_approx(r.pos.x, x), "Chợ Lá: giữ nút cúi thì ngồi, đứng yên")
	r.press("up")
	_check(r.hop < 0.0, "Chợ Lá: đang ngồi thì chưa nhảy")
	r.step(0.016, {})
	_check(r.sit_t < 0.0, "Chợ Lá: nhả nút cúi thì đứng dậy")
	r.press("up")
	r.step(0.016, {"dir": Vector2(1, 0)})
	_check(r.pos.x > x, "Chợ Lá: vừa nhảy vừa đi được")


func _test_chat() -> void:
	for id in ChatSim.CHATS:
		var c := ChatSim.new()
		c.open(id)
		_check(c.is_open() and Lang.has_key(String(ChatSim.CHATS[id]["say"])) and c.choices().size() >= 2, "lời %s có lời nói và từ hai lựa chọn" % id)
		for ch in c.choices():
			_check(Lang.has_key(String(ch[0])), "lựa chọn %s có lời" % ch[0])
		c.press("c0")
		_check(c.is_open() and c.choice == "", "chạm quá sớm thì chưa chọn")
		c.step(ChatSim.TAP_WAIT + 0.05)
		var last: int = c.choices().size() - 1
		var want := String(c.choices()[last][1])
		c.press("c%d" % last)
		_check(not c.is_open() and c.choice == want and c.events.has("done"), "chọn nút cuối thì báo done với kết quả (%s)" % want)
		var e := ChatSim.new()
		e.open(id)
		e.step(1.0)
		e.press("close")
		_check(e.choice == "none" and e.events.has("done"), "Esc thì thoát, không chọn gì")
		var z := ChatSim.new()
		z.open(id)
		z.step(1.0)
		z.press("c9")
		_check(z.is_open(), "nút không có thì bỏ qua")



