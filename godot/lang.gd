class_name Lang
## Bảng chữ của game: tiếng Việt và tiếng Anh. Mỗi khóa có đủ hai bản theo thứ
## tự trong CODES (có kiểm thử).

const CODES: Array[String] = ["vi", "en"]
const NAMES: Array[String] = ["Tiếng Việt", "English"]

## Ngôn ngữ đang dùng: chỉ số trong CODES.
static var current := 0

const TEXT := {
	"title": ["Dế Mèn Du Ký", "Dế Mèn Du Ký"],
	"subtitle": ["Phỏng theo truyện của Tô Hoài", "Inspired by the novel by Tô Hoài"],
	"chapter": ["Chương %d", "Chapter %d"],
	"endless_tag": ["Bất tận", "Endless"],
	"locked": ["Qua chương trước để mở", "Finish the previous chapter"],
	"home": ["Hang nhà Dế Mèn", "Dế Mèn's burrow"],
	"choose": ["Chạm vào một nơi để đi", "Tap a place to travel"],
	"best": ["Xa nhất: %d m", "Best: %d m"],
	"goal_m": ["Đích: %d m", "Goal: %d m"],
	"ch1_name": ["Bãi cỏ", "The Grass Field"],
	"ch2_name": ["Hầm rễ cây", "The Root Tunnel"],
	"ch3_name": ["Đầm sen", "The Lotus Pond"],
	"ch4_name": ["Bụi tre và mạng nhện", "Bamboo and Webs"],
	"ch5_name": ["Đường du ký", "The Long Road"],
	"ch1_story": [
		"Sau chuyện đau lòng với Dế Choắt, Dế Mèn rời cái hang quen thuộc. Chị Cốc vẫn đuổi sát phía sau. Chạy qua bãi cỏ trước khi chị bắt kịp!",
		"After the sad business with Dế Choắt, Dế Mèn leaves his burrow behind. Chị Cốc is still hot on his heels. Cross the grass field before she catches up!",
	],
	"ch2_story": [
		"Mèn chui xuống đường hầm dưới rễ cây, nơi đèn vàng le lói. Đá lăn, nước đọng, mạng nhện giăng ngang lối. Nhảy qua đá, cúi dưới tơ.",
		"Mèn ducks into the tunnel under the roots, lit by dim amber lamps. Stones, puddles and cobwebs bar the way. Jump the stones, duck the silk.",
	],
	"ch3_story": [
		"Lên khỏi hầm là đầm sen. Vũng nước chắn lối, chuồn chuồn bay vù vù ngang tầm đầu. Nhảy qua vũng, cúi dưới cánh chuồn chuồn.",
		"Back above ground lies a lotus pond. Puddles block the way and dragonflies buzz at head height. Jump the puddles, duck the dragonflies.",
	],
	"ch4_story": [
		"Bụi tre già giăng đầy tơ nhện. Cúi thấp mà luồn qua, đừng để vướng tơ. Chị Cốc chưa bỏ cuộc đâu.",
		"The old bamboo grove is thick with spider webs. Duck low and slip beneath them. Chị Cốc has not given up.",
	],
	"ch5_story": [
		"Dế Mèn đã học được bài học đầu tiên của chuyến đi. Đường phía trước còn dài, chạy xa nhất có thể.",
		"Dế Mèn has learned the first lesson of the journey. The road is long. Run as far as you can.",
	],
	"how_jump": ["Chạm bên phải: nhảy. Chạm tiếp khi đang bay: nhảy đôi.", "Tap right: jump. Tap again in the air: double jump."],
	"how_duck": ["Giữ bên trái: cúi, chui qua mạng nhện và chuồn chuồn.", "Hold left: duck under webs and dragonflies."],
	"how_attack": ["Nút Đánh: đá vỡ đá, gai; đấm vỡ chuồn chuồn, nhện. Đánh hụt thì hụt hơi.", "Strike: kick rocks, thorns; punch dragonflies, webs. A miss winds you."],
	"attack": ["Đánh", "Strike"],
	"how_keys": ["Bàn phím: Space hoặc mũi tên lên để nhảy, mũi tên xuống để cúi, J để đánh.", "Keyboard: Space or Up to jump, Down to duck, J to strike."],
	"tap_to_run": ["Chạm để chạy", "Tap to run"],
	"cuoc": ["Chị Cốc", "Chị Cốc"],
	"pause": ["Tạm dừng", "Paused"],
	"resume": ["Tiếp tục", "Resume"],
	"retry": ["Chơi lại", "Retry"],
	"menu": ["Về bản đồ", "Back to map"],
	"next": ["Chương kế", "Next chapter"],
	"won_title": ["Qua chương!", "Chapter clear!"],
	"lost_title": ["Chị Cốc bắt kịp rồi!", "Chị Cốc caught up!"],
	"stat_dist": ["Quãng đường: %d m", "Distance: %d m"],
	"stat_dew": ["Hạt sương: %d / %d", "Dew drops: %d / %d"],
	"stat_hits": ["Số lần vấp: %d", "Stumbles: %d"],
	"new_best": ["Kỷ lục mới!", "New best!"],
	"language": ["Ngôn ngữ", "Language"],
	"v_start": ["Tìm sáo trúc, cuộn chỉ và giọt sương.", "Find the bamboo flute, the thread and a dew drop."],
	"v_far": ["Đến gần vật phẩm hoặc thang hơn nhé!", "Get closer to the item or the ladder!"],
	"v_need_all": ["Cần đủ sáo, chỉ và giọt sương.", "You need the flute, the thread and the dew drop."],
	"v_have": ["Đã lấy %s. Mở bản đồ để đi tiếp.", "You already have the %s. Open the map to move on."],
	"v_got": ["Đã nhặt %s  ·  %d/3", "Picked up the %s  ·  %d/3"],
	"v_got_all": ["Đủ ba món! Xuống hầm đèn mở rương.", "All three! Go down to the lamp cellar and open the chest."],
	"v_items": ["Vật phẩm  %d/%d", "Items  %d/%d"],
	"v_ladder": ["Bàn tay  ·  Leo thang", "Hand  ·  Climb the ladder"],
	"v_take": ["Bàn tay  ·  %s", "Hand  ·  %s"],
	"v_pick": ["Làng Dế  ·  Chọn điểm đến", "Dế Village  ·  Pick a place"],
	"v_adventure": ["Ra ngoài phiêu lưu", "Go out adventuring"],
	"v_paused": ["Tạm nghỉ", "Taking a break"],
	"v_bag": ["Túi đồ", "Bag"],
	"v_win": ["Đã mở rương!", "Chest opened!"],
	"v_bag_done": ["Đến hầm đèn để mở rương.", "Go to the lamp cellar to open the chest."],
	"v_bag_todo": ["Tìm đủ ba món để mở rương.", "Find all three items to open the chest."],
	"v_again": ["Chơi lại", "Play again"],
	"v_sound_on": ["Âm thanh: bật", "Sound: on"],
	"v_sound_off": ["Âm thanh: tắt", "Sound: off"],
	"room_home": ["Hang của tôi", "My burrow"],
	"h_level": ["Cấp %d", "Level %d"],
	"h_grass": ["Hái cỏ", "Pick grass"],
	"h_dew": ["Hứng sương", "Catch dew"],
	"h_out": ["Ra ngoài", "Go outside"],
	"h_full_grass": ["Kho cỏ đã đầy.", "The grass store is full."],
	"h_full_dew": ["Bình sương đã đầy.", "The dew jar is full."],
	"h_badges": ["Huy hiệu", "Badges"],
	"h_badge_hint": ["Qua chương để nhận huy hiệu: 1 sao đồng, 2 sao bạc, 3 sao vàng.", "Clear a chapter to earn its badge: 1 star bronze, 2 silver, 3 gold."],
	"h_home": ["Về hang", "Back to the burrow"],
	"v_back": ["Về làng", "Back to the village"],
	"room_music": ["Phòng nhạc", "Music room"],
	"room_workshop": ["Xưởng may", "Sewing workshop"],
	"room_meadow": ["Đồi cỏ", "The meadow"],
	"room_cellar": ["Hầm đèn", "Lamp cellar"],
	"item_flute": ["Sáo trúc", "Bamboo flute"],
	"item_thread": ["Cuộn chỉ", "Spool of thread"],
	"item_dew": ["Giọt sương", "Dew drop"],
	"item_chest": ["Rương bí mật", "Secret chest"],
	"studio": ["Oriziro Studio  ·  orizirostudio.com", "Oriziro Studio  ·  orizirostudio.com"],
}


static func t(key: String) -> String:
	var row: Array = TEXT[key]
	return row[current]


static func tf(key: String, args: Array) -> String:
	return t(key) % args
