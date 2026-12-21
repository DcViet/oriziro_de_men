class_name RoadView
## Vẽ màn "Lối về Chợ Lá" (hệ 1280 x 720), chuyển từ mã vẽ trong kit của họa sĩ (arena.js):
## chợ, dốc dương xỉ, bẫy tơ, đối thoại, trận đánh nhện và các bảng. Nút, chiêu và hiệu ứng dùng
## chung với võ đài (DuelView).
##
## `hits` nhận {id, rect} cho nút chữ và {id, circle, r} cho nút tròn; nút nằm sau đè nút nằm trước.

const W := 1280.0
const H := 720.0
## Bước đi của Dế Mèn ở Chợ Lá mỗi giây (đi theo hướng bất kỳ nên tính theo giờ, không theo quãng đường).
const ROAD_STEPS := 2.6
const PEOPLE := ["moth", "bee", "ant", "lady"]
const BOX := Color("102630f7")
const NAME_BOX := Color("83362c")

static var _cache := {}


static func tex(file: String) -> Texture2D:
	if not _cache.has(file):
		_cache[file] = load("res://art/road/" + file)
	return _cache[file]


static func draw(ci: CanvasItem, font: Font, r: RoadSim, held: Dictionary, hits: Array, xform: Transform2D) -> void:
	DuelView.begin(xform)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	ci.draw_texture_rect(tex("market.webp" if r.mode == "market" or r.mode == "ask" else "road.webp"), Rect2(0, 0, W, H), false)
	match r.mode:
		"market", "ask":
			_market(ci, font, r, held, hits)
		"road", "trap", "rush":
			_slope(ci, font, r, held, hits)
		_:
			_stage(ci, font, r, held, hits)


# ---------------------------------------------------------------- đoạn đi

static func _heading(ci: CanvasItem, font: Font, label: String) -> void:
	DuelView._rect(ci, 221, 53, 383, 65, 30)
	DuelView._text(ci, font, label, 221, 53, 25, DuelView.GOLD)


static func _back(ci: CanvasItem, font: Font, hits: Array) -> void:
	DuelView._btn(ci, font, hits, "leave", Lang.t("road_back_field"), 1140, 52, 220)


static func _anywhere(hits: Array, id: String) -> void:
	hits.append({"id": id, "rect": Rect2(0, 0, W, H)})


## Biển chỉ lối ra, nhấp nhô.
static func _exit_sign(ci: CanvasItem, font: Font, r: RoadSim, key: String, at: Vector2) -> void:
	VillageView._tag(ci, font, Lang.t(key) + "  ›", at + Vector2(0, 4.0 * sin(r.elapsed * 4.5)))


## Cần điều khiển (ở chợ là hai mũi tên của bộ nút, vì chỉ đi ngang); khi có thứ để bấm thì thêm
## nút bàn tay và dòng gợi ý.
static func _walk_controls(ci: CanvasItem, font: Font, r: RoadSim, held: Dictionary, hits: Array) -> void:
	if r.mode == "market":
		ChaseView._walk_buttons(ci, held, hits)
		PadView.button(ci, hits, held, "down")
		PadView.button(ci, hits, held, "up")
		return
	DuelView._stick(ci, held, hits)
	if r.mode != "trap" and r.mode != "free":
		return
	var what := r.target()
	PadView.hand(ci, hits, held, "use", what != "")
	if what != "":
		var hint := Lang.t("road_use_report" if what == "report" else "road_use_knot")
		DuelView._rect(ci, 640, 662, 420, 46, 22)
		DuelView._text(ci, font, hint, 640, 662, 20)


## Nút bàn tay và khung gợi ý như ở Đồi cỏ khi đứng cạnh người để trò chuyện: gần thì nút sáng viền vàng và hiện khung (chạm khung cũng như bấm nút), xa thì nút mờ.
static func talk_prompt(ci: CanvasItem, font: Font, hits: Array, held: Dictionary, near: bool, hint: String) -> void:
	PadView.hand(ci, hits, held, "talk", near)
	if not near:
		return
	var box := Rect2(398, 520, 400, 190)
	VillageView.speech(ci, font, box, hint)
	hits.append({"id": "talk", "rect": Rect2(box.position.x, box.end.y - 160.0, box.size.x, 160.0)})


## Dòng thông báo ngắn (chưa đủ gần).
static func _toast(ci: CanvasItem, font: Font, r: RoadSim) -> void:
	if r.msg_until > r.t:
		DuelView._rect(ci, 640, 600, 420, 42)
		DuelView._text(ci, font, Lang.t(r.msg), 640, 600, 19)


## Vẽ theo chiều sâu đoàn khách và Dế Mèn: ai đứng thấp hơn thì vẽ sau.
static func _walkers(ci: CanvasItem, r: RoadSim, spots: Array, size: float) -> void:
	var order := [0, 1, 2, 3]
	order.sort_custom(func(a: int, b: int) -> bool: return (spots[a] as Vector2).y < (spots[b] as Vector2).y)
	var hero_drawn := false
	for i in order:
		if not hero_drawn and (spots[i] as Vector2).y >= r.pos.y:
			_hero(ci, r)
			hero_drawn = true
		_traveler(ci, r, i, spots[i], size)
	if not hero_drawn:
		_hero(ci, r)


static func _market(ci: CanvasItem, font: Font, r: RoadSim, held: Dictionary, hits: Array) -> void:
	_walkers(ci, r, [Vector2(311, 490), Vector2(565, 490), Vector2(915, 490), Vector2(1165, 490)], 121.0 * VillageView.HERO_W / 184.0)
	# Mép trái chợ dẫn về Cánh đồng.
	var probe := Kit.sign(ci, VillageView.PEN, "left", Lang.t("room_field"), Vector2(-9999, -9999), 56.0, false, 26)
	Kit.sign(ci, VillageView.PEN, "left", Lang.t("room_field"), Vector2(6.0 + probe.size.x * 0.5, 290.0), 56.0, false, 26)
	# Mép phải chợ dẫn thẳng sang đoạn đuổi bắt (đường về Gốc Đa), không bắt buộc phải qua dốc nhện.
	var nudge := 5.0 * (0.5 + 0.5 * sin(r.elapsed * 4.5))
	var probe_r := Kit.sign(ci, VillageView.PEN, "right", Lang.t("room_banyan"), Vector2(-9999, -9999), 56.0, false, 26)
	var sr := Kit.sign(ci, VillageView.PEN, "right", Lang.t("room_banyan"), Vector2(W - 6.0 + nudge - probe_r.size.x * 0.5, 290.0), 56.0, false, 26)
	hits.append({"id": "onward", "rect": sr.grow_individual(4, 8, 4, 8)})
	if r.asked:
		# Chị Phấn đã nhờ thì mở cổng dốc nhện, đặt ngay trên đầu chị: chạm là vào.
		var gate := Kit.sign(ci, VillageView.PEN, "wood", Lang.t("road_slope"), Vector2(1000.0, 290.0 + nudge * 0.4), 56.0, false, 26)
		hits.append({"id": "enter", "rect": gate.grow_individual(4, 8, 4, 8)})
	else:
		# Chạm vào chị Phấn để trò chuyện.
		hits.append({"id": "talk", "rect": Rect2(1075, 360, 180, 165)})
		RoadView.talk_prompt(ci, font, hits, held, r.pos.x >= RoadSim.ASK_AT, Lang.t("road_talk_hint"))
	if not r.asked:
		# Chị Phấn đang chờ nhờ việc: dấu chấm than nhấp nhô trên đầu chị.
		var bob := 6.0 * sin(r.elapsed * 4.5)
		DuelView._ellipse(ci, 1165, 345 + bob, 22, 22, Color("ffda46"), Color("5a3a12"), 3.0)
		DuelView._text(ci, font, "!", 1165, 345 + bob, 28, Color("4a2a08"))
	_heading(ci, font, Lang.t("road_h1"))
	DuelView._rect(ci, 640, 53, 440, 49, 21)
	DuelView._text(ci, font, Lang.t("road_task"), 640, 53, 19)
	_back(ci, font, hits)
	_walk_controls(ci, font, r, held, hits)


static func _slope(ci: CanvasItem, font: Font, r: RoadSim, held: Dictionary, hits: Array) -> void:
	if r.mode == "rush":
		# Nhện từ bốn phía nhảy bổ vào.
		_walkers(ci, r, RoadSim.WAIT_SPOTS, 96.0)
		var a := minf(1.0, r.timer / 0.85)
		var leaps := [[Vector2(25, 228), Vector2(595, 342)], [Vector2(1300, 520), Vector2(736, 460)], [Vector2(1070, 130), Vector2(924, 383)], [Vector2(1210, 60), Vector2(812, 287)]]
		for i in 4:
			var from: Vector2 = leaps[i][0]
			var to: Vector2 = leaps[i][1]
			var p := from.lerp(to, a) + Vector2(0, -78.0 * sin(PI * a))
			_enemy(ci, r, {"pos": p, "boss": i == 3, "zone": {"age": a}, "hurt": 0.0, "hp": 1, "max": 1})
		_heading(ci, font, Lang.t("road_h2"))
		return
	_web(ci, RoadSim.WEB_AT, 174.0, 0.51, 0.36 + r.knots.size() * 0.21)
	var what := r.target()
	for i in r.knots:
		var k: Vector2 = RoadSim.KNOTS[i]
		var rad := 24.0 + 3.0 * sin(r.elapsed * 5.0)
		if what == "knot%d" % i:
			DuelView._ellipse(ci, k.x, k.y, rad + 9.0, rad + 9.0, Color("4aebca33"), DuelView.MINT, 4.0)
		DuelView._ellipse(ci, k.x, k.y, rad, rad, Color("9b3b22"), DuelView.IVORY, 3.0)
		DuelView._text(ci, font, str(i + 1), k.x, k.y, 22)
		if r.mode == "trap":
			hits.append({"id": "knot%d" % i, "circle": k, "r": 55.0})
	_walkers(ci, r, RoadSim.WAIT_SPOTS, 96.0)
	_heading(ci, font, Lang.t("road_h2"))
	DuelView._rect(ci, 640, 122, 780, 52, 22)
	DuelView._text(ci, font, Lang.t("road_warn") if r.mode == "road" else Lang.tf("road_untie", [3 - r.knots.size()]), 640, 122, 20)
	_back(ci, font, hits)
	_walk_controls(ci, font, r, held, hits)
	_toast(ci, font, r)


# ---------------------------------------------------------------- đối thoại và trận đánh

static func _stage(ci: CanvasItem, font: Font, r: RoadSim, held: Dictionary, hits: Array) -> void:
	# Sau trận: nhện đã chạy, đoàn khách ở lại cho tới khi được dẫn đi.
	var freed := r.mode in ["free", "cross", "won"] or (r.mode == "talk" and r.page >= 6)
	if r.mode == "talk" and not freed:
		_enemy(ci, r, {"pos": Vector2(812, 287), "boss": true, "zone": {}, "hurt": 0.0, "hp": 1, "max": 1})
		for i in 4:
			_traveler(ci, r, i, Vector2(157.0 + i * 75.0, 413.0 - i * 28.0), 92.0)
	var fighting := r.mode in ["live", "pause", "lost"]
	for u in r.enemies:
		if freed:
			break
		var z: Dictionary = u["zone"]
		if not z.is_empty():
			var c: Vector2 = z["pos"]
			var zr: float = z["r"]
			DuelView._ellipse(ci, c.x, c.y, zr, zr / 1.45, Color("b917274d"), Color("c33123"), 3.0)
			var fill := zr * float(z["age"])
			if fill > 1.0:
				DuelView._ellipse(ci, c.x, c.y, fill, fill / 1.45, Color("ff381444"))
	if r.action >= 0 and fighting:
		var reach: float = DuelSim.SKILLS[r.action]["range"]
		DuelView._ellipse(ci, r.pos.x, r.pos.y, reach, reach / 1.45, Color("2beed014"), Color("21887388"))
	if freed:
		_walkers(ci, r, r.followers, 112.0)
	else:
		# Vẽ theo chiều sâu: ai đứng thấp hơn thì vẽ sau.
		var order: Array = r.enemies.duplicate()
		order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a["pos"] as Vector2).y < (b["pos"] as Vector2).y)
		var hero_drawn := false
		for u in order:
			if not hero_drawn and (u["pos"] as Vector2).y >= r.pos.y:
				_hero(ci, r)
				hero_drawn = true
			_enemy(ci, r, u)
		if not hero_drawn:
			_hero(ci, r)
	for f in r.fx:
		var age: float = r.t - float(f["t"])
		var at: Vector2 = f["pos"]
		if age < 0.12:
			DuelView._burst(ci, at, 42.0, Color("fffbab"))
		var col := DuelView.GOLD if bool(f["foe"]) else DuelView.RED
		DuelView._rect(ci, at.x, at.y - age * 85.0, 52, 30, 14, DuelView.NAVY, col)
		DuelView._text(ci, font, "-%d" % int(f["n"]), at.x, at.y - age * 85.0, 20, col)
	match r.mode:
		"talk":
			_talk(ci, font, r, hits)
		"live":
			_hud(ci, font, r, held, hits)
		"free", "cross":
			if r.mode == "free":
				var lady: Vector2 = r.followers[3]
				VillageView._tag(ci, font, "!", lady + Vector2(0, -148.0 + 4.0 * sin(r.elapsed * 5.0)))
			else:
				_exit_sign(ci, font, r, "road_exit_slope", Vector2(1120, 190))
			DuelView._rect(ci, 640, 53, 640, 52, 22)
			DuelView._text(ci, font, Lang.t("road_goal_report" if r.mode == "free" else "road_goal_lead"), 640, 53, 20)
			_back(ci, font, hits)
			_walk_controls(ci, font, r, held, hits)
		"pause", "lost", "won":
			if r.mode == "pause":
				_hud(ci, font, r, held, [])
			_panel(ci, font, r, hits)


static func _talk(ci: CanvasItem, font: Font, r: RoadSim, hits: Array) -> void:
	if r.page != 3:
		_anywhere(hits, "next")
	DuelView._rect(ci, 220, 53, 368, 66, 26)
	DuelView._text(ci, font, Lang.t("road_gang"), 220, 53, 28, DuelView.GOLD)
	DuelView._rect(ci, 640, 601, 1192, 191, 29, BOX, DuelView.GOLD, 3)
	DuelView._rect(ci, 211, 510, 257, 54, 19, NAME_BOX)
	DuelView._text(ci, font, Lang.t("road_n_" + String(RoadSim.SPEAKERS[r.page])), 211, 510, 25)
	var key := "road_l%d" % r.page
	if r.page == 4:
		key = "road_l4a" if r.peace else "road_l4b"
	var f := DuelView._font(font)
	Kit.light = true  # lời thoại nằm trên giấy kem (hộp lớn), mực nâu
	ci.draw_multiline_string(f, Vector2(93, 573), Lang.t(key), HORIZONTAL_ALIGNMENT_LEFT, 1094, 24, 2, Kit.ink(DuelView.IVORY))
	if r.page == 3:
		DuelView._btn(ci, font, hits, "call", Lang.t("road_call"), 347, 647, 475)
		DuelView._btn(ci, font, hits, "dare", Lang.t("road_dare"), 920, 647, 475, true)
	else:
		var label := "road_battle" if r.page == 5 else ("road_reward" if r.page == 7 else "road_next")
		DuelView._btn(ci, font, hits, "next", Lang.t(label), 1080, 647, 240, true)
	if r.page < 4:
		DuelView._rect(ci, 1170, 48, 162, 51)
		DuelView._text(ci, font, Lang.t("road_skip"), 1170, 48, 20)
		hits.append({"id": "skip", "rect": Rect2(1087, 20, 166, 58)})


static func _hud(ci: CanvasItem, font: Font, r: RoadSim, held: Dictionary, hits: Array) -> void:
	DuelView._rect(ci, 236, 57, 417, 78)
	DuelView._text(ci, font, Lang.t("duel_me"), 61, 40, 21, DuelView.IVORY, -1)
	DuelView._text(ci, font, "%d / %d" % [r.hp, r.hp_max], 409, 40, 18, DuelView.IVORY, 1)
	DuelView._bar(ci, 59, 67, 350, 14, float(r.hp) / float(r.hp_max), DuelView.MINT)
	DuelView._bar(ci, 59, 85, 350, 6, r.charge / 100.0, DuelView.GOLD)
	var goal := Lang.tf("road_goal1", [r.enemies.size()]) if r.wave == 1 else Lang.t("road_goal2")
	DuelView._rect(ci, 641, 51, 337, 64)
	DuelView._text(ci, font, goal, 641, 51, 23, DuelView.GOLD)
	DuelView._rect(ci, 901, 51, 134, 57)
	DuelView._text(ci, font, "%ds" % ceili(r.clock), 884, 51, 23)
	for x in [925.0, 937.0]:
		DuelView._rect(ci, x, 51, 6, 20, 2, DuelView.IVORY, Color.TRANSPARENT)
	hits.append({"id": "pause", "rect": Rect2(829, 18, 144, 66)})
	DuelView._controls(ci, font, r.cd, r.charge, r.energy, held, hits)
	var slowed := r.slow_until > r.t
	if slowed or r.msg_until > r.t:
		DuelView._rect(ci, 610, 544, 360, 42)
		DuelView._text(ci, font, Lang.t("road_tied" if slowed else r.msg), 610, 544, 19)


static func _panel(ci: CanvasItem, font: Font, r: RoadSim, hits: Array) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), Color("0a152769"))
	var mood := "reward" if r.mode == "won" else ("defeat" if r.mode == "lost" else "paper")
	Kit.panel(ci, Rect2(640 - 412, 360 - 215, 824, 430), mood)
	Kit.on_gold = mood == "reward"
	_panel_body(ci, font, r, hits)
	Kit.on_gold = false


static func _panel_body(ci: CanvasItem, font: Font, r: RoadSim, hits: Array) -> void:
	var win := r.mode == "won"
	var title := "road_win"
	if r.mode == "pause":
		title = "duel_pause"
	elif r.mode == "lost":
		title = "duel_r_time" if r.clock <= 0.0 else "road_lose"
	DuelView._text(ci, font, Lang.t(title), 640, 213, 34, DuelView.GOLD)
	if win:
		DuelView._img(ci, "i3.webp", 640, 313, 109)
		DuelView._text(ci, font, Lang.t("road_medal"), 640, 398, 24)
		if r.first_win:
			DuelView._text(ci, font, Lang.t("road_xp"), 640, 432, 21, DuelView.MINT)
	else:
		for i in 3:
			DuelView._text(ci, font, Lang.t("road_help%d" % i), 640, 291.0 + 45.0 * i, 20)
	if win:
		DuelView._btn(ci, font, hits, "leave", Lang.t("road_back_field"), 390, 506, 230)
		DuelView._btn(ci, font, hits, "again", Lang.t("road_again"), 640, 506, 230)
		DuelView._btn(ci, font, hits, "onward", Lang.t("chase_onward"), 890, 506, 230, true)
		return
	var main := "resume" if r.mode == "pause" else "retry"
	DuelView._btn(ci, font, hits, "leave", Lang.t("road_back_field"), 492, 506, 250)
	DuelView._btn(ci, font, hits, main, Lang.t("duel_resume" if main == "resume" else "road_retry"), 788, 506, 250, true)


# ---------------------------------------------------------------- nhân vật

## Chị Phấn, Ong Mật, Cụ Kiến và Bướm đêm: ảnh tĩnh, nhún nhẹ theo thời gian.
static func _traveler(ci: CanvasItem, r: RoadSim, i: int, at: Vector2, h: float) -> void:
	var a := tex("%s.png" % PEOPLE[i])
	var w := h * a.get_width() / float(a.get_height())
	DuelView._ellipse(ci, at.x, at.y, 32, 10, Color("31182345"))
	DuelView._set_local(ci, Transform2D(0.0, Vector2(-1.0 if i == 0 else 1.0, 1.0), 0.0, at + Vector2(0, 3.0 * sin(i + r.elapsed * 4.0))))
	ci.draw_texture_rect(a, Rect2(-w * 0.5, -h, w, h), false)
	DuelView._set_local(ci, Transform2D.IDENTITY)


static func _enemy(ci: CanvasItem, r: RoadSim, u: Dictionary) -> void:
	var boss: bool = u["boss"]
	var at: Vector2 = u["pos"]
	var z: Dictionary = u["zone"]
	var size := 184.0 if boss else 117.0
	var up := sin(float(z["age"]) * 3.14) * 27.0 if not z.is_empty() else sin(r.elapsed * 5.0 + at.x) * 2.0
	DuelView._ellipse(ci, at.x, at.y, size * 0.41, size * 0.11, Color("3b191e50"))
	var jolt := 8.0 if float(u["hurt"]) > r.t else 0.0
	var hero := r.pos
	DuelView._set_local(ci, Transform2D(0.0, Vector2(-1.0 if hero.x > at.x else 1.0, 1.0), 0.0, at + Vector2(jolt, -up)))
	if z.is_empty():
		# Đang bò: nhện thường crawl0, Nhện Chúa crawl1 (atlas V3), nhịp bò lệch theo chỗ đứng.
		var id := "crawl1" if boss else "crawl0"
		Clip.draw_pos(ci, tex(id + ".png"), id, Clip.pos_time(id, r.elapsed + at.x * 0.011), Vector2.ZERO, size / 412.0)
	else:
		var a := tex("queen.png" if boss else "leap.png")
		var h := size * a.get_height() / float(a.get_width())
		ci.draw_texture_rect(a, Rect2(-size * 0.5, -h, size, h), false)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	if r.mode == "live" or r.mode == "pause":
		DuelView._bar(ci, at.x - 43.0, at.y - size * (0.94 if boss else 0.78) - up, 86, 9, float(u["hp"]) / float(u["max"]), DuelView.RED)


static func _hero(ci: CanvasItem, r: RoadSim) -> void:
	var u := r.pos
	var fighting := r.mode in ["live", "pause", "lost"]
	DuelView._ellipse(ci, u.x, u.y, 56, 16, Color("34181f55"), DuelView.MINT if r.mode == "live" else Color.TRANSPARENT, 3.0)
	# Chợ cùng cỡ Dế Mèn với Đồi cỏ (ô 230 nhân k cho ra HERO_W); dốc 2,5D vẫn theo độ sâu.
	var k := VillageView.HERO_W / 230.0 if r.mode == "market" else Stage.sprite_scale(u.y)
	var base := Transform2D(0.0, Vector2(-k if r.flipped() else k, k), 0.0, u)
	if r.action >= 0 and r.action < 3 and fighting:
		DuelView._set_local(ci, base * Transform2D(0.0, Vector2(0.74, 0.74), 0.0, Vector2.ZERO))
		DuelView._skill(ci, r.action, r.action_ms)
	else:
		DuelView._set_local(ci, base)
		var moving := r.walking and (r.strolling() or r.mode in ["live", "pause"])
		if r.mode == "market" and (r.hop >= 0.0 or r.sit_t >= 0.0):
			_hop_sit(ci, r)
			DuelView._set_local(ci, Transform2D.IDENTITY)
			return
		var p := DuelSim.stance(r.guard, r.action if fighting else -1, r.action_ms, r.combo, moving, r.t)
		var f := int(p[1])
		if not fighting and not moving:
			# Ở chợ, lúc hội thoại: đứng nghỉ (idle V4) thay cho thế đấm.
			# Chợ theo cỡ chuẩn của Đồi cỏ; dốc nhện giữ cỡ cũ theo độ sâu (0,5 nhân k).
			Clip.draw_idle(ci, ChaseView.tex("idle.png"), Vector2.ZERO, VillageView.IDLE_SCALE / k if r.mode == "market" else 0.5, r.elapsed)
		else:
			var dest := Rect2(-115, -221.0 + 2.0 * sin(r.t * 4.0), 230, 230)
			if String(p[0]) == "walk_right":
				VillageView.walk_draw(ci, VillageView.tex("hero/walk_right.webp"), r.t * ROAD_STEPS, dest)
			else:
				ci.draw_texture_rect_region(VillageView.tex("hero/%s.webp" % p[0]), dest, Rect2(320.0 * float(f % 3), 320.0 * float(f / 3), 320, 320))
	DuelView._set_local(ci, Transform2D.IDENTITY)
	if r.guard:
		DuelView._ellipse(ci, u.x, u.y - 73.0, 67, 90, Color("5addff35"), Color("c3ffff"), 3.0)
	if r.slow_until > r.t and r.mode == "live":
		_web(ci, u + Vector2(0, -24), 42.0, 1.0, 1.0)


## Nhảy và ngồi ở chợ, dùng hoạt ảnh của Làng Dế (ô 320).
static func _hop_sit(ci: CanvasItem, r: RoadSim) -> void:
	var jumping := r.hop >= 0.0
	var id := "jump_right" if jumping else "sit_right"
	var ms := r.hop if jumping else r.sit_t
	var i := VillageSim.frame_in(VillageSim.data()["animations"][id], ms)
	var lift := 0.0
	if jumping:
		var a := clampf((ms - 130.0) / 420.0, 0.0, 1.0)
		lift = 4.0 * 110.0 * a * (1.0 - a)
	var dest := Rect2(-115, -221.0 - lift, 230, 230)
	ci.draw_texture_rect_region(VillageView.tex("hero/%s.webp" % id), dest, Rect2(320.0 * float(i % 3), 320.0 * float(i / 3), 320, 320))


## Mạng tơ 12 cánh; `squash` ép dẹt theo phối cảnh sàn.
static func _web(ci: CanvasItem, c: Vector2, rad: float, squash: float, alpha: float) -> void:
	var place := func(v: Vector2) -> Vector2: return c + Vector2(v.x, v.y * squash)
	var strands: Array[PackedVector2Array] = []
	var step := PI / 6.0
	for i in 12:
		var a := i * step
		strands.append(PackedVector2Array([place.call(Vector2.ZERO), place.call(Vector2.from_angle(a) * rad)]))
		for k in [0.23, 0.46, 0.69, 0.93]:
			var v := float(k) * rad
			var from := Vector2.from_angle(a) * v
			var mid := Vector2.from_angle(a + step * 0.5) * v * 0.79
			var to := Vector2.from_angle(a + step) * v
			var arc := PackedVector2Array()
			for j in 7:
				arc.append(place.call(DuelView._quad(from, mid, to, j / 6.0)))
			strands.append(arc)
	for line in strands:
		ci.draw_polyline(line, Color(Color("67422d"), 0.53 * alpha), 5.0, true)
	for line in strands:
		ci.draw_polyline(line, Color(Color("fffdf5"), alpha), 2.8, true)
