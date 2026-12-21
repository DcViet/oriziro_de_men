class_name JournalView
## Vẽ cuốn sổ Nhật ký của họa sĩ (kit V8): năm tab (Nhật ký, Bản đồ, Nhiệm vụ, Túi đồ, Huy hiệu), bảng thưởng và bảng tạm dừng.
## Bố cục lấy nguyên từ menu.js của kit trên khung 1600 x 900, vẽ thu về khung game 1280 x 720 (K = 0,8): mọi tọa độ trong file này
## là tọa độ của họa sĩ ("art"), chỉ khi tạo vùng chạm mới đổi sang hệ game. Dữ liệu và thao tác nằm ở JournalSim.

const K := 0.8
const BROWN := Color("573418")
const GREEN := Color("25482a")
const RUST := Color("a03719")
const CREAM := Color("fff3ce")
const INK := Color("5a351e")
const TAB_X := 126.0
const TAB_STEP := 266.0
const TABS := ["journal", "map", "quest", "bag", "medal"]
const TAB_MODE := ["journal", "map", "quest", "bag", "badges"]
const TAB_ICON := ["nav/journal", "nav/map", "nav/quest", "nav/bag", "nav/medal"]
## Ảnh nhỏ cắt từ ảnh chặng: góc trái, góc trên (phần trăm ảnh) và cạnh (phần trăm chiều cao).
const CROP := [[0.09, 0.12, 0.72], [0.21, 0.18, 0.34], [0.12, 0.12, 0.72], [0.56, 0.03, 0.62], [0.30, 0.08, 0.62]]

## Phông viết tay MenGioPen cho tab, tiêu đề và lời kể (bộ UI màu nước); Nunito Bold Italic là phông dự phòng. MenGioPen nhỏ hơn cùng cỡ nên chữ được nhân PEN_SCALE.
static var note_font: Font = preload("res://ui/MenGioPen.ttf")
const PEN_SCALE := 1.3
static var page_font: Font = preload("res://ui/Caveat_700Bold.ttf")
static var _tex := {}
static var _tab_on: Texture2D
## Phép biến đổi của màn (co vào giữa cửa sổ), do VillageView.draw đặt.
static var screen := Transform2D.IDENTITY
## Dịch cả cuốn sổ theo chiều dọc (điểm art) lúc trượt vào.
static var _lift := 0.0
static var _hits: Array
static var _live := false


# ---------------------------------------------------------------- hình cơ bản (tọa độ art)

static func img(path: String) -> Texture2D:
	if not _tex.has(path):
		var f := "res://art/village/%s" % path if path.begins_with("props/") else "res://art/kit/%s" % path
		_tex[path] = load(f + ".png" if ResourceLoader.exists(f + ".png") else f + ".webp") as Texture2D
	return _tex[path]


static func _base(ci: CanvasItem) -> void:
	ci.draw_set_transform_matrix(screen * Transform2D(0.0, Vector2(K, K), 0.0, Vector2(0.0, _lift * K)))


static func _turn(ci: CanvasItem, x: float, y: float, a: float) -> void:
	ci.draw_set_transform_matrix(screen * Transform2D(a, Vector2(K, K), 0.0, Vector2(x * K, (y + _lift) * K)))


static func pic(ci: CanvasItem, path: String, x: float, y: float, w: float, h: float = -1.0, mod: Color = Color.WHITE) -> void:
	ci.draw_texture_rect(img(path), Rect2(x, y, w, w if h < 0.0 else h), false, mod)


static func rect(ci: CanvasItem, x: float, y: float, w: float, h: float, col: Color) -> void:
	ci.draw_rect(Rect2(x, y, w, h), col)


## Chữ co nhỏ cho vừa bề rộng `maxw`; align: -1 trái, 0 giữa, 1 phải; (x, y) là giữa dòng theo chiều dọc.
static func txt(ci: CanvasItem, font: Font, s: String, x: float, y: float, size: int, col: Color, align: int = -1, maxw: float = 1500.0) -> void:
	var sz := float(size) * (PEN_SCALE if font == note_font else 1.0)
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(sz)).x
	if w > maxw:
		sz = sz * maxw / w
		w = maxw
	var isz := maxi(8, int(sz))
	var left := x - w * 0.5 if align == 0 else (x - w if align > 0 else x)
	var base := y + (font.get_ascent(isz) - font.get_descent(isz)) * 0.5
	ci.draw_string(font, Vector2(left, base), s, HORIZONTAL_ALIGNMENT_LEFT, -1, isz, col)


static func note(ci: CanvasItem, s: String, x: float, y: float, size: int, col: Color = INK, maxw: float = 560.0) -> void:
	txt(ci, note_font, s, x, y, size, col, 0, maxw)


## Nhãn nhiều dòng canh giữa quanh (x, y), mỗi dòng cao `lh`.
static func note_wrap(ci: CanvasItem, s: String, x: float, y: float, size: int, maxw: float, lh: float) -> void:
	var words := s.split(" ")
	var lines: Array[String] = []
	var cur := ""
	for w in words:
		var t := w if cur == "" else cur + " " + w
		if cur != "" and note_font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, int(size * PEN_SCALE)).x > maxw:
			lines.append(cur)
			cur = w
		else:
			cur = t
	lines.append(cur)
	var y0 := y - lh * 0.5 * float(lines.size() - 1)
	for i in lines.size():
		note(ci, lines[i], x, y0 + lh * i, size, INK, maxw)


static func paper(ci: CanvasItem, x: float, y: float, w: float, h: float, col: Color = Color("fff3d1")) -> void:
	for k in 4:
		ci.draw_rect(Rect2(x - 2.0 + k, y + 6.0 - k, w + 4.0 - k * 2.0, h), Color(0.39, 0.21, 0.05, 0.1))
	ci.draw_rect(Rect2(x, y, w, h), col)


static func corner(ci: CanvasItem, x: float, y: float, a: float) -> void:
	var m := Transform2D(a, Vector2.ONE, 0.0, Vector2(x, y))
	ci.draw_colored_polygon(PackedVector2Array([m * Vector2(0, 0), m * Vector2(47, 0), m * Vector2(0, 47)]), Color("80451d"))
	ci.draw_colored_polygon(PackedVector2Array([m * Vector2(0, 0), m * Vector2(38, 0), m * Vector2(0, 38)]), Color("d5983b"))


## Nét đứt theo đường cong Bézier bậc ba.
static func dashed(ci: CanvasItem, p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, col: Color, w: float, on: float, off: float) -> void:
	var pts := PackedVector2Array()
	for i in 41:
		var t := float(i) / 40.0
		var u := 1.0 - t
		pts.append(u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3)
	var run := 0.0
	var draw_now := true
	for i in range(1, pts.size()):
		var seg := pts[i - 1].distance_to(pts[i])
		if draw_now:
			ci.draw_line(pts[i - 1], pts[i], col, w, true)
		run += seg
		if run >= (on if draw_now else off):
			run = 0.0
			draw_now = not draw_now


## Thêm vùng chạm (tọa độ art) vào danh sách khi sổ nhận chạm.
static func hit(id: String, x: float, y: float, w: float, h: float) -> void:
	if _live:
		_hits.append({"rect": Rect2(x * K, (y + _lift) * K, w * K, h * K), "id": id})


## Nút chữ: xanh rêu, hoặc vàng khi `active`.
static func btn(ci: CanvasItem, font: Font, label: String, x: float, y: float, w: float, id: String, active: bool = false, h: float = 85.0) -> void:
	Kit.button(ci, Rect2(x, y, w, h), active)
	txt(ci, DuelView._font(font), label, x + w * 0.5, y + h * 0.46, 30, Kit.label_color(active), 0, w * 0.78)
	hit(id, x, y, w, h)


static func line(ci: CanvasItem, x: float, y: float, w: float) -> void:
	rect(ci, x, y, w, 2.0, Color("9e692b50"))


static func head(ci: CanvasItem, font: Font, t: String) -> void:
	txt(ci, note_font, t, 879, 199, 43, GREEN, -1, 535)
	line(ci, 880, 238, 546)


static func row(ci: CanvasItem, font: Font, i: int, icon: String, t: String, info: String, lock: bool, active: bool, id: String, pitch: float = 94.0, tint: Color = Color.WHITE) -> void:
	var y := 254.0 + i * pitch
	if active:
		pic(ci, "plates/secondary", 873, y, 564, 87)
	else:
		line(ci, 897, y + 87.0, 521)
	var f := DuelView._font(font)
	pic(ci, icon, 903, y + 8.0, 70, 70, tint)
	txt(ci, f, t, 987, y + 44.0, 29, CREAM if active else BROWN, -1, 300)
	if lock:
		pic(ci, "nav/lock", 1340, y + 17.0, 51, 51)
	else:
		txt(ci, f, info, 1405, y + 44.0, 24, Color("ffdf83") if active else RUST, 1, 130)
	hit(id, 877, y, 550, 88)


## Sổ mở trống (journal/book, vòng gáy ở giữa) và một tab: olive, tab đang mở màu đỏ có dấu tích bên phải (chừa 20% bề rộng cho dấu).
static func book(ci: CanvasItem) -> void:
	pic(ci, "journal/book", 45, 74, 1510, 826)


static func tab(ci: CanvasItem, f: Font, x: float, icon: String, label: String, on: bool) -> void:
	ci.draw_texture_rect(img("journal/tab_selected" if on else "journal/tab"), Rect2(x, 40, 264, 74), false)
	pic(ci, icon, x + 22, 49, 56, 56)
	txt(ci, note_font, label, x + 86, 78, 27, CREAM, -1, 130)


# ---------------------------------------------------------------- cuốn sổ

## Vẽ cuốn sổ đang mở ở tab của `s.mode`. Vùng chạm (hệ game) vào `hits` khi sổ đã mở xong.
static func draw(ci: CanvasItem, font: Font, s: VillageSim, held: Dictionary, hits: Array) -> void:
	var jr := s.jr
	var e := s.book_eased()
	_hits = hits
	_live = s.book_ready() and jr.reward < 0
	_lift = (1.0 - e) * 120.0
	ci.draw_set_transform_matrix(screen)
	ci.draw_rect(Rect2(0, 0, 1280, 720), Color(0.035, 0.1, 0.07, 0.67 * e))
	_base(ci)
	book(ci)
	var f := DuelView._font(font)
	var cur := TAB_MODE.find(s.mode)
	for i in TABS.size():
		var x := TAB_X + i * TAB_STEP
		tab(ci, f, x, TAB_ICON[i], Lang.t("jr_t_" + String(TABS[i])), i == cur)
		hit(TAB_MODE[i], x, 39, 264, 80)
	VillageView.kit_button(ci, "close", Vector2(1514.5, 96.5), 100.0 * (0.91 if held.get("close", false) else 1.0))
	hit("close", 1470, 52, 89, 89)
	match s.mode:
		"journal":
			_journal(ci, font, jr)
		"map":
			_map(ci, font, jr, s)
		"quest":
			_quest(ci, font, jr)
		"bag":
			_bag(ci, font, jr)
		"badges":
			_medal(ci, font, jr, s.badges)
	if jr.notice != "" and not (s.mode == "bag" and jr.sub == "gear"):
		note(ci, Lang.t(jr.notice), 1140, 725, 22, RUST, 520)
	if jr.reward >= 0:
		_reward(ci, font, jr, hits, s.book_ready())
	ci.draw_set_transform_matrix(screen)


static func _journal(ci: CanvasItem, font: Font, jr: JournalSim) -> void:
	var i := jr.chapter
	var c: Dictionary = JournalSim.CHAPTERS[i]
	var f := DuelView._font(font)
	txt(ci, f, Lang.t(String(c["name"])), 430, 197, 45, GREEN, 0, 530)
	var photo := img("pages/" + String(c["photo"]))
	_turn(ci, 439, 416, -0.048)
	paper(ci, -261, -162, 522, 326)
	ci.draw_texture_rect(photo, Rect2(-250, -151, 500, 280), false)
	corner(ci, -263, -164, 0.0)
	corner(ci, 263, 166, PI)
	note(ci, Lang.t("jr_cap%d" % i), 0, 146, 24, INK, 410)
	_turn(ci, 196, 550, -0.19)
	pic(ci, String(c["sticker"]), -58, -58, 116)
	_base(ci)
	for n in int(c["lines"]):
		note(ci, Lang.t("jr_s%d_%d" % [i, n]), 449, 627 + n * 36, 30, INK, 533)
	_turn(ci, 1033, 316, -0.068)
	paper(ci, -142, -132, 284, 264)
	var cr: Array = CROP[i]
	var r: float = photo.get_height() * float(cr[2])
	ci.draw_texture_rect_region(photo, Rect2(-130, -120, 260, 210), Rect2(photo.get_width() * float(cr[0]), photo.get_height() * float(cr[1]), r, r * 0.87))
	note(ci, Lang.t("jr_snap%d" % i), 0, 110, 26, INK, 244)
	corner(ci, -143, -133, 0.0)
	corner(ci, 143, 133, PI)
	_base(ci)
	dashed(ci, Vector2(900, 480), Vector2(1080, 431), Vector2(1145, 548), Vector2(1212, 402), Color("ab7744"), 3.0, 7.0, 9.0)
	_turn(ci, 1042, 530, 0.026)
	pic(ci, "plates/title", -167, -45, 334, 90)
	txt(ci, f, Lang.t("jr_keep_t"), 0, -2, 28, INK, 0, 230)
	_turn(ci, 1038, 639, 0.028)
	pic(ci, "slots/slot_paper", -133, -60, 120, 120)
	pic(ci, String(c["keep"]), -126, -54, 105, 105)
	note_wrap(ci, Lang.t("jr_keep%d" % i), 73, 0, 27, 140, 30)
	_base(ci)
	hit("jr-keep", 890, 568, 303, 150)
	# Dải ảnh chọn chặng: ba ô một lúc, cuộn theo chặng đang xem.
	var first := clampi(i - 1, 0, JournalSim.CHAPTERS.size() - 3)
	_turn(ci, 1323, 423, 0.045)
	paper(ci, -108, -245, 216, 490, Color("9a5e32"))
	for n in 3:
		var id := first + n
		var y := -230.0 + 159.0 * n
		var open := jr.chapter_open(id)
		rect(ci, -98, y - 5, 196, 150, Color("a82f15") if id == i else Color("f6e4ba"))
		ci.draw_texture_rect(img("pages/" + String(JournalSim.CHAPTERS[id]["photo"])), Rect2(-92, y, 184, 105), false, Color.WHITE if open else Color(0.35, 0.35, 0.35))
		if not open:
			pic(ci, "nav/lock", -22, y + 22, 60, 60)
		note(ci, Lang.t(String(JournalSim.CHAPTERS[id]["name"])), 0, y + 124, 23, Color("fff5db") if id == i else INK, 177)
	corner(ci, -109, -246, 0.0)
	corner(ci, 109, 246, PI)
	_base(ci)
	for n in 3:
		hit("jr-ch%d" % (first + n), 1204, 176 + n * 159, 234, 159)
	txt(ci, page_font, "0%d / 0%d" % [i + 1, JournalSim.CHAPTERS.size()], 1309, 705, 34, RUST, 0)


## Chấm Bãi Cỏ Sương trên bản đồ hang (giữa Đồi cỏ ở (672, 138) và Gốc Đa ở (1150, 170), theo ảnh làng 1280 x 720).
const PASTURE_PIN := Vector2(910.0, 158.0)
const CAVE_MAP := Rect2(150, 276, 586, 330)


## Bản đồ: trang trái là bản đồ hang (ảnh làng của họa sĩ, mỗi phòng một chấm bấm để đến thẳng), trang phải là chặng đường
## của nhật ký (chọn một nơi rồi bấm nút Đến).
static func _map(ci: CanvasItem, font: Font, jr: JournalSim, s: VillageSim) -> void:
	var i := jr.where
	var f := DuelView._font(font)
	txt(ci, f, Lang.t("jr_map_head"), 449, 185, 22, RUST, 0)
	txt(ci, f, Lang.t("jr_cave_map"), 449, 233, 42, GREEN, 0, 530)
	paper(ci, CAVE_MAP.position.x - 12, CAVE_MAP.position.y - 12, CAVE_MAP.size.x + 24, CAVE_MAP.size.y + 24, Color("fffaf0"))
	ci.draw_texture_rect(VillageView.tex("bg/village.webp"), CAVE_MAP, false)
	hit("jr-zoom", CAVE_MAP.position.x, CAVE_MAP.position.y, CAVE_MAP.size.x, CAVE_MAP.size.y)
	var k := CAVE_MAP.size.x / 1280.0
	var rooms := s.rooms()
	for id in rooms:
		var room: Dictionary = rooms[id]
		if not room.has("pin"):
			continue
		var pin: Array = room["pin"]
		var done: bool = s.bag.has(room["item"]) or (id == "cellar" and s.won)
		_pin(ci, f, CAVE_MAP.position + Vector2(float(pin[0]), float(pin[1])) * k, Lang.t("room_%s" % id), id == s.room, done, "go-" + id, s.room_locked(id) != "")
	_pin(ci, f, CAVE_MAP.position + PASTURE_PIN * k, Lang.t("h_pasture"), false, false, "go-pasture", not s.pasture_open())
	# Nút Phóng to có kính lúp, đặt trên bản đồ để người chơi biết chạm vào đây.
	var zb := Rect2(CAVE_MAP.end.x - 210, CAVE_MAP.end.y + 20, 210, 48)
	Kit.button(ci, zb, true)
	hit("jr-zoom", zb.position.x, zb.position.y, zb.size.x, zb.size.y)
	var mc := Vector2(zb.position.x + 38.0, zb.get_center().y - 3.0)
	var ink := Kit.label_color(true)
	ci.draw_arc(mc, 9.0, 0.0, TAU, 20, ink, 3.0, true)
	ci.draw_line(mc + Vector2(6.5, 6.5), mc + Vector2(14.0, 14.0), ink, 4.0, true)
	txt(ci, f, Lang.t("jr_zoom_in"), zb.position.x + 122.0, zb.get_center().y - 1.0, 22, ink, 0, 120)
	note(ci, Lang.t("jr_cave_hint"), 449, 700, 22, INK, 560)
	head(ci, font, Lang.t("jr_choose"))
	for n in 5:
		row(ci, font, n, JournalSim.PLACE_ICON[n], Lang.t("jr_p%d" % n), Lang.t("jr_here") if n == jr.where else Lang.t("jr_goin"), not jr.place_open(n), n == i, "jr-mp%d" % n, 80.0)
	var open := jr.place_open(i)
	btn(ci, font, (Lang.t("jr_to_banyan") if i == 2 else Lang.tf("jr_to", [Lang.t("jr_p%d" % i)])) if open else Lang.t("jr_not_yet"), 877, 662, 546, "jr-go%d" % i if open else "jr-mp%d" % i, open, 70.0)


## Chấm một phòng trên bản đồ hang: nhãn xanh rêu, vàng nếu Mèn đang đứng ở đó, kèm dấu tích nếu đã nhặt xong.
static func _pin(ci: CanvasItem, f: Font, c: Vector2, label: String, here: bool, done: bool, id: String, locked: bool = false) -> void:
	var w := maxf(96.0, f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 26.0 + (22.0 if done or locked else 0.0))
	var r := Rect2(c.x - w * 0.5, c.y - 18.0, w, 36.0)
	Kit.button(ci, r, here)
	txt(ci, f, label, c.x + (10.0 if done else 0.0), c.y - 1.0, 17, Kit.label_color(here), 0, w - 24.0)
	if done:
		pic(ci, "actions/confirm", r.position.x + 6.0, c.y - 12.0, 24)
	if locked:
		pic(ci, "nav/lock", r.end.x - 26.0, c.y - 13.0, 26)
	# Vùng chạm tối thiểu 56 (art) = 45 điểm game, kể cả khi nhãn nhỏ.
	var hr := r.grow_individual(maxf(0.0, (56.0 - r.size.x) * 0.5), maxf(0.0, (56.0 - r.size.y) * 0.5), maxf(0.0, (56.0 - r.size.x) * 0.5), maxf(0.0, (56.0 - r.size.y) * 0.5))
	hit(id, hr.position.x, hr.position.y, hr.size.x, hr.size.y)


static func _quest(ci: CanvasItem, font: Font, jr: JournalSim) -> void:
	var list := jr.quest_list()
	if not list.has(jr.mission):
		jr.mission = list[0]
	var i := jr.mission
	var q: Dictionary = JournalSim.QUESTS[i]
	var id := String(q["id"])
	var f := DuelView._font(font)
	var claimed := jr.quest_claimed(i)
	var ready := jr.quest_ready(i)
	txt(ci, f, Lang.t("jr_book_q"), 445, 198, 25, RUST, 0)
	pic(ci, JournalSim.quest_icon(q), 345, 222, 200)
	txt(ci, f, Lang.t("jr_q_%s_t" % id), 445, 463, 35, GREEN, 0, 520)
	txt(ci, f, Lang.t("jr_q_%s_d" % id), 445, 509, 25, BROWN, 0, 520)
	var rw: Dictionary = q["reward"]
	var rkey := String(rw.keys()[0])
	txt(ci, f, Lang.t("jr_reward") + ":", 258, 580, 26, GREEN, -1, 160)
	icon(ci, rkey, 428, 546, 68)
	txt(ci, f, "%s · %s" % [Lang.tf("jr_reward_line", [int(rw[rkey]), Lang.t("jr_n_" + rkey)]), Lang.tf("jr_xp", [int(q.get("xp", 0))])], 506, 580, 24, BROWN, -1, 240)
	btn(ci, font, Lang.t("jr_claimed" if claimed else ("jr_claim" if ready else "jr_goto")), 284, 625, 320, "jr-qa", not claimed)
	head(ci, font, Lang.t("jr_tasks"))
	for n in list.size():
		var qi: int = list[n]
		var qq: Dictionary = JournalSim.QUESTS[qi]
		var info := Lang.t("jr_done") if jr.quest_claimed(qi) else "%d/%d" % [jr.progress(qi), int(qq["need"])]
		row(ci, font, n, JournalSim.quest_icon(qq), Lang.t("jr_q_%s_t" % String(qq["id"])), info, false, qi == i, "jr-qs%d" % qi)
		# Dấu nhỏ ở góc biểu tượng: đã nhận thưởng, hoặc đủ điều kiện nhận.
		var my := 254.0 + n * 94.0 + 46.0
		if jr.quest_claimed(qi):
			pic(ci, "quests/claimed", 944, my, 40)
		elif jr.quest_ready(qi):
			pic(ci, "quests/claimable", 944, my, 40)


static func _bag(ci: CanvasItem, font: Font, jr: JournalSim) -> void:
	var f := DuelView._font(font)
	btn(ci, font, Lang.t("jr_items"), 172, 170, 170, "jr-items", jr.sub == "items")
	btn(ci, font, Lang.t("jr_gear"), 350, 170, 170, "jr-gear", jr.sub == "gear")
	# Tab Trang trí chỉ hiện khi cửa hàng mở hoặc đã có đồ trang trí (đồ chỉ có từ gói mua).
	if Store.packs_enabled or not jr.save.decor_owned.is_empty():
		btn(ci, font, Lang.t("jr_decor"), 528, 170, 170, "jr-decor", jr.sub == "decor")
	elif jr.sub == "decor":
		jr.sub = "items"
	if jr.sub == "gear":
		_gear(ci, font, jr)
		return
	var keys: Array[String] = jr.bag_items()
	if jr.sub == "decor":
		keys = jr.decor_items()
	if not keys.has(jr.detail) and not keys.is_empty():
		jr.detail = keys[0]
	for n in keys.size():
		var k := keys[n]
		var x := 165.0 + (n % 4) * 137.0
		var y := 293.0 + (n / 4) * 154.0
		pic(ci, "slots/slot_focus" if k == jr.detail else "slots/slot_paper", x, y, 129)
		icon(ci, k, x + 16, y + 12, 97)
		if jr.sub == "items" and not JournalSim.TOOLS.has(k):
			txt(ci, f, "×%d" % jr.count(k), x + 110, y + 104, 23, BROWN, 1)
		elif (jr.sub == "gear" and jr.is_worn(k)) or (jr.sub == "decor" and jr.is_placed(k)):
			pic(ci, "actions/confirm", x + 79, y + 78, 48)
		hit("jr-bi" + k, x, y, 129, 129)
	var hint := {"items": "jr_pick_hint", "gear": "jr_gear_hint", "decor": "jr_decor_hint"}[jr.sub] as String
	txt(ci, f, Lang.t(hint), 440, 665 if keys.size() <= 8 else 700, 24, BROWN, 0, 505)
	if keys.is_empty():
		head(ci, font, Lang.t("jr_t_bag"))
		note_wrap(ci, Lang.t("jr_empty_decor"), 1148, 450, 28, 470, 36)
		return
	head(ci, font, Lang.t("jr_n_" + jr.detail))
	icon(ci, jr.detail, 1050, 254, 188)
	if jr.sub == "gear":
		txt(ci, f, Lang.t("jr_on" if jr.is_worn(jr.detail) else "jr_can"), 1148, 486, 30, BROWN, 0, 520)
		btn(ci, font, Lang.t("jr_unwear" if jr.is_worn(jr.detail) else "jr_wear"), 976, 540, 350, "jr-bw", true)
		note(ci, Lang.t("jr_gear_note"), 1150, 688, 20, INK, 520)
	elif jr.sub == "decor":
		txt(ci, f, Lang.t("jr_in_cave" if jr.is_placed(jr.detail) else "jr_not_in_cave"), 1148, 486, 30, BROWN, 0, 520)
		btn(ci, font, Lang.t("jr_unplace" if jr.is_placed(jr.detail) else "jr_place"), 976, 540, 350, "jr-dp", true)
		note(ci, Lang.t("jr_decor_note"), 1150, 688, 20, INK, 520)
	else:
		note_wrap(ci, Lang.t("jr_d_" + jr.detail), 1148, 500, 26, 470, 34)


## Trang bị kiểu Diablo: Mèn đứng giữa, tám ô trang bị hai bên (chạm ô để tháo); trang bên phải là túi trang bị (chạm món để mặc).
static func _gear(ci: CanvasItem, font: Font, jr: JournalSim) -> void:
	var f := DuelView._font(font)
	if not JournalSim.EQUIP.has(jr.detail):
		jr.detail = ""
	Clip.draw_idle(ci, ChaseView.tex("idle.png"), Vector2(442, 656), 0.8, float(Time.get_ticks_msec()) / 1000.0, false)
	for side in 2:
		var slots: Array = JournalSim.DOLL_LEFT if side == 0 else JournalSim.DOLL_RIGHT
		var x := 172.0 if side == 0 else 610.0
		for n in slots.size():
			var slot: String = slots[n]
			var y := 272.0 + n * 106.0
			var k := jr.worn_in(slot)
			if k != "" and k == jr.detail:
				pic(ci, "slots/slot_focus", x, y, 88)
			elif k != "":
				pic(ci, "slots/slot_green", x, y, 88)
			else:
				pic(ci, "equipment/empty_" + slot, x, y, 88)
			if k != "":
				icon(ci, k, x + 11, y + 9, 66)
				if JournalSim.gear_locked:
					# Ổ khóa tạm ở góc ô: trang bị mặc định đang khóa.
					pic(ci, "nav/lock", x + 54, y + 50, 38)
			txt(ci, f, Lang.t("jr_slot_" + slot), x + 44, y + 98, 19, BROWN, 0, 104)
			hit("jr-sl" + slot, x, y, 88, 104)
	txt(ci, f, Lang.t("jr_gear_locked" if JournalSim.gear_locked else "jr_gear_hint"), 441, 712, 21, RUST if JournalSim.gear_locked else BROWN, 0, 530)
	head(ci, font, Lang.t("jr_gear_bag"))
	var keys: Array[String] = jr.gear_bag()
	for n in 12:
		var x := 880.0 + (n % 4) * 137.0
		var y := 258.0 + (n / 4) * 137.0
		if n >= keys.size():
			pic(ci, "slots/slot_paper", x, y, 129, 129, Color(1, 1, 1, 0.42))
			continue
		var k := keys[n]
		pic(ci, "slots/slot_focus" if k == jr.detail else "slots/slot_paper", x, y, 129)
		icon(ci, k, x + 16, y + 12, 97)
		hit("jr-bi" + k, x, y, 129, 129)
	if jr.detail != "":
		var state := Lang.t("jr_on" if jr.is_worn(jr.detail) else "jr_can")
		txt(ci, f, "%s · %s" % [Lang.t("jr_n_" + jr.detail), state], 1148, 686, 28, GREEN, 0, 540)
		note(ci, Lang.t("jr_d_" + jr.detail), 1148, 714, 20, INK, 540)
	elif keys.is_empty():
		note(ci, Lang.t("jr_gear_none"), 1148, 700, 22, INK, 540)


## Huy hiệu theo thứ tự Badges.NAMES: Dế đồng, Dế chũi, Bọ ngựa, Xén tóc, Người mở lối, Giữ Gốc Đa (bản _locked khi chưa đạt).
const BADGE_ART := ["cricket", "mole", "mantis", "longhorn", "path", "banyan"]


static func badge_art(i: int, got: bool) -> String:
	return "badges/%s%s" % [BADGE_ART[i], "" if got else "_locked"]


static func _medal(ci: CanvasItem, font: Font, jr: JournalSim, badges: Array) -> void:
	var i := jr.medal
	var f := DuelView._font(font)
	var got := i < badges.size() and bool(badges[i])
	txt(ci, f, Lang.t("jr_medal_head"), 445, 198, 25, RUST, 0)
	pic(ci, badge_art(i, got), 308, 238, 276, 276)
	txt(ci, f, Lang.t(Badges.NAMES[i]), 445, 555, 35, GREEN, 0, 520)
	for n in 3:
		pic(ci, "nav/star", 331 + n * 78, 592, 69, 69, Color.WHITE if got else Color(1, 1, 1, 0.22))
	head(ci, font, Lang.t("jr_medal_list"))
	for n in Badges.count():
		var has := n < badges.size() and bool(badges[n])
		row(ci, font, n, badge_art(n, has), Lang.t(Badges.NAMES[n]), Lang.t("jr_got" if has else "jr_not_got"), false, n == i, "jr-md%d" % n, 78.0)


## Bảng thưởng vừa nhận: chỉ nút Tiếp tục nhận chạm.
static func _reward(ci: CanvasItem, font: Font, jr: JournalSim, hits: Array, ready: bool) -> void:
	var q: Dictionary = JournalSim.QUESTS[jr.reward]
	var f := DuelView._font(font)
	rect(ci, 0, 0, 1600, 900, Color("0d2019aa"))
	Kit.panel(ci, Rect2(392, 154, 816, 592), "reward")
	txt(ci, f, Lang.t("jr_reward_title"), 800, 300, 36, Color("4a2a0c"), 0, 640)
	var rw: Dictionary = q["reward"]
	var key := String(rw.keys()[0])
	icon(ci, key, 708, 323, 184)
	txt(ci, f, Lang.tf("jr_reward_line", [int(rw[key]), Lang.t("jr_n_" + key)]), 800, 525, 32, Color("4a2a0c"), 0, 600)
	txt(ci, f, Lang.tf("jr_xp", [int(q.get("xp", 0))]), 800, 562, 28, Color("8a4a14"), 0, 600)
	Kit.button(ci, Rect2(610, 591, 380, 85), true)
	txt(ci, f, Lang.t("jr_continue"), 800, 633, 30, Kit.label_color(true), 0, 300)
	if ready:
		hits.append({"rect": Rect2(610 * K, 591 * K + _lift * K, 380 * K, 85 * K), "id": "jr-rw"})


## Hình của một vật phẩm, món trang phục hay đồ trang trí (món cửa hàng dùng hình tạm nhuộm màu, xem JournalSim.ART).
static func icon(ci: CanvasItem, k: String, x: float, y: float, w: float) -> void:
	var a := JournalSim.art_of(k)
	var t := img(String(a[0]))
	var h := w * float(t.get_height()) / float(t.get_width())
	if h > w:
		pic(ci, String(a[0]), x + (w - w * w / h) * 0.5, y, w * w / h, w, a[1])
	else:
		pic(ci, String(a[0]), x, y + (w - h) * 0.5, w, h, a[1])


# ---------------------------------------------------------------- bảng tạm dừng

## Bảng tạm dừng (nút Tạm dừng ở làng): âm thanh, ngôn ngữ, về hang, tiếp tục.
static func draw_pause(ci: CanvasItem, font: Font, held: Dictionary, hits: Array, sound_on: bool) -> void:
	_hits = hits
	_live = true
	_lift = 0.0
	ci.draw_set_transform_matrix(screen)
	ci.draw_rect(Rect2(0, 0, 1280, 720), Color("0d2019aa"))
	_base(ci)
	Kit.panel(ci, Rect2(392, 154, 816, 592), "inventory")
	var f := DuelView._font(font)
	txt(ci, f, Lang.t("duel_pause"), 800, 232, 46, CREAM, 0, 600)
	var rows := [["sound", Lang.t("v_sound_on" if sound_on else "v_sound_off"), false], ["lang", Lang.NAMES[Lang.current], false],
		["home", Lang.t("h_home"), false], ["check", Lang.t("resume"), true]]
	for n in rows.size():
		var y := 290.0 + n * 100.0
		var down: bool = held.get(String(rows[n][0]), false)
		btn(ci, font, String(rows[n][1]), 575.0 + (8.0 if down else 0.0), y + (3.0 if down else 0.0), 450.0 - (16.0 if down else 0.0), String(rows[n][0]), bool(rows[n][2]), 85.0 - (6.0 if down else 0.0))
	ci.draw_set_transform_matrix(screen)


# ---------------------------------------------------------------- cửa hàng

## Cửa hàng: sổ một tab. Trang trái là chi tiết sản phẩm (nội dung, giá, nút mua), trang phải là danh sách. Mua có bảng xác nhận
## và bảng thành công riêng. Chế độ thử được ghi rõ ở cuối trang phải.
static func draw_shop(ci: CanvasItem, font: Font, s: VillageSim, held: Dictionary, hits: Array) -> void:
	var jr := s.jr
	var e := s.book_eased()
	_hits = hits
	var modal := jr.shop_ask or jr.shop_done != ""
	_live = s.book_ready() and not modal
	_lift = (1.0 - e) * 120.0
	ci.draw_set_transform_matrix(screen)
	ci.draw_rect(Rect2(0, 0, 1280, 720), Color(0.035, 0.1, 0.07, 0.67 * e))
	_base(ci)
	book(ci)
	var f := DuelView._font(font)
	tab(ci, f, TAB_X, "nav/coin", Lang.t("jr_t_shop"), true)
	VillageView.kit_button(ci, "close", Vector2(1514.5, 96.5), 100.0 * (0.91 if held.get("close", false) else 1.0))
	hit("close", 1470, 52, 89, 89)
	var i := jr.shop
	var p: Dictionary = Store.PRODUCTS[i]
	var id := String(p["id"])
	var have := Store.owned(jr.save, id)
	txt(ci, f, Lang.t("jr_shop_head"), 445, 198, 25, RUST, 0)
	txt(ci, f, Lang.t("jr_pr_" + id), 445, 245, 38, GREEN, 0, 540)
	note_wrap(ci, Lang.t("jr_prd_" + id), 445, 305, 24, 520, 31)
	var rows: Array = []
	if (p["gear"] as Array).size() > 0:
		rows.append(p["gear"])
	if (p["decor"] as Array).size() > 0:
		rows.append(p["decor"])
	var y0 := 375.0 if rows.size() == 2 else 450.0
	for r in rows.size():
		var arr: Array = rows[r]
		for n in arr.size():
			var cx := 445.0 + (n - (arr.size() - 1) * 0.5) * 150.0
			var cy := y0 + r * 122.0
			pic(ci, "extra/product", cx - 52, cy - 52, 104)
			icon(ci, String(arr[n]), cx - 40, cy - 42, 80)
			note(ci, Lang.t("jr_n_" + String(arr[n])), cx, cy + 66, 18, INK, 140)
	if bool(p["combo"]):
		var sum := 0
		for q in Store.PRODUCTS:
			if not bool(q["combo"]):
				sum += int(q["price"])
		# Nhãn Combo (mảng vàng) ở góc tiêu đề và dải "tiết kiệm" của bộ UI màu nước.
		pic(ci, "extra/combo", 520, 226, 150, 38)
		txt(ci, f, "Combo", 595, 245, 22, INK, 0, 120)
		pic(ci, "extra/save", 285, 580, 320, 40)
		txt(ci, f, Lang.tf("jr_save", [Store.price_text({"price": sum - int(p["price"])})]), 445, 599, 22, CREAM, 0, 290)
	if have:
		pic(ci, "extra/owned", 275, 635, 340, 66)
		txt(ci, DuelView._font(font), Lang.t("jr_owned"), 445, 668, 28, CREAM, 0, 280)
		hit("jr-buy", 275, 635, 340, 66)
	elif not Store.packs_enabled:
		# Gói tạm khóa: nút xám kèm ổ khóa, bấm không mua được.
		pic(ci, "extra/buy", 265, 618, 360, 100, Color(0.55, 0.55, 0.55, 0.75))
		txt(ci, DuelView._font(font), Lang.t("jr_pack_off"), 445, 667, 28, CREAM, 0, 230)
		pic(ci, "nav/lock", 292, 640, 54, 54)
		hit("jr-buy", 275, 625, 340, 85)
	else:
		# Nút Mua là mảng đỏ (màu tương tác) của bộ UI.
		pic(ci, "extra/buy", 265, 618, 360, 100)
		txt(ci, DuelView._font(font), Lang.tf("jr_buy", [Store.price_text(p)]), 445, 667, 30, CREAM, 0, 290)
		hit("jr-buy", 275, 625, 340, 85)
	head(ci, font, Lang.t("jr_shop_list"))
	for n in Store.PRODUCTS.size():
		var q: Dictionary = Store.PRODUCTS[n]
		var ic := JournalSim.art_of(String(q["icon"]))
		row(ci, font, n, String(ic[0]), Lang.t("jr_pr_" + String(q["id"])), Lang.t("jr_owned_short") if Store.owned(jr.save, String(q["id"])) else Store.price_text(q), not Store.packs_enabled and not Store.owned(jr.save, String(q["id"])), n == i, "jr-sp%d" % n, 94.0, ic[1])
	btn(ci, font, Lang.t("jr_restore"), 877, 566, 546, "jr-restore", false, 70.0)
	if jr.shop_note != "":
		note(ci, Lang.t(jr.shop_note), 1150, 668, 22, RUST, 540)
	if Store.packs_enabled:
		note(ci, Lang.t("jr_test_mode" if Store.test_mode else "jr_store_off"), 1150, 715, 21, RUST, 560)
	if jr.shop_ask:
		_shop_modal(ci, font, p, true, s.book_ready())
	elif jr.shop_done != "":
		_shop_modal(ci, font, Store.PRODUCTS[Store.find(jr.shop_done)], false, s.book_ready())
	ci.draw_set_transform_matrix(screen)


## Bảng xác nhận mua (ask) hoặc báo đã mua xong.
static func _shop_modal(ci: CanvasItem, font: Font, p: Dictionary, ask: bool, ready: bool) -> void:
	var f := DuelView._font(font)
	var ink := Color("4a2a0c")
	rect(ci, 0, 0, 1600, 900, Color("0d2019aa"))
	Kit.panel(ci, Rect2(392, 154, 816, 592), "reward")
	txt(ci, f, Lang.t("jr_confirm_t" if ask else "jr_bought_t"), 800, 232, 38, ink, 0, 640)
	txt(ci, f, Lang.t("jr_pr_" + String(p["id"])), 800, 292, 32, Color("8a3a0c"), 0, 640)
	var all: Array = []
	all.append_array(p["gear"])
	all.append_array(p["decor"])
	for n in all.size():
		var cx := 800.0 + (n - (all.size() - 1) * 0.5) * 118.0
		icon(ci, String(all[n]), cx - 46, 330, 92)
	if ask:
		txt(ci, f, Store.price_text(p), 800, 470, 40, ink, 0, 400)
		note(ci, Lang.t("jr_test_mode" if Store.test_mode else "jr_store_off"), 800, 520, 22, Color("8f1f10"), 640)
		_modal_btn(ci, f, Lang.t("jr_cancel"), 458, 575, 300, "jr-buy_no", false, ready)
		_modal_btn(ci, f, Lang.t("jr_pay"), 842, 575, 300, "jr-buy_yes", true, ready)
	else:
		note(ci, Lang.t("jr_bought_note"), 800, 490, 26, ink, 640)
		_modal_btn(ci, f, Lang.t("jr_continue"), 650, 575, 300, "jr-sd", true, ready)


static func _modal_btn(ci: CanvasItem, f: Font, label: String, x: float, y: float, w: float, id: String, active: bool, ready: bool) -> void:
	Kit.button(ci, Rect2(x, y, w, 85), active)
	txt(ci, f, label, x + w * 0.5, y + 39, 30, Kit.label_color(active), 0, w * 0.8)
	if ready:
		_hits.append({"rect": Rect2(x * K, (y + _lift) * K, w * K, 85 * K), "id": id})


# ---------------------------------------------------------------- bản đồ hang phóng to

## Khung xem bản đồ (hệ game 1280 x 720): đúng tỉ lệ 16:9 của ảnh làng.
const MAP_VIEW := Rect2(20, 20, 1120, 630)


## Từ tọa độ ảnh làng sang tọa độ màn hình của khung xem, theo độ phóng và tâm của JournalSim.
static func map_to_screen(jr: JournalSim, p: Vector2) -> Vector2:
	var sc := MAP_VIEW.size.x / (JournalSim.MAP_SIZE.x / jr.map_zoom)
	return MAP_VIEW.get_center() + (p - jr.map_pan) * sc


## Số điểm màn hình cho mỗi điểm ảnh (để đổi độ kéo của ngón tay sang độ dời trên ảnh).
static func map_scale(jr: JournalSim) -> float:
	return MAP_VIEW.size.x / (JournalSim.MAP_SIZE.x / jr.map_zoom)


## Bản đồ hang toàn màn hình: phóng to, thu nhỏ (nút, bánh xe, hai ngón), kéo để di chuyển, chạm chấm phòng để đến thẳng.
## Vẽ thẳng ở hệ game 1280 x 720 (không qua khung sổ 1600 x 900).
static func draw_cavemap(ci: CanvasItem, font: Font, s: VillageSim, held: Dictionary, hits: Array) -> void:
	var jr := s.jr
	var e := s.book_eased()
	var ready := s.book_ready()
	ci.draw_set_transform_matrix(screen)
	ci.draw_rect(Rect2(0, 0, 1280, 720), Color(0.035, 0.1, 0.07, 0.9 * e))
	var f := DuelView._font(font)
	var sc := map_scale(jr)
	var half := JournalSim.MAP_SIZE * 0.5 / jr.map_zoom
	var tex := VillageView.tex("bg/village.webp")
	ci.draw_rect(MAP_VIEW.grow(10.0), Color("fffaf0", e))
	var kx := float(tex.get_width()) / JournalSim.MAP_SIZE.x
	ci.draw_texture_rect_region(tex, MAP_VIEW, Rect2((jr.map_pan - half) * kx, half * 2.0 * kx), Color(1, 1, 1, e))
	# Mọi chạm trong khung xem là kéo/phóng (xử lý ở main); các nút và chấm nằm trên nó.
	if ready:
		hits.append({"rect": MAP_VIEW, "id": "mapview"})
	var rooms := s.rooms()
	var pins: Array = []
	for id in rooms:
		var room: Dictionary = rooms[id]
		if room.has("pin"):
			pins.append([Lang.t("room_%s" % id), Vector2(float(room["pin"][0]), float(room["pin"][1])), id == s.room, s.bag.has(room["item"]) or (id == "cellar" and s.won), "go-" + id, s.room_locked(id) != ""])
	pins.append([Lang.t("h_pasture"), PASTURE_PIN, false, false, "go-pasture", not s.gate_open("pasture")])
	for pn in pins:
		var c := map_to_screen(jr, pn[1])
		var label := String(pn[0])
		var w := maxf(110.0, f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 36.0 + (24.0 if pn[3] or pn[5] else 0.0))
		var r := Rect2(c.x - w * 0.5, c.y - 22.0, w, 44.0)
		if not MAP_VIEW.encloses(r):
			continue
		Kit.button(ci, r, bool(pn[2]))
		ci.draw_string(f, Vector2(c.x - w * 0.5 + (40.0 if pn[3] else 18.0), c.y + 8.0), label, HORIZONTAL_ALIGNMENT_LEFT, w - 30.0, 22, Kit.label_color(bool(pn[2])))
		if pn[3]:
			pic_game(ci, "actions/confirm", Rect2(r.position.x + 8.0, c.y - 15.0, 30.0, 30.0))
		if pn[5]:
			pic_game(ci, "nav/lock", Rect2(r.end.x - 34.0, c.y - 15.0, 30.0, 30.0))
		if ready:
			hits.append({"rect": r, "id": String(pn[4])})
	# Cột nút bên phải.
	VillageView.kit_button(ci, "close", Vector2(1208, 62), 92.0 * (0.91 if held.get("close", false) else 1.0))
	if ready:
		hits.append({"rect": Rect2(1162, 16, 92, 92), "id": "close"})
	_map_btn(ci, f, "+", Vector2(1208, 190), "mz+", held, hits, ready)
	_map_btn(ci, f, "−", Vector2(1208, 280), "mz-", held, hits, ready)
	_map_btn(ci, f, "1×", Vector2(1208, 370), "mz1", held, hits, ready)
	txt(ci, f, "×%.1f" % jr.map_zoom, 1208, 440, 24, CREAM, 0, 100)
	txt(ci, f, Lang.t("jr_cave_map"), 580, 683, 26, CREAM, 0, 500)
	if jr.notice.begins_with("v_lock_"):
		txt(ci, f, Lang.t(jr.notice), 580, 708, 22, Color("ffdf83"), 0, 1000)
	else:
		txt(ci, f, Lang.t("jr_map_help"), 580, 708, 18, Color("e8d9a8"), 0, 1000)
	ci.draw_set_transform_matrix(screen)


static func pic_game(ci: CanvasItem, path: String, r: Rect2) -> void:
	ci.draw_texture_rect(img(path), r, false)


static func _map_btn(ci: CanvasItem, f: Font, label: String, c: Vector2, id: String, held: Dictionary, hits: Array, ready: bool) -> void:
	var d := 76.0 * (0.91 if held.get(id, false) else 1.0)
	ci.draw_circle(c, d * 0.5, Color("1b2a44"))
	ci.draw_arc(c, d * 0.5 - 2.5, 0.0, TAU, 40, Color("f0c24a"), 4.0, true)
	txt(ci, f, label, c.x, c.y - 2.0, 38 if label.length() == 1 else 30, CREAM, 0, 60)
	if ready:
		hits.append({"rect": Rect2(c - Vector2(38, 38), Vector2(76, 76)), "id": id})
