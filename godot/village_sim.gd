class_name VillageSim
extends RefCounted
## Làng Dế: hang dế gồm bốn phòng nhìn ngang. Dế Mèn đi trên sàn, nhặt vật phẩm, leo thang
## giữa phòng nhạc và hầm đèn, mở bản đồ để đi nhanh. Thuần mô phỏng, không đụng đồ họa, nên
## kiểm thử được. Tọa độ theo hệ 1280 x 720 của bộ asset (art/village/manifest.json); thời gian
## hoạt ảnh tính bằng mili giây như trong file.
##
## Cách chơi (theo bản mẫu của họa sĩ): nhặt sáo ở phòng nhạc, cuộn chỉ ở xưởng may, giọt sương ở
## đồi cỏ, rồi xuống hầm đèn mở rương. Đấm, đá chỉ là hoạt ảnh trình diễn ở đây.

const MANIFEST := "res://art/village/manifest.json"
const NEED := 3
## Tốc độ đi trong làng (điểm ảnh mỗi giây; bộ asset gốc 340, chậm lại để bước chân không dồn dập) và độ dài một
## bước: nhịp chân tính theo quãng đường nên 252 / 106 = 2,4 bước mỗi giây, chân gần như không trượt.
const WALK_SPEED := 252.0
const STEP_LEN := 106.0
## Khoảng cách tối thiểu giữa hai chỗ tương tác cùng phòng, và từ chỗ tương tác tới mép phòng (theo x).
const MIN_GAP := 200.0
const EDGE_GAP := 100.0
## Mèn đi ra khỏi màn thêm chừng này (tâm ảnh cách mép) thì mới sang phòng bên cạnh, và vào phòng mới cách mép đúng chừng đó.
const EDGE_EXIT := 70.0

## Các phòng ta thêm ngoài bốn phòng của bộ asset. Phòng chưa có tranh dùng nền trống tạm
## ("plain", dựng từ nền phòng nhạc) và đồ mẫu, chờ họa sĩ vẽ.
## spots: chỗ bấm bàn tay; x theo hệ 1280 x 720. exit ra khỏi hang, cave vào hang, duelN đối thủ thứ N ngoài hang,
## read xem huy hiệu. Cỏ, sương không hái ở làng nữa. Các màn 2,5D (Bãi Cỏ Sương, Chợ Lá, sân đấu) là
## điểm đến riêng: vào qua một chỗ bấm (pasture, road, duelN) có chuyển cảnh, xong việc thì về đúng chỗ cửa đó, không có đường mòn
## xuyên qua nối 2D với 2,5D.
##
## Cách bày (có kiểm thử ở test_sim, `_test_spots`): hai chỗ tương tác cách nhau ít nhất MIN_GAP; chỗ đặt cách
## mép phòng ít nhất EDGE_GAP; đứng ở chỗ vừa tới (qua cửa, qua phòng, chọn trên bản đồ) không chạm sẵn chỗ nào,
## nên không bấm nhầm. Ngoài hang xếp từ trái sang phải theo thứ tự dùng, năm chỗ cách đều 270: ở Đồi cỏ là cửa hang thật, lối giả,
## đối thủ dễ, đối thủ khó (nạp hành trang rồi mới đấu), Bãi Cỏ Sương; ở Gốc Đa là biển đi phiêu lưu, hai đối thủ, hang nhỏ
## xuống Quán trà, rồi cửa Chợ Lá. Trong hang chỉ còn nghỉ ngơi, nhặt đồ, đọc sách và đi tìm lối lên Gốc Đa.
## left/right rỗng nghĩa là vách, đi tới đó thì dừng.
const EXTRA_ROOMS := {
	"home": {"name": "Hang của tôi", "floor": 494, "pin": [135, 250], "item": "", "label": "", "x": 0,
		"left": "", "right": "", "bg": "plain",
		"spots": [{"id": "exit", "x": 150}]},
	"tea": {"name": "Quán trà", "floor": 494, "pin": [728, 292], "item": "", "label": "", "x": 0,
		"left": "", "right": "private", "bg": "plain",
			"spots": [{"id": "leave_tea", "x": 200}, {"id": "duel2", "x": 1000}]},
	# Phòng trà riêng tư: phòng mới ở cuối Quán trà (nền trống tạm, chờ họa sĩ vẽ).
	"private": {"name": "Phòng riêng", "floor": 494, "pin": [930, 300], "item": "", "label": "", "x": 0,
		"left": "tea", "right": "", "bg": "plain"},
	# Hang giả từ Đồi cỏ: hai hang trống, Dế chũi đứng trong hang thứ hai, cuối hang là lối lên Bãi Cỏ Sương.
	"tunnel1": {"name": "Hang trống", "floor": 494, "item": "", "label": "", "x": 0,
		"left": "", "right": "tunnel2", "bg": "plain", "spots": [{"id": "out", "x": 200}]},
	"tunnel2": {"name": "Hang trống", "floor": 494, "item": "", "label": "", "x": 0,
		"left": "tunnel1", "right": "", "bg": "plain", "spots": [{"id": "duel1", "x": 560}, {"id": "pasture", "x": 1100}]},
	"bedroom": {"name": "Phòng ngủ", "floor": 494, "pin": [1127, 405], "item": "dew", "label": "Giọt sương", "x": 640,
		"left": "workshop", "right": "study", "bg": "plain"},
	"study": {"name": "Phòng đọc", "floor": 494, "pin": [1048, 554], "item": "", "label": "", "x": 0,
		"left": "bedroom", "right": "", "bg": "plain", "spots": [{"id": "read", "x": 640}]},
	"pantry": {"name": "Kho thức ăn", "floor": 494, "pin": [317, 584], "item": "", "label": "", "x": 0,
		"left": "", "right": "cellar", "bg": "plain", "spots": [{"id": "upgrade", "x": 700}]},
	"banyan": {"name": "Gốc Đa", "floor": 500, "pin": [1150, 170], "item": "", "label": "", "x": 0,
		"left": "", "right": "", "bg": "banyan",
		# Đấu trường Gốc Đa chỉ để giao đấu (Xén tóc) và tụ họp sau trận thủ thành: không có lối xuống Quán trà.
		"spots": [{"id": "duel3", "x": 640}]},
	# Cánh đồng: nối Đồi cỏ với Chợ Lá. Biển Chợ Lá ở cuối đường; nền là tranh cánh đồng của đoạn đuổi bắt.
	"field": {"name": "Cánh đồng", "floor": 510, "item": "", "label": "", "x": 0,
		"left": "meadow", "right": "", "right_go": "road", "bg": "field", "spots": []},
	# (Cánh đồng còn một chỗ ẩn "secret": nhảy ba lần thì lối xuống các phòng khóa hiện ra, xem spots().)
}
## Đổi lối đi của bốn phòng gốc: đồi cỏ nằm ngoài hang, chỉ vào hang qua cửa hang.
const LINKS := {
	"music": {"left": ""},
	# Xưởng may là cửa vào hang bí mật từ Cánh đồng: có cửa lên lại Cánh đồng; bên trái nối Phòng nhạc (rồi Hầm đèn, Kho thức ăn), bên phải nối Phòng ngủ, Phòng đọc.
	"workshop": {"right": "bedroom", "spots": [{"id": "leave_secret", "x": 600}]},
	# Đồi cỏ chật chỗ (năm chỗ bấm), nên giọt sương nhặt dời sang Quán trà.
	# Đi hết mép phải Đồi cỏ là sang Cánh đồng (khóa tới khi thắng Dế đồng); biển Bãi Cỏ Sương dời vào giữa để chỗ vừa về từ Cánh đồng không chạm sẵn biển.
	"meadow": {"left": "", "right": "field", "item": "", "label": "", "spots": [{"id": "cave", "x": 100}, {"id": "tea", "x": 370},
		{"id": "duel0", "x": 640}, {"id": "hole", "x": 910}]},
	"cellar": {"left": "pantry", "right": ""},
}
## Cửa hang: chỗ đứng sau khi đi qua.
## cave là cửa thật (cây gốc, vào Hang của tôi); hole là lối giả ở Đồi cỏ (vào hang trống), out ra lại Đồi cỏ.
## Gốc Đa là chốn riêng, không có cửa nối với Quán trà hay Phòng đọc: tới đó bằng bản đồ (sổ tay) hoặc sau các đoạn truyện.
const DOORS := {"exit": ["meadow", 225.0], "cave": ["home", 340.0], "hole": ["tunnel1", 350.0], "out": ["meadow", 1050.0], "tea": ["tea", 350.0], "leave_tea": ["meadow", 510.0],
	"secret": ["workshop", 400.0], "leave_secret": ["field", 800.0]}
## Về từ màn riêng thì đứng cạnh cửa đã vào (cách cửa 140, ngoài tầm với): Bãi Cỏ Sương về Đồi cỏ, Chợ Lá (và hang đuổi bắt) về Gốc Đa.
const RETURN_AT := {"pasture": ["tunnel2", 960.0], "road": ["field", 1130.0]}
## Dế đồng dẫn Mèn ra đứng cạnh Hang nhỏ ở Đồi cỏ (lối bí mật tới Bãi Cỏ Sương).
const LEAD_AT := ["meadow", 775.0]
## Chỗ đứng khi chọn phòng trên bản đồ (mặc định 350), với phòng mà 350 đang nằm trong tầm với một chỗ bấm.
const ENTRY := {"meadow": 225.0, "banyan": 235.0, "field": 300.0}
const ENTRY_DEFAULT := 350.0

static var _cache: Dictionary = {}

var cfg: Dictionary
var anim: Dictionary
var room := ""
var x := 354.0
var dir := "right"
## "" (đang đi), "journal", "map", "quest", "bag", "badges", "pause", "win". Năm mục đầu là năm tab của cuốn sổ Nhật ký (kit V8);
## "pause" là bảng Tạm dừng (âm thanh, ngôn ngữ, về hang); "win" là bảng mở rương.
var mode := ""
## Sổ Nhật ký nổi lên: 0 (đóng) đến 1 (mở xong). Chạy cả khi làng đang tạm dừng.
var book_t := 0.0
const BOOK_TIME := 0.28
const BOOK_MODES := ["journal", "map", "quest", "bag", "badges"]
## Tab đã xem gần nhất (không tính Cài đặt); nút Nhật ký trên màn hình mở lại đúng tab này.
var last_tab := "journal"
## Dữ liệu và thao tác của sổ (trang nhật ký, nhiệm vụ, túi đồ, trang phục); main gán `jr.save` là file lưu thật.
var jr := JournalSim.new()
var bag := {}
var won := false
## Kho cỏ, sương và XP ở hang; số sao từng chương (để vẽ huy hiệu).
var home := HomeSim.new()
## Huy hiệu đã có, cùng thứ tự với Badges.NAMES (main gán mỗi khung hình từ file lưu).
var badges: Array[bool] = []
## Đã mở đường về Chợ Lá (để gắn huy chương ở biển chỉ đường).
var road_open := false
## Đã giữ được Gốc Đa: cả đội tụ về đấu trường Gốc Đa (main gán mỗi khung hình từ file lưu).
var siege_done := false
## Trận thủ thành đang tạm nghỉ (Mèn về hang giữa trận): mọi người đã ra Gốc Đa, Dế đồng không còn ở Đồi cỏ; có lối ra Gốc Đa để quay lại trận (main gán).
var siege_wait := false
## Đối thủ đã thắng (để gắn huy chương) và đối thủ vừa bị thách đấu.
var beaten: Array[bool] = [false, false, false, false]
var rival := 0
## Cảnh trò chuyện sắp mở (khi có sự kiện "talk").
var talk_id := ""
## "", "jump", "sit", "stand", "kick", "punch".
var action := ""
var age := 0.0
var walk := 0.0
## 0 không leo; 1 đang leo ở phòng xuất phát; 2 đang leo ở phòng đích.
var climb := 0
var now := 0.0
## Thông báo ngắn: khóa chữ, tham số, và thời điểm (theo `now`) hết hiển thị.
var msg := ""
var msg_args: Array = []
var until := 0.0
## Sự kiện của bước vừa chạy: pickup, win, swing, room, climb, click, duel, road và của kho
## hang (start, grass, dew, full, level).
var events: Array[String] = []


static func data() -> Dictionary:
	if _cache.is_empty():
		var f := FileAccess.open(MANIFEST, FileAccess.READ)
		var d: Variant = JSON.parse_string(f.get_as_text()) if f != null else null
		_cache = d if typeof(d) == TYPE_DICTIONARY else {}
	return _cache


func _init() -> void:
	var d := data()
	cfg = (d.get("map", {}) as Dictionary).duplicate(true)
	anim = d.get("animations", {})
	for id in EXTRA_ROOMS:
		cfg["rooms"][id] = (EXTRA_ROOMS[id] as Dictionary).duplicate(true)
	for id in LINKS:
		(cfg["rooms"][id] as Dictionary).merge((LINKS[id] as Dictionary).duplicate(true), true)
	cfg["start"] = "home"
	jr.home = home
	tell("v_start")
	enter(String(cfg.get("start", "music")))


func rooms() -> Dictionary:
	return cfg["rooms"]


func cur() -> Dictionary:
	return cfg["rooms"][room]


func tell(key: String, args: Array = []) -> void:
	msg = key
	msg_args = args
	until = now + 2400.0


## Khóa đường: mỗi đối thủ là một nhiệm vụ mở một lối. Thắng Dế đồng mở cửa Bãi Cỏ Sương, thắng Dế chũi mở đường tới Quán trà
## (và Phòng ngủ, Phòng đọc), thắng Bọ ngựa mở đường tới võ đài Gốc Đa, thắng Xén tóc mở đường ra Chợ Lá.
const GATES := {"pasture": 0, "tunnel": 1, "field": 0, "banyan": 2, "road": 0}
## Phòng nằm sau khóa nào.
## Hang bí mật (Xưởng may, Phòng nhạc, Hầm đèn, Kho thức ăn, Phòng ngủ, Phòng đọc) nằm sau khóa "secret": lối vào ẩn ở Cánh đồng, nhảy ba lần thì hiện ra.
## Quán trà chỉ có một lối duy nhất sang Phòng riêng (phòng trà riêng tư), không nối với hang bí mật.
const ROOM_GATE := {"tunnel1": "pasture", "banyan": "banyan", "field": "field",
	"workshop": "secret", "music": "secret", "cellar": "secret", "pantry": "secret", "bedroom": "secret", "study": "secret"}
## Lần nhảy gần nhất (ms) và số lần nhảy liên tiếp ở Cánh đồng.
var _jump_at := -99999.0
var _jumps := 0


## Lên được Bãi Cỏ Sương nhờ Dế đồng dẫn (bản đồ, sổ): chỉ cần đã thắng Dế đồng. Đi bằng hang giả thì còn phải thắng Dế chũi (pasture_lock).
func pasture_open() -> bool:
	return gate_open("pasture")


## Khóa chặn lối lên Bãi Cỏ Sương: "pasture" (chưa vào được hang giả), "tunnel" (Dế chũi còn chặn), "" (đi được).
func pasture_lock() -> String:
	return "pasture" if not gate_open("pasture") else ("tunnel" if not gate_open("tunnel") else "")


func gate_open(g: String) -> bool:
	if g == "secret":
		return secret_found()
	return not GATES.has(g) or beaten[int(GATES[g])]


## Lối ẩn ở Cánh đồng đã hiện ra (nhảy ba lần).
func secret_found() -> bool:
	return jr.visited("secret")


func _count_jump() -> void:
	if room != "field" or secret_found():
		return
	_jumps = (_jumps + 1) if now - _jump_at <= 2500.0 else 1
	_jump_at = now
	if _jumps >= 3:
		jr.visit("secret")
		tell("v_secret")
		events.append("secret")


## Khóa đang chặn phòng `room` ("" là đi được).
func room_locked(room: String) -> String:
	var g := String(ROOM_GATE.get(room, ""))
	return g if g != "" and not gate_open(g) else ""


## Báo lối đang khóa (khóa chữ v_lock_<khóa>) cả ở làng lẫn trong sổ.
func _locked(g: String) -> void:
	tell("v_lock_" + g)
	jr.notice = "v_lock_" + g
	events.append("locked")


func enter(id: String, px: float = 350.0) -> void:
	room = id
	if siege_wait and id == "meadow":
		tell("v_siege_away")
	x = px
	mode = ""
	age = 0.0
	walk = 0.0
	climb = 0
	action = ""
	until = 0.0
	_jumps = 0


## Chỗ tương tác của phòng: [{id, x}].
func spots() -> Array:
	if room == "field" and secret_found():
		return [{"id": "secret", "x": 640}]
	if room == "meadow" and siege_wait:
		# Dế đồng đã ra Gốc Đa cùng mọi người: chỗ cậu đứng thành biển chỉ lối ra Gốc Đa.
		var out: Array = []
		for sp in cur().get("spots", []):
			out.append({"id": "to_siege", "x": sp["x"]} if String(sp["id"]) == "duel0" else sp)
		return out
	return cur().get("spots", [])


## Chỗ tương tác gần nhất trong tầm với, hoặc "".
func spot_near() -> String:
	var best := ""
	var best_d := float(cfg["reach"]) + 0.001
	for sp in spots():
		var d := absf(x - float(sp["x"]))
		if d < best_d:
			best_d = d
			best = String(sp["id"])
	return best


func _pull_home() -> void:
	events.append_array(home.events)
	home.events.clear()


func spot_x(id: String) -> float:
	for sp in spots():
		if String(sp["id"]) == id:
			return float(sp["x"])
	return -10000.0


func _use_spot(spot: String) -> void:
	if DOORS.has(spot):
		var door: Array = DOORS[spot]
		var lock := room_locked(String(door[0]))
		if lock != "":
			_locked(lock)
			return
		enter(String(door[0]), float(door[1]))
		events.append("room")
	elif spot == "to_siege":
		events.append("siege")
	elif spot == "duel0":
		# Dế đồng ở Đồi cỏ: nói chuyện trước (thách thức khi chưa thắng, thân thiện và dẫn đường sau khi thắng).
		rival = 0
		talk_id = "cricket_friend" if beaten[0] else "cricket_taunt"
		events.append("talk")
	elif spot.begins_with("duel"):
		# Dế chũi, Bọ ngựa, Xén tóc: chào hỏi một câu (xin phép, mời trà, khoe võ đài) rồi mới chọn đấu.
		rival = int(spot.substr(4))
		talk_id = "%s_%s" % [["cricket", "mole", "mantis", "cutter"][rival], "friend" if beaten[rival] else "taunt"]
		events.append("talk")
	elif spot == "pasture":
		# Cuối hang giả: lên Bãi Cỏ Sương, sau khi thắng Dế chũi.
		if pasture_lock() != "":
			_locked(pasture_lock())
			return
		events.append("pasture")
	elif spot == "upgrade":
		# Kho thức ăn: dùng tài nguyên làm nhiệm vụ để nâng sức chứa.
		if home.pantry_max():
			tell("v_pantry_max")
		elif jr.upgrade_pantry(home):
			tell("v_pantry_up", [home.cap()])
			events.append("upgrade")
		else:
			tell("v_lack_pantry", [JournalSim.cost_text(jr.pantry_cost(home))])
	elif spot == "read":
		mode = "journal"
		last_tab = "journal"
		book_t = 0.0
		events.append("click")
	_pull_home()


func near_item() -> bool:
	if String(cur()["item"]) == "":
		return false
	return absf(x - float(cur()["x"])) <= float(cfg["reach"])


func near_ladder() -> bool:
	return cur().has("ladder") and absf(x - float(cfg["ladderX"])) <= float(cfg["reach"])


## Vật phẩm còn nằm trong phòng (chưa nhặt; rương biến mất khi đã thắng).
func item_visible() -> bool:
	var r := cur()
	var item: String = r["item"]
	if item == "":
		return false
	if item == "chest":
		return not won
	return not bag.has(item)


func collected() -> int:
	return bag.size()


func use() -> void:
	var r := cur()
	if near_ladder():
		x = float(cfg["ladderX"])
		climb = 1
		age = 0.0
		events.append("climb")
		return
	var spot := spot_near()
	# Đứng giữa vật phẩm và một chỗ tương tác thì chọn cái gần hơn.
	if spot != "" and not (item_visible() and near_item() and absf(x - float(r["x"])) < absf(x - spot_x(spot))):
		_use_spot(spot)
		return
	if not near_item():
		tell("v_far")
		return
	var item: String = r["item"]
	if item == "chest":
		if won:
			return
		if bag.size() < NEED:
			tell("v_need_all")
			return
		won = true
		mode = "win"
		events.append("win")
		return
	if bag.has(item):
		tell("v_have", [item])
		return
	bag[item] = true
	events.append("pickup")
	tell("v_got_all" if bag.size() >= NEED else "v_got", [item, bag.size()])


## Nhận một lệnh bấm: left/right/down/up/hand/punch/kick/map/bag/pause/close/check/restart/go-<phòng>.
func press(k: String) -> void:
	if mode != "":
		if k == "go-pasture":
			# Bãi Cỏ Sương không phải phòng mà là màn riêng: chọn trên bản đồ thì vào luôn (Dế đồng dẫn đi).
			if not pasture_open():
				_locked("pasture")
				return
			mode = ""
			events.append("pasture")
		elif k.begins_with("go-"):
			if room_locked(k.substr(3)) != "":
				_locked(room_locked(k.substr(3)))
				return
			enter(k.substr(3), float(ENTRY.get(k.substr(3), ENTRY_DEFAULT)))
			events.append("room")
		elif k == "restart":
			won = false
			bag.clear()
			enter(String(cfg["start"]))
		elif mode == "cavemap" and k in ["close", "check", "pause", "back"]:
			# Từ bản đồ phóng to quay về tab Bản đồ của sổ (không chạy lại hoạt ảnh mở sổ).
			mode = "map"
			book_t = 1.0
			events.append("click")
		elif mode == "cavemap" and k in ["mz+", "mz-", "mz1"]:
			if k == "mz1":
				jr.map_zoom = 1.0
				jr.map_clamp()
			else:
				jr.map_zoom_by(1.5 if k == "mz+" else 1.0 / 1.5)
		elif k.begins_with("jr-") and (mode in BOOK_MODES or mode == "shop"):
			_journal_act(k.substr(3))
		elif k in BOOK_MODES and mode in BOOK_MODES and k != mode:
			# Chuyển tab trong sổ Nhật ký.
			mode = k
			last_tab = k
			jr.notice = ""
			events.append("click")
		elif k in ["close", "check", "pause", "shop", mode]:
			if jr.reward >= 0:
				jr.reward = -1
			jr.shop_ask = false
			jr.shop_done = ""
			mode = ""
		return
	if climb != 0:
		return
	if k == "book":
		k = last_tab
	if k == "shop":
		# Các gói đang khóa thì không có cửa hàng (bản phát hành không bày giá cho món chưa mua được).
		if not Store.packs_enabled:
			return
		mode = "shop"
		jr.shop_ask = false
		jr.shop_note = ""
		book_t = 0.0
		events.append("click")
		return
	if k in BOOK_MODES or k == "pause":
		mode = k
		if k != "pause":
			last_tab = k
		jr.notice = ""
		book_t = 0.0
		events.append("click")
		return
	if k in ["edge-left", "edge-right"]:
		# Chạm mũi tên chỉ đường ở mép phòng: sang phòng bên cạnh, đứng ngay chỗ nối tiếp (như tự đi qua mép).
		var left := k == "edge-left"
		var go := String(cur().get("left_go" if left else "right_go", ""))
		if go != "":
			if gate_open(go):
				x = 1130.0
				events.append(go)
			else:
				_locked(go)
			return
		var to := String(cur()["left" if left else "right"])
		if to != "" and room_locked(to) != "":
			_locked(room_locked(to))
			return
		if to != "" and home.busy == "":
			enter(to, 1210.0 if left else 70.0)
			dir = "left" if left else "right"
			events.append("room")
		return
	if action != "" or home.busy != "":
		return
	if k == "hand" or (k == "down" and near_ladder()):
		use()
	elif k in ["up", "kick", "punch", "down"]:
		action = {"up": "jump", "down": "sit"}.get(k, k)
		age = 0.0
		if k == "up":
			_count_jump()
		if k == "kick" or k == "punch":
			events.append("swing")


func is_modal() -> bool:
	return mode != ""


## Sổ Nhật ký đang mở (một trong năm tab).
func book_open() -> bool:
	return mode in BOOK_MODES


## Độ trượt của sổ đã làm mượt (0 đến 1).
func book_eased() -> float:
	return smoothstep(0.0, 1.0, book_t)


## Lật sang tab kế (d = 1) hoặc trước (d = -1) khi sổ đang mở.
func flip_tab(d: int) -> void:
	var i := BOOK_MODES.find(mode)
	if i < 0:
		return
	mode = BOOK_MODES[posmod(i + d, BOOK_MODES.size())]
	last_tab = mode
	jr.notice = ""
	events.append("click")


## Thao tác trong sổ (id đã bỏ tiền tố "jr-"): JournalSim đổi dữ liệu, trả về việc làng phải làm.
func _journal_act(id: String) -> void:
	var r := jr.act(id)
	match r:
		"click":
			events.append("click")
		"reward":
			events.append("win")
		"bag", "map":
			mode = r
			last_tab = r
			events.append("click")
		"go-meadow", "go-banyan", "go-field":
			if room_locked(r.substr(3)) != "":
				_locked(room_locked(r.substr(3)))
				return
			mode = ""
			enter(r.substr(3), float(ENTRY.get(r.substr(3), ENTRY_DEFAULT)))
			events.append("room")
		"go-pasture":
			if not pasture_open():
				_locked("pasture")
				return
			mode = ""
			events.append("pasture")
		"cavemap":
			mode = "cavemap"
			book_t = 0.0
			jr.map_open(JournalSim.MAP_SIZE * 0.5)
			events.append("click")


## Sổ đã trượt xong, nhận chạm được.
func book_ready() -> bool:
	return (book_open() or mode == "shop" or mode == "cavemap") and book_t >= 1.0


func anim_len(id: String) -> float:
	var total := 0.0
	for v in (anim[id]["ms"] as Array):
		total += float(v)
	return total


## Ô hình của hoạt ảnh `id` tại thời điểm `ms`.
func frame(id: String, ms: float) -> int:
	return frame_in(anim[id], ms)


## Như frame nhưng nhận thẳng bản mô tả hoạt ảnh {count, ms, loop}.
static func frame_in(a: Dictionary, ms: float) -> int:
	var total := 0.0
	for v in (a["ms"] as Array):
		total += float(v)
	if a["loop"]:
		ms = fposmod(ms, total)
	var counts: int = a["count"]
	var times: Array = a["ms"]
	for i in counts:
		ms -= float(times[i])
		if ms < 0.0:
			return i
	return counts - 1


## `dt` giây; `held` có khóa left, right, down (đang giữ).
func step(dt: float, held: Dictionary) -> void:
	events.clear()
	var ms := dt * 1000.0
	book_t = minf(book_t + dt / BOOK_TIME, 1.0) if (mode in BOOK_MODES or mode == "shop" or mode == "cavemap") else 0.0
	if mode != "":
		return
	now += ms
	age += ms
	home.step(dt)
	_pull_home()
	if climb != 0:
		if age >= 750.0 and climb == 1:
			room = String(cur()["ladder"])
			climb = 2
		if age >= 1500.0:
			enter(room, float(cfg["ladderX"]))
		return
	if home.busy != "":
		walk = 0.0
		return
	if action != "":
		var duration := anim_len("%s_%s" % [action, dir])
		if age >= duration:
			if action == "sit" and held.get("down", false):
				return
			action = "stand" if action == "sit" else ""
			age = 0.0
		if action != "" and action != "jump":
			return
	var v := int(held.get("right", false)) - int(held.get("left", false))
	if v != 0:
		dir = "right" if v > 0 else "left"
		walk += ms
		x += float(v) * WALK_SPEED * dt
		var to := String(cur()[dir])
		var go := String(cur().get(dir + "_go", ""))
		if go != "" and to == "":
			# Mép dẫn sang màn riêng (Cánh đồng -> Chợ Lá): đi hết mép là sang, không tốn gì; lối còn khóa thì dừng sát mép.
			if not gate_open(go):
				x = clampf(x, 38.0, 1242.0)
				if now >= until and (x < 40.0 or x > 1240.0):
					_locked(go)
			elif x < -EDGE_EXIT or x > 1280.0 + EDGE_EXIT:
				x = 1130.0
				events.append(go)
			return
		# Qua phòng bên cạnh thì đi hẳn ra khỏi màn rồi mới sang, vào phòng mới đúng chỗ nối tiếp (1350 - 1280 = 70):
		# ảnh Mèn không bị nhảy thụt lại ở mép. Mép cụt (vách) thì dừng sát mép.
		if to == "" or room_locked(to) != "":
			# Mép cụt (vách) hoặc lối còn khóa: dừng sát mép.
			if x < 38.0 or x > 1242.0:
				x = clampf(x, 38.0, 1242.0)
				walk = 0.0
				if to != "" and now >= until:
					_locked(room_locked(to))
		elif x < -EDGE_EXIT or x > 1280.0 + EDGE_EXIT:
			enter(to, x - 1280.0 if v > 0 else x + 1280.0)
			events.append("room")
	else:
		walk = 0.0


## Số bước đã đi (lẻ) sau `ms` mili giây đi bộ: nhịp chân theo quãng đường nên chân không trượt.
static func steps_in(ms: float) -> float:
	return ms / 1000.0 * WALK_SPEED / STEP_LEN


## Thông tin vẽ nhân vật: [id hoạt ảnh, chỉ số ô, độ cao chân y, số bước đã đi nếu đang đi bộ hoặc -1].
func hero_pose() -> Array:
	var y := float(cur()["floor"])
	if home.busy != "":
		var sid := "sit_%s" % dir
		return [sid, frame(sid, home.t * 1000.0 * 0.78), y, -1.0]
	var id := "%s_%s" % [action if action != "" else ("walk" if walk > 0.0 else "sit"), dir]
	var t_ms := age if action != "" else walk
	var smooth := steps_in(t_ms) if (action == "" and walk > 0.0 and climb == 0) else -1.0
	if action == "jump":
		var t := clampf((age - 130.0) / 420.0, 0.0, 1.0)
		y -= 4.0 * 126.0 * t * (1.0 - t)
	if climb != 0:
		var down := (room == "music") == (climb == 1)
		id = "climb_down" if down else "climb_up"
		t_ms = age
		y += ((age if climb == 1 else 1500.0 - age) / 750.0) * (540.0 if room == "music" else -520.0)
	return [id, frame(id, t_ms), y, smooth]
