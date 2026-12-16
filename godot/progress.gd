class_name Progress
## Cấp của Dế Mèn theo kinh nghiệm (XP) và sức chứa kho cỏ, sương theo cấp.

## XP cần có để đạt cấp n (cấp 1 là 0): 0, 30, 90, 180, 300, 450...
static func level_xp(n: int) -> int:
	return 15 * n * (n - 1)


static func level_of(xp: int) -> int:
	var n := 1
	while xp >= level_xp(n + 1):
		n += 1
	return n


## Phần trăm đã đi trong cấp hiện tại (0..1).
static func fraction(xp: int) -> float:
	var n := level_of(xp)
	var a := level_xp(n)
	var b := level_xp(n + 1)
	return clampf(float(xp - a) / float(b - a), 0.0, 1.0)


## Sức chứa mỗi kho (cỏ, sương) ở cấp n.
static func capacity(n: int) -> int:
	return 10 + n
