class_name SaveData
extends RefCounted
## Dữ liệu lưu trên máy: số sao từng chương, kỷ lục chạy bất tận, ngôn ngữ, âm thanh.

const PATH := "user://save.json"

var stars: Array[int] = []
var best_endless := 0.0
var lang := 0
var sound := true
## Tiến độ Làng Dế: vật phẩm đã nhặt (khóa từ manifest) và đã mở rương chưa.
var village_bag: Array[String] = []
var village_won := false
## Kho ở hang: cỏ, sương và kinh nghiệm (XP).
var grass := 0
var dew := 0
var xp := 0
## Đã thắng đối thủ nào ở màn giao đấu (4 đối thủ), mỗi bên một huy hiệu.
var duel_won: Array[bool] = [false, false, false, false]
## Đã mở đường về Chợ Lá (huy chương Người mở lối).
var road_open := false
## Đã vượt đoạn đuổi bắt, mở chương II.
var chase_done := false
## Đã thắng trận thủ thành Gốc Đa (huy chương Vệ binh Gốc Đa).
var siege_won := false
## Tắt khi kiểm thử để không ghi đè dữ liệu thật.
var persist := true


func _init() -> void:
	for i in Chapters.count():
		stars.append(0)


func is_unlocked(idx: int) -> bool:
	if idx <= 0:
		return true
	return stars[idx - 1] > 0


func record_run(idx: int, star_count: int, distance_m: float) -> bool:
	## Trả về true nếu phá kỷ lục chạy bất tận.
	var broke := false
	if Chapters.is_endless(idx):
		if distance_m > best_endless:
			best_endless = distance_m
			broke = true
	elif star_count > stars[idx]:
		stars[idx] = star_count
	save()
	return broke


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
	var s: Variant = d.get("stars", [])
	if typeof(s) == TYPE_ARRAY:
		for i in mini(stars.size(), (s as Array).size()):
			stars[i] = clampi(int(s[i]), 0, 3)
	best_endless = maxf(0.0, float(d.get("best_endless", 0.0)))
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
	road_open = bool(d.get("road_open", false))
	chase_done = bool(d.get("chase_done", false))
	siege_won = bool(d.get("siege_won", false))
	var dw: Variant = d.get("duel_won", [])
	if typeof(dw) == TYPE_ARRAY:
		for i in mini((dw as Array).size(), 4):
			duel_won[i] = bool((dw as Array)[i])


func save() -> void:
	if not persist:
		return
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"stars": stars,
		"best_endless": best_endless,
		"lang": lang,
		"sound": sound,
		"village_bag": village_bag,
		"village_won": village_won,
		"grass": grass,
		"dew": dew,
		"xp": xp,
		"duel_won": duel_won,
		"road_open": road_open,
		"chase_done": chase_done,
		"siege_won": siege_won,
	}))
