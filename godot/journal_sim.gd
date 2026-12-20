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
const TRAVEL := ["go-meadow", "go-pasture", "go-banyan"]
const PLACE_ICON := ["nav/home", "items/dew", "items/basket", "items/silk", "items/wings"]

## Nhiệm vụ: tiến độ lấy từ `src` (stat: bộ đếm, visited: đã đến, duel: số trận thắng, flag: cờ của save),
## cần `need`, thưởng `reward` {khóa: số lượng} (trang phục thì thêm vào tủ đồ).
const QUESTS := [
	{"id": "grass", "icon": "items/grass", "src": "stat", "key": "pasture_grass", "need": 3, "place": 1, "reward": {"honey": 1}},
	{"id": "dew", "icon": "items/dew", "src": "stat", "key": "pasture_dew", "need": 3, "place": 1, "reward": {"strawberry": 1}},
	{"id": "market", "icon": "items/basket", "src": "visited", "key": "road", "need": 1, "place": 2, "reward": {"chestnut": 2}},
	{"id": "duel", "icon": "nav/medal", "src": "duel", "key": "", "need": 1, "place": 0, "reward": {"lotus": 1}},
	{"id": "road", "icon": "items/silk", "src": "flag", "key": "road_open", "need": 1, "place": 2, "reward": {"bedroll": 1}},
]
## Món trang phục (có icon trong kit). Mèn đang mặc sẵn bảy món đầu trên sprite; túi ngủ là thưởng nhiệm vụ.
const EQUIP := ["hat", "goggles", "boots", "scarf", "vest", "sash", "wings", "bedroll"]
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
var gear := false
## Khóa chữ của dòng nhắc (như "Mở chặng để đọc trang này"), rỗng là không có.
var notice := ""
## Nhiệm vụ vừa nhận thưởng đang hiện bảng thưởng; -1 là không.
var reward := -1


func _init() -> void:
	save.persist = false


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


func place_open(i: int) -> bool:
	return i < TRAVEL.size()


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
	reward = i
	save.save()
	return true


# ---------------------------------------------------------------- túi đồ, trang phục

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


func is_worn(k: String) -> bool:
	return save.worn.has(k)


func toggle_worn(k: String) -> bool:
	if not save.owned.has(k):
		return false
	if save.worn.has(k):
		save.worn.erase(k)
	else:
		save.worn.append(k)
	save.save()
	return true


# ---------------------------------------------------------------- bấm trong sổ

## Xử lý id bấm của sổ (bỏ tiền tố "jr-"). Trả về sự kiện cho làng: "" (không gì), "click", "reward", "bag", "map", "go-..." (đi tới).
func act(id: String) -> String:
	notice = ""
	if reward >= 0:
		if id == "rw":
			reward = -1
			return "click"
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
			gear = false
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
	if id == "gear" or id == "items":
		gear = id == "gear"
		detail = "hat" if gear else "grass"
		return "click"
	if id.begins_with("bi"):
		detail = id.substr(2)
		return "click"
	if id == "bw":
		if toggle_worn(detail):
			notice = "jr_worn" if is_worn(detail) else "jr_unworn"
			return "click"
		return ""
	if id.begins_with("md"):
		medal = int(id.substr(2))
		return "click"
	return ""
