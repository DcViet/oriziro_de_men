class_name Stage
extends RefCounted
## Tỷ lệ chung của các map 2,5D (Bãi Cỏ Sương, dốc Chợ Lá): một nguồn duy nhất cho cỡ Dế Mèn theo độ sâu và tốc độ đi,
## để qua map nào Mèn cũng cùng cỡ so với cảnh và cùng "nhịp" đi. Tốc độ tính theo thân Mèn (thân dài bao nhiêu thì
## mỗi giây đi được bấy nhiêu lần), nên cỡ lớn lên thì đi nhanh theo, đúng phối cảnh.
## Võ đài là cảnh đánh nhau, giữ cỡ riêng (ô vẽ 230) nên không dùng lớp này.

## Cỡ ô vẽ của Mèn khi đứng ở độ sâu y (màn 1280 x 720): xa (y nhỏ) thì nhỏ, gần thì lớn. Tại y = 430 là 179, bằng
## cỡ cũ ở dốc Chợ Lá.
const BODY_BASE := 153.0
const BODY_SLOPE := 0.06
## Thân dài mỗi giây khi cần đẩy hết cỡ.
const WALK_BODIES := 1.7
## Cỡ ô vẽ Mèn dùng cho tranh chiều rộng 230 (ô gốc của sprite), để ra tỉ lệ vẽ.
const SPRITE_BOX := 230.0


static func body_size(y: float) -> float:
	return BODY_BASE + y * BODY_SLOPE


## Tỉ lệ vẽ cho sprite có ô gốc 230 điểm ảnh.
static func sprite_scale(y: float) -> float:
	return body_size(y) / SPRITE_BOX


## Tốc độ đi ngang (điểm ảnh mỗi giây) khi Mèn đứng ở độ sâu y; chiều dọc còn chia thêm độ dẹt phối cảnh của từng map.
static func walk_speed(y: float) -> float:
	return WALK_BODIES * body_size(y)
