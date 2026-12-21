class_name ChatSim
extends RefCounted
## Lời NPC nói ngắn ngay trên bản đồ: một bong bóng trên đầu người nói kèm vài nút chọn nhỏ (khác StorySim là cảnh thoại chen giữa
## các màn). Dế đồng dùng ở Đồi cỏ và Cánh đồng. Thuần mô phỏng; main lo việc sau khi chọn.

## Mỗi lời: "say" khóa lời thoại, "choices" là [khóa nhãn, kết quả]; ai cũng có một lối "mặc kệ / chào" để thoát.
const CHATS := {
	"cricket_taunt": {"say": "ch_taunt", "choices": [["ch_duel", "duel"], ["ch_ignore", "none"]]},
	"cricket_friend": {"say": "ch_friend", "choices": [["ch_pasture", "pasture"], ["ch_rematch", "duel"], ["ch_bye", "none"]]},
	"mole_taunt": {"say": "ch_mole", "choices": [["ch_polite", "duel"], ["ch_sorry", "none"]]},
	"mole_friend": {"say": "ch_mole_friend", "choices": [["ch_rematch", "duel"], ["ch_bye", "none"]]},
	"mantis_taunt": {"say": "ch_mantis", "choices": [["ch_learn", "duel"], ["ch_later", "none"]]},
	"mantis_friend": {"say": "ch_mantis_friend", "choices": [["ch_rematch", "duel"], ["ch_bye", "none"]]},
	"cutter_taunt": {"say": "ch_cutter", "choices": [["ch_duel", "duel"], ["ch_later", "none"]]},
	"cutter_friend": {"say": "ch_cutter_friend", "choices": [["ch_rematch", "duel"], ["ch_bye", "none"]]},
	"cricket_news": {"say": "ch_news", "choices": [["ch_fight", "siege"], ["ch_ignore", "none"]]},
	"cricket_again": {"say": "ch_again", "choices": [["ch_fight", "siege"], ["ch_ignore", "none"]]},
}
## Mới hiện thì chưa nhận chạm, khỏi lỡ tay.
const TAP_WAIT := 0.25

var id := ""
## Giây từ lúc mở (bong bóng hiện dần).
var t := 0.0
## Kết quả người chơi chọn ("none" nếu thoát).
var choice := ""
## done: đã chọn (choice có kết quả); click.
var events: Array[String] = []


func open(chat_id: String) -> void:
	id = chat_id
	choice = ""
	t = 0.0
	events.clear()


func is_open() -> bool:
	return id != ""


func say() -> String:
	return Lang.t(String(CHATS[id]["say"])) if CHATS.has(id) else ""


func choices() -> Array:
	return (CHATS[id]["choices"] as Array) if CHATS.has(id) else []


func step(dt: float) -> void:
	if is_open():
		t += dt


## c0..c2 chọn theo thứ tự; close (Esc) là thoát, không chọn gì.
func press(k: String) -> void:
	if not is_open() or t < TAP_WAIT:
		return
	var cs := choices()
	if k == "close":
		choice = "none"
	elif k.begins_with("c") and int(k.substr(1)) < cs.size():
		choice = String(cs[int(k.substr(1))][1])
	else:
		return
	id = ""
	events.append("click")
	events.append("done")
