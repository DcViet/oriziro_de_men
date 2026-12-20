class_name StorySim
extends RefCounted
## Đoạn hội thoại chen giữa các màn của hành trình Chợ Lá (Chợ Lá, đuổi bắt, thủ thành, kết): màn mờ đen, vài câu thoại, rồi mờ đen
## sang màn kế để cả hành trình liền một mạch. Thuần mô phỏng; main lo chuyển màn.

## Mỗi cảnh: ảnh nền (art/chase), và các dòng [khóa tên người nói ("" là lời dẫn), khóa lời thoại].
const SCENES := {
	"market_start": {"bg": "field.webp", "lines": [["road_n_hero", "st_i1"], ["road_n_lady", "st_i2"], ["road_n_hero", "st_i3"]]},
	"market_end": {"bg": "field.webp", "lines": [["road_n_ant", "st_m1"], ["road_n_lady", "st_m2"], ["road_n_hero", "st_m3"]]},
	"market_flee": {"bg": "field.webp", "lines": [["road_n_hero", "st_f1"], ["road_n_lady", "st_f2"]]},
	# Trò chuyện có lựa chọn ở dòng cuối: "choices" là [khóa nhãn, kết quả].
	"cricket_taunt": {"bg": "hill.webp", "lines": [["duel_n0", "st_t1"], ["duel_n0", "st_t2"], ["road_n_hero", "st_t3"]],
		"choices": [["ch_duel", "duel"], ["ch_ignore", "none"]]},
	"cricket_friend": {"bg": "hill.webp", "lines": [["duel_n0", "st_f_1"], ["duel_n0", "st_f_2"]],
		"choices": [["ch_pasture", "pasture"], ["ch_rematch", "duel"], ["ch_bye", "none"]]},
	"cricket_news": {"bg": "hill.webp", "lines": [["", "st_s1"], ["duel_n0", "st_s2"], ["duel_n0", "st_s3"]],
		"choices": [["ch_fight", "siege"], ["ch_ignore", "none"]]},
	"cricket_again": {"bg": "hill.webp", "lines": [["duel_n0", "st_a1"]],
		"choices": [["ch_fight", "siege"], ["ch_ignore", "none"]]},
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
## Kết quả người chơi chọn ở dòng cuối ("" nếu cảnh không có lựa chọn).
var choice := ""


func open(scene_id: String) -> void:
	id = scene_id
	choice = ""
	line = 0
	age = 0.0
	t = 0.0
	events.clear()


func lines() -> Array:
	return (SCENES[id]["lines"] as Array) if SCENES.has(id) else []


## Các lựa chọn đang hiện (chỉ ở dòng cuối của cảnh có lựa chọn).
func choices() -> Array:
	if SCENES.has(id) and SCENES[id].has("choices") and line >= lines().size() - 1:
		return SCENES[id]["choices"]
	return []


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
			if t < TAP_WAIT or not choices().is_empty():
				return
			line += 1
			t = 0.0
			events.append("click")
			if line >= lines().size():
				events.append("done")
		"skip":
			# Cảnh có lựa chọn thì bỏ qua là nhảy tới lựa chọn, không tự chọn thay người chơi.
			if SCENES.has(id) and SCENES[id].has("choices"):
				line = lines().size() - 1
				return
			events.append("done")
		"c0", "c1", "c2":
			var cs := choices()
			var i := int(k.substr(1))
			if i < cs.size() and t >= TAP_WAIT:
				choice = String(cs[i][1])
				events.append("click")
				events.append("done")
