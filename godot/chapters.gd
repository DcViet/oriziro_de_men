class_name Chapters
## Dữ liệu các chương, theo thứ tự đi trên bản đồ từ trái sang phải. Chương cuối
## có goal = 0: chế độ chạy bất tận. Mỗi chương chọn kiểu vật cản, tốc độ và
## bảng màu để vẽ.

enum Kind { ROCK, THORN, PUDDLE, DRAGONFLY, WEB }

## Kiểu trang trí nền giữa (vẽ trong art.gd).
const DECO_GRASS := "grass"
const DECO_LOTUS := "lotus"
const DECO_BAMBOO := "bamboo"
const DECO_ROOTS := "roots"
const DECO_FIREFLY := "firefly"

const LIST: Array[Dictionary] = [
	{
		"id": "grass", "underground": false,
		"goal": 500.0, "speed0": 300.0, "speed1": 380.0,
		"gap_min": 1.25, "gap_max": 2.0,
		"kinds": [[Kind.ROCK, 3], [Kind.THORN, 3], [Kind.DRAGONFLY, 1]],
		"pal": {
			"sky_top": Color("86c9ee"), "sky_bottom": Color("f1f3d2"), "sun": Color("fff3b0"),
			"far": Color("a9d98f"), "mid": Color("7fc16b"), "deco": Color("4f9d4a"),
			"ground": Color("5aa83f"), "ground_dark": Color("3f7f2e"), "deco_kind": DECO_GRASS,
		},
	},
	{
		"id": "roots", "underground": true,
		"goal": 600.0, "speed0": 320.0, "speed1": 410.0,
		"gap_min": 1.2, "gap_max": 1.95,
		"kinds": [[Kind.ROCK, 3], [Kind.WEB, 2], [Kind.PUDDLE, 2], [Kind.THORN, 1]],
		"pal": {
			"sky_top": Color("3b2412"), "sky_bottom": Color("8a5a2b"), "sun": Color("ffd58a"),
			"far": Color("5d3a1b"), "mid": Color("754a22"), "deco": Color("e8a84a"),
			"ground": Color("d09a5c"), "ground_dark": Color("a8743d"), "deco_kind": DECO_ROOTS,
		},
	},
	{
		"id": "lotus", "underground": false,
		"goal": 700.0, "speed0": 340.0, "speed1": 430.0,
		"gap_min": 1.15, "gap_max": 1.9,
		"kinds": [[Kind.PUDDLE, 3], [Kind.ROCK, 2], [Kind.DRAGONFLY, 3]],
		"pal": {
			"sky_top": Color("6fbfdc"), "sky_bottom": Color("daf1e4"), "sun": Color("ffe9a8"),
			"far": Color("8cc9b0"), "mid": Color("5fb095"), "deco": Color("2f8a6e"),
			"ground": Color("4f9e6a"), "ground_dark": Color("367a50"), "deco_kind": DECO_LOTUS,
		},
	},
	{
		"id": "bamboo", "underground": false,
		"goal": 900.0, "speed0": 370.0, "speed1": 470.0,
		"gap_min": 1.05, "gap_max": 1.8,
		"kinds": [[Kind.THORN, 2], [Kind.WEB, 3], [Kind.DRAGONFLY, 2], [Kind.PUDDLE, 2]],
		"pal": {
			"sky_top": Color("eab06f"), "sky_bottom": Color("fbe6b9"), "sun": Color("fff0c9"),
			"far": Color("c7a46a"), "mid": Color("9db35c"), "deco": Color("6e8f3a"),
			"ground": Color("8aa046"), "ground_dark": Color("667a2f"), "deco_kind": DECO_BAMBOO,
		},
	},
	{
		"id": "endless", "underground": false,
		"goal": 0.0, "speed0": 380.0, "speed1": 560.0,
		"gap_min": 1.0, "gap_max": 1.7,
		"kinds": [[Kind.ROCK, 2], [Kind.THORN, 2], [Kind.PUDDLE, 2], [Kind.DRAGONFLY, 2], [Kind.WEB, 2]],
		"pal": {
			"sky_top": Color("2a2f6b"), "sky_bottom": Color("e58c6a"), "sun": Color("ffd9a0"),
			"far": Color("4b4a85"), "mid": Color("3a5a6e"), "deco": Color("284a52"),
			"ground": Color("3d6b45"), "ground_dark": Color("2a4c32"), "deco_kind": DECO_FIREFLY,
		},
	},
]


static func count() -> int:
	return LIST.size()


static func is_endless(idx: int) -> bool:
	return float(LIST[idx]["goal"]) <= 0.0
