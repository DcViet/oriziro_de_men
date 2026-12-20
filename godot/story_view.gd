class_name StoryView
## Vẽ cảnh hội thoại: ảnh nền tối, khung lời thoại của họa sĩ (VillageView.speech) ở dưới, nút Bỏ qua ở góc trên phải.

static func draw(ci: CanvasItem, font: Font, s: StorySim, hits: Array, xform: Transform2D) -> void:
	DuelView.begin(xform)
	DuelView._set_local(ci, Transform2D.IDENTITY)
	ci.draw_rect(Rect2(0, 0, 1280, 720), Color.BLACK)
	var k := clampf(s.age / 1.0, 0.0, 1.0)
	ci.draw_texture_rect(ChaseView.tex(s.bg()), Rect2(0, 0, 1280, 720), false, Color(0.36 * k, 0.32 * k, 0.32 * k, 1.0))
	# Viền tối ở trên và dưới cho có kịch tính, chữ dễ đọc.
	for i in 24:
		var a := 0.5 * (1.0 - float(i) / 24.0)
		ci.draw_rect(Rect2(0, i * 5.0, 1280, 5), Color(0, 0, 0, a))
		ci.draw_rect(Rect2(0, 720.0 - (i + 1) * 9.0, 1280, 9), Color(0, 0, 0, a * 1.1))
	var cur := s.current()
	VillageView.speech(ci, font, Rect2(280, 400, 720, 300), String(cur[1]), String(cur[0]))
	var fo := DuelView._font(font)
	var pos := "%d/%d" % [mini(s.line + 1, s.lines().size()), s.lines().size()]
	DuelView._text(ci, font, pos, 1230, 690, 20, Color("e8d9a8"), 1)
	var cs := s.choices()
	if cs.is_empty():
		DuelView._text(ci, font, Lang.t("end_tap"), 640, 700, 20, Color("e8d9a8"))
	else:
		# Lựa chọn nằm ngay trên khung lời thoại.
		var bw := 330.0
		var gap := 22.0
		var x0 := 640.0 - (bw * cs.size() + gap * (cs.size() - 1)) * 0.5 + bw * 0.5
		for i in cs.size():
			DuelView._btn(ci, font, hits, "c%d" % i, Lang.t(String(cs[i][0])), x0 + i * (bw + gap), 350.0, bw, i == 0)
	DuelView._btn(ci, font, hits, "skip", Lang.t("end_skip"), 1140, 50, 200)
