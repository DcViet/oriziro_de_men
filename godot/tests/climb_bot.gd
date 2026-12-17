extends RefCounted
## Người leo giỏi cho kiểm thử Hang Rễ Đa: thử cú nhảy trên một bản sao của mô phỏng, chắc đáp
## được mới nhảy; không chắc thì đứng chờ (bậc trượt tới gần, bậc sụp hiện lại, Lão Chả đi vắng).


static func clone(s: ChaseSim) -> ChaseSim:
	var c := ChaseSim.new()
	for p in s.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			var v: Variant = s.get(p["name"])
			c.set(p["name"], v.duplicate() if v is Array else v)
	return c


## Phím giữ để đi về giữa bậc `goal`.
static func steer(s: ChaseSim, goal: int) -> Dictionary:
	var dx := s.ledge_x(goal) - s.x
	return {"left": dx < -14.0, "right": dx > 14.0}


## Nhảy ngay bây giờ thì có đứng được lên bậc `goal` không.
static func can_jump(s: ChaseSim, goal: int, dt: float = 1.0 / 60.0) -> bool:
	if s.mode != "climb" or not s.ground or goal >= ChaseSim.STEPS.size():
		return false
	# Lên bậc sụp thì phải còn đủ thời gian để nhảy tiếp.
	if ChaseSim.CRUMBLY.has(goal) and s.time_to_home() < 2.4:
		return false
	var c := clone(s)
	c.press("jump")
	for i in 90:
		c.step(dt, steer(c, goal))
		if c.mode == "sunrise":
			return true
		if c.mode != "climb":
			return false
		if c.ground:
			return c.level == goal
	return false
