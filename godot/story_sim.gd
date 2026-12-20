class_name StorySim
extends RefCounted
## Đoạn hội thoại chen giữa các màn của hành trình Chợ Lá (Chợ Lá, đuổi bắt, thủ thành, kết): màn mờ đen, vài câu thoại, rồi mờ đen
## sang màn kế để cả hành trình liền một mạch. Thuần mô phỏng; main lo chuyển màn.

## Mỗi cảnh: ảnh nền (art/chase), và các dòng [khóa tên người nói ("" là lời dẫn), khóa lời thoại].
const SCENES := {
	"market_start": {"bg": "field.webp", "lines": [["road_n_hero", "st_i1"], ["road_n_lady", "st_i2"], ["road_n_hero", "st_i3"]]},
	"market_end": {"bg": "field.webp", "lines": [["road_n_ant", "st_m1"], ["road_n_lady", "st_m2"], ["road_n_hero", "st_m3"]]},
	"market_flee": {"bg": "field.webp", "lines": [["road_n_hero", "st_f1"], ["road_n_lady", "st_f2"]]},
	"siege_call": {"bg": "hill.webp", "lines": [["", "st_s1"], ["duel_n0", "st_s2"], ["duel_n0", "st_s3"], ["road_n_hero", "st_s4"]]},
	"pasture_lead": {"bg": "hill.webp", "lines": [["duel_n0", "st_p1"], ["duel_n0", "st_p2"]]},
	"siege_won": {"bg": "hill.webp", "lines": [["road_n_hero", "st_w1"], ["duel_n1", "st_w2"], ["", "st_w3"]]},
}
## Mới hiện dòng thì chưa nhận chạm, khỏi lỡ tay lướt qua.
const TAP_WAIT := 0.3

var id := ""
var line := 0
## Giây từ lúc vào cảnh (ảnh nền sáng dần) và từ lúc sang dòng này.
var age := 0.0
var t := 0.0
## done: hết cảnh (hoặc bỏ qua); click.
var events: Array[String] = []


func open(scene_id: String) -> void:
	id = scene_id
	line = 0
	age = 0.0
	t = 0.0
	events.clear()


func lines() -> Array:
	return (SCENES[id]["lines"] as Array) if SCENES.has(id) else []


func bg() -> String:
	return String(SCENES[id]["bg"]) if SCENES.has(id) else "field.webp"


## Dòng đang hiện: [tên người nói (đã dịch, "" là lời dẫn), lời thoại].
func current() -> Array:
	var l := lines()
	if line >= l.size():
		return ["", ""]
	var pair: Array = l[line]
	return [Lang.t(String(pair[0])) if String(pair[0]) != "" else "", Lang.t(String(pair[1]))]


func step(dt: float) -> void:
	age += dt
	t += dt


## next (chạm màn hình, Enter, Space), skip (bỏ cả cảnh).
func press(k: String) -> void:
	match k:
		"next":
			if t < TAP_WAIT:
				return
			line += 1
			t = 0.0
			events.append("click")
			if line >= lines().size():
				events.append("done")
		"skip":
			events.append("done")
