class_name JournalSim
extends RefCounted
## Sổ Nhật ký của Mèn (kit V8): trang nhật ký theo chặng đường, nhiệm vụ, kho đồ sưu tầm, trang phục, huy hiệu.
## Dữ liệu thật nằm ở SaveData (nơi đã đến, bộ đếm, nhiệm vụ đã nhận, đồ, trang phục); lớp này chỉ tính và đổi trạng thái,
## cộng thêm lựa chọn đang xem ở giao diện. Phần thưởng nhận đúng một lần. Trang phục chỉ đổi trạng thái mặc/tháo trong túi,
## chưa đổi sprite (kit chưa có lớp gắn lên người Mèn) và không ảnh hưởng chỉ số chiến đấu.

## Năm chặng của nhật ký: tên (khóa chữ), ảnh trang (art/kit/pages), ba dòng chuyện, nhãn ảnh lớn và ảnh nhỏ,
## nhãn kỷ vật; nơi cần đã đến để mở trang ("" là luôn mở); hình dán góc và kỷ vật.
const CHAPTERS := [
	{"name": "jr_p0", "photo": "01_Doi_Co", "lines": 3, "need": "", "sticker": "items/hat", "keep": "items/scarf", "keep_key": "scarf", "gear": true},
	{"name": "jr_p1", "photo": "02_Bai_Co_Suong", "lines": 3, "need": "pasture", "sticker": "items/dew", "keep": "items/leaf_cup", "keep_key": "leaf_cup", "gear": false},
	{"name": "jr_p2", "photo": "03_Cho_La", "lines": 3, "need": "road", "sticker": "items/basket", "keep": "items/strawberry", "keep_key": "strawberry", "gear": false},
	{"name": "jr_p3", "photo": "04_Bay_To", "lines": 2, "need": "chase", "sticker": "items/silk", "keep": "items/honey", "keep_key": "honey", "gear": false},
	{"name": "jr_p4", "photo": "05_Chim_Cha", "lines": 2, "need": "siege", "sticker": "items/wings", "keep": "items/wings", "keep_key": "wings", "gear": true},
]
## Nơi trên bản đồ: chỉ ba nơi đầu đi tới được (cửa vào ở làng); hai nơi sau là chặng đường chỉ mở khi chơi tới.
const TRAVEL := ["go-meadow", "go-pasture", "go-field"]
const PLACE_ICON := ["nav/home", "items/dew", "items/basket", "items/silk", "items/wings"]

## Nhiệm vụ: tiến độ lấy từ `src` (stat: bộ đếm, visited: đã đến, duel: số trận thắng, flag: cờ của save),
## cần `need`, thưởng `reward` {khóa: số lượng} (trang phục thì thêm vào tủ đồ).
const QUESTS := [
	{"id": "grass", "icon": "items/grass", "src": "stat", "key": "pasture_grass", "need": 3, "place": 1, "reward": {"honey": 1}, "xp": 10},
	{"id": "dew", "icon": "items/dew", "src": "stat", "key": "pasture_dew", "need": 3, "place": 1, "reward": {"strawberry": 1}, "xp": 10},
	{"id": "market", "icon": "items/basket", "src": "visited", "key": "road", "need": 1, "place": 2, "reward": {"chestnut": 2}, "xp": 15},
	{"id": "duel", "icon": "nav/medal", "src": "duel", "key": "", "need": 1, "place": 0, "reward": {"lotus": 1}, "xp": 20},
	{"id": "road", "icon": "items/silk", "src": "flag", "key": "road_open", "need": 1, "place": 2, "reward": {"bedroll": 1}, "xp": 20},
	{"id": "grass2", "icon": "items/grass", "src": "stat", "key": "pasture_grass", "need": 12, "place": 1, "reward": {"honey": 2}, "xp": 30},
	{"id": "grass3", "icon": "items/grass", "src": "stat", "key": "pasture_grass", "need": 30, "place": 1, "reward": {"honey": 3}, "xp": 60},
	{"id": "grass4", "icon": "items/grass", "src": "stat", "key": "pasture_grass", "need": 60, "place": 1, "reward": {"honey": 4}, "xp": 100},
	{"id": "grass5", "icon": "items/grass", "src": "stat", "key": "pasture_grass", "need": 100, "place": 1, "reward": {"honey": 5}, "xp": 150},
	{"id": "dew2", "icon": "items/dew", "src": "stat", "key": "pasture_dew", "need": 12, "place": 1, "reward": {"strawberry": 2}, "xp": 30},
	{"id": "dew3", "icon": "items/dew", "src": "stat", "key": "pasture_dew", "need": 30, "place": 1, "reward": {"strawberry": 3}, "xp": 60},
	{"id": "dew4", "icon": "items/dew", "src": "stat", "key": "pasture_dew", "need": 60, "place": 1, "reward": {"strawberry": 4}, "xp": 100},
	{"id": "dew5", "icon": "items/dew", "src": "stat", "key": "pasture_dew", "need": 100, "place": 1, "reward": {"strawberry": 5}, "xp": 150},
	{"id": "duel2", "icon": "nav/medal", "src": "duel", "key": "", "need": 2, "place": 0, "reward": {"lotus": 1}, "xp": 40},
	{"id": "duel3", "icon": "nav/medal", "src": "duel", "key": "", "need": 3, "place": 0, "reward": {"lotus": 1}, "xp": 70},
	{"id": "duel4", "icon": "nav/medal", "src": "duel", "key": "", "need": 4, "place": 0, "reward": {"lotus": 1}, "xp": 110},
	{"id": "chase", "icon": "items/silk", "src": "visited", "key": "chase", "need": 1, "place": 2, "reward": {"chestnut": 2}, "xp": 30},
	{"id": "siege", "icon": "items/wings", "src": "visited", "key": "siege", "need": 1, "place": 2, "reward": {"chestnut": 3}, "xp": 50},
]
## Bốn chuỗi nhiệm vụ, mỗi chuỗi hiện một bậc (bậc đầu chưa nhận); nhận xong bậc này thì bậc kế hiện ra. Làm nhiệm vụ cho tài nguyên và XP:
## tài nguyên dùng nâng cấp kho thức ăn (PANTRY_COST), XP làm tăng cấp và sức chứa kho.
## Biểu tượng nhiệm vụ của bộ UI màu nước (quests/): theo chuỗi nhiệm vụ.
static func quest_icon(q: Dictionary) -> String:
	var id := String(q["id"])
	if id.begins_with("grass"):
		return "quests/grass"
	if id.begins_with("dew"):
		return "quests/dew"
	if id.begins_with("duel"):
		return "quests/duel"
	return "quests/journey"


const CHAINS := [
	["grass", "grass2", "grass3", "grass4", "grass5"],
	["dew", "dew2", "dew3", "dew4", "dew5"],
	["market", "road", "chase", "siege"],
	["duel", "duel2", "duel3", "duel4"],
]
## Nâng kho thức ăn từ cấp i lên i + 1 tốn các tài nguyên nhiệm vụ này (tổng nhiệm vụ cho đủ mọi cấp).
const PANTRY_COST := [
	{"honey": 1, "strawberry": 1},
	{"honey": 2, "strawberry": 2},
	{"honey": 3, "strawberry": 3, "chestnut": 2},
	{"honey": 4, "strawberry": 4, "lotus": 2},
	{"honey": 5, "strawberry": 5, "chestnut": 3, "lotus": 2},
]
## Món trang phục (có icon trong kit). Mèn đang mặc sẵn bảy món đầu trên sprite; túi ngủ là thưởng nhiệm vụ.
## Tạm khóa trang bị: Mèn giữ bộ mặc định (chưa có thân dế và trang phục, phụ kiện thêm), không mặc/tháo/đổi được.
static var gear_locked := true
const EQUIP := ["hat", "goggles", "boots", "scarf", "vest", "sash", "wings", "bedroll", "noel_hat", "noel_scarf", "noel_boots"]
## Chỗ mặc của từng món: mặc món mới thì món cùng chỗ được tháo ra.
const SLOT := {"hat": "head", "goggles": "eyes", "boots": "feet", "scarf": "neck", "vest": "body", "sash": "waist", "wings": "back",
	"bedroll": "bed", "noel_hat": "head", "noel_scarf": "neck", "noel_boots": "feet"}
## Ô trang bị quanh hình Mèn (kiểu Diablo): cột trái và cột phải, từ trên xuống.
const DOLL_LEFT := ["head", "neck", "body", "waist"]
const DOLL_RIGHT := ["eyes", "back", "feet", "bed"]
## Đồ trang trí hang (cửa hàng) và chỗ đặt trong Hang của tôi (x trên sàn).
const DECOR := ["noel_tree", "noel_gift", "noel_lamp"]
const DECOR_X := {"noel_tree": 560.0, "noel_gift": 760.0, "noel_lamp": 930.0}
## Hình TẠM cho món cửa hàng (họa sĩ sẽ gửi hình thật): ảnh có sẵn trong game, nhuộm màu cho khác món gốc.
## [đường dẫn trong art/kit, màu nhuộm]. Món không có ở đây dùng items/<khóa>.png.
const ART := {
	"noel_hat": ["items/hat", Color("ff7a6b")], "noel_scarf": ["items/scarf", Color("7bd88f")], "noel_boots": ["items/boots", Color("ff8f80")],
	"noel_tree": ["props/clover", Color("8fe39a")], "noel_gift": ["props/chest", Color("ff9a8a")], "noel_lamp": ["props/lamp", Color("ff8070")],
}
## Vật phẩm sưu tầm hiện trong túi khi có (cỏ, sương lấy từ kho ở hang); ba dụng cụ thu thập luôn có một.
const ITEMS := ["grass", "dew", "honey", "strawberry", "chestnut", "lotus", "basket", "leaf_cup", "water_jug"]
const TOOLS := ["basket", "leaf_cup", "water_jug"]

var save: SaveData = SaveData.new()
## Kho cỏ và sương thật ở hang (làng gán); rỗng thì lấy từ file lưu.
var home: HomeSim
## Lựa chọn đang xem trong sổ.
var chapter := 0
var mission := 0
var medal := 0
var where := 1
var detail := "grass"
var sub := "items"
var gear: bool:
	get:
		return sub == "gear"
	set(v):
		sub = "gear" if v else "items"
## Cửa hàng: sản phẩm đang xem, đang hỏi xác nhận mua, sản phẩm vừa mua xong, thông báo kết quả.
var shop := 0
var shop_ask := false
var shop_done := ""
var shop_note := ""
## Xem bản đồ hang toàn màn hình: độ phóng (1 là vừa khung) và tâm đang xem (theo tọa độ ảnh làng 1280 x 720).
const MAP_SIZE := Vector2(1280.0, 720.0)
const ZOOM_MIN := 1.0
const ZOOM_MAX := 4.0
var map_zoom := 1.0
var map_pan := Vector2(640.0, 360.0)
## Khóa chữ của dòng nhắc (như "Mở chặng để đọc trang này"), rỗng là không có.
var notice := ""
## Nhiệm vụ vừa nhận thưởng đang hiện bảng thưởng; -1 là không.
var reward := -1


func _init() -> void:
	save.persist = false


# ---------------------------------------------------------------- bản đồ hang phóng to

## Mở xem bản đồ hang toàn màn hình, mặc định vừa khung (1×); phóng sẵn thì đặt giữa `pin` (tọa độ ảnh làng).
func map_open(pin: Vector2, zoom: float = 1.0) -> void:
	map_zoom = clampf(zoom, ZOOM_MIN, ZOOM_MAX)
	map_pan = pin
	map_clamp()


func map_clamp() -> void:
	var half := MAP_SIZE * 0.5 / map_zoom
	map_pan = Vector2(clampf(map_pan.x, half.x, MAP_SIZE.x - half.x), clampf(map_pan.y, half.y, MAP_SIZE.y - half.y))


## Đổi độ phóng, giữ nguyên điểm `at` (tọa độ ảnh) đứng yên trên màn hình khi có; `at` ngoài ảnh thì phóng quanh tâm.
func map_zoom_by(factor: float, at: Vector2 = Vector2(-1, -1)) -> void:
	var z := clampf(map_zoom * factor, ZOOM_MIN, ZOOM_MAX)
	if at.x >= 0.0:
		map_pan = at + (map_pan - at) * (map_zoom / z)
	map_zoom = z
	map_clamp()


## Kéo bản đồ: `d` là độ dời ngón tay tính theo tọa độ ảnh (ảnh đi theo ngón nên tâm đi ngược lại).
func map_drag(d: Vector2) -> void:
	map_pan -= d
	map_clamp()


# ---------------------------------------------------------------- nơi đã đến, bộ đếm

func visit(k: String) -> void:
	if not save.visited.has(k):
		save.visited.append(k)
		save.save()


func visited(k: String) -> bool:
	return save.visited.has(k)


func stat_add(k: String, n: int = 1) -> void:
	save.stats[k] = int(save.stats.get(k, 0)) + n
	save.save()


func stat(k: String) -> int:
	return int(save.stats.get(k, 0))


func chapter_open(i: int) -> bool:
	var need := String(CHAPTERS[i]["need"])
	return need == "" or visited(need)


## Ba nơi đầu đi tới được khi đã mở lối: Bãi Cỏ Sương sau khi thắng Dế đồng, Gốc Đa (đường ra Chợ Lá) sau khi thắng Bọ ngựa.
func place_open(i: int) -> bool:
	if i >= TRAVEL.size():
		return false
	var need := {1: [0], 2: [2]}
	if not need.has(i):
		return true
	for n in need[i]:
		if save.duel_won.size() <= int(n) or not bool(save.duel_won[int(n)]):
			return false
	return true


# ---------------------------------------------------------------- nhiệm vụ

func progress(i: int) -> int:
	var q: Dictionary = QUESTS[i]
	var v := 0
	match String(q["src"]):
		"stat":
			v = stat(String(q["key"]))
		"visited":
			v = 1 if visited(String(q["key"])) else 0
		"duel":
			v = save.duel_won.count(true)
		"flag":
			v = 1 if bool(save.get(String(q["key"]))) else 0
	return mini(v, int(q["need"]))


func quest_index(id: String) -> int:
	for i in QUESTS.size():
		if String(QUESTS[i]["id"]) == id:
			return i
	return -1


## Các nhiệm vụ đang hiện (chỉ số trong QUESTS): mỗi chuỗi một bậc, bậc chưa nhận đầu tiên, hoặc bậc cuối khi đã nhận hết.
func quest_list() -> Array[int]:
	var out: Array[int] = []
	for chain in CHAINS:
		var pick := String(chain[chain.size() - 1])
		for id in chain:
			if not save.claimed.has(String(id)):
				pick = String(id)
				break
		out.append(quest_index(pick))
	return out


func quest_claimed(i: int) -> bool:
	return save.claimed.has(String(QUESTS[i]["id"]))


func quest_ready(i: int) -> bool:
	return progress(i) >= int(QUESTS[i]["need"])


## Nhận thưởng nhiệm vụ i: đúng một lần, chỉ khi đã đủ tiến độ. Trả về đã nhận hay chưa.
func claim(i: int) -> bool:
	if quest_claimed(i) or not quest_ready(i):
		return false
	var q: Dictionary = QUESTS[i]
	save.claimed.append(String(q["id"]))
	var rw: Dictionary = q["reward"]
	for k in rw:
		if EQUIP.has(String(k)):
			if not save.owned.has(String(k)):
				save.owned.append(String(k))
		else:
			save.items[String(k)] = int(save.items.get(String(k), 0)) + int(rw[k])
	var xp := int(q.get("xp", 0))
	if home != null:
		home.add_xp(xp)
	else:
		save.xp += xp
	reward = i
	save.save()
	return true


# ---------------------------------------------------------------- túi đồ, trang phục

## Chi phí nâng kho lên cấp kế ({khóa: số lượng}), rỗng khi đã tối đa.
func pantry_cost(h: HomeSim) -> Dictionary:
	return {} if h.pantry_max() else PANTRY_COST[h.pantry]


func can_upgrade_pantry(h: HomeSim) -> bool:
	var cost := pantry_cost(h)
	if cost.is_empty():
		return false
	for k in cost:
		if count(String(k)) < int(cost[k]):
			return false
	return true


## Nâng kho thức ăn: trừ tài nguyên nhiệm vụ rồi tăng cấp kho. Thiếu hay đã tối đa thì không đổi gì.
func upgrade_pantry(h: HomeSim) -> bool:
	if not can_upgrade_pantry(h):
		return false
	var cost := pantry_cost(h)
	for k in cost:
		save.items[String(k)] = int(save.items.get(String(k), 0)) - int(cost[k])
	h.level_up_pantry()
	save.save()
	return true


## Chuỗi chữ cho một khoản chi phí: "2 Mật ong, 1 Dâu rừng".
static func cost_text(cost: Dictionary) -> String:
	var parts: Array[String] = []
	for k in cost:
		parts.append("%d %s" % [int(cost[k]), Lang.t("jr_n_" + String(k))])
	return ", ".join(parts)


func count(k: String) -> int:
	if k == "grass":
		return save.grass if home == null else home.grass
	if k == "dew":
		return save.dew if home == null else home.dew
	if TOOLS.has(k):
		return 1
	return int(save.items.get(k, 0))


## Vật phẩm hiện trong túi (số lượng lớn hơn 0), theo thứ tự ITEMS.
func bag_items() -> Array[String]:
	var out: Array[String] = []
	for k in ITEMS:
		if count(k) > 0:
			out.append(k)
	return out


## Tủ trang phục: món đã có đứng trước, món chưa có (khóa) đứng sau.
func gear_items() -> Array[String]:
	var out: Array[String] = []
	for k in EQUIP:
		if save.owned.has(k):
			out.append(k)
	return out


## Món đang mặc ở ô `slot`, hoặc "".
func worn_in(slot: String) -> String:
	for k in save.worn:
		if String(SLOT.get(String(k), String(k))) == slot:
			return String(k)
	return ""


## Túi trang bị (kiểu Diablo): món đã có nhưng chưa mặc, theo thứ tự EQUIP.
func gear_bag() -> Array[String]:
	var out: Array[String] = []
	for k in EQUIP:
		if save.owned.has(k) and not save.worn.has(k):
			out.append(k)
	return out


func is_worn(k: String) -> bool:
	return save.worn.has(k)


func toggle_worn(k: String) -> bool:
	if gear_locked or not save.owned.has(k):
		return false
	if save.worn.has(k):
		save.worn.erase(k)
	else:
		# Món cùng chỗ mặc (mũ với mũ) được tháo ra.
		for o in save.worn.duplicate():
			if SLOT.get(String(o), String(o)) == SLOT.get(k, k):
				save.worn.erase(o)
		save.worn.append(k)
	save.save()
	return true


## Đồ trang trí đã có (mua ở cửa hàng) và đã đặt vào hang.
func decor_items() -> Array[String]:
	var out: Array[String] = []
	for k in DECOR:
		if save.decor_owned.has(k):
			out.append(k)
	return out


func is_placed(k: String) -> bool:
	return save.decor_placed.has(k)


func toggle_placed(k: String) -> bool:
	if not save.decor_owned.has(k):
		return false
	if save.decor_placed.has(k):
		save.decor_placed.erase(k)
	else:
		save.decor_placed.append(k)
	save.save()
	return true


## Ảnh (đường dẫn trong art/kit hoặc art/village) và màu nhuộm của một món trang phục, đồ trang trí hay vật phẩm.
static func art_of(k: String) -> Array:
	return ART.get(k, ["items/" + k, Color.WHITE])


# ---------------------------------------------------------------- bấm trong sổ

## Xử lý id bấm của sổ (bỏ tiền tố "jr-"). Trả về sự kiện cho làng: "" (không gì), "click", "reward", "bag", "map", "go-..." (đi tới).
func act(id: String) -> String:
	notice = ""
	if reward >= 0:
		if id == "rw":
			reward = -1
			return "click"
		return ""
	if shop_done != "" and id != "sd":
		return ""
	if id.begins_with("ch"):
		var i := int(id.substr(2))
		if not chapter_open(i):
			notice = "jr_locked_page"
			return ""
		chapter = i
		return "click"
	if id == "keep":
		var c: Dictionary = CHAPTERS[chapter]
		gear = bool(c["gear"])
		detail = String(c["keep_key"])
		if not (bag_items().has(detail) or gear_items().has(detail)):
			sub = "items"
			detail = "grass"
		return "bag"
	if id.begins_with("mp"):
		where = int(id.substr(2))
		return "click"
	if id.begins_with("go"):
		var i := int(id.substr(2))
		return TRAVEL[i] if place_open(i) else ""
	if id.begins_with("qs"):
		mission = int(id.substr(2))
		return "click"
	if id == "qa":
		if quest_claimed(mission):
			return ""
		if quest_ready(mission):
			return "reward" if claim(mission) else ""
		where = int(QUESTS[mission]["place"])
		return "map"
	if id == "zoom":
		return "cavemap"
	if id == "gear" or id == "items" or id == "decor":
		sub = id
		detail = {"gear": "hat", "items": "grass", "decor": "noel_tree"}[id]
		return "click"
	if id == "dp":
		if toggle_placed(detail):
			notice = "jr_placed" if is_placed(detail) else "jr_unplaced"
			return "click"
		return ""
	if id.begins_with("sp"):
		shop = int(id.substr(2))
		shop_ask = false
		return "click"
	if id == "buy":
		if Store.owned(save, String(Store.PRODUCTS[shop]["id"])):
			return ""
		if not Store.packs_enabled:
			shop_note = "jr_buy_disabled"
			return "click"
		shop_ask = true
		return "click"
	if id == "buy_no":
		shop_ask = false
		return "click"
	if id == "buy_yes":
		shop_ask = false
		var pid := String(Store.PRODUCTS[shop]["id"])
		var r := Store.purchase(save, pid)
		shop_note = "jr_buy_" + r
		if r == "ok":
			shop_done = pid
			return "reward"
		return "click"
	if id == "sd":
		shop_done = ""
		return "click"
	if id == "restore":
		var n := Store.restore(save)
		shop_note = "jr_restored" if n > 0 else "jr_restore_none"
		return "click"
	if id.begins_with("bi"):
		detail = id.substr(2)
		if sub == "gear":
			# Chạm một món trong túi là mặc luôn (món cùng ô được trả về túi); chạm món đang mặc là tháo.
			if toggle_worn(detail):
				notice = "jr_worn" if is_worn(detail) else "jr_unworn"
		return "click"
	if id.begins_with("sl"):
		# Chạm ô trang bị: có món thì tháo bỏ vào túi.
		var worn_k := worn_in(id.substr(2))
		if worn_k == "":
			return ""
		detail = worn_k
		if gear_locked:
			return "click"
		toggle_worn(worn_k)
		notice = "jr_unworn"
		return "click"
	if id == "bw":
		if gear_locked:
			return ""
		if toggle_worn(detail):
			notice = "jr_worn" if is_worn(detail) else "jr_unworn"
			return "click"
		return ""
	if id.begins_with("md"):
		medal = int(id.substr(2))
		return "click"
	return ""
