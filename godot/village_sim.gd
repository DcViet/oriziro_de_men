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
## bước: nhịp chân tính theo quãng đường nên 280 / 118 = 2,4 bước mỗi giây, chân gần như không trượt.
const WALK_SPEED := 280.0
const STEP_LEN := 118.0
## Khoảng cách tối thiểu giữa hai chỗ tương tác cùng phòng, và từ chỗ tương tác tới mép phòng (theo x).
const MIN_GAP := 200.0
const EDGE_GAP := 100.0
## Mèn đi ra khỏi màn thêm chừng này (tâm ảnh cách mép) thì mới sang phòng bên cạnh, và vào phòng mới cách mép đúng chừng đó.
const EDGE_EXIT := 70.0

## Các phòng ta thêm ngoài bốn phòng của bộ asset. Phòng chưa có tranh dùng nền trống tạm
## ("plain", dựng từ nền phòng nhạc) và đồ mẫu, chờ họa sĩ vẽ.
## spots: chỗ bấm bàn tay; x theo hệ 1280 x 720. exit ra khỏi hang, cave vào hang, duelN đối thủ thứ N ngoài hang,
## adventure đi phiêu lưu, read xem huy hiệu. Cỏ, sương không hái ở làng nữa: đường mòn ra Đồi cỏ qua Bãi Cỏ Sương
## (PastureSim, màn riêng) rồi mới tới Gốc Đa; "pasture" ở left/right nghĩa là lối sang màn đó.
##
## Cách bày (có kiểm thử ở test_sim, `_test_spots`): hai chỗ tương tác cách nhau ít nhất MIN_GAP; chỗ đặt cách
## mép phòng ít nhất EDGE_GAP; đứng ở chỗ vừa tới (qua cửa, qua phòng, chọn trên bản đồ) không chạm sẵn chỗ nào,
## nên không bấm nhầm. Ngoài hang xếp từ trái sang phải theo thứ tự dùng: ở Đồi cỏ là cửa hang thật, lối giả, đối thủ
## dễ, đối thủ khó (nạp hành trang rồi mới đấu); ở Gốc Đa là biển đi phiêu lưu ngay lối vào, hai đối thủ, hang nhỏ
## xuống Quán trà, rồi lối sang Chợ Lá. Trong hang chỉ còn nghỉ ngơi, nhặt đồ, đọc sách và đi tìm lối lên Gốc Đa.
## left/right rỗng nghĩa là vách, đi tới đó thì dừng; "road" là lối sang màn Lối về Chợ Lá.
const EXTRA_ROOMS := {
	"home": {"name": "Hang của tôi", "floor": 494, "pin": [135, 250], "item": "", "label": "", "x": 0,
		"left": "", "right": "music", "bg": "plain",
		"spots": [{"id": "exit", "x": 150}]},
	"tea": {"name": "Quán trà", "floor": 494, "pin": [728, 292], "item": "dew", "label": "Giọt sương", "x": 900,
		"left": "workshop", "right": "bedroom", "bg": "plain", "spots": [{"id": "surface", "x": 600}]},
	"bedroom": {"name": "Phòng ngủ", "floor": 494, "pin": [1127, 405], "item": "", "label": "", "x": 0,
		"left": "tea", "right": "study", "bg": "plain"},
	"study": {"name": "Phòng đọc", "floor": 494, "pin": [1048, 554], "item": "", "label": "", "x": 0,
		"left": "bedroom", "right": "", "bg": "plain", "spots": [{"id": "read", "x": 640}, {"id": "surface", "x": 1080}]},
	# Hang trống của lối giả: ba đoạn dài, không có gì, đi hoài mới tới lối lên Gốc Đa. Không có chấm trên bản đồ.
	"tunnel1": {"name": "Hang trống", "floor": 494, "item": "", "label": "", "x": 0,
		"left": "", "right": "tunnel2", "bg": "plain", "spots": [{"id": "out", "x": 150}]},
	"tunnel2": {"name": "Hang trống", "floor": 494, "item": "", "label": "", "x": 0,
		"left": "tunnel1", "right": "tunnel3", "bg": "plain"},
	"tunnel3": {"name": "Hang trống", "floor": 494, "item": "", "label": "", "x": 0,
		"left": "tunnel2", "right": "", "bg": "plain", "spots": [{"id": "surface", "x": 1100}]},
	"pantry": {"name": "Kho thức ăn", "floor": 494, "pin": [317, 584], "item": "", "label": "", "x": 0,
		"left": "", "right": "cellar", "bg": "plain"},
	"banyan": {"name": "Gốc Đa", "floor": 500, "pin": [1150, 170], "item": "", "label": "", "x": 0,
		"left": "pasture", "right": "road", "bg": "banyan",
		"spots": [{"id": "adventure", "x": 220}, {"id": "duel2", "x": 480}, {"id": "duel3", "x": 740}, {"id": "den", "x": 1000}]},
}
## Đổi lối đi của bốn phòng gốc: đồi cỏ nằm ngoài hang, chỉ vào hang qua cửa hang.
const LINKS := {
	"music": {"left": "home"},
	"workshop": {"right": "tea"},
	# Đồi cỏ chật chỗ (năm chỗ bấm), nên giọt sương nhặt dời sang Quán trà.
	"meadow": {"left": "", "right": "pasture", "item": "", "label": "", "spots": [{"id": "cave", "x": 100}, {"id": "hole", "x": 450},
		{"id": "duel0", "x": 790}, {"id": "duel1", "x": 1010}]},
	"cellar": {"left": "pantry", "right": ""},
}
## Cửa hang: chỗ đứng sau khi đi qua.
## cave là cửa thật (cây gốc, vào Hang của tôi); hole là lối giả ở Đồi cỏ (vào hang trống), out ra lại Đồi cỏ.
## surface (cuối Phòng đọc, Quán trà, cuối hang trống) lên Gốc Đa; den là hang nhỏ ở Gốc Đa, dẫn xuống Phòng trà.
const DOORS := {"exit": ["meadow", 225.0], "cave": ["home", 340.0], "hole": ["tunnel1", 340.0], "out": ["meadow", 575.0],
	"surface": ["banyan", 870.0], "den": ["tea", 350.0]}
## Chỗ đứng khi chọn phòng trên bản đồ (mặc định 350), với phòng mà 350 đang nằm trong tầm với một chỗ bấm.
const ENTRY := {"meadow": 225.0, "banyan": 350.0}
const ENTRY_DEFAULT := 350.0

static var _cache: Dictionary = {}

var cfg: Dictionary
var anim: Dictionary
var room := ""
var x := 354.0
var dir := "right"
## "" (đang đi), "map", "bag", "badges", "pause", "win".
var mode := ""
var bag := {}
var won := false
## Kho cỏ, sương và XP ở hang; số sao từng chương (để vẽ huy hiệu).
var home := HomeSim.new()
var stars: Array[int] = []
## Đã mở đường về Chợ Lá (để gắn huy chương ở biển chỉ đường).
var road_open := false
## Lối vào Bãi Cỏ Sương khi sự kiện "pasture" nổ: "left" (từ Đồi cỏ) hoặc "right" (từ Gốc Đa).
var pasture_from := "left"
## Đối thủ đã thắng (để gắn huy chương) và đối thủ vừa bị thách đấu.
var beaten: Array[bool] = [false, false, false, false]
var rival := 0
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
## Sự kiện của bước vừa chạy: pickup, win, swing, room, climb, click, duel, adventure, road và của kho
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


func enter(id: String, px: float = 350.0) -> void:
	room = id
	x = px
	mode = ""
	age = 0.0
	walk = 0.0
	climb = 0
	action = ""
	until = 0.0


## Chỗ tương tác của phòng: [{id, x}].
func spots() -> Array:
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
		enter(String(door[0]), float(door[1]))
		events.append("room")
	elif spot.begins_with("duel"):
		rival = int(spot.substr(4))
		events.append("duel")
	elif spot == "adventure":
		events.append("adventure")
	elif spot == "read":
		mode = "badges"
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
			# Bãi Cỏ Sương không phải phòng mà là màn riêng: chọn trên bản đồ thì vào từ lối dưới trái (từ Đồi cỏ).
			mode = ""
			pasture_from = "left"
			events.append("pasture")
		elif k.begins_with("go-"):
			enter(k.substr(3), float(ENTRY.get(k.substr(3), ENTRY_DEFAULT)))
			events.append("room")
		elif k == "restart":
			won = false
			bag.clear()
			enter(String(cfg["start"]))
		elif k in ["close", "check", "pause", mode]:
			mode = ""
		return
	if climb != 0:
		return
	if k in ["map", "pause", "bag", "badges"]:
		mode = k
		events.append("click")
		return
	if action != "" or home.busy != "":
		return
	if k == "hand" or (k == "down" and near_ladder()):
		use()
	elif k in ["up", "kick", "punch", "down"]:
		action = {"up": "jump", "down": "sit"}.get(k, k)
		age = 0.0
		if k == "kick" or k == "punch":
			events.append("swing")


func is_modal() -> bool:
	return mode != ""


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
		# Qua phòng bên cạnh thì đi hẳn ra khỏi màn rồi mới sang, vào phòng mới đúng chỗ nối tiếp (1350 - 1280 = 70):
		# ảnh Mèn không bị nhảy thụt lại ở mép. Mép cụt, ra đường, vào bãi thì vẫn dừng sát mép như cũ.
		var passing := to != "" and to != "road" and to != "pasture"
		if (passing and (x < -EDGE_EXIT or x > 1280.0 + EDGE_EXIT)) or (not passing and (x < 38.0 or x > 1242.0)):
			if to == "" or to == "road" or to == "pasture":
				x = clampf(x, 38.0, 1242.0)
				walk = 0.0
				if to == "pasture":
					# Đường mòn Đồi cỏ - Bãi Cỏ Sương - Gốc Đa: ra mép phải Đồi cỏ thì vào bãi từ lối dưới trái,
					# ra mép trái Gốc Đa thì vào bãi từ lối trên phải. Màn bãi do main điều khiển.
					pasture_from = "left" if dir == "right" else "right"
					events.append("pasture")
				elif to == "road":
					# Đi Chợ Lá tốn hành trang: thiếu thì ở lại Gốc Đa, về hang hái thêm.
					if home.pay(HomeSim.ROAD_COST):
						events.append("road")
						_pull_home()
					else:
						tell("v_lack_road", [HomeSim.ROAD_COST[0], HomeSim.ROAD_COST[1]])
			else:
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
