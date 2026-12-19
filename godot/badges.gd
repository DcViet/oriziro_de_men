class_name Badges
## Huy hiệu của Dế Mèn: bốn đối thủ ở võ đài, Người mở lối (thông đường về Chợ Lá), Vệ binh Gốc Đa (thắng trận thủ thành).
## Mỗi huy hiệu chỉ có hai trạng thái: chưa có hoặc đã có.

## Khóa chữ của từng huy hiệu (xem lang.gd).
const NAMES := ["duel_n0", "duel_n1", "duel_n2", "duel_n3", "road_medal", "td_end"]


static func count() -> int:
	return NAMES.size()


## Danh sách đã đạt, cùng thứ tự với NAMES.
static func earned(save: SaveData) -> Array[bool]:
	var out: Array[bool] = []
	for i in 4:
		out.append(i < save.duel_won.size() and save.duel_won[i])
	out.append(save.road_open)
	out.append(save.siege_won)
	return out
