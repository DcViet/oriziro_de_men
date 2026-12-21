extends Node2D
## Điều phối game: chuyển giữa các màn (mở đầu, làng, đấu, Chợ Lá, đuổi bắt, thủ thành, kết). Luật chơi nằm trong các file *_sim.gd,
## hình trong *_view.gd. File này lo đầu vào (chạm, phím), chuyển cảnh và lưu tiến trình.

enum Scr { VILLAGE, DUEL, ROAD, CHASE, SIEGE, ENDING, PASTURE, TITLE, STORY, LOAD }


var font: Font = preload("res://ui/Exo2.ttf")
var save := SaveData.new()
var sfx: Sfx

var screen := Scr.VILLAGE
## Màn mở đầu (ảnh nền + trang nhật ký trượt từ phải); kiểm thử đặt skip_title để vào thẳng làng.
var title: TitleSim
var skip_title := false
## Màn tải lúc mở game (LoadView): danh sách tệp cần nạp, chỉ số đang nạp, tiến độ hiển thị, giờ chạy, và các ảnh đã nạp (giữ để không bị giải phóng).
var _load_files: Array[String] = []
var _load_i := 0
var _load_p := 0.0
## Phần thanh đã chạy trước khi vào game (bản web tải tệp ở trang HTML); thanh trong game chạy tiếp từ đó đến 100%.
var _load_base := 0.0
var _load_t := 0.0
## Mờ dần từ ảnh tải sang ảnh bìa màn mở đầu: 1 là còn nguyên ảnh tải, 0 là xong.
var _load_xfade := 0.0
const LOAD_XFADE_TIME := 1.0
var _loaded: Array = []
var _thits: Array = []

## Chuyển cảnh vào, ra điểm đến riêng (màn 2,5D, Chợ Lá): tối dần, đổi màn, sáng dần. Pha 1 là đang tối dần (màn cũ đứng yên).
const FADE_TIME := 0.22
var _fade_phase := 0
var _fade_a := 0.0
## Thời gian tối dần hoặc sáng dần của lần chuyển này (chuyển vào hội thoại thì chậm hơn cho kịch tính).
var _fade_time := 0.22
var _fade_cb := Callable()

var W := 960.0
var H := 540.0
var t := 0.0
var _touches := {}

## Làng Dế (hang dế): mô phỏng, vùng chạm theo hệ 1280 x 720 và các nút đang giữ.
var village: VillageSim
var _vhits: Array = []
## Màn Dế Mèn giao đấu 1 chọi 1; vùng chạm theo hệ 1280 x 720 như Làng Dế.
var duel: DuelSim
var _dhits: Array = []
var _dheld := {}
## Màn Lối về Chợ Lá; vùng chạm cùng hệ 1280 x 720.
var road: RoadSim
var _rhits: Array = []
var _rheld := {}
## Bãi Cỏ Sương (hái cỏ, hứng sương); vùng chạm cùng hệ 1280 x 720.
var pasture: PastureSim
var _phits: Array = []
var _pheld := {}
## Đoạn đuổi bắt sau Chợ Lá; vùng chạm cùng hệ 1280 x 720.
var chase: ChaseSim
var _chits: Array = []
var _cheld := {}
## Trận cuối thủ thành Gốc Đa; vùng chạm cùng hệ 1280 x 720.
var siege: SiegeSim
var _ghits: Array = []
## Đoạn kết và cảnh bí mật sau trận cuối.
var ending: EndingSim
var story: StorySim
## Lời NPC nói ngắn trên đầu ở bản đồ (Dế đồng): trạng thái, các nút chọn đang hiện, và việc làm sau khi chọn (Callable, đọc chat.choice).
var chat: ChatSim
var _chathits: Array = []
var _chat_next := Callable()
var _shits: Array = []
## Sau cảnh hội thoại thì làm gì (Callable), gọi giữa lúc màn tối.
var _story_next := Callable()
var _lead_scene := ""
## Trận thủ thành đang tạm nghỉ vì Mèn về hang giữa trận.
var _siege_held := false
var _ehits: Array = []
## Cần điều khiển ở võ đài và ở Lối về Chợ Lá (-1..1).
var _djoy := Vector2.ZERO
## Tâm cần điều khiển đang hiện (hệ 1280 x 720) và vị trí knob (-1..1 trong vòng): cần nổi theo ngón tay.
var _djoy_at := DuelView.STICK
var _djoy_knob := Vector2.ZERO
## Vùng chạm của nút mũi tên rộng thêm bấy nhiêu khi ngón tay đang trượt (hệ 1280 x 720).
const DRAG_SLACK := 22.0
var _vheld := {}


func _ready() -> void:
	get_window().title = Lang.t("title")
	save.persist = not OS.get_cmdline_user_args().has("--nosave")
	save.load_file()
	Lang.current = save.lang
	sfx = Sfx.new()
	sfx.enabled = save.sound
	add_child(sfx)
	village = VillageSim.new()
	duel = DuelSim.new()
	duel.won.assign(save.duel_won)
	road = RoadSim.new()
	pasture = PastureSim.new()
	chase = ChaseSim.new()
	siege = SiegeSim.new()
	ending = EndingSim.new()
	story = StorySim.new()
	chat = ChatSim.new()
	village.road_open = save.road_open
	village.home.grass = save.grass
	village.home.dew = save.dew
	village.home.xp = save.xp
	village.home.pantry = save.pantry
	village.beaten.assign(save.duel_won)
	for k in save.village_bag:
		village.bag[k] = true
	village.won = save.village_won
	pasture.home = village.home
	village.jr.save = save
	title = TitleSim.new()
	title.has_progress = save.xp > 0 or not save.village_bag.is_empty() or Badges.earned(save).has(true)
	if not skip_title and screen == Scr.VILLAGE:
		screen = Scr.TITLE
		# Kiểm thử (--nosave) vào thẳng màn mở đầu; người chơi thấy màn tải trước.
		if not OS.get_cmdline_user_args().has("--nosave"):
			begin_load()
	_layout()


## Bắt đầu màn tải: nạp dần các ảnh dùng ngay, Dế Mèn chạy theo thanh tiến độ.
func begin_load() -> void:
	_load_files = LoadView.files()
	_load_i = 0
	_load_p = 0.0
	_load_t = 0.0
	_load_base = 0.0
	_loaded.clear()
	screen = Scr.LOAD


func _update_load(delta: float) -> void:
	_load_t += delta
	# Bản web: trang HTML ghi phần thanh đã chạy vào window.menGioLoadStart sau khi game khởi động xong, nên đọc dần ở những khung đầu.
	if _load_base <= 0.0 and _load_t < 2.0 and OS.has_feature("web"):
		var v: Variant = JavaScriptBridge.eval("window.menGioLoadStart || 0")
		if v is float or v is int:
			_load_base = clampf(float(v), 0.0, 0.95)
	var t0 := Time.get_ticks_usec()
	while _load_i < _load_files.size() and float(Time.get_ticks_usec() - t0) < LoadView.BUDGET * 1.0e6:
		var r := load(_load_files[_load_i])
		if r != null:
			_loaded.append(r)
		_load_i += 1
	var goal := 1.0 if _load_files.is_empty() else float(_load_i) / float(_load_files.size())
	_load_p = minf(goal, _load_p + LoadView.MAX_SPEED * delta / maxf(0.05, 1.0 - _load_base))
	if _load_p >= 1.0:
		# Tải xong thì ảnh tải mờ dần để lộ ảnh bìa (không tối màn).
		screen = Scr.TITLE
		_load_xfade = 1.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if screen == Scr.DUEL:
			_touches.clear()
			duel.press("pause")
			duel.events.clear()
		elif screen == Scr.ROAD:
			_touches.clear()
			road.press("pause")
			road.events.clear()
		elif screen == Scr.CHASE:
			_touches.clear()
			chase.press("pause")
			chase.events.clear()
		elif screen == Scr.SIEGE:
			_touches.clear()
			siege.press("pause")
			siege.events.clear()


# ------------------------------------------------------------------ vòng lặp

func _layout() -> void:
	var size := get_viewport_rect().size
	W = size.x
	H = size.y


func _process(delta: float) -> void:
	t += delta
	_layout()
	if _fade_phase != 0:
		_fade_step(delta)
		if _fade_phase == 1:
			queue_redraw()
			return
	chat.step(minf(delta, 0.06))
	ChatView.active = chat.is_open()
	if _load_xfade > 0.0:
		_load_xfade = maxf(0.0, _load_xfade - delta / LOAD_XFADE_TIME)
		_load_t += delta
	match screen:
		Scr.LOAD:
			_update_load(minf(delta, 0.1))
		Scr.TITLE:
			title.step(minf(delta, 0.06))
			_title_events()
		Scr.VILLAGE:
			_update_village(delta)
		Scr.DUEL:
			_update_duel(delta)
		Scr.ROAD:
			_update_road(delta)
		Scr.PASTURE:
			_update_pasture(delta)
		Scr.CHASE:
			_update_chase(delta)
		Scr.SIEGE:
			siege.step(minf(delta, 0.06))
			_siege_events()
		Scr.ENDING:
			ending.advance(minf(delta, 0.06))
			_ending_events()
		Scr.STORY:
			story.step(minf(delta, 0.06))
			_story_events()
	_chat_events()
	queue_redraw()


## Các nút đang giữ ở Làng Dế: bàn phím hoặc chạm.
func _village_held() -> Dictionary:
	if chat.is_open():
		return {"left": false, "right": false, "down": false}
	var h := {
		"left": _has_role("left") or Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A),
		"right": _has_role("right") or Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D),
		"down": _has_role("down") or Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S),
	}
	return h


## Đang giữ gì ở màn đánh: cần (hoặc WASD, mũi tên), đấm, đỡ và ba chiêu.
func _fight_held() -> Dictionary:
	# Cần điều khiển: nhả ngón thì về giữa. Phím WASD hoặc mũi tên khi không dùng cần.
	if not _has_role("joy"):
		_djoy = Vector2.ZERO
		_djoy_knob = Vector2.ZERO
		_djoy_at = DuelView.STICK
	var dir := _djoy
	if dir == Vector2.ZERO:
		var kx := int(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - int(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
		var ky := int(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - int(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
		dir = Vector2(kx, ky)
	return {
		"dir": dir,
		"joy": _djoy,
		"joy_at": _djoy_at,
		"knob": _djoy_knob,
		"punch": _has_role("punch") or Input.is_physical_key_pressed(KEY_J) or Input.is_physical_key_pressed(KEY_X),
		"guard": _has_role("guard") or Input.is_physical_key_pressed(KEY_K) or Input.is_physical_key_pressed(KEY_SPACE),
		"s0": _has_role("s0"), "s1": _has_role("s1"), "s2": _has_role("s2"),
	}


## Cất kho cỏ, sương, XP vào file lưu khi có đổi.
func _save_stock() -> void:
	var hm := village.home
	if hm.grass != save.grass or hm.dew != save.dew or hm.xp != save.xp or hm.pantry != save.pantry:
		save.grass = hm.grass
		save.dew = hm.dew
		save.xp = hm.xp
		save.pantry = hm.pantry
		save.save()


func _update_duel(delta: float) -> void:
	_dheld = _fight_held()
	duel.level = village.home.level()
	duel.have = [village.home.grass, village.home.dew]
	duel.recover = _recover_info()
	duel.step(minf(delta, 0.06), _dheld)
	_duel_events()


func _duel_events() -> void:
	for e in duel.events:
		match e:
			"click":
				sfx.play("click")
			"fight":
				sfx.play("click")
				# Vào trận là trả cỏ, sương; thắng hay thua cũng không hoàn lại.
				village.home.pay(duel.paid)
				village.home.events.clear()
				_save_stock()
			"lack":
				sfx.play("hit")
			"ad":
				# Bản thử: chưa gắn SDK quảng cáo thật, bấm là nhận luôn.
				_recover_now()
			"wait":
				var left := HomeSim.wait_left(save.recover_at, Time.get_unix_time_from_system())
				if left < 0.0:
					save.recover_at = Time.get_unix_time_from_system()
					save.save()
					sfx.play("click")
				elif left == 0.0:
					_recover_now()
			"swing":
				sfx.play("swing")
			"hit", "hurt":
				sfx.play("hit")
			"win", "lose":
				_duel_over(e == "win")
			"home":
				sfx.play("click")
				_touches.clear()
				village.mode = ""
				if _lead_scene != "":
					var sc := _lead_scene
					_lead_scene = ""
					_tell(sc, _lead_to_pasture if sc == "pasture_lead" else _back_to_village)
				else:
					screen = Scr.VILLAGE
	duel.events.clear()


## Hồi sức sau khi thua: thông tin cho bảng (còn hồi được không, đếm ngược chờ).
func _recover_info() -> Dictionary:
	var hm := village.home
	return {"can": hm.can_recover(), "goal": hm.recover_goal(), "cap": hm.cap(), "left": HomeSim.wait_left(save.recover_at, Time.get_unix_time_from_system())}


## Bù cỏ, sương lên một nửa sức chứa (xem quảng cáo hoặc chờ đủ giờ), hủy đồng hồ chờ, rồi lưu.
func _recover_now() -> void:
	var hm := village.home
	var g0 := hm.grass
	var d0 := hm.dew
	if hm.recover():
		sfx.play("win")
		hm.events.clear()
		save.grass = hm.grass
		save.dew = hm.dew
		save.recover_at = 0.0
		save.save()
		duel.have = [hm.grass, hm.dew]
		duel.stock["grass"] = hm.grass
		duel.stock["dew"] = hm.dew
		duel.stock["got_grass"] = hm.grass - g0
		duel.stock["got_dew"] = hm.dew - d0
		duel.warn_left = 0.0


## Hết trận: thắng thì cất thưởng vào kho hang rồi lưu; bảng kết quả luôn hiện kho hiện tại.
func _duel_over(victory: bool) -> void:
	sfx.play("win" if victory else "lost")
	# Lần đầu thắng Dế đồng: Dế đồng dẫn Mèn ra biển Bãi Cỏ Sương (kể sau khi rời bảng kết quả).
	_lead_scene = ""
	if victory and duel.sel >= 0 and duel.sel < 4 and not bool(save.duel_won[duel.sel]):
		_lead_scene = ["pasture_lead", "mole_won", "mantis_won", "cutter_won"][duel.sel]
	_touches.clear()
	var hm := village.home
	var grass0 := hm.grass
	var dew0 := hm.dew
	if victory:
		hm.reward_duel(int(duel.earn[0]), int(duel.earn[1]), bool(duel.earn[2]))
		hm.events.clear()
		save.grass = hm.grass
		save.dew = hm.dew
		save.xp = hm.xp
		save.pantry = hm.pantry
		save.duel_won.assign(duel.won)
		save.save()
	duel.stock = {"grass": hm.grass, "dew": hm.dew, "cap": hm.cap(), "got_grass": hm.grass - grass0, "got_dew": hm.dew - dew0, "gift": false}


## Vào võ đài với đối thủ village.rival.
func _start_duel() -> void:
	sfx.play("click")
	village.mode = ""
	duel.won.assign(save.duel_won)
	duel.level = village.home.level()
	duel.open_arena(village.rival)
	_touches.clear()
	screen = Scr.DUEL


## Xong cuộc trò chuyện với Dế đồng ở Đồi cỏ.
func _after_meadow_talk() -> void:
	_touches.clear()
	match chat.choice:
		"duel":
			_start_duel()
		"pasture":
			_open_pasture()
		_:
			if village.rival == 0 and not save.duel_won[0]:
				village.tell("v_cricket_scoff")


## Xong cảnh thoại sau trận: về lại màn Làng Dế.
func _back_to_village() -> void:
	screen = Scr.VILLAGE


## Sau lời Dế đồng: Mèn đứng ở Đồi cỏ, cách biển Bãi Cỏ Sương một quãng (đi tới rồi chọn vào).
func _lead_to_pasture() -> void:
	village.mode = ""
	var back: Array = VillageSim.LEAD_AT
	village.beaten.assign(save.duel_won)
	village.enter(String(back[0]), float(back[1]))
	village.dir = "left"
	screen = Scr.VILLAGE


## Bãi Cỏ Sương: cần điều khiển (hoặc WASD, mũi tên) như các map 2.5D khác.
func _update_pasture(delta: float) -> void:
	_pheld = _fight_held()
	pasture.step(minf(delta, 0.06), _pheld)
	_pasture_events()


## Đổi màn có chuyển cảnh: tối dần, gọi `cb` (đổi màn), rồi sáng dần. Đang chuyển thì bỏ qua lệnh mới.
func _transition(cb: Callable, slow: bool = false) -> void:
	if _fade_phase != 0:
		return
	_fade_time = 0.55 if slow else FADE_TIME
	_fade_cb = cb
	_fade_phase = 1
	_fade_a = 0.0
	_touches.clear()


func _fade_step(delta: float) -> void:
	if _fade_phase == 1:
		_fade_a = minf(1.0, _fade_a + delta / _fade_time)
		if _fade_a >= 1.0:
			_fade_cb.call()
			_fade_phase = 2
	else:
		_fade_a = maxf(0.0, _fade_a - delta / _fade_time)
		if _fade_a <= 0.0:
			_fade_phase = 0


## Vào Bãi Cỏ Sương (từ cửa ở Đồi cỏ hoặc chấm trên bản đồ).
func _open_pasture() -> void:
	sfx.play("click")
	village.mode = ""
	_touches.clear()
	_djoy = Vector2.ZERO
	_phits.clear()
	pasture.open()
	village.jr.visit("pasture")
	screen = Scr.PASTURE


func _pasture_events() -> void:
	for e in pasture.events:
		match e:
			"click":
				sfx.play("click")
			"grass":
				sfx.play("land")
				village.jr.stat_add("pasture_grass")
			"dew":
				sfx.play("dew")
				village.jr.stat_add("pasture_dew")
			"level", "done":
				sfx.play("win")
			"full":
				sfx.play("hit")
			"back":
				# Hết đường mòn: về Đồi cỏ, đứng cạnh cửa Bãi Cỏ Sương.
				_transition(_leave_pasture)
	pasture.events.clear()
	_save_stock()


func _leave_pasture() -> void:
	sfx.play("click")
	_touches.clear()
	_djoy = Vector2.ZERO
	var back: Array = VillageSim.RETURN_AT["pasture"]
	village.enter(String(back[0]), float(back[1]))
	village.dir = "left"
	screen = Scr.VILLAGE


## Chạm ở Bãi Cỏ Sương: nút (Hái lượt mới) hoặc cần điều khiển.
func _pasture_press(index: int, pos: Vector2) -> void:
	var id := _fight_press(_phits, index, pos)
	if id != "":
		pasture.press(id)
		_pasture_events()


## Hết đoạn thoại nhận việc ở chợ: về lại chợ, lối lên dốc đã mở.
func _accept_market() -> void:
	road.accept()
	_touches.clear()
	_rhits.clear()
	screen = Scr.ROAD


func _update_road(delta: float) -> void:
	_rheld = _fight_held()
	if road.mode == "market":
		# Chợ là đường thẳng: hai mũi tên của bộ nút, hoặc A D.
		var left := _has_role("left") or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
		var right := _has_role("right") or Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
		_rheld["left"] = left
		_rheld["right"] = right
		_rheld["down"] = _has_role("down") or Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)
		_rheld["dir"] = Vector2(int(right) - int(left), 0)
	road.level = village.home.level()
	road.step(minf(delta, 0.06), _rheld)
	_road_events()


func _road_events() -> void:
	for e in road.events:
		match e:
			"click":
				sfx.play("click")
			"scene":
				sfx.play("click")
				# Hết chợ thì đổi từ mũi tên sang cần: ngón đang giữ mũi tên không còn tính.
				_touches.clear()
			"knot":
				sfx.play("dew")
			"talk", "fight":
				sfx.play("click")
				# Đổi giữa đi, đối thoại và đánh thì ngón đang giữ không còn tính.
				_touches.clear()
			"swing":
				sfx.play("swing")
			"hit", "hurt":
				sfx.play("hit")
			"boss":
				sfx.play("smash")
			"cleared":
				sfx.play("win")
				_touches.clear()
			"lose":
				sfx.play("lost")
				_touches.clear()
			"won":
				_road_won()
			"back":
				# Đi hết mép trái chợ: sang thẳng Cánh đồng, đứng đúng chỗ nối tiếp, không tối màn.
				sfx.play("click")
				village.enter("field", 1280.0 + RoadSim.MARKET_MIN)
				village.dir = "left"
				_rhits.clear()
				screen = Scr.VILLAGE
			"ask":
				# Tới chỗ chị Phấn: nhận nhiệm vụ rồi chị mở lối lên dốc.
				sfx.play("click")
				_touches.clear()
				_tell("market_start", _accept_market)
			"onward":
				# Đi qua mép phải chợ thì sang luôn đoạn đuổi bắt, không tối màn: Dế Mèn cứ bước tiếp (ngón đang giữ mũi tên vẫn tính),
				# Lão Chả lượn trên trời, rồi người ở chợ cảnh báo (cụ Kiến nếu đã dẹp nhện, còn không là chị Phấn) và vào chạy.
				var scene := "market_end" if (road.mode == "won" or road.passed) else "market_flee"
				if road.mode == "won":
					# Từ dốc nhện (2,5D) sang đường đuổi bắt (2D): có tối màn.
					_transition(func() -> void: _open_chase(scene))
				else:
					_open_chase(scene)
			"leave":
				# Chỉ rời từ dốc nhện (2,5D) mới tối màn; ở chợ (2D) về cánh đồng thì đi thẳng.
				_back_to_field(road.mode not in ["market", "exit"])
	road.events.clear()


## Rời Chợ Lá hay đoạn đuổi bắt: về Cánh đồng, đứng cạnh biển Chợ Lá.
func _back_to_field(fade: bool = true) -> void:
	if fade:
		_transition(_back_to_field_now)
	else:
		_back_to_field_now()


func _back_to_field_now() -> void:
	sfx.play("click")
	_touches.clear()
	var back: Array = VillageSim.RETURN_AT["road"]
	village.enter(String(back[0]), float(back[1]))
	village.dir = "left"
	screen = Scr.VILLAGE


## Rời trận thủ thành hay đoạn kết: về Gốc Đa, đứng cạnh hang nhỏ.
func _back_to_banyan() -> void:
	_transition(func() -> void:
		sfx.play("click")
		_touches.clear()
		village.enter("banyan", 1045.0)
		village.dir = "left"
		if save.siege_won:
			village.tell("v_cheer")
		screen = Scr.VILLAGE)


func _open_chase(warn_scene: String = "") -> void:
	sfx.play("click")
	# Ngón đang giữ mũi tên từ Chợ Lá vẫn tính (đi qua mép chợ là bước tiếp, không tối màn); vào từ chỗ khác thì bỏ.
	if warn_scene == "":
		_touches.clear()
	_chits.clear()
	chase.open(warn_scene)
	village.jr.visit("chase")
	screen = Scr.CHASE


func _update_chase(delta: float) -> void:
	_cheld = {} if chat.is_open() else {
		"down": _has_role("duck") or Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S),
		"left": _has_role("left") or Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A),
		"right": _has_role("right") or Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D),
	}
	chase.replay = save.siege_won
	chase.step(minf(delta, 0.06), _cheld)
	_chase_events()


func _chase_events() -> void:
	for e in chase.events:
		match e:
			"click":
				sfx.play("click")
			"jump":
				sfx.play("jump")
			"land":
				sfx.play("land")
			"stumble", "respawn", "break":
				sfx.play("hit")
			"run_start":
				# Vào chạy: ngón còn giữ mũi tên từ đoạn dạo không tính nữa, để chạm cúi hay nhảy là ăn ngay.
				_touches.clear()
			"bird_warn":
				sfx.play("swing")
			"bird_home":
				sfx.play("smash")
			"caught":
				sfx.play("lost")
				_touches.clear()
			"crumble":
				sfx.play("land")
			"snatch":
				sfx.play("lost")
			"grab":
				sfx.play("smash")
			"checkpoint":
				sfx.play("dew")
			"fall":
				_touches.clear()
			"won":
				_chase_won()
			"arrive":
				# Tới chỗ Dế đồng: cậu báo tin, xong thì lối vào Gốc Đa hiện ra (không tự vào).
				sfx.play("dew")
				_touches.clear()
			"talk":
				# Dế đồng ở cuối cánh đồng: lần đầu báo tin, lần sau hỏi lại; chọn Chiến thì vào Gốc Đa, Mặc kệ thì ở lại.
				sfx.play("click")
				_chat("cricket_again" if chase.news else "cricket_news", _after_field_talk)
			"siege":
				_open_siege()
			"ending":
				_open_ending()
			"leave":
				_back_to_field(false)
	chase.events.clear()


## Vượt được lần đầu: ghi lại và trao XP. Lượt xem cảnh gắp thì không tính.
func _chase_won() -> void:
	sfx.play("win")
	_touches.clear()
	chase.first_win = not chase.practice and not save.chase_done
	if chase.first_win:
		var hm := village.home
		hm.reward_chase()
		hm.events.clear()
		save.chase_done = true
		save.xp = hm.xp
		save.pantry = hm.pantry
		save.save()


## Xong cuộc trò chuyện với Dế đồng ở cánh đồng: Chiến thì tối dần vào Gốc Đa; Mặc kệ thì Mèn vẫn đứng đó.
func _after_field_talk() -> void:
	chase.news = true
	_touches.clear()
	if chat.choice == "siege":
		chase.press("enter")


## Vào trận cuối. Cây được tặng theo hành trình: thông Chợ Lá được Gai dẻ và Hoa sương, qua đoạn
## đuổi bắt được Nấm lửa.
func _open_siege() -> void:
	sfx.play("click")
	_touches.clear()
	var road_seed := int(save.road_open)
	_siege_held = false
	siege.open([road_seed, road_seed, int(chase.arrived() or save.chase_done)])
	village.jr.visit("siege")
	_ghits.clear()
	screen = Scr.SIEGE


## Về hang giữa trận thủ thành: trận giữ nguyên (đang tạm dừng), Mèn ra Đồi cỏ rồi theo lối "Ra Gốc Đa" để quay lại.
func _siege_to_home() -> void:
	_siege_held = true
	_transition(func() -> void:
		sfx.play("click")
		_touches.clear()
		village.mode = ""
		village.siege_wait = true
		village.enter("home", 350.0)
		village.tell("v_siege_hold")
		screen = Scr.VILLAGE)


## Từ Đồi cỏ ra Gốc Đa tiếp tục trận đang nghỉ (bảng Tạm dừng, bấm Tiếp tục).
func _return_to_siege() -> void:
	_siege_held = false
	village.siege_wait = false
	_transition(func() -> void:
		sfx.play("click")
		_touches.clear()
		_ghits.clear()
		screen = Scr.SIEGE)


func _siege_events() -> void:
	for e in siege.events:
		match e:
			"click":
				sfx.play("click")
			"build", "sell":
				sfx.play("land")
			"upgrade", "cleared":
				sfx.play("dew")
			"deny", "leak":
				sfx.play("hit")
			"wave":
				sfx.play("swing")
			"storm":
				sfx.play("smash")
			"won":
				_siege_won()
			"lost":
				sfx.play("lost")
			"ending":
				_tell("siege_won", _open_ending)
			"leave":
				_back_to_banyan()
			"home":
				_siege_to_home()
	siege.events.clear()


## Chen một đoạn hội thoại giữa hai màn: tối dần, hiện cảnh "id", hết thoại lại tối dần rồi gọi "next" (đổi màn).
## Màn tới nhận lúc đang tối nên không thấy cú nhảy.
func _tell(id: String, next: Callable) -> void:
	_transition(func() -> void:
		_touches.clear()
		_story_next = next
		story.open(id)
		_shits.clear()
		screen = Scr.STORY, true)


## Dế đồng nói ngắn trên đầu, kèm nút chọn: mở bong bóng, chọn xong thì gọi "next" (đọc chat.choice). Không đổi màn, không tối màn.
func _chat(id: String, next: Callable) -> void:
	sfx.play("click")
	_touches.clear()
	chat.open(id)
	_chat_next = next


func _chat_events() -> void:
	for e in chat.events:
		match e:
			"click":
				sfx.play("click")
			"done":
				var nx := _chat_next
				_chat_next = Callable()
				chat.events.clear()
				if nx.is_valid():
					nx.call()
				return
	chat.events.clear()


func _chat_press(pos: Vector2) -> void:
	var f := VillageView.fit(Vector2(W, H))
	var p := (pos - (f[1] as Vector2)) / float(f[0])
	for i in range(_chathits.size() - 1, -1, -1):
		if (_chathits[i]["rect"] as Rect2).has_point(p):
			chat.press(String(_chathits[i]["id"]))
			_chat_events()
			return


func _story_events() -> void:
	for e in story.events:
		match e:
			"click":
				sfx.play("click")
			"done":
				var nx := _story_next
				_story_next = Callable()
				story.events.clear()
				_transition(func() -> void:
					_touches.clear()
					if nx.is_valid():
						nx.call(), true)
				return
	story.events.clear()


func _story_press(pos: Vector2) -> void:
	if _fade_phase != 0:
		return
	var f := VillageView.fit(Vector2(W, H))
	var p := (pos - (f[1] as Vector2)) / float(f[0])
	var id := "next"
	for i in range(_shits.size() - 1, -1, -1):
		if (_shits[i]["rect"] as Rect2).has_point(p):
			id = _shits[i]["id"]
			break
	story.press(id)
	_story_events()


func _open_ending() -> void:
	sfx.play("click")
	_touches.clear()
	ending.open()
	_ehits.clear()
	screen = Scr.ENDING


func _ending_events() -> void:
	for e in ending.events:
		match e:
			"click":
				sfx.play("click")
			"rumble":
				sfx.play("smash")
			"plea":
				sfx.play("dew")
			"title":
				sfx.play("win")
			"leave":
				_back_to_banyan()
	ending.events.clear()


## Chạm ở đoạn kết: trúng nút thì bấm nút, chỗ khác là sang nhịp sau.
func _ending_press(pos: Vector2) -> void:
	var f := VillageView.fit(Vector2(W, H))
	var p := (pos - (f[1] as Vector2)) / float(f[0])
	var id := "next"
	for i in range(_ehits.size() - 1, -1, -1):
		if (_ehits[i]["rect"] as Rect2).has_point(p):
			id = _ehits[i]["id"]
			break
	ending.press(id)
	_ending_events()


## Phím ở đoạn kết: Space hoặc Enter sang nhịp sau (ở màn cuối là về Gốc Đa), Esc bỏ qua.
func _ending_key(code: Key) -> void:
	if code == KEY_ENTER or code == KEY_SPACE:
		ending.press("leave" if ending.step == "soon" else "next")
	elif code == KEY_ESCAPE:
		ending.press("leave" if ending.step == "soon" else "skip")
	_ending_events()


## Giữ được Gốc Đa lần đầu: ghi huy chương và trao XP.
func _siege_won() -> void:
	sfx.play("win")
	siege.first_win = not save.siege_won
	if siege.first_win:
		var hm := village.home
		hm.reward_siege()
		hm.events.clear()
		save.siege_won = true
		save.xp = hm.xp
		save.pantry = hm.pantry
		save.save()


## Chạm ở trận cuối: nút trên cùng trúng điểm chạm; trượt ra ngoài mọi nút là bỏ chọn.
func _siege_press(pos: Vector2) -> void:
	var f := VillageView.fit(Vector2(W, H))
	var p := (pos - (f[1] as Vector2)) / float(f[0])
	var id := "none"
	for i in range(_ghits.size() - 1, -1, -1):
		if (_ghits[i]["rect"] as Rect2).has_point(p):
			id = _ghits[i]["id"]
			break
	siege.press(id)
	_siege_events()


## Phím ở trận cuối: 1..6 chọn quân, Space gọi đợt, R tung bão, P hoặc Esc tạm dừng.
func _siege_key(code: Key) -> void:
	var k := ""
	var confirm := code == KEY_ENTER or code == KEY_SPACE
	if siege.playing():
		if code == KEY_SPACE:
			k = "wave"
		elif code == KEY_R:
			k = "storm"
		elif code == KEY_ESCAPE or code == KEY_P:
			k = "pause"
		elif code >= KEY_1 and code <= KEY_6:
			k = "card%d" % (code - KEY_1)
	elif siege.phase == "help" or siege.phase == "pause":
		if confirm or code == KEY_ESCAPE or code == KEY_P:
			k = "resume"
	elif confirm:
		k = "again"
	if k != "":
		siege.press(k)
		_siege_events()


## Chạm ở đoạn đuổi bắt: giữ cúi và hai mũi tên là giữ, còn lại là bấm.
func _chase_press(index: int, pos: Vector2) -> void:
	var f := VillageView.fit(Vector2(W, H))
	var p := (pos - (f[1] as Vector2)) / float(f[0])
	for i in range(_chits.size() - 1, -1, -1):
		if not (_chits[i]["rect"] as Rect2).has_point(p):
			continue
		var id: String = _chits[i]["id"]
		if id in ["duck", "left", "right"]:
			_touches[index] = id
			return
		if id == "pause":
			_touches.clear()
		chase.press(id)
		_chase_events()
		return


## Phím ở đoạn đuổi bắt: Space, W, mũi tên lên để nhảy; S giữ cúi; A D đi trong hang.
func _chase_key(code: Key) -> void:
	var k := ""
	var confirm := code == KEY_ENTER or code == KEY_SPACE
	if chase.paused:
		if confirm or code == KEY_ESCAPE or code == KEY_P:
			k = "resume"
	elif chase.line_wait() and (confirm or code == KEY_ESCAPE):
		k = "next" if confirm else "skip"
	elif chase.playing():
		if chase.mode == "field" and confirm:
			k = "talk"
		elif code == KEY_SPACE or code == KEY_W or code == KEY_UP:
			k = "jump"
		elif code == KEY_ESCAPE or code == KEY_P:
			k = "pause"
	elif code == KEY_ESCAPE:
		k = "leave"
	if k != "":
		chase.press(k)
		_chase_events()


## Thông đường lần đầu: ghi huy chương và trao XP.
func _road_won() -> void:
	sfx.play("win")
	road.first_win = not save.road_open
	if road.first_win:
		var hm := village.home
		hm.reward_road()
		hm.events.clear()
		save.road_open = true
		save.xp = hm.xp
		save.pantry = hm.pantry
		village.road_open = true
		save.save()


## Vị trí cần điều khiển (-1..1) từ điểm chạm trong hệ 1280 x 720, tính từ tâm cần đang hiện (_djoy_at). Kéo quá
## STICK_FOLLOW thì tâm trôi theo ngón. Đẩy nhẹ cũng đi nhanh: đầy tốc độ khi kéo STICK_REACH / STICK_BOOST.
func _duel_stick(p: Vector2) -> Vector2:
	var d := p - _djoy_at
	if d.length() > DuelView.STICK_FOLLOW:
		_djoy_at = p - d.normalized() * DuelView.STICK_FOLLOW
		d = p - _djoy_at
	_djoy_knob = d / maxf(DuelView.STICK_REACH, d.length())
	return d.normalized() * minf(1.0, d.length() / DuelView.STICK_REACH * DuelView.STICK_BOOST)


## Đặt ngón xuống cần: trong vòng góc thì kéo từ vòng đó, ở chỗ trống thì cần hiện ngay dưới ngón.
func _joy_begin(p: Vector2) -> Vector2:
	_djoy_at = DuelView.STICK if p.distance_to(DuelView.STICK) <= DuelView.STICK_GRAB else p
	return _duel_stick(p)


## Chạm ở màn đánh: đổi sang hệ 1280 x 720 rồi tìm nút trên cùng. Trả về id nút cần báo cho
## mô phỏng, hoặc "" (không trúng gì, hay chỉ cầm cần điều khiển).
func _fight_press(hits: Array, index: int, pos: Vector2) -> String:
	var f := VillageView.fit(Vector2(W, H))
	var p := (pos - (f[1] as Vector2)) / float(f[0])
	for i in range(hits.size() - 1, -1, -1):
		var h: Dictionary = hits[i]
		var inside: bool = p.distance_to(h["circle"]) <= float(h["r"]) if h.has("circle") else (h["rect"] as Rect2).has_point(p)
		if not inside:
			continue
		var id: String = h["id"]
		if id == "joy" or id == "joyzone":
			_touches[index] = "joy"
			_djoy = _joy_begin(p)
			return ""
		if id in ["punch", "guard", "s0", "s1", "s2", "left", "right", "down"]:
			_touches[index] = id
		if id == "pause":
			_touches.clear()
		return id
	return ""


func _update_village(delta: float) -> void:
	_vheld = _village_held()
	village.badges.assign(Badges.earned(save))
	village.beaten.assign(save.duel_won)
	village.siege_done = save.siege_won
	village.siege_wait = _siege_held
	village.step(minf(delta, 0.06), _vheld)
	_village_events()


## Vào Chợ Lá (từ biển ở Cánh đồng).
func _open_road(from_x: float = RoadSim.MARKET_START.x, keep_touch: bool = false) -> void:
	village.mode = ""
	road.level = village.home.level()
	road.passed = save.road_open
	road.open(from_x)
	village.jr.visit("road")
	# Qua mép liền mạch thì ngón đang giữ mũi tên vẫn tính, Dế Mèn cứ thế đi tiếp.
	if not keep_touch:
		_touches.clear()
	_rhits.clear()
	screen = Scr.ROAD


func _village_events() -> void:
	for e in village.events:
		match e:
			"pickup":
				sfx.play("dew")
			"win":
				sfx.play("win")
			"swing":
				sfx.play("swing")
			"room", "climb", "click", "start":
				sfx.play("click")
			"grass":
				sfx.play("land")
			"dew":
				sfx.play("dew")
			"level":
				sfx.play("win")
			"secret":
				sfx.play("win")
				_tell("secret_letter", _back_to_village)
			"full":
				sfx.play("hit")
			"pasture":
				_transition(_open_pasture)
			"siege":
				_return_to_siege()
			"duel":
				_start_duel()
			"talk":
				# Dế đồng ở Đồi cỏ: trò chuyện (thách thức, hay hỏi thăm và dẫn tới Bãi Cỏ Sương), rồi chọn.
				sfx.play("click")
				village.mode = ""
				_chat(village.talk_id, _after_meadow_talk)
			"road":
				# Qua mép phải Cánh đồng: sang thẳng Chợ Lá, không tối màn, như từ Đồi cỏ sang Cánh đồng.
				sfx.play("click")
				_open_road(RoadSim.MARKET_ENTER, true)
	# Lưu tiến độ khi có thay đổi (túi đồ, rương, kho cỏ, sương, XP).
	var hm := village.home
	if hm.grass != save.grass or hm.dew != save.dew or hm.xp != save.xp or hm.pantry != save.pantry:
		save.grass = hm.grass
		save.dew = hm.dew
		save.xp = hm.xp
		save.pantry = hm.pantry
		save.save()
	var bag: Array[String] = []
	for k in village.bag:
		bag.append(String(k))
	bag.sort()
	var saved := save.village_bag.duplicate()
	saved.sort()
	if bag != saved or village.won != save.village_won:
		save.village_bag = bag
		save.village_won = village.won
		save.save()


## Chạm ở màn mở đầu: tìm mục trên trang nhật ký, chạm chỗ khác thì mở trang.
func _title_press(index: int, pos: Vector2) -> void:
	var f := VillageView.fit(Vector2(W, H))
	var p := (pos - (f[1] as Vector2)) / float(f[0])
	var id := "tap"
	for i in range(_thits.size() - 1, -1, -1):
		if (_thits[i]["rect"] as Rect2).has_point(p):
			id = _thits[i]["id"]
			break
	if id != "tap":
		sfx.play("click")
		# Giữ nút để nút đổi sang hình nhấn xuống (nhả ngón thì _touches tự xóa).
		_touches[index] = id
	title.press(id)
	_title_events()


func _title_events() -> void:
	for e in title.events:
		match e:
			"play":
				if save.intro_seen:
					_transition(_leave_title)
				else:
					_tell("prologue", _after_prologue)
			"lang", "sound":
				_on_button(e)
			"studio":
				OS.shell_open(TitleView.STUDIO_URL)
			"policy_web":
				OS.shell_open(TitleView.POLICY_URL)
	title.events.clear()


## Xem xong đoạn mở đầu thì vào làng, lần sau không chiếu lại.
func _after_prologue() -> void:
	save.intro_seen = true
	save.save()
	_leave_title()


func _leave_title() -> void:
	screen = Scr.VILLAGE


## Chạm ở Làng Dế: đổi sang hệ 1280 x 720 rồi tìm nút.
func _village_press(index: int, pos: Vector2) -> void:
	if village.mode == "cavemap":
		if village.book_ready():
			_map_press(index, pos)
		return
	var f := VillageView.fit(Vector2(W, H))
	var p := (pos - (f[1] as Vector2)) / float(f[0])
	for i in range(_vhits.size() - 1, -1, -1):
		if (_vhits[i]["rect"] as Rect2).has_point(p):
			var id: String = _vhits[i]["id"]
			match id:
				"lang", "sound", "home":
					_on_button(id)
					return
			if id in ["left", "right", "down"]:
				_touches[index] = id
			village.press(id)
			_village_events()
			return


## Ngón tay trượt: kéo cần điều khiển ở võ đài, hoặc đổi nút trên cụm mũi tên ở làng.
func _village_drag(index: int, pos: Vector2) -> void:
	if village.mode == "cavemap":
		_map_drag(index, pos)
		return
	if not _touches.has(index):
		return
	var f := VillageView.fit(Vector2(W, H))
	var p := (pos - (f[1] as Vector2)) / float(f[0])
	if (screen == Scr.DUEL or screen == Scr.ROAD or screen == Scr.PASTURE) and _touches[index] == "joy":
		_djoy = _duel_stick(p)
		return
	if screen == Scr.DUEL:
		return
	if screen == Scr.CHASE or screen == Scr.ROAD:
		# Ngón trượt qua lại giữa hai mũi tên (trong hang, trên cánh đồng, ở chợ).
		if _touches[index] in ["left", "right"]:
			for h in (_chits if screen == Scr.CHASE else _rhits):
				if String(h["id"]) in ["left", "right"] and (h["rect"] as Rect2).has_point(p):
					_touches[index] = String(h["id"])
		return
	if screen != Scr.VILLAGE or village.mode != "":
		return
	var role := ""
	for h in _vhits:
		if String(h["id"]) in ["left", "right", "down"] and (h["rect"] as Rect2).grow(DRAG_SLACK).has_point(p):
			role = String(h["id"])
			break
	if role == "":
		_touches.erase(index)
	else:
		_touches[index] = role


# ------------------------------------------------------------------ hạt

# ------------------------------------------------------------------ đầu vào

## Các ngón đang chạm vào khung xem bản đồ hang phóng to: vị trí lúc đặt, vị trí gần nhất, đã kéo chưa, nút/chấm lúc đặt.
var _mapt := {}


func _map_scene(pos: Vector2) -> Vector2:
	var f := VillageView.fit(Vector2(W, H))
	return (pos - (f[1] as Vector2)) / float(f[0])


## Chạm ở bản đồ hang phóng to: nút (đóng, +, −) chạy ngay; chạm trong khung xem thì chờ xem là chạm hay kéo.
func _map_press(index: int, pos: Vector2) -> void:
	var p := _map_scene(pos)
	var id := ""
	for i in range(_vhits.size() - 1, -1, -1):
		if (_vhits[i]["rect"] as Rect2).has_point(p):
			id = String(_vhits[i]["id"])
			break
	if id == "" or id == "mapview" or id.begins_with("go-"):
		_mapt[index] = {"start": p, "last": p, "moved": false, "hit": "" if id == "mapview" else id}
		return
	village.press(id)
	_village_events()


func _map_drag(index: int, pos: Vector2) -> void:
	if not _mapt.has(index):
		return
	var p := _map_scene(pos)
	var t: Dictionary = _mapt[index]
	if not bool(t["moved"]) and (p - (t["start"] as Vector2)).length() > 14.0:
		t["moved"] = true
	if _mapt.size() >= 2:
		# Hai ngón: khoảng cách đổi thì phóng/thu quanh điểm giữa hai ngón.
		var ks := _mapt.keys()
		var other: Dictionary = _mapt[ks[1] if ks[0] == index else ks[0]]
		var old_d := (t["last"] as Vector2).distance_to(other["last"] as Vector2)
		var new_d := p.distance_to(other["last"] as Vector2)
		if old_d > 20.0 and new_d > 20.0:
			var mid := (p + (other["last"] as Vector2)) * 0.5
			village.jr.map_zoom_by(new_d / old_d, _screen_to_map(mid))
		t["moved"] = true
		other["moved"] = true
	elif bool(t["moved"]):
		village.jr.map_drag((p - (t["last"] as Vector2)) / JournalView.map_scale(village.jr))
	t["last"] = p


func _screen_to_map(p: Vector2) -> Vector2:
	var jr := village.jr
	return jr.map_pan + (p - JournalView.MAP_VIEW.get_center()) / JournalView.map_scale(jr)


## Nhấc ngón: chạm yên trên một chấm phòng thì đến phòng đó.
func _map_release(index: int) -> void:
	if not _mapt.has(index):
		return
	var t: Dictionary = _mapt[index]
	_mapt.erase(index)
	if not bool(t["moved"]) and String(t["hit"]) != "" and village.mode == "cavemap":
		village.press(String(t["hit"]))
		_village_events()


func _has_role(role: String) -> bool:
	for k in _touches:
		if _touches[k] == role:
			return true
	return false


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		if te.pressed:
			_on_press(te.index, te.position)
		else:
			_touches.erase(te.index)
			_map_release(te.index)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var me := event as InputEventMouseButton
		if me.pressed:
			_on_press(100, me.position)
		else:
			_touches.erase(100)
			_map_release(100)
	elif event is InputEventMouseButton and screen == Scr.VILLAGE and village.mode == "cavemap" and (event as InputEventMouseButton).pressed \
			and (event as InputEventMouseButton).button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var wb := event as InputEventMouseButton
		village.jr.map_zoom_by(1.2 if wb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.2, _screen_to_map(_map_scene(wb.position)))
	elif event is InputEventScreenDrag:
		var de := event as InputEventScreenDrag
		_village_drag(de.index, de.position)
	elif event is InputEventMouseMotion and (_touches.has(100) or _mapt.has(100)):
		_village_drag(100, (event as InputEventMouseMotion).position)
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			_on_key(ke.physical_keycode)


func _on_key(code: Key) -> void:
	if _fade_phase == 1:
		return
	if chat.is_open() and screen in [Scr.VILLAGE, Scr.CHASE]:
		var ck := {KEY_1: "c0", KEY_2: "c1", KEY_3: "c2", KEY_ENTER: "c0", KEY_SPACE: "c0", KEY_E: "c0", KEY_ESCAPE: "close"}.get(code, "") as String
		if ck != "":
			chat.press(ck)
			_chat_events()
		return
	match screen:
		Scr.DUEL:
			var dk := ""
			match code:
				KEY_J, KEY_X:
					dk = "punch"
				KEY_Q, KEY_1:
					dk = "s0"
				KEY_E, KEY_2:
					dk = "s1"
				KEY_R, KEY_3:
					dk = "s2"
				KEY_ENTER:
					dk = "start" if duel.page in ["ready", "help", "result"] else ""
				KEY_ESCAPE:
					dk = {"fight": "pause", "pause": "resume", "ready": "home"}.get(duel.page, "ready")
			if dk != "":
				duel.press(dk)
				_duel_events()
		Scr.ROAD:
			_road_key(code)
		Scr.PASTURE:
			if code == KEY_ESCAPE or code == KEY_ENTER:
				pasture.press("leave")
			elif code == KEY_R:
				pasture.press("again")
			_pasture_events()
		Scr.CHASE:
			_chase_key(code)
		Scr.SIEGE:
			_siege_key(code)
		Scr.ENDING:
			_ending_key(code)
		Scr.STORY:
			if _fade_phase != 0:
				return
			if code == KEY_ENTER or code == KEY_SPACE or code == KEY_KP_ENTER:
				story.press("next")
			elif code == KEY_ESCAPE:
				story.press("skip")
			_story_events()
		Scr.TITLE:
			match code:
				KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
					title.press("play")
				KEY_ESCAPE, KEY_BACKSPACE:
					title.press("back")
			_title_events()
		Scr.VILLAGE:
			var k := ""
			if village.book_open() and code in [KEY_TAB, KEY_LEFT, KEY_RIGHT]:
				# Lật qua lại giữa các tab của sổ Nhật ký.
				village.flip_tab(-1 if code == KEY_LEFT else 1)
				_village_events()
				return
			match code:
				KEY_UP, KEY_SPACE, KEY_W:
					k = "up"
				KEY_DOWN, KEY_S:
					k = "down"
				KEY_E, KEY_ENTER:
					k = "hand"
				KEY_M:
					k = "map"
				KEY_B:
					k = "bag"
				KEY_H:
					k = "badges"
				KEY_Q:
					k = "quest"
				KEY_C:
					k = "shop"
				KEY_N:
					k = "journal"
				KEY_J, KEY_X:
					k = "punch"
				KEY_K, KEY_Z:
					k = "kick"
				KEY_ESCAPE, KEY_P:
					k = "pause"
			if k != "":
				village.press(k)
				_village_events()


## Phím ở Lối về Chợ Lá: WASD hoặc mũi tên đi, E bấm bàn tay, Enter đọc tiếp, 1 2 chọn lời,
## J Q E R đánh.
func _road_key(code: Key) -> void:
	var k := ""
	var confirm := code == KEY_ENTER or code == KEY_SPACE
	var num := int(code) - int(KEY_1)
	match road.mode:
		"market":
			if confirm or code == KEY_E:
				k = "enter" if road.asked else "talk"
			elif code == KEY_W or code == KEY_UP:
				k = "up"
		"trap", "free":
			if confirm or code == KEY_E or code == KEY_J:
				k = "use"
		"talk":
			if road.page == 3:
				if num == 0 or num == 1:
					k = "call" if num == 0 else "dare"
			elif confirm:
				k = "next"
		"live":
			if code == KEY_ESCAPE:
				k = "pause"
			else:
				k = {KEY_J: "punch", KEY_X: "punch", KEY_Q: "s0", KEY_E: "s1", KEY_R: "s2"}.get(code, "")
		"pause":
			if code == KEY_ESCAPE or confirm:
				k = "resume"
		"lost":
			if confirm:
				k = "retry"
		"won":
			if confirm:
				k = "onward"
	if k == "" and code == KEY_ESCAPE:
		k = "leave"
	if k != "":
		_road_press(k)


## Nút ở Lối về Chợ Lá. Vào dốc nhện (từ chợ 2D sang dốc 2,5D) thì tối màn rồi mới đổi.
func _road_press(k: String) -> void:
	if k == "enter" and road.mode == "market" and road.asked:
		_transition(func() -> void:
			road.press("enter")
			_road_events())
		return
	road.press(k)
	_road_events()


func _on_press(index: int, pos: Vector2) -> void:
	if _fade_phase == 1:
		return
	if chat.is_open() and screen in [Scr.VILLAGE, Scr.CHASE]:
		_chat_press(pos)
		return
	match screen:
		Scr.TITLE:
			_title_press(index, pos)
		Scr.VILLAGE:
			_village_press(index, pos)
		Scr.DUEL:
			var id := _fight_press(_dhits, index, pos)
			if id != "":
				duel.press(id)
				_duel_events()
		Scr.ROAD:
			var id := _fight_press(_rhits, index, pos)
			if id != "":
				_road_press(id)
		Scr.PASTURE:
			_pasture_press(index, pos)
		Scr.CHASE:
			_chase_press(index, pos)
		Scr.SIEGE:
			_siege_press(pos)
		Scr.ENDING:
			_ending_press(pos)
		Scr.STORY:
			_story_press(pos)


func _on_button(id: String) -> void:
	match id:
		"lang":
			Lang.current = (Lang.current + 1) % Lang.CODES.size()
			save.lang = Lang.current
			save.save()
		"sound":
			save.sound = not save.sound
			sfx.enabled = save.sound
			save.save()
		"village":
			screen = Scr.VILLAGE
		"home":
			village.mode = ""
			village.enter("home", 350.0)
			screen = Scr.VILLAGE


# ------------------------------------------------------------------ vẽ

func _draw() -> void:
	Kit.light = false
	Kit.on_button = false
	match screen:
		Scr.LOAD:
			var lf := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(lf[1], 0.0, Vector2(lf[0], lf[0]))
			LoadView.draw(self, _load_base + (1.0 - _load_base) * _load_p, _load_t)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_draw_letterbox(lf)
		Scr.TITLE:
			var tf := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(tf[1], 0.0, Vector2(tf[0], tf[0]))
			_thits.clear()
			var th := {}
			for k in _touches:
				th[_touches[k]] = true
			# Ảnh tải mờ đi trước, logo và nút của bìa hiện sau (hai đoạn gối nhau một chút).
			TitleView.intro = 1.0 - smoothstep(0.0, 0.7, _load_xfade) if _load_xfade > 0.0 else 1.0
			TitleView.draw(self, font, title, th, _thits, save.sound, Badges.earned(save))
			if _load_xfade > 0.0:
				LoadView.draw(self, 1.0, _load_t, smoothstep(0.3, 1.0, _load_xfade))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_draw_letterbox(tf)
		Scr.VILLAGE:
			var f := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(f[1], 0.0, Vector2(f[0], f[0]))
			_vhits.clear()
			JournalView.screen = Transform2D(0.0, Vector2(f[0], f[0]), 0.0, f[1])
			VillageView.draw(self, font, village, _vheld, _vhits, save.sound)
			_draw_chat(Transform2D(0.0, Vector2(f[0], f[0]), 0.0, f[1]), VillageView.rival_head(village, village.rival) if chat.is_open() and village.talk_id != "" and village.spot_x("duel%d" % village.rival) > -1000.0 else Vector2.ZERO)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		Scr.DUEL:
			var df := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(df[1], 0.0, Vector2(df[0], df[0]))
			_dhits.clear()
			DuelView.draw(self, font, duel, _dheld, _dhits, Transform2D(0.0, Vector2(df[0], df[0]), 0.0, df[1]))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		Scr.ROAD:
			var rf := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(rf[1], 0.0, Vector2(rf[0], rf[0]))
			_rhits.clear()
			RoadView.draw(self, font, road, _rheld, _rhits, Transform2D(0.0, Vector2(rf[0], rf[0]), 0.0, rf[1]))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_draw_letterbox(rf)
		Scr.PASTURE:
			var pf := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(pf[1], 0.0, Vector2(pf[0], pf[0]))
			_phits.clear()
			PastureView.draw(self, font, pasture, _pheld, _phits, Transform2D(0.0, Vector2(pf[0], pf[0]), 0.0, pf[1]))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_draw_letterbox(pf)
		Scr.CHASE:
			var cf := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(cf[1], 0.0, Vector2(cf[0], cf[0]))
			_chits.clear()
			ChaseView.draw(self, font, chase, _cheld, _chits, Transform2D(0.0, Vector2(cf[0], cf[0]), 0.0, cf[1]))
			_draw_chat(Transform2D(0.0, Vector2(cf[0], cf[0]), 0.0, cf[1]), ChaseView.cricket_head(chase))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_draw_letterbox(cf)
		Scr.SIEGE:
			var sf := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(sf[1], 0.0, Vector2(sf[0], sf[0]))
			_ghits.clear()
			SiegeView.draw(self, font, siege, _ghits, Transform2D(0.0, Vector2(sf[0], sf[0]), 0.0, sf[1]))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_draw_letterbox(sf)
		Scr.STORY:
			var yf := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(yf[1], 0.0, Vector2(yf[0], yf[0]))
			_shits.clear()
			StoryView.draw(self, font, story, _shits, Transform2D(0.0, Vector2(yf[0], yf[0]), 0.0, yf[1]))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_draw_letterbox(yf)
		Scr.ENDING:
			var ef := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(ef[1], 0.0, Vector2(ef[0], ef[0]))
			_ehits.clear()
			EndingView.draw(self, font, ending, _ehits, Transform2D(0.0, Vector2(ef[0], ef[0]), 0.0, ef[1]))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_draw_letterbox(ef)
	if _fade_a > 0.0:
		draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.035, 0.02, _fade_a))


## Bong bóng nói chuyện trên đầu NPC (nếu đang mở).
func _draw_chat(xform: Transform2D, head: Vector2) -> void:
	_chathits.clear()
	if not chat.is_open():
		return
	DuelView.begin(xform)
	DuelView._set_local(self, Transform2D.IDENTITY)
	ChatView.draw(self, font, chat, head, _chathits)


## Che phần ảnh tràn ra ngoài khung 1280 x 720 (cảnh cuộn, nhân vật bay ra ngoài).
func _draw_letterbox(f: Array) -> void:
	var at: Vector2 = f[1]
	if at.x > 0.5:
		draw_rect(Rect2(0, 0, at.x, H), Color.BLACK)
		draw_rect(Rect2(W - at.x, 0, at.x, H), Color.BLACK)
	if at.y > 0.5:
		draw_rect(Rect2(0, 0, W, at.y), Color.BLACK)
		draw_rect(Rect2(0, H - at.y, W, at.y), Color.BLACK)

