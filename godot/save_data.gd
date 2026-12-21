class_name SaveData
extends RefCounted
## Dữ liệu lưu trên máy: ngôn ngữ, âm thanh, tiến độ làng, kho cỏ sương, huy hiệu.

const PATH := "user://save.json"

var lang := 0
var sound := true
## Tiến độ Làng Dế: vật phẩm đã nhặt (khóa từ manifest) và đã mở rương chưa.
var village_bag: Array[String] = []
var village_won := false
## Kho ở hang: cỏ, sương và kinh nghiệm (XP).
## Lần đầu chơi kho đầy một nửa (HomeSim.START_STOCK).
var grass := HomeSim.START_STOCK
var dew := HomeSim.START_STOCK
var xp := 0
## Cấp kho thức ăn trong hang.
var pantry := 0
## Đã thắng đối thủ nào ở màn giao đấu (4 đối thủ), mỗi bên một huy hiệu.
var duel_won: Array[bool] = [false, false, false, false]
## Đã mở đường về Chợ Lá (huy chương Người mở lối).
var road_open := false
## Lúc bấm chờ hồi sức sau khi thua (giây unix); 0 là chưa chờ.
var recover_at := 0.0
## Đã vượt đoạn đuổi bắt, mở chương II.
var chase_done := false
## Đã thắng trận thủ thành Gốc Đa (huy chương Vệ binh Gốc Đa).
var siege_won := false
## Đã xem đoạn mở đầu (ông Gió, chiếc khăn đỏ).
var intro_seen := false
## Sổ Nhật ký: nơi đã đến (pasture, road, slope, chase), bộ đếm (nhặt cỏ, hứng sương), nhiệm vụ đã nhận thưởng,
## vật phẩm sưu tầm (khóa: số lượng), trang phục đã có và đang mặc.
var visited: Array[String] = []
var stats: Dictionary = {}
var claimed: Array[String] = []
var items: Dictionary = {}
var owned: Array[String] = ["hat", "goggles", "boots", "scarf", "vest", "sash", "wings"]
var worn: Array[String] = ["hat", "goggles", "boots", "scarf", "vest", "sash", "wings"]
## Cửa hàng: sản phẩm đã mua, đồ trang trí hang đã có và đang đặt trong hang.
var purchased: Array[String] = []
var decor_owned: Array[String] = []
var decor_placed: Array[String] = []
## Tắt khi kiểm thử để không ghi đè dữ liệu thật.
var persist := true


func load_file() -> void:
	if not persist or not FileAccess.file_exists(PATH):
		return
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return
	var d: Dictionary = data
	lang = clampi(int(d.get("lang", 0)), 0, Lang.CODES.size() - 1)
	sound = bool(d.get("sound", true))
	village_bag.clear()
	var vb: Variant = d.get("village_bag", [])
	if typeof(vb) == TYPE_ARRAY:
		for k in (vb as Array):
			if typeof(k) == TYPE_STRING and not village_bag.has(String(k)):
				village_bag.append(String(k))
	village_won = bool(d.get("village_won", false))
	grass = maxi(0, int(d.get("grass", 0)))
	dew = maxi(0, int(d.get("dew", 0)))
	xp = maxi(0, int(d.get("xp", 0)))
	pantry = clampi(int(d.get("pantry", 0)), 0, HomeSim.PANTRY_CAP.size() - 1)
	road_open = bool(d.get("road_open", false))
	recover_at = maxf(0.0, float(d.get("recover_at", 0.0)))
	chase_done = bool(d.get("chase_done", false))
	siege_won = bool(d.get("siege_won", false))
	intro_seen = bool(d.get("intro_seen", false))
	_strings(d.get("visited", []), visited)
	_strings(d.get("claimed", []), claimed)
	var st: Variant = d.get("stats", {})
	stats.clear()
	if typeof(st) == TYPE_DICTIONARY:
		for k in (st as Dictionary):
			stats[String(k)] = maxi(0, int((st as Dictionary)[k]))
	var it: Variant = d.get("items", {})
	items.clear()
	if typeof(it) == TYPE_DICTIONARY:
		for k in (it as Dictionary):
			items[String(k)] = maxi(0, int((it as Dictionary)[k]))
	if d.has("owned"):
		_strings(d["owned"], owned)
	if d.has("worn"):
		_strings(d["worn"], worn)
	enforce_gear_lock()
	_strings(d.get("purchased", []), purchased)
	_strings(d.get("decor_owned", []), decor_owned)
	_strings(d.get("decor_placed", []), decor_placed)
	var dw: Variant = d.get("duel_won", [])
	if typeof(dw) == TYPE_ARRAY:
		for i in mini((dw as Array).size(), 4):
			duel_won[i] = bool((dw as Array)[i])


## Đọc mảng chuỗi (bỏ phần tử sai kiểu, bỏ trùng) vào `out`.
## Trang bị đang khóa: luôn mặc bộ mặc định, dù bản lưu cũ có đổi.
func enforce_gear_lock() -> void:
	if JournalSim.gear_locked:
		worn = ["hat", "goggles", "boots", "scarf", "vest", "sash", "wings"]


func _strings(v: Variant, out: Array[String]) -> void:
	out.clear()
	if typeof(v) != TYPE_ARRAY:
		return
	for k in (v as Array):
		if typeof(k) == TYPE_STRING and not out.has(String(k)):
			out.append(String(k))


func save() -> void:
	if not persist:
		return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"lang": lang,
		"sound": sound,
		"village_bag": village_bag,
		"village_won": village_won,
		"grass": grass,
		"dew": dew,
		"xp": xp,
		"pantry": pantry,
		"duel_won": duel_won,
		"road_open": road_open,
		"recover_at": recover_at,
		"chase_done": chase_done,
		"siege_won": siege_won,
		"intro_seen": intro_seen,
		"visited": visited,
		"stats": stats,
		"claimed": claimed,
		"items": items,
		"owned": owned,
		"worn": worn,
		"purchased": purchased,
		"decor_owned": decor_owned,
		"decor_placed": decor_placed,
	}))
