extends SceneTree
## Kiểm thử lõi mô phỏng. Chạy:
##   godot --headless --path godot -s tests/test_sim.gd
## Thoát với mã 1 nếu có ca sai.

const DT := 1.0 / 120.0

var _fails := 0
var _checks := 0


func _init() -> void:
	_test_physics()
	_test_obstacles()
	_test_attack()
	_test_chase_and_win()
	_test_bot_clears_every_chapter()
	_test_determinism()
	_test_lang()
	_test_save_roundtrip()
	_test_sprites()
	_test_demen_frames()
	_test_village()
	_test_home()
	_test_costs()
	_test_spots()
	_test_clips()
	_test_pasture()
	_test_title()
	_test_book()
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


## Dựng một mô phỏng trống chỉ có đúng một vật cản ngay phía trước.
func _scene(kind: int) -> RunSim:
	var s := RunSim.new(0, 1)
	s.obstacles.clear()
	s.pickups.clear()
	s._spawn_done = true
	var b := RunSim.box_of(kind)
	s.obstacles.append({"kind": kind, "x": s.scroll + 500.0, "w": b["w"], "y0": b["y0"], "y1": b["y1"], "hit": false})
	return s


func _run(s: RunSim, secs: float, jump_at := -1.0, hold_jump := true, duck := false) -> void:
	var t := 0.0
	var jumped := false
	while t < secs and s.status == RunSim.Status.PLAYING:
		var press := false
		if jump_at >= 0.0 and not jumped and t >= jump_at:
			press = true
			jumped = true
		var held := hold_jump and jumped and t - jump_at < 0.5
		s.step(DT, press, held, duck)
		t += DT


func _test_physics() -> void:
	var s := RunSim.new(0, 1)
	s.obstacles.clear()
	s._spawn_done = true
	s.step(DT, true, true, false)
	_check(s.vy > 0.0 and s.h > 0.0, "nhảy rời đất")
	var apex := 0.0
	for i in 400:
		s.step(DT, false, true, false)
		apex = maxf(apex, s.h)
	_check(apex > 120.0 and apex < 160.0, "độ cao nhảy đầy đủ ~139, thực tế %.0f" % apex)
	_check(s.h == 0.0 and s.jumps_left == 2, "đáp đất thì hồi lại hai lần nhảy")

	# Chạm ngắn vẫn đủ cao để qua tảng đá.
	var t := RunSim.new(0, 1)
	t.obstacles.clear()
	t._spawn_done = true
	t.step(DT, true, true, false)
	var peak := 0.0
	for i in 400:
		t.step(DT, false, false, false)
		peak = maxf(peak, t.h)
	_check(peak > 60.0, "nhảy ngắn vẫn cao hơn 60 (thực tế %.0f)" % peak)

	# Nhảy đôi cao hơn nhảy đơn.
	var d := RunSim.new(0, 1)
	d.obstacles.clear()
	d._spawn_done = true
	d.step(DT, true, true, false)
	var dpeak := 0.0
	for i in 400:
		d.step(DT, i == 30, true, false)
		dpeak = maxf(dpeak, d.h)
	_check(dpeak > apex + 20.0, "nhảy đôi cao hơn (đôi %.0f, đơn %.0f)" % [dpeak, apex])
	_check(d.events.size() >= 0, "events tồn tại")


func _test_obstacles() -> void:
	# Đá: đứng yên là vấp, nhảy là qua.
	var s := _scene(Chapters.Kind.ROCK)
	_run(s, 3.0)
	_check(s.hits == 1, "chạy thẳng vào đá thì vấp 1 lần (thực tế %d)" % s.hits)
	s = _scene(Chapters.Kind.ROCK)
	_run(s, 3.0, 0.69)
	_check(s.hits == 0, "nhảy qua đá không vấp (thực tế vấp %d)" % s.hits)

	# Vũng nước: phải bay.
	s = _scene(Chapters.Kind.PUDDLE)
	_run(s, 3.0)
	_check(s.hits == 1, "chạy xuống vũng thì vấp")
	s = _scene(Chapters.Kind.PUDDLE)
	_run(s, 3.0, 0.8)
	_check(s.hits == 0, "nhảy qua vũng (thực tế vấp %d)" % s.hits)

	# Mạng nhện: đứng thẳng vấp, cúi thì chui, nhảy không qua được.
	s = _scene(Chapters.Kind.WEB)
	_run(s, 3.0)
	_check(s.hits == 1, "mạng nhện chặn người đứng")
	s = _scene(Chapters.Kind.WEB)
	_run(s, 3.0, -1.0, false, true)
	_check(s.hits == 0, "cúi thì chui qua mạng nhện")
	s = _scene(Chapters.Kind.WEB)
	_run(s, 3.0, 0.7)
	_check(s.hits == 1, "nhảy không qua nổi mạng nhện")

	# Chuồn chuồn: cúi thì qua.
	s = _scene(Chapters.Kind.DRAGONFLY)
	_run(s, 3.0)
	_check(s.hits == 1, "chuồn chuồn chặn người đứng")
	s = _scene(Chapters.Kind.DRAGONFLY)
	_run(s, 3.0, -1.0, false, true)
	_check(s.hits == 0, "cúi thì qua chuồn chuồn")


func _test_chase_and_win() -> void:
	# Vấp liên tục thì thua.
	var s := RunSim.new(0, 1)
	s.obstacles.clear()
	s.pickups.clear()
	s._spawn_done = true
	for i in 3:
		var b := RunSim.box_of(Chapters.Kind.ROCK)
		s.obstacles.append({"kind": Chapters.Kind.ROCK, "x": s.scroll + 400.0 + i * 700.0, "w": b["w"], "y0": b["y0"], "y1": b["y1"], "hit": false})
	_run(s, 20.0)
	_check(s.status == RunSim.Status.LOST, "ba lần vấp liền thì Chị Cốc bắt kịp")

	# Chạy không vật cản thì đến đích.
	s = RunSim.new(0, 1)
	s.obstacles.clear()
	s.pickups.clear()
	s._spawn_done = true
	_run(s, 120.0)
	_check(s.status == RunSim.Status.WON, "không vật cản thì tới đích")
	_check(s.stars() >= 1, "qua chương thì có ít nhất 1 sao")

	# Chạy bất tận không bao giờ thắng.
	s = RunSim.new(Chapters.count() - 1, 1)
	s.obstacles.clear()
	s._spawn_done = true
	_run(s, 120.0)
	_check(s.status == RunSim.Status.PLAYING and s.distance_m() > 1000.0, "chế độ bất tận không có đích")


## Bot: nhảy hoặc cúi theo vật cản gần nhất phía trước.
func _bot(s: RunSim) -> Array:
	var x0 := s.scroll + RunSim.PLAYER_X + RunSim.HALF_W
	var spd := s.current_speed()
	for o in s.obstacles:
		var ox: float = o["x"]
		var ow: float = o["w"]
		if ox + ow < x0 - RunSim.HALF_W * 2.0:
			continue
		var dist := ox - x0
		var k: int = o["kind"]
		if k == Chapters.Kind.WEB or k == Chapters.Kind.DRAGONFLY:
			if dist < spd * 0.35:
				return [false, false, true]
			return [false, false, false]
		var take := spd * 0.2
		if k == Chapters.Kind.PUDDLE:
			take = maxf(4.0, (spd * 0.66 - ow - RunSim.HALF_W * 2.0) * 0.5)
		if dist < take and s.h <= 0.0:
			return [true, true, false]
		return [false, s.h > 0.0, false]
	return [false, false, false]


func _test_bot_clears_every_chapter() -> void:
	for idx in Chapters.count():
		var worst := 0
		for seed_value in range(1, 9):
			var s := RunSim.new(idx, seed_value)
			var t := 0.0
			var limit := 400.0 if not Chapters.is_endless(idx) else 120.0
			var held_duck := false
			while s.status == RunSim.Status.PLAYING and t < limit:
				var a := _bot(s)
				# Bot cúi cho đến khi vật cản trôi qua hẳn.
				if a[2]:
					held_duck = true
				elif held_duck:
					held_duck = _bot_still_under(s)
				s.step(DT, a[0], a[1], a[2] or held_duck)
				t += DT
			worst = maxi(worst, s.hits)
			if not Chapters.is_endless(idx):
				_check(s.status == RunSim.Status.WON, "bot qua chương %d (seed %d), thực tế %s, vấp %d" % [idx + 1, seed_value, s.status, s.hits])
			else:
				_check(s.status == RunSim.Status.PLAYING, "bot sống 120 giây ở chế độ bất tận (seed %d, vấp %d)" % [seed_value, s.hits])
		_check(worst <= 1, "bot gần như không vấp ở chương %d (tệ nhất %d)" % [idx + 1, worst])


func _bot_still_under(s: RunSim) -> bool:
	var x0 := s.scroll + RunSim.PLAYER_X
	for o in s.obstacles:
		var k: int = o["kind"]
		if k != Chapters.Kind.WEB and k != Chapters.Kind.DRAGONFLY:
			continue
		if float(o["x"]) - RunSim.HALF_W - 4.0 <= x0 and x0 <= float(o["x"]) + float(o["w"]) + RunSim.HALF_W + 4.0:
			return true
	return false


func _test_determinism() -> void:
	var a := RunSim.new(1, 42)
	var b := RunSim.new(1, 42)
	var ok := a.obstacles.size() == b.obstacles.size()
	for i in mini(a.obstacles.size(), b.obstacles.size()):
		ok = ok and a.obstacles[i]["x"] == b.obstacles[i]["x"] and a.obstacles[i]["kind"] == b.obstacles[i]["kind"]
	_check(ok, "cùng seed thì cùng màn")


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
	for i in Chapters.count():
		_check(Lang.TEXT.has("ch%d_name" % (i + 1)) and Lang.TEXT.has("ch%d_story" % (i + 1)), "chương %d có tên và truyện" % (i + 1))


func _test_save_roundtrip() -> void:
	var s := SaveData.new()
	s.persist = false
	_check(s.is_unlocked(0) and not s.is_unlocked(1), "chỉ chương 1 mở lúc đầu")
	s.stars[0] = 2
	_check(s.is_unlocked(1) and not s.is_unlocked(2), "qua chương 1 thì mở chương 2")
	_check(s.record_run(Chapters.count() - 1, 0, 500.0), "kỷ lục bất tận đầu tiên")
	_check(not s.record_run(Chapters.count() - 1, 0, 300.0), "quãng ngắn hơn không phải kỷ lục")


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


## Chạy mô phỏng, ra đòn ở các thời điểm cho trước; trả về mọi sự kiện đã xảy ra.
func _run_attack(s: RunSim, secs: float, attack_times: Array, duck := false) -> Array[String]:
	var all: Array[String] = []
	var t := 0.0
	var pending := attack_times.duplicate()
	while t < secs and s.status == RunSim.Status.PLAYING:
		var press := false
		if not pending.is_empty() and t >= float(pending[0]):
			press = true
			pending.pop_front()
		s.step(DT, false, false, duck, press)
		all.append_array(s.events)
		t += DT
	return all


func _test_attack() -> void:
	# Đá ở xa 266 px, tốc độ 300 px/s: vào tầm đánh khoảng giây 0.65.
	var s := _scene(Chapters.Kind.ROCK)
	var rock: Dictionary = s.obstacles[0]
	var ev := _run_attack(s, 3.0, [0.6])
	_check(s.hits == 0 and s.smashed == 1, "đá vỡ khi đá trúng, không vấp (vấp %d, vỡ %d)" % [s.hits, s.smashed])
	_check(ev.has("swing") and ev.has("smash"), "có sự kiện swing và smash")
	_check(rock["smashed"] and rock["hit"], "vật cản được đánh dấu đã vỡ")
	_check(s.gap > RunSim.GAP_START, "đánh vỡ được cộng khoảng cách với Chị Cốc")
	s = _scene_in_reach(Chapters.Kind.ROCK)
	s.step(DT, false, false, false, true)
	_check(s.attack_kind == "kick", "trước mặt là đá thì đá (thực tế %s)" % s.attack_kind)
	s = _scene_in_reach(Chapters.Kind.THORN)
	s.step(DT, false, false, false, true)
	_check(s.attack_kind == "kick", "trước mặt là gai thì đá")
	s = _scene(Chapters.Kind.THORN)
	_run_attack(s, 3.0, [0.6])
	_check(s.hits == 0 and s.smashed == 1, "gai vỡ khi đá trúng")

	for kind in [Chapters.Kind.DRAGONFLY, Chapters.Kind.WEB]:
		s = _scene_in_reach(kind)
		s.step(DT, false, false, false, true)
		_check(s.attack_kind == "punch", "chuồn chuồn và mạng nhện thì đấm (kiểu %d)" % kind)
		s = _scene(kind)
		_run_attack(s, 3.0, [0.6])
		_check(s.hits == 0 and s.smashed == 1, "đấm vỡ vật cản kiểu %d (vấp %d, vỡ %d)" % [kind, s.hits, s.smashed])

	# Không có gì trước mặt: đấm khi đứng, đá khi đang bay.
	s = _scene(Chapters.Kind.ROCK)
	s.step(DT, false, false, false, true)
	_check(s.attack_kind == "punch", "không có gì trước mặt, đứng thì đấm")
	s = _scene(Chapters.Kind.ROCK)
	s.step(DT, true, true, false, false)
	s.step(DT, false, true, false, true)
	_check(s.attack_kind == "kick", "không có gì trước mặt, đang bay thì đá")

	# Vũng nước không đánh vỡ được.
	s = _scene(Chapters.Kind.PUDDLE)
	_run_attack(s, 3.0, [0.6])
	_check(s.smashed == 0 and s.hits == 1, "vũng nước không đánh vỡ được, vẫn phải nhảy")

	# Đánh sớm quá thì hụt, và hụt hơi chặn đòn kế tiếp.
	s = _scene(Chapters.Kind.ROCK)
	ev = _run_attack(s, 3.0, [0.0, 0.6])
	_check(s.smashed == 0 and s.hits == 1, "đánh quá sớm thì hụt, rồi vấp đá")
	_check(ev.count("swing") == 1, "đang hụt hơi thì đòn thứ hai bị bỏ qua (số đòn %d)" % ev.count("swing"))
	# Hết hụt hơi (0.4 + 0.7 giây) thì đánh lại được.
	s = _scene(Chapters.Kind.ROCK)
	s.obstacles[0]["x"] = s.scroll + 1000.0
	ev = _run_attack(s, 3.0, [0.0, 1.2])
	_check(ev.count("swing") == 2, "hết hụt hơi thì ra đòn lại (số đòn %d)" % ev.count("swing"))

	# Không thể bấm liên tục khi đang ra đòn.
	s = _scene(Chapters.Kind.ROCK)
	s.obstacles[0]["x"] = s.scroll + 2000.0
	ev = _run_attack(s, 0.35, [0.0, 0.05, 0.1, 0.2])
	_check(ev.count("swing") == 1, "bấm dồn trong lúc ra đòn chỉ tính một đòn")

	# Đánh trúng thì nghỉ ngắn hơn đánh hụt.
	s = _scene(Chapters.Kind.ROCK)
	_run_attack(s, 1.4, [0.6])
	_check(s.attack_rest <= RunSim.ATTACK_REST_HIT + 0.001 and s.smashed == 1, "đánh trúng chỉ nghỉ ngắn")


## Mô phỏng một vật cản đã chạy gần tới, vừa vào tầm đánh (chưa ra đòn).
func _scene_in_reach(kind: int) -> RunSim:
	var s := _scene(kind)
	_run_attack(s, 0.6, [])
	return s


## Đi bộ n giây với các nút giữ cho trước.
func _walk(v: VillageSim, secs: float, held: Dictionary) -> void:
	var el := 0.0
	while el < secs:
		v.step(DT, held)
		el += DT


func _test_village() -> void:
	var v := VillageSim.new()
	var cfg: Dictionary = v.cfg
	_check(v.room == "home" and v.mode == "", "làng bắt đầu ở Hang của tôi")
	_check(cfg["rooms"].size() == 13, "mười ba phòng: tám trong hang, ba hang trống, hai ngoài hang")
	for id in cfg["rooms"]:
		var rm: Dictionary = cfg["rooms"][id]
		for side in ["left", "right"]:
			_check(String(rm[side]) == "" or cfg["rooms"].has(rm[side]), "%s: lối %s dẫn tới phòng có thật" % [id, side])
		_check(Lang.has_key("room_%s" % id), "%s có tên phòng" % id)
	# Trong hang không có đối thủ; bốn đối thủ đều đứng ngoài hang.
	var met := {}
	for id in cfg["rooms"]:
		for sp in (cfg["rooms"][id] as Dictionary).get("spots", []):
			if String(sp["id"]).begins_with("duel"):
				met[sp["id"]] = id
	_check(met.size() == 4 and met.values().all(func(n: String) -> bool: return n in ["meadow", "banyan"]), "bốn đối thủ gặp ngoài hang (%s)" % str(met))
	_check(met.size() == 4, "bốn đối thủ")
	# Lối giả ở Đồi cỏ: hang trống ba đoạn, đi hoài mới tới lối lên Gốc Đa; hang thật có lối lên ở cuối.
	var vv := VillageSim.new()
	vv.enter("meadow")
	vv.x = vv.spot_x("hole")
	vv.press("hand")
	_check(vv.room == "tunnel1" and vv.events.has("room"), "lối giả ở Đồi cỏ dẫn vào hang trống")
	vv.x = vv.spot_x("out")
	vv.press("hand")
	_check(vv.room == "meadow", "hang trống có lối quay ra Đồi cỏ")
	vv.enter("tunnel1", 350.0)
	var steps := 0
	while vv.room != "tunnel3" and steps < 4000:
		vv.step(1.0 / 60.0, {"right": true})
		steps += 1
	_check(vv.room == "tunnel3" and steps > 400, "hang trống phải đi hoài mới hết (%d bước)" % steps)
	vv.x = vv.spot_x("surface")
	vv.press("hand")
	_check(vv.room == "banyan" and vv.events.has("room"), "cuối hang trống lên Gốc Đa")
	for from in ["study", "tea"]:
		vv.enter(from)
		vv.x = vv.spot_x("surface")
		vv.press("hand")
		_check(vv.room == "banyan", "%s: lối lên Gốc Đa" % from)
	vv.enter("banyan")
	vv.x = vv.spot_x("den")
	vv.press("hand")
	_check(vv.room == "tea", "hang nhỏ ở Gốc Đa dẫn xuống Phòng trà")
	# Đi từ Hang của tôi sang phải qua hết các phòng trong hang tới phòng đọc, cuối là vách.
	var path: Array[String] = ["home"]
	while String(cfg["rooms"][path[-1]]["right"]) != "" and path.size() < 12:
		path.append(String(cfg["rooms"][path[-1]]["right"]))
	_check(path == ["home", "music", "workshop", "tea", "bedroom", "study"], "chuỗi phòng trong hang (%s)" % str(path))
	v.enter("study", 1200.0)
	_walk(v, 0.5, {"right": true})
	_check(v.room == "study" and v.x <= 1242.0, "tới vách thì dừng")
	v.enter("study", 640.0)
	v.press("hand")
	_check(v.mode == "badges", "phòng đọc: xem huy hiệu")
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
	v = VillageSim.new()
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
	_check(Progress.capacity(5) == 15, "cấp 5 chứa 15")
	_check(absf(Progress.fraction(135) - 0.5) < 0.001, "135 XP là nửa đường từ cấp 3 (90) tới cấp 4 (180)")

	var h := HomeSim.new()
	_check(h.level() == 1 and h.cap() == 11, "mới vào: cấp 1, kho chứa 11")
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

	# Lên cấp phát sự kiện level; thưởng sau lượt chạy cộng sương và XP.
	h = HomeSim.new()
	h.xp = 29
	h.reward_run(0, 0)
	h.step(DT)
	h.reward_run(0, 1)
	_check(h.level() == 2 and h.xp == 39, "thưởng chạy: 1 sao = 10 XP, qua mốc 30 là cấp 2")
	h.dew = 0
	h.reward_run(5, 0)
	_check(h.dew == 5, "sương nhặt khi chạy vào kho")
	h.dew = 0
	var cap_before := h.cap()
	h.reward_run(99, 0)
	_check(h.dew == cap_before, "kho sương không vượt sức chứa (có %d, chứa %d)" % [h.dew, cap_before])

	# Cỏ, sương lấy ở Bãi Cỏ Sương (đường mòn giữa Đồi cỏ và Gốc Đa), không còn hái ở làng.
	var v := VillageSim.new()
	for sp in v.spots():
		_check(not String(sp["id"]) in ["grass", "dew", "pasture", "road"], "trong hang không có chỗ hái cỏ, hứng sương, cửa màn riêng")
	var ex := v.spot_x("exit")
	v.x = ex
	v.press("hand")
	_check(v.room == "meadow" and v.events.has("room"), "đứng ở cửa ra bấm E thì ra đồi cỏ")
	_check(v.spot_near() == "", "vừa ra đồi cỏ không đứng sẵn chỗ nào")
	_check(v.spot_x("grass") < -9000.0 and v.spot_x("dew") < -9000.0, "đồi cỏ không còn bụi cỏ, lá sương")
	# Màn 2,5D là điểm đến riêng: vào qua cửa (chỗ bấm), không còn đường mòn xuyên qua; mép phòng là vách.
	_check(String(v.cfg["rooms"]["meadow"]["right"]) == "" and String(v.cfg["rooms"]["banyan"]["left"]) == "" and String(v.cfg["rooms"]["banyan"]["right"]) == "", "mép Đồi cỏ, Gốc Đa là vách, không nối thẳng sang màn 2,5D")
	_check(v.spot_x("pasture") > 0.0, "Đồi cỏ có cửa Bãi Cỏ Sương")
	v.x = v.spot_x("pasture")
	v.events.clear()
	v.press("hand")
	_check(v.events.has("pasture") and v.room == "meadow", "đứng ở cửa Bãi Cỏ Sương bấm tay thì sang bãi")
	v.enter("meadow", 1200.0)
	v.events.clear()
	for i in 120:
		v.step(1.0 / 60.0, {"right": true})
	_check(v.room == "meadow" and v.x <= 1242.0 and not v.events.has("pasture"), "đi sát mép phải Đồi cỏ thì dừng, không tự sang bãi")
	v.enter("banyan", 100.0)
	for i in 120:
		v.step(1.0 / 60.0, {"left": true})
	_check(v.room == "banyan" and v.x >= 38.0, "mép trái Gốc Đa là vách")
	var back_p: Array = VillageSim.RETURN_AT["pasture"]
	v.enter(String(back_p[0]), float(back_p[1]))
	_check(v.room == "meadow" and v.spot_near() == "" and absf(v.x - v.spot_x("pasture")) > 120.0 and absf(v.x - v.spot_x("pasture")) < 200.0, "về từ bãi thì đứng cạnh cửa Bãi Cỏ Sương, ngoài tầm với")
	v.enter("meadow")
	v.x = v.spot_x("cave")
	v.press("hand")
	_check(v.room == "home", "đứng ở cửa hang bấm E thì vào lại hang")
	v.enter("banyan")
	v.x = v.spot_x("adventure")
	v.press("hand")
	_check(v.events.has("adventure"), "biển chỉ đường ở Gốc Đa: đi phiêu lưu")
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
	_check(not t.open and t.slide == 0.0, "mới vào: trang nhật ký chưa mở")
	t.press("play")
	_check(t.open and t.events.is_empty(), "chạm lần đầu chỉ mở trang, không vào game")
	t.step(0.1)
	t.press("play")
	_check(not t.ready() and t.events.is_empty(), "trang đang trượt thì chưa nhận chạm mục")
	t.step(TitleSim.SLIDE_TIME)
	_check(t.ready() and is_equal_approx(t.eased(), 1.0), "trượt xong thì sẵn sàng")
	t.press("diary")
	_check(t.page == "diary", "mở trang Nhật ký")
	t.press("back")
	t.press("settings")
	_check(t.page == "settings", "mở trang Cài đặt")
	t.press("sound")
	t.press("lang")
	_check(t.events == ["sound", "lang"], "bật tắt âm thanh, đổi ngôn ngữ báo cho main")
	t.events.clear()
	t.press("back")
	t.press("policy")
	_check(t.page == "policy", "mở trang Chính sách")
	t.press("studio")
	_check(t.events == ["studio"], "mở trang web studio")
	t.events.clear()
	t.press("policy_web")
	_check(t.events == ["policy_web"], "mở trang chính sách đầy đủ")
	_check(TitleView.POLICY_URL.begins_with("https://orizirostudio.com/chinhsachriengtu/"), "địa chỉ chính sách riêng tư")
	t.events.clear()
	t.press("back")
	t.press("play")
	_check(t.events == ["play"] and t.page == "menu", "Tiếp tục báo 'play'")
	var u := TitleSim.new()
	u.step(TitleSim.OPEN_AFTER + 0.05)
	_check(u.open, "tự mở trang sau một lúc")
	for id in ["t_start", "t_continue", "t_diary", "t_diary_title", "t_settings", "t_back", "t_tap", "t_policy", "t_policy_title", "t_policy_1", "t_policy_2", "t_policy_3", "t_policy_full", "t_studio"]:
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


## Sổ Nhật ký ở làng: bốn tab (bản đồ, túi, huy hiệu, cài đặt), trượt vào, chuyển tab, nhớ tab, chữ đủ dấu.
func _test_book() -> void:
	var v := VillageSim.new()
	_check(not v.book_open() and v.book_t == 0.0, "sổ chưa mở lúc đầu")
	v.press("map")
	_check(v.mode == "map" and v.book_open() and not v.book_ready(), "bấm bản đồ thì sổ mở ở tab Bản đồ, chưa trượt xong")
	v.step(0.1, {})
	_check(not v.book_ready() and v.book_eased() > 0.0 and v.book_eased() < 1.0, "sổ đang trượt vào")
	v.step(VillageSim.BOOK_TIME, {})
	_check(v.book_ready() and is_equal_approx(v.book_eased(), 1.0), "trượt xong thì nhận chạm")
	v.press("bag")
	_check(v.mode == "bag" and v.last_tab == "bag" and v.book_ready(), "bấm tab Túi thì đổi tab, sổ không trượt lại")
	v.press("badges")
	_check(v.mode == "badges" and v.last_tab == "badges", "bấm tab Huy hiệu")
	v.press("settings")
	_check(v.mode == "pause" and v.last_tab == "badges", "tab Cài đặt không làm mất tab đã nhớ")
	v.press("settings")
	_check(v.mode == "pause", "bấm lại tab đang mở thì giữ nguyên")
	v.press("check")
	_check(v.mode == "" and not v.book_open(), "Tiếp tục thì gập sổ")
	v.step(0.1, {})
	_check(v.book_t == 0.0, "đóng sổ thì về 0")
	v.press("book")
	_check(v.mode == "badges", "nút Nhật ký mở lại tab đã xem gần nhất")
	v.press("badges")
	_check(v.mode == "", "bấm đúng phím của tab đang mở thì đóng (H)")
	v.press("pause")
	_check(v.mode == "pause" and v.last_tab == "badges", "nút tạm nghỉ mở sổ ở tab Cài đặt")
	v.press("pause")
	_check(v.mode == "", "bấm tạm nghỉ lần nữa thì đóng")
	v.press("map")
	var seen := []
	for i in 4:
		v.flip_tab(1)
		seen.append(v.mode)
	_check(seen == ["bag", "badges", "pause", "map"], "lật tab theo vòng: %s" % str(seen))
	v.flip_tab(-1)
	_check(v.mode == "pause", "lật lùi từ Bản đồ về Cài đặt")
	var w := VillageSim.new()
	w.mode = "win"
	w.flip_tab(1)
	_check(w.mode == "win" and not w.book_open(), "bảng mở rương không phải một tab của sổ")
	w.step(0.5, {})
	_check(w.book_t == 0.0, "bảng mở rương không chạy hoạt ảnh sổ")
	# Chọn phòng trên bản đồ trong sổ: đi tới phòng và đóng sổ.
	var m := VillageSim.new()
	m.press("map")
	m.press("go-banyan")
	_check(m.room == "banyan" and m.mode == "", "chọn Gốc Đa trên bản đồ thì đến đó")
	# Chữ trên sổ dùng Patrick Hand và Bangers: đủ dấu.
	var miss := ""
	var keys: Array = ["b_map", "v_bag", "h_badges", "t_settings", "h_badge_hint", "v_pick", "v_adventure", "v_items", "v_bag_done", "v_bag_todo", "v_sound_on", "v_sound_off", "h_home", "resume", "h_pasture", "t_diary"]
	for k in Lang.TEXT:
		if String(k).begins_with("room_") or String(k).begins_with("item_") or String(k).begins_with("ch") and String(k).ends_with("_name"):
			keys.append(k)
	for fp in ["PatrickHand-Regular", "Bangers-Regular"]:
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
	_check(ChaseSim.FIELD_SPEED / (VillageView.STEP_FRAC * 160.0) < 2.6, "cánh đồng: dưới 2,6 bước mỗi giây")
	_check(VillageView.walk_cell(0.0) == 0 and VillageView.walk_cell(0.4) == 1 and VillageView.walk_cell(0.7) == 2 and VillageView.walk_cell(1.0) == 0 and VillageView.walk_cell(-0.1) == 2, "walk_cell: ba ô lặp theo bước")
	var wv := VillageSim.new()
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
	var v := VillageSim.new()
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
	_check(count == 16, "có 16 chỗ tương tác (%d)" % count)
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
	_check(String((rooms["tea"] as Dictionary)["item"]) == "dew" and String((rooms["meadow"] as Dictionary)["item"]) == "", "giọt sương nhặt nằm ở Phòng trà")
	# Chỉ có một rương thật (ở Hầm đèn), phòng khác không bày rương giả.
	var chests := 0
	for id in rooms:
		if String((rooms[id] as Dictionary).get("item", "")) == "chest":
			chests += 1
	_check(chests == 1, "chỉ một rương thật")
	for room in VillageView.DECOR:
		for it in VillageView.DECOR[room]:
			_check(String(it[0]) != "chest", "%s: không bày rương giả" % room)


## Đấu, chạy chương và đi Chợ Lá tiêu hao cỏ, sương; thiếu thì không đi, phải về hang nạp.
func _test_costs() -> void:
	# Bảng chi phí: tăng dần theo đối thủ và chương, luôn vừa kho đầy ở cấp 1.
	var cap1 := Progress.capacity(1)
	for i in 4:
		var c := HomeSim.duel_cost(i)
		_check(int(c[0]) >= 1 and int(c[1]) >= 1 and int(c[0]) <= cap1 and int(c[1]) <= cap1, "chi phí đấu đối thủ %d nằm trong sức chứa kho (%s)" % [i, str(c)])
		if i > 0:
			_check(int(c[0]) > int(HomeSim.duel_cost(i - 1)[0]) and int(c[1]) > int(HomeSim.duel_cost(i - 1)[1]), "đối thủ %d tốn nhiều hơn đối thủ trước" % i)
		_check(int(c[0]) < int(DuelSim.loot(i)[0]) and int(c[1]) < int(DuelSim.loot(i)[1]), "thắng đối thủ %d vẫn lời hơn chi phí vào trận" % i)
	for ch in Chapters.count():
		var c := HomeSim.run_cost(ch)
		_check(int(c[0]) >= 1 and int(c[1]) >= 1 and int(c[0]) <= cap1 and int(c[1]) <= cap1, "chi phí chạy chương %d nằm trong sức chứa kho (%s)" % [ch + 1, str(c)])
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

	# Gốc Đa: thiếu thì không sang Chợ Lá, đủ thì trả phí đúng một lần.
	var v := VillageSim.new()
	v.enter("banyan", VillageSim.RETURN_AT["road"][1])
	v.x = v.spot_x("road")
	v.home.grass = 1
	v.home.dew = 1
	var went := false
	v.events.clear()
	v.press("hand")
	went = went or v.events.has("road")
	_check(not went and v.room == "banyan" and v.msg == "v_lack_road" and v.home.grass == 1 and v.home.dew == 1, "thiếu hành trang thì ở lại Gốc Đa, kho giữ nguyên")
	v.home.grass = 6
	v.home.dew = 3
	went = false
	v.events.clear()
	v.press("hand")
	went = went or v.events.has("road")
	_check(went and v.home.grass == 6 - int(HomeSim.ROAD_COST[0]) and v.home.dew == 3 - int(HomeSim.ROAD_COST[1]), "đủ hành trang thì sang Chợ Lá và trả phí (cỏ %d, sương %d)" % [v.home.grass, v.home.dew])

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

	# Gặp đối thủ ngoài hang thì vào võ đài với đúng đối thủ đó.
	var v := VillageSim.new()
	v.enter("banyan", 740.0)
	v.press("hand")
	_check(v.events.has("duel") and v.rival == 3, "đứng trước Xén tóc bấm E thì thách đấu")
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
	_road_go(r, Vector2(1400, RoadSim.MARKET_Y))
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

	# Gốc Đa: bấm tay ở cửa Chợ Lá thì sang Chợ Lá; mép phải là vách.
	var v := VillageSim.new()
	v.enter("banyan", 1200.0)
	v.home.grass = 10
	v.home.dew = 10
	var seen := false
	for i in 60:
		v.step(1.0 / 60.0, {"right": true})
		seen = seen or v.events.has("road")
	_check(not seen and v.x <= 1242.0, "đi sát mép phải Gốc Đa thì dừng, không tự sang Chợ Lá")
	v.x = v.spot_x("road")
	v.events.clear()
	v.press("hand")
	seen = v.events.has("road")
	_check(seen and v.room == "banyan", "bấm tay ở cửa Chợ Lá thì sang Chợ Lá")
	v.enter("banyan")
	v.x = v.spot_x("adventure")
	v.press("hand")
	_check(v.events.has("adventure"), "biển đi phiêu lưu ở Gốc Đa vẫn dùng được")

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
	_check(w.mode == "market" and not w.walking, "mở màn thì đứng chờ người chơi")
	_road_go(w, Vector2(1400, RoadSim.MARKET_Y))
	_check(w.mode == "road" and w.pos == RoadSim.SLOPE_START, "đi hết chợ thì tới dốc")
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
	for n in ["hill.webp", "cave.webp", "field.webp", "up.png", "down.png", "dangle.png", "burr.png", "wasp.png", "platform.png"]:
		_check(ResourceLoader.exists("res://art/chase/" + n), "có ảnh đoạn đuổi bắt %s" % n)

	var s := ChaseSim.new()
	s.open()
	_check(s.mode == "brief", "mở màn ở bảng hướng dẫn")
	s.press("jump")
	_check(s.ground, "ở bảng hướng dẫn thì chưa nhảy")
	s.press("run")
	var seen := _chase_run(s)
	_check(s.miss == 0 and s.mode == "sunrise" and seen.has("won"), "né hết 16 vật cản thì tới đích (%s, vấp %d, %d)" % [s.mode, s.miss, int(s.d)])
	for i in 110:
		s.step(1.0 / 60.0, {})
	_check(s.mode == "chapter", "rồi sang chương II")
	s.press("again")
	_check(s.mode == "brief" and s.d == 0.0 and s.miss == 0, "chơi lại từ đầu")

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
	r.press("onward")
	_check(not r.events.has("onward"), "chưa mở đường thì chưa sang đoạn đuổi bắt")
	r.passed = true
	r.open()
	r.press("onward")
	_check(r.events.has("onward"), "đã mở đường thì sang thẳng được")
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
	c.press("walk")
	_check(c.mode == "brief", "chưa qua màn chương thì chưa đi cánh đồng")
	c.mode = "chapter"
	c.press("walk")
	_check(c.mode == "field" and c.x == ChaseSim.FIELD_START and c.playing(), "từ màn chương đi ra cánh đồng")
	c.press("jump")
	_check(c.ground, "trên cánh đồng chỉ đi, không nhảy")
	c.press("siege")
	_check(not c.events.has("siege"), "trên cánh đồng không có nút vào trận")
	for i in 60:
		c.step(1.0 / 60.0, {"left": true})
	_check(c.x > ChaseSim.FIELD_START + 200.0 and c.face == 1 and c.moving, "Dế Mèn tự đi tới, không cần bấm (%d)" % int(c.x))
	var secs := 1.0
	var arrivals := 0
	var sieges := 0
	var arrived_at := 0.0
	var siege_at := 0.0
	while secs < 30.0:
		c.step(1.0 / 60.0, {})
		if c.events.has("arrive"):
			arrivals += 1
			arrived_at = secs
		if c.events.has("siege"):
			sieges += 1
			siege_at = secs
		secs += 1.0 / 60.0
	_check(c.arrived() and arrivals == 1, "đi tới cuối đường, báo tới nơi một lần (%d)" % arrivals)
	_check(sieges == 1 and siege_at - arrived_at >= ChaseSim.FIELD_LEAVE - 0.05, "tối dần xong thì tự vào trận, đúng một lần (%d)" % sieges)
	c.open()
	c.events.clear()
	c.press("siege")
	_check(c.events.has("siege"), "màn mở đầu có lối đi tắt vào trận cuối")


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
	_check(ProjectSettings.get_setting("application/boot_splash/image") == "res://art/ui/loading.png", "nền tải game là tranh Lúa Vàng cũ")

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
	e.press("skip")
	_check(e.step == "party", "cảnh bí mật không có nút bỏ qua")
	var seen: Array[String] = []
	var said: Array[String] = []
	for i in 2000:
		e.events.clear()
		e.advance(0.02)
		said.append_array(e.events)
		if not seen.has(e.step):
			seen.append(e.step)
	_check(e.step == "plea" and said.has("rumble") and said.has("plea"), "đất rung, chú mối lên tiếng rồi đứng chờ (%s)" % e.step)
	e.press("next")
	for i in 700:
		e.events.clear()
		e.advance(0.02)
		said.append_array(e.events)
	_check(e.step == "soon" and said.has("title"), "lộ thành phố, hiện tên phần II rồi dừng (%s)" % e.step)
	e.press("next")
	_check(e.step == "soon", "màn cuối chạm không đi đâu")
	e.press("again")
	_check(e.step == "party", "xem lại cảnh bí mật")
	e.open()
	for i in 1500:
		e.advance(0.02)
	_check(e.step == "plea", "không chạm gì thì chữ cuối game tự qua, dừng ở lời cầu cứu (%s)" % e.step)
	for i in 8:
		e.advance(1.0)
		e.press("next")
	e.events.clear()
	e.press("leave")
	_check(e.events.has("leave"), "màn cuối thì về Gốc Đa được")

	var c := ChaseSim.new()
	c.open()
	c.press("ending")
	_check(not c.events.has("ending"), "chưa giữ được Gốc Đa thì chưa xem lại được đoạn kết")
	c.replay = true
	c.press("ending")
	_check(c.events.has("ending"), "giữ được rồi thì xem lại được từ màn hướng dẫn")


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

