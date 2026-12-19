extends Node2D
## Điều phối game: bản đồ du ký, màn giới thiệu chương, phần chạy, tạm dừng và
## kết quả. Luật chơi nằm trong sim.gd; vẽ nhân vật, nền và bản đồ ở art.gd và
## map_art.gd. File này lo đầu vào (chạm, phím), giao diện và hiệu ứng.

enum Scr { MAP, INTRO, PLAY, PAUSE, END, VILLAGE, DUEL, ROAD, CHASE, SIEGE, ENDING, PASTURE, TITLE }

const FIXED_DT := 1.0 / 120.0
const END_DELAY := 1.0

var font: Font = preload("res://ui/Exo2.ttf")
var save := SaveData.new()
var sfx: Sfx
var map_layer: Node2D

var screen := Scr.VILLAGE
## Màn mở đầu (ảnh nền + trang nhật ký trượt từ phải); kiểm thử đặt skip_title để vào thẳng làng.
var title: TitleSim
var skip_title := false
var _thits: Array = []
var sim: RunSim
var chapter := 0
var seed_override := -1

## Bản đồ: Dế Mèn đứng ở điểm map_at, đi dọc `route` khi đổi chương.
var map_at := "home"
var route := PackedVector2Array()
var route_len := 0.0
var route_pos := 0.0
var travel_to := -1
var map_scale := 1.0
var toast := ""
var toast_time := 0.0
## Chuyển cảnh vào, ra điểm đến riêng (màn 2,5D, Chợ Lá): tối dần, đổi màn, sáng dần. Pha 1 là đang tối dần (màn cũ đứng yên).
const FADE_TIME := 0.22
var _fade_phase := 0
var _fade_a := 0.0
var _fade_cb := Callable()

var W := 960.0
var H := 540.0
var ground_y := 430.0
var t := 0.0
var _acc := 0.0
var _end_timer := -1.0
var _new_best := false
var _shake := 0.0
var _buttons: Array[Dictionary] = []
var _touches := {}
var _jump_flag := false
var _attack_flag := false
var _particles: Array[Dictionary] = []
var _styles := {}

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
var _ehits: Array = []
## Cần điều khiển ở võ đài và ở Lối về Chợ Lá (-1..1).
var _djoy := Vector2.ZERO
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
	map_layer = preload("res://map_layer.gd").new()
	map_layer.z_index = -1
	add_child(map_layer)
	# Cho phép chụp thẳng một màn khi kiểm thử: --screen=play --chapter=2
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--chapter="):
			chapter = clampi(int(a.get_slice("=", 1)), 0, Chapters.count() - 1)
		if a == "--screen=intro":
			screen = Scr.INTRO
		elif a == "--screen=play":
			_start_run()
	village = VillageSim.new()
	duel = DuelSim.new()
	duel.won.assign(save.duel_won)
	road = RoadSim.new()
	pasture = PastureSim.new()
	chase = ChaseSim.new()
	siege = SiegeSim.new()
	ending = EndingSim.new()
	village.road_open = save.road_open
	village.home.grass = save.grass
	village.home.dew = save.dew
	village.home.xp = save.xp
	for k in save.village_bag:
		village.bag[k] = true
	village.won = save.village_won
	pasture.home = village.home
	title = TitleSim.new()
	title.has_progress = save.xp > 0 or not save.village_bag.is_empty() or save.stars.any(func(n): return n > 0)
	if not skip_title and screen == Scr.VILLAGE:
		screen = Scr.TITLE
	_layout()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if screen == Scr.PLAY:
			screen = Scr.PAUSE
		elif screen == Scr.DUEL:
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
	ground_y = H - 110.0
	map_scale = clampf(maxf(W / MapArt.W, H / MapArt.H), 0.05, H / 640.0)
	map_layer.position = size * 0.5 - Vector2(800.0, 410.0) * map_scale
	map_layer.scale = Vector2(map_scale, map_scale)
	map_layer.visible = screen == Scr.MAP or screen == Scr.INTRO


func _process(delta: float) -> void:
	t += delta
	_layout()
	if _fade_phase != 0:
		_fade_step(delta)
		if _fade_phase == 1:
			queue_redraw()
			return
	toast_time = maxf(0.0, toast_time - delta)
	_shake = maxf(0.0, _shake - delta * 1.6)
	_update_particles(delta)
	match screen:
		Scr.MAP:
			_update_travel(delta)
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
		Scr.PLAY:
			_update_play(delta)
	queue_redraw()


## Các nút đang giữ ở Làng Dế: bàn phím hoặc chạm.
func _village_held() -> Dictionary:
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
	var dir := _djoy
	if dir == Vector2.ZERO:
		var kx := int(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - int(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
		var ky := int(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - int(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
		dir = Vector2(kx, ky)
	return {
		"dir": dir,
		"joy": _djoy,
		"punch": _has_role("punch") or Input.is_physical_key_pressed(KEY_J) or Input.is_physical_key_pressed(KEY_X),
		"guard": _has_role("guard") or Input.is_physical_key_pressed(KEY_K) or Input.is_physical_key_pressed(KEY_SPACE),
		"s0": _has_role("s0"), "s1": _has_role("s1"), "s2": _has_role("s2"),
	}


## Cất kho cỏ, sương, XP vào file lưu khi có đổi.
func _save_stock() -> void:
	var hm := village.home
	if hm.grass != save.grass or hm.dew != save.dew or hm.xp != save.xp:
		save.grass = hm.grass
		save.dew = hm.dew
		save.xp = hm.xp
		save.save()


func _update_duel(delta: float) -> void:
	_dheld = _fight_held()
	duel.level = village.home.level()
	duel.have = [village.home.grass, village.home.dew]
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
				screen = Scr.VILLAGE
	duel.events.clear()


## Hết trận: thắng thì cất thưởng vào kho hang rồi lưu; bảng kết quả luôn hiện kho hiện tại.
func _duel_over(victory: bool) -> void:
	sfx.play("win" if victory else "lost")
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
		save.duel_won.assign(duel.won)
		save.save()
	duel.stock = {"grass": hm.grass, "dew": hm.dew, "cap": hm.cap(), "got_grass": hm.grass - grass0, "got_dew": hm.dew - dew0}


## Bãi Cỏ Sương: cần điều khiển (hoặc WASD, mũi tên) như các map 2.5D khác.
func _update_pasture(delta: float) -> void:
	_pheld = _fight_held()
	pasture.step(minf(delta, 0.06), _pheld)
	_pasture_events()


## Đổi màn có chuyển cảnh: tối dần, gọi `cb` (đổi màn), rồi sáng dần. Đang chuyển thì bỏ qua lệnh mới.
func _transition(cb: Callable) -> void:
	if _fade_phase != 0:
		return
	_fade_cb = cb
	_fade_phase = 1
	_fade_a = 0.0
	_touches.clear()


func _fade_step(delta: float) -> void:
	if _fade_phase == 1:
		_fade_a = minf(1.0, _fade_a + delta / FADE_TIME)
		if _fade_a >= 1.0:
			_fade_cb.call()
			_fade_phase = 2
	else:
		_fade_a = maxf(0.0, _fade_a - delta / FADE_TIME)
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
	screen = Scr.PASTURE


func _pasture_events() -> void:
	for e in pasture.events:
		match e:
			"click":
				sfx.play("click")
			"grass":
				sfx.play("land")
			"dew":
				sfx.play("dew")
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


func _update_road(delta: float) -> void:
	_rheld = _fight_held()
	if road.mode == "market":
		# Chợ là đường thẳng: hai mũi tên của bộ nút, hoặc A D.
		var left := _has_role("left") or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)
		var right := _has_role("right") or Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)
		_rheld["left"] = left
		_rheld["right"] = right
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
			"onward":
				sfx.play("click")
				_touches.clear()
				_chits.clear()
				chase.open()
				screen = Scr.CHASE
			"leave":
				_to_banyan()
	road.events.clear()


## Rời Chợ Lá hay đoạn đuổi bắt: về Gốc Đa, đứng cạnh cửa Chợ Lá.
func _to_banyan() -> void:
	_transition(_to_banyan_now)


func _to_banyan_now() -> void:
	sfx.play("click")
	_touches.clear()
	var back: Array = VillageSim.RETURN_AT["road"]
	village.enter(String(back[0]), float(back[1]))
	village.dir = "left"
	screen = Scr.VILLAGE


func _update_chase(delta: float) -> void:
	_cheld = {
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
				sfx.play("dew")
				_touches.clear()
			"siege":
				_open_siege()
			"ending":
				_open_ending()
			"leave":
				_to_banyan()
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
		save.save()


## Vào trận cuối. Cây được tặng theo hành trình: thông Chợ Lá được Gai dẻ và Hoa sương, qua đoạn
## đuổi bắt được Nấm lửa.
func _open_siege() -> void:
	sfx.play("click")
	_touches.clear()
	var road_seed := int(save.road_open)
	siege.open([road_seed, road_seed, int(chase.arrived() or save.chase_done)])
	_ghits.clear()
	screen = Scr.SIEGE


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
				_open_ending()
			"leave":
				_to_banyan()
	siege.events.clear()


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
				_to_banyan()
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
	elif code == KEY_ESCAPE:
		k = "leave"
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
	elif chase.playing():
		if code == KEY_SPACE or code == KEY_W or code == KEY_UP:
			k = "jump"
		elif code == KEY_ESCAPE or code == KEY_P:
			k = "pause"
	elif chase.mode == "brief" and confirm:
		k = "run"
	elif chase.mode == "chapter" and confirm:
		k = "walk"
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
		village.road_open = true
		save.save()


## Vị trí cần điều khiển (-1..1) từ điểm chạm trong hệ 1280 x 720.
func _duel_stick(p: Vector2) -> Vector2:
	var d := p - DuelView.STICK
	return d / maxf(DuelView.STICK_REACH, d.length())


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
		if id == "joy":
			_touches[index] = id
			_djoy = _duel_stick(p)
			return ""
		if id in ["punch", "guard", "s0", "s1", "s2", "left", "right"]:
			_touches[index] = id
		if id == "pause":
			_touches.clear()
		return id
	return ""


func _update_village(delta: float) -> void:
	_vheld = _village_held()
	village.stars.assign(save.stars)
	village.beaten.assign(save.duel_won)
	village.step(minf(delta, 0.06), _vheld)
	_village_events()


## Vào Lối về Chợ Lá (từ cửa ở Gốc Đa).
func _open_road() -> void:
	village.mode = ""
	road.level = village.home.level()
	road.passed = save.road_open
	road.open()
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
			"full":
				sfx.play("hit")
			"adventure":
				sfx.play("click")
				village.mode = ""
				screen = Scr.MAP
			"pasture":
				_transition(_open_pasture)
			"duel":
				sfx.play("click")
				village.mode = ""
				duel.won.assign(save.duel_won)
				duel.level = village.home.level()
				duel.open_arena(village.rival)
				_touches.clear()
				screen = Scr.DUEL
			"road":
				sfx.play("click")
				_transition(_open_road)
	# Lưu tiến độ khi có thay đổi (túi đồ, rương, kho cỏ, sương, XP).
	var hm := village.home
	if hm.grass != save.grass or hm.dew != save.dew or hm.xp != save.xp:
		save.grass = hm.grass
		save.dew = hm.dew
		save.xp = hm.xp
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
func _title_press(pos: Vector2) -> void:
	var f := VillageView.fit(Vector2(W, H))
	var p := (pos - (f[1] as Vector2)) / float(f[0])
	var id := "tap"
	for i in range(_thits.size() - 1, -1, -1):
		if (_thits[i]["rect"] as Rect2).has_point(p):
			id = _thits[i]["id"]
			break
	if id != "tap":
		sfx.play("click")
	title.press(id)
	_title_events()


func _title_events() -> void:
	for e in title.events:
		match e:
			"play":
				_transition(_leave_title)
			"lang", "sound":
				_on_button(e)
			"studio":
				OS.shell_open(TitleView.STUDIO_URL)
			"policy_web":
				OS.shell_open(TitleView.POLICY_URL)
	title.events.clear()


func _leave_title() -> void:
	screen = Scr.VILLAGE


## Chạm ở Làng Dế: đổi sang hệ 1280 x 720 rồi tìm nút.
func _village_press(index: int, pos: Vector2) -> void:
	var f := VillageView.fit(Vector2(W, H))
	var p := (pos - (f[1] as Vector2)) / float(f[0])
	for i in range(_vhits.size() - 1, -1, -1):
		if (_vhits[i]["rect"] as Rect2).has_point(p):
			var id: String = _vhits[i]["id"]
			match id:
				"adventure":
					village.mode = ""
					sfx.play("click")
					screen = Scr.MAP
					return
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


func _update_travel(delta: float) -> void:
	if travel_to < 0:
		return
	route_pos += 520.0 * delta
	if route_pos >= route_len:
		map_at = MapArt.chapter_id(travel_to)
		chapter = travel_to
		travel_to = -1
		screen = Scr.INTRO


func _update_play(delta: float) -> void:
	if sim.status != RunSim.Status.PLAYING:
		_end_timer += delta
		if _end_timer >= END_DELAY:
			_finish_run()
		return
	_acc += minf(delta, 0.05)
	var jump_held := _has_role("jump") or Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W)
	var duck := _has_role("duck") or Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S)
	var steps := 0
	while _acc >= FIXED_DT and steps < 8:
		sim.step(FIXED_DT, _jump_flag, jump_held, duck, _attack_flag)
		_jump_flag = false
		_attack_flag = false
		_handle_events()
		_acc -= FIXED_DT
		steps += 1
		if sim.status != RunSim.Status.PLAYING:
			_end_timer = 0.0
			break


func _handle_events() -> void:
	var feet := Vector2(RunSim.PLAYER_X, ground_y - sim.h)
	for e in sim.events:
		match e:
			"jump":
				sfx.play("jump")
				_burst(Vector2(RunSim.PLAYER_X - 10.0, ground_y), 5, Color(0.85, 0.75, 0.55, 0.8), 60.0, 4.0)
			"djump":
				sfx.play("djump")
				_burst(feet + Vector2(-6.0, 6.0), 7, Color(1, 1, 1, 0.8), 70.0, 3.5)
			"land":
				sfx.play("land")
				_burst(Vector2(RunSim.PLAYER_X, ground_y), 6, Color(0.85, 0.75, 0.55, 0.8), 80.0, 4.5)
			"dew":
				sfx.play("dew")
				_burst(feet + Vector2(10.0, -26.0), 6, Color("bff0ff"), 90.0, 3.5)
			"hit":
				sfx.play("hit")
				_shake = 0.5
				_burst(feet + Vector2(20.0, -24.0), 12, Color("ffd24a"), 160.0, 4.0)
			"swing":
				sfx.play("swing")
			"smash":
				sfx.play("smash")
				_shake = maxf(_shake, 0.22)
				var at := Vector2(RunSim.PLAYER_X + (sim.last_smash.x - (sim.scroll + RunSim.PLAYER_X)), ground_y - sim.last_smash.y)
				_burst(at, 14, Color("e8d8b0"), 190.0, 4.5)
				_burst(at, 8, Color("ffd24a"), 120.0, 3.0)
			"won":
				sfx.play("win")
			"lost":
				sfx.play("lost")
				_shake = 0.8


func _finish_run() -> void:
	_new_best = save.record_run(chapter, sim.stars(), sim.distance_m())
	village.home.reward_run(sim.dew, sim.stars() if sim.status == RunSim.Status.WON else 0)
	_village_events()
	screen = Scr.END


func _start_run() -> void:
	sim = RunSim.new(chapter, seed_override if seed_override >= 0 else randi())
	screen = Scr.PLAY
	_acc = 0.0
	_end_timer = -1.0
	_jump_flag = false
	_attack_flag = false
	_touches.clear()
	_particles.clear()
	_shake = 0.0


# ------------------------------------------------------------------ hạt

func _burst(pos: Vector2, n: int, col: Color, speed: float, size: float) -> void:
	for i in n:
		var a := randf() * TAU
		var v := Vector2(cos(a), sin(a) * 0.8 - 0.4) * speed * randf_range(0.4, 1.0)
		var life := randf_range(0.3, 0.6)
		_particles.append({"pos": pos, "vel": v, "life": life, "max": life, "color": col, "size": size})


func _update_particles(delta: float) -> void:
	var keep: Array[Dictionary] = []
	for p in _particles:
		p["life"] = float(p["life"]) - delta
		if float(p["life"]) <= 0.0:
			continue
		var v: Vector2 = p["vel"]
		v.y += 380.0 * delta
		p["vel"] = v
		p["pos"] = (p["pos"] as Vector2) + v * delta
		keep.append(p)
	_particles = keep


# ------------------------------------------------------------------ đầu vào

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
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var me := event as InputEventMouseButton
		if me.pressed:
			_on_press(100, me.position)
		else:
			_touches.erase(100)
	elif event is InputEventScreenDrag:
		var de := event as InputEventScreenDrag
		_village_drag(de.index, de.position)
	elif event is InputEventMouseMotion and _touches.has(100):
		_village_drag(100, (event as InputEventMouseMotion).position)
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			_on_key(ke.physical_keycode)


func _on_key(code: Key) -> void:
	if _fade_phase == 1:
		return
	# Phím tắt cho bản debug: F1..F5 vào thẳng chương, F9 mở khóa tất cả.
	if OS.is_debug_build():
		if code >= KEY_F1 and code < KEY_F1 + Chapters.count():
			chapter = code - KEY_F1
			seed_override = 5
			_start_run()
			return
		if code == KEY_F9:
			save.persist = false
			for i in save.stars.size():
				save.stars[i] = maxi(save.stars[i], 1)
			return
	match screen:
		Scr.PLAY:
			if code == KEY_SPACE or code == KEY_UP or code == KEY_W:
				_jump_flag = true
			elif code == KEY_J or code == KEY_K or code == KEY_X or code == KEY_Z:
				_attack_flag = true
			elif code == KEY_ESCAPE or code == KEY_P:
				screen = Scr.PAUSE
		Scr.PAUSE:
			if code == KEY_ESCAPE or code == KEY_P or code == KEY_SPACE:
				screen = Scr.PLAY
		Scr.INTRO:
			if code == KEY_SPACE or code == KEY_ENTER or code == KEY_UP:
				_start_run()
			elif code == KEY_ESCAPE:
				screen = Scr.MAP
		Scr.END:
			if code == KEY_SPACE or code == KEY_ENTER:
				_start_run()
			elif code == KEY_ESCAPE:
				screen = Scr.MAP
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
		Scr.TITLE:
			match code:
				KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
					title.press("play" if title.open and title.page == "menu" else "tap")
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
				KEY_J, KEY_X:
					k = "punch"
				KEY_K, KEY_Z:
					k = "kick"
				KEY_ESCAPE, KEY_P:
					k = "pause"
			if k != "":
				village.press(k)
				_village_events()
		Scr.MAP:
			if code >= KEY_1 and code < KEY_1 + Chapters.count():
				_choose_chapter(code - KEY_1)


## Phím ở Lối về Chợ Lá: WASD hoặc mũi tên đi, E bấm bàn tay, Enter đọc tiếp, 1 2 chọn lời,
## J Q E R đánh.
func _road_key(code: Key) -> void:
	var k := ""
	var confirm := code == KEY_ENTER or code == KEY_SPACE
	var num := int(code) - int(KEY_1)
	match road.mode:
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
		road.press(k)
		_road_events()


func _on_press(index: int, pos: Vector2) -> void:
	if _fade_phase == 1:
		return
	for i in range(_buttons.size() - 1, -1, -1):
		if (_buttons[i]["rect"] as Rect2).has_point(pos):
			if _buttons[i]["id"] == "attack":
				_attack_flag = true
				return
			sfx.play("click")
			_on_button(_buttons[i]["id"])
			return
	match screen:
		Scr.PLAY:
			if sim.status == RunSim.Status.PLAYING:
				if pos.x < W * 0.4:
					_touches[index] = "duck"
				else:
					_touches[index] = "jump"
					_jump_flag = true
		Scr.TITLE:
			_title_press(pos)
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
				road.press(id)
				_road_events()
		Scr.PASTURE:
			_pasture_press(index, pos)
		Scr.CHASE:
			_chase_press(index, pos)
		Scr.SIEGE:
			_siege_press(pos)
		Scr.ENDING:
			_ending_press(pos)
		Scr.INTRO:
			_start_run()
		Scr.MAP:
			var world := (pos - map_layer.position) / map_scale
			for i in Chapters.count():
				if world.distance_to(MapArt.token_pos(i)) < MapArt.HIT_R * 1.1:
					_choose_chapter(i)
					return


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
		"start", "retry":
			# Mỗi lượt chạy tốn cỏ, sương trả trước; thiếu thì ở lại, về hang nạp.
			var hm := village.home
			var cost := HomeSim.run_cost(chapter)
			if not hm.pay(cost):
				toast = Lang.lack_text(hm.lack(cost), cost, hm.grass, hm.dew)
				toast_time = 3.2
				sfx.play("hit")
				return
			hm.events.clear()
			_save_stock()
			_start_run()
		"back", "map":
			screen = Scr.MAP
		"village":
			screen = Scr.VILLAGE
		"home":
			village.mode = ""
			village.enter("home", 350.0)
			screen = Scr.VILLAGE
		"pause":
			screen = Scr.PAUSE
		"resume":
			screen = Scr.PLAY
		"next":
			chapter = mini(chapter + 1, Chapters.count() - 1)
			map_at = MapArt.chapter_id(chapter)
			screen = Scr.INTRO


func _choose_chapter(i: int) -> void:
	if travel_to >= 0:
		return
	if not save.is_unlocked(i):
		toast = Lang.t("locked")
		toast_time = 1.8
		return
	var id := MapArt.chapter_id(i)
	if id == map_at:
		chapter = i
		screen = Scr.INTRO
		return
	route = MapArt.route(map_at, id)
	route_len = MapArt.path_length(route)
	route_pos = 0.0
	travel_to = i


# ------------------------------------------------------------------ vẽ

func _draw() -> void:
	_buttons.clear()
	match screen:
		Scr.TITLE:
			var tf := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(tf[1], 0.0, Vector2(tf[0], tf[0]))
			_thits.clear()
			TitleView.draw(self, font, title, {}, _thits, save.sound, save.stars)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_draw_letterbox(tf)
		Scr.VILLAGE:
			var f := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(f[1], 0.0, Vector2(f[0], f[0]))
			_vhits.clear()
			VillageView.draw(self, font, village, _vheld, _vhits, save.sound)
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
		Scr.ENDING:
			var ef := VillageView.fit(Vector2(W, H))
			draw_rect(Rect2(0, 0, W, H), Color.BLACK)
			draw_set_transform(ef[1], 0.0, Vector2(ef[0], ef[0]))
			_ehits.clear()
			EndingView.draw(self, font, ending, _ehits, Transform2D(0.0, Vector2(ef[0], ef[0]), 0.0, ef[1]))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_draw_letterbox(ef)
		Scr.MAP:
			_draw_map()
		Scr.INTRO:
			_draw_map()
			draw_rect(Rect2(0, 0, W, H), Color(0.08, 0.04, 0.02, 0.62))
			_draw_intro()
		Scr.PLAY:
			_draw_run()
			_draw_hud()
		Scr.PAUSE:
			_draw_run()
			_draw_hud()
			draw_rect(Rect2(0, 0, W, H), Color(0.08, 0.04, 0.02, 0.6))
			_draw_pause()
		Scr.END:
			_draw_run()
			draw_rect(Rect2(0, 0, W, H), Color(0.08, 0.04, 0.02, 0.6))
			_draw_end()
	if screen in [Scr.MAP, Scr.INTRO, Scr.PAUSE, Scr.END]:
		_draw_toast()
	if _fade_a > 0.0:
		draw_rect(Rect2(0, 0, W, H), Color(0.05, 0.035, 0.02, _fade_a))


## Dòng báo ngắn giữa màn hình (chương bị khóa, thiếu cỏ, sương để chạy).
func _draw_toast() -> void:
	if toast_time <= 0.0:
		return
	var a := minf(toast_time, 0.4) / 0.4
	var w := minf(W - 24.0, font.get_string_size(toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 40.0)
	draw_rect(Rect2(W * 0.5 - w * 0.5, H - 128.0, w, 44.0), Color(0.1, 0.05, 0.02, 0.9 * a))
	_ctext(W * 0.5, H - 98.0, toast, 22, Color(1, 0.95, 0.8, a))


## Che phần ảnh tràn ra ngoài khung 1280 x 720 (cảnh cuộn, nhân vật bay ra ngoài).
func _draw_letterbox(f: Array) -> void:
	var at: Vector2 = f[1]
	if at.x > 0.5:
		draw_rect(Rect2(0, 0, at.x, H), Color.BLACK)
		draw_rect(Rect2(W - at.x, 0, at.x, H), Color.BLACK)
	if at.y > 0.5:
		draw_rect(Rect2(0, 0, W, at.y), Color.BLACK)
		draw_rect(Rect2(0, H - at.y, W, at.y), Color.BLACK)


func _style(primary: bool) -> StyleBoxFlat:
	if not _styles.has(primary):
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("f2a63a") if primary else Color(1.0, 0.95, 0.82, 0.94)
		sb.border_color = Color("5a3414")
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(16)
		sb.shadow_color = Color(0, 0, 0, 0.3)
		sb.shadow_size = 4
		sb.shadow_offset = Vector2(0, 3)
		_styles[primary] = sb
	return _styles[primary]


func _text(pos: Vector2, s: String, size: int, col: Color, outline: int = 0) -> void:
	if outline > 0:
		draw_string_outline(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(0.13, 0.06, 0.02, 0.92))
	draw_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func _ctext(cx: float, y: float, s: String, size: int, col: Color, outline: int = 0) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	_text(Vector2(cx - w * 0.5, y), s, size, col, outline)


func _button(rect: Rect2, label: String, id: String, primary: bool = false) -> void:
	draw_style_box(_style(primary), rect)
	_ctext(rect.get_center().x, rect.position.y + rect.size.y * 0.5 + 8.0, label, 24, Color("4a2a10"))
	_buttons.append({"rect": rect, "id": id})


func _draw_corner_buttons() -> void:
	_button(Rect2(W - 78.0, 14.0, 64.0, 44.0), Lang.CODES[Lang.current].to_upper(), "lang")
	var r := Rect2(W - 154.0, 14.0, 64.0, 44.0)
	draw_style_box(_style(false), r)
	_buttons.append({"rect": r, "id": "sound"})
	var c := r.get_center()
	draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -4), c + Vector2(-8, -4), c + Vector2(0, -11), c + Vector2(0, 11), c + Vector2(-8, 4), c + Vector2(-14, 4)]), Color("4a2a10"))
	if save.sound:
		draw_arc(c + Vector2(2, 0), 7.0, -0.9, 0.9, 10, Color("4a2a10"), 2.5, true)
		draw_arc(c + Vector2(2, 0), 12.0, -0.9, 0.9, 10, Color("4a2a10"), 2.5, true)
	else:
		draw_line(c + Vector2(5, -8), c + Vector2(15, 8), Color("b0301e"), 3.0, true)
		draw_line(c + Vector2(15, -8), c + Vector2(5, 8), Color("b0301e"), 3.0, true)


func _draw_map() -> void:
	var info: Array = []
	for i in Chapters.count():
		info.append({"unlocked": save.is_unlocked(i), "stars": save.stars[i], "best": save.best_endless})
	draw_set_transform(map_layer.position, 0.0, Vector2(map_scale, map_scale))
	MapArt.draw_dynamic(self, font, t, info, chapter if screen == Scr.INTRO else -1)
	_draw_traveler()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	## Tên game dài hơn khoảng giữa hai hàng nút: thu chữ cho vừa, không đè lên nút.
	var title_size := 54
	while title_size > 30 and font.get_string_size(Lang.t("title"), HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x > 590.0:
		title_size -= 2
	_ctext(W * 0.5, 62.0, Lang.t("title"), title_size, Color("fff3c8"), 12)
	if screen == Scr.MAP:
		_ctext(W * 0.5, H - 52.0, Lang.t("choose"), 22, Color("fff3c8"), 6)
		_ctext(W * 0.5, H - 22.0, Lang.t("studio"), 17, Color("f0cc92"), 5)
		_draw_corner_buttons()
		_button(Rect2(14.0, 14.0, 168.0, 44.0), Lang.t("h_home"), "home")


func _draw_traveler() -> void:
	var pos := MapArt.point(map_at)
	var dir := Vector2.RIGHT
	if travel_to >= 0:
		var r := MapArt.point_along(route, route_pos)
		pos = r[0]
		dir = r[1]
	var moving := travel_to >= 0
	Art.base_xf = Transform2D(0.0, Vector2(map_scale, map_scale), 0.0, map_layer.position)
	Art.player(self, pos.x, pos.y + 14.0, false, false, t if moving else 0.0, 0.85, dir.x < 0.0)
	Art.base_xf = Transform2D.IDENTITY


func _draw_intro() -> void:
	var pw := minf(700.0, W - 40.0)
	var ph := minf(380.0, H - 40.0)
	var r := Rect2((W - pw) * 0.5, (H - ph) * 0.5, pw, ph)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("fff1d0")
	sb.border_color = Color("5a3414")
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(22)
	draw_style_box(sb, r)
	var n := chapter + 1
	var tag := Lang.t("endless_tag") if Chapters.is_endless(chapter) else Lang.tf("chapter", [n])
	_ctext(W * 0.5, r.position.y + 46.0, tag.to_upper(), 20, Color("b0702a"))
	_ctext(W * 0.5, r.position.y + 90.0, Lang.t("ch%d_name" % n), 38, Color("4a2a10"))
	var story := Lang.t("ch%d_story" % n)
	var tw := pw - 80.0
	draw_multiline_string(font, Vector2(r.position.x + 40.0, r.position.y + 132.0), story, HORIZONTAL_ALIGNMENT_LEFT, tw, 21, -1, Color("5a3a20"))
	var sh := font.get_multiline_string_size(story, HORIZONTAL_ALIGNMENT_LEFT, tw, 21).y
	var y := r.position.y + 132.0 + sh + 18.0
	for key in ["how_jump", "how_duck", "how_attack", "how_keys"]:
		_text(Vector2(r.position.x + 40.0, y), Lang.t(key), 17, Color("7a5a3a"))
		y += 24.0
	# Chi phí lượt chạy và kho hiện có (đỏ khi không đủ).
	var hm := village.home
	var cost := HomeSim.run_cost(chapter)
	var lack_col := Color("c4452e") if not hm.can_pay(cost) else Color("7a5a3a")
	_ctext(r.end.x - 140.0, r.position.y + 40.0, Lang.cost_text(cost), 17, lack_col)
	_ctext(r.end.x - 140.0, r.position.y + 62.0, Lang.tf("have_fmt", [hm.grass, hm.dew]), 15, Color("8a6a4a"))
	var bw := 220.0
	_button(Rect2(W * 0.5 - bw * 0.5, r.end.y - 64.0, bw, 48.0), Lang.t("tap_to_run"), "start", true)
	_button(Rect2(r.position.x + 14.0, r.position.y + 14.0, 96.0, 40.0), "<", "back")


func _draw_run() -> void:
	var pal: Dictionary = sim.chapter["pal"]
	var off := Vector2.ZERO
	if _shake > 0.0:
		off = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake * 10.0
	draw_set_transform(off, 0.0, Vector2.ONE)
	Art.base_xf = Transform2D(0.0, Vector2.ONE, 0.0, off)
	Art.background(self, pal, sim.scroll, W, H, ground_y, t)
	# Vạch đích, vật cản, hạt sương.
	if sim.goal_m > 0.0:
		var fx := sim.finish_x() - sim.scroll
		if fx > -100.0 and fx < W + 100.0:
			Art.finish_gate(self, fx, ground_y, t)
	for o in sim.obstacles:
		var sx: float = float(o["x"]) - sim.scroll
		if sx > -220.0 and sx < W + 120.0:
			Art.obstacle(self, o, sx, ground_y, t, pal)
	for p in sim.pickups:
		if p["taken"]:
			continue
		var sx: float = float(p["x"]) - sim.scroll
		if sx > -30.0 and sx < W + 30.0:
			Art.dew(self, Vector2(sx, ground_y - float(p["h"])), t)
	# Chị Cốc phía sau, rồi đến Dế Mèn.
	var head_x := lerpf(-300.0, 180.0, 1.0 - sim.gap)
	if sim.gap < 0.75:
		Art.cuoc(self, head_x, ground_y, t)
	var blink := sim.invul > 0.0 and int(t * 16.0) % 2 == 0
	if not blink:
		Art.player(self, RunSim.PLAYER_X, ground_y - sim.h, sim.crouch, sim.airborne, sim.time, 1.0, false, sim.vy, sim.attack_kind if sim.attacking() else "", sim.attack_t)
	Art.particles(self, _particles)
	Art.base_xf = Transform2D.IDENTITY
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if sim.gap < 0.3 and sim.status == RunSim.Status.PLAYING:
		var pulse := 0.5 + 0.5 * sin(t * 10.0)
		draw_rect(Rect2(0, 0, W, H), Color(0.85, 0.1, 0.05, (0.3 - sim.gap) * 0.5 * pulse))


func _draw_hud() -> void:
	# Khoảng cách tới Chị Cốc.
	_text(Vector2(18.0, 30.0), Lang.t("cuoc"), 20, Color.WHITE, 6)
	var bar := Rect2(18.0, 40.0, 220.0, 16.0)
	draw_rect(bar.grow(3.0), Color(0.1, 0.05, 0.02, 0.75))
	var gc := Color("d9402e").lerp(Color("6fcf4a"), clampf(sim.gap, 0.0, 1.0))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(sim.gap, 0.0, 1.0), bar.size.y)), gc)
	# Quãng đường.
	var dist := int(sim.distance_m())
	if sim.goal_m > 0.0:
		var track := Rect2(W * 0.5 - 140.0, 30.0, 280.0, 8.0)
		draw_rect(track.grow(3.0), Color(0.1, 0.05, 0.02, 0.75))
		var k := clampf(sim.distance_m() / sim.goal_m, 0.0, 1.0)
		draw_rect(Rect2(track.position, Vector2(track.size.x * k, track.size.y)), Color("f2a63a"))
		draw_circle(track.position + Vector2(track.size.x * k, 4.0), 9.0, Color("7a3a14"))
		draw_circle(track.position + Vector2(track.size.x * k, 4.0), 5.0, Color("c47a3c"))
		_ctext(W * 0.5, 66.0, "%d / %d m" % [dist, int(sim.goal_m)], 20, Color.WHITE, 6)
	else:
		_ctext(W * 0.5, 44.0, "%d m" % dist, 30, Color.WHITE, 8)
	# Hạt sương và nút tạm dừng.
	var pr := Rect2(W - 70.0, 14.0, 56.0, 44.0)
	draw_style_box(_style(false), pr)
	_buttons.append({"rect": pr, "id": "pause"})
	draw_rect(Rect2(pr.position + Vector2(16, 12), Vector2(8, 20)), Color("4a2a10"))
	draw_rect(Rect2(pr.position + Vector2(32, 12), Vector2(8, 20)), Color("4a2a10"))
	Art.dew(self, Vector2(W - 112.0, 40.0), t)
	_text(Vector2(W - 100.0, 46.0), str(sim.dew), 26, Color.WHITE, 6)
	_draw_attack_button()


## Nút Đánh ở góc dưới bên phải; thanh tối phía trên cho biết còn nghỉ bao lâu.
func _draw_attack_button() -> void:
	var r := Rect2(W - 150.0, H - 100.0, 130.0, 70.0)
	var ready := sim.attack_rest <= 0.0 and not sim.attacking()
	var sb := _style(ready)
	draw_style_box(sb, r)
	if not ready:
		var left := clampf(sim.attack_rest / RunSim.ATTACK_REST_MISS, 0.0, 1.0) if not sim.attacking() else 1.0
		draw_rect(Rect2(r.position + Vector2(6, 6), Vector2((r.size.x - 12.0) * left, r.size.y - 12.0)), Color(0.2, 0.1, 0.04, 0.35))
	_ctext(r.get_center().x, r.position.y + 32.0, Lang.t("attack"), 24, Color("4a2a10"))
	_ctext(r.get_center().x, r.position.y + 56.0, "J", 15, Color("8a5a2b"))
	_buttons.append({"rect": r, "id": "attack"})


func _draw_pause() -> void:
	_ctext(W * 0.5, H * 0.5 - 70.0, Lang.t("pause"), 44, Color("fff3c8"), 10)
	_button(Rect2(W * 0.5 - 130.0, H * 0.5 - 36.0, 260.0, 52.0), Lang.t("resume"), "resume", true)
	_button(Rect2(W * 0.5 - 130.0, H * 0.5 + 26.0, 260.0, 52.0), Lang.t("retry"), "retry")
	_button(Rect2(W * 0.5 - 130.0, H * 0.5 + 88.0, 260.0, 52.0), Lang.t("menu"), "map")


func _draw_end() -> void:
	var won := sim.status == RunSim.Status.WON
	var pw := minf(560.0, W - 40.0)
	var ph := minf(400.0, H - 30.0)
	var r := Rect2((W - pw) * 0.5, (H - ph) * 0.5, pw, ph)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("fff1d0")
	sb.border_color = Color("5a3414")
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(22)
	draw_style_box(sb, r)
	_ctext(W * 0.5, r.position.y + 54.0, Lang.t("won_title") if won else Lang.t("lost_title"), 38, Color("4a2a10"))
	if won:
		for k in 3:
			Art.star(self, Vector2(W * 0.5 + (k - 1) * 64.0, r.position.y + 106.0), 26.0, Color("f7d24a") if k < sim.stars() else Color(0, 0, 0, 0.2))
	else:
		_ctext(W * 0.5, r.position.y + 100.0, Lang.t("ch%d_name" % (chapter + 1)), 22, Color("7a5a3a"))
	var y := r.position.y + 156.0
	_ctext(W * 0.5, y, Lang.tf("stat_dist", [int(sim.distance_m())]), 22, Color("5a3a20"))
	_ctext(W * 0.5, y + 30.0, Lang.tf("stat_dew", [sim.dew, sim.dew_total]), 22, Color("5a3a20"))
	_ctext(W * 0.5, y + 60.0, Lang.tf("stat_hits", [sim.hits]), 22, Color("5a3a20"))
	if _new_best:
		_ctext(W * 0.5, y + 92.0, Lang.t("new_best"), 24, Color("c4452e"))
	var by := r.end.y - 62.0
	var has_next := won and chapter + 1 < Chapters.count()
	if has_next:
		_button(Rect2(W * 0.5 - 250.0, by, 160.0, 48.0), Lang.t("retry"), "retry")
		_button(Rect2(W * 0.5 - 80.0, by, 160.0, 48.0), Lang.t("next"), "next", true)
		_button(Rect2(W * 0.5 + 90.0, by, 160.0, 48.0), Lang.t("menu"), "map")
	else:
		_button(Rect2(W * 0.5 - 170.0, by, 160.0, 48.0), Lang.t("retry"), "retry", true)
		_button(Rect2(W * 0.5 + 10.0, by, 160.0, 48.0), Lang.t("menu"), "map")
