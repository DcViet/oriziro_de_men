class_name Store
extends RefCounted
## Cửa hàng: gói trang phục và đồ trang trí hang mua bằng tiền thật. Chỉ là mỹ phẩm, không đổi chỉ số hay luật chơi.
##
## ĐANG Ở CHẾ ĐỘ THỬ (`test_mode`): bấm mua là nhận luôn, KHÔNG tính tiền, màn hình ghi rõ như vậy. Cổng thanh toán thật
## (Google Play Billing, StoreKit) chưa nối; khi nối, thay thân `purchase` bằng lời gọi plugin của cửa hàng, giữ nguyên
## `grant` (cấp quyền lợi, an toàn khi gọi nhiều lần) và `restore` (Khôi phục giao dịch). TRƯỚC KHI PHÁT HÀNH CÔNG KHAI phải
## tắt `test_mode` (xem docs/BUILD_MOBILE.md), nếu không người chơi nhận đồ miễn phí.
## Giá hiển thị tạm; sau này lấy từ cửa hàng (đúng tiền tệ từng nước).

static var test_mode := true
## Tạm vô hiệu hóa các gói (Noel…): xem được nhưng không mua được, tới khi có thân dế và trang phục mới.
static var packs_enabled := false

## Sản phẩm: mã nội bộ, mã trên cửa hàng, giá (đồng), nội dung. `gear` là trang phục, `decor` là đồ trang trí hang.
const PRODUCTS := [
	{"id": "noel_combo", "sku": "com.orizirostudio.mengio.noel_combo", "price": 59000, "icon": "noel_tree", "combo": true,
		"gear": ["noel_hat", "noel_scarf", "noel_boots"], "decor": ["noel_tree", "noel_lamp", "noel_gift"]},
	{"id": "noel_costume", "sku": "com.orizirostudio.mengio.noel_costume", "price": 29000, "icon": "noel_hat", "combo": false,
		"gear": ["noel_hat", "noel_scarf", "noel_boots"], "decor": []},
	{"id": "noel_decor", "sku": "com.orizirostudio.mengio.noel_decor", "price": 39000, "icon": "noel_tree", "combo": false,
		"gear": [], "decor": ["noel_tree", "noel_lamp", "noel_gift"]},
]


## "59.000₫"
static func price_text(p: Dictionary) -> String:
	var s := str(int(p["price"]))
	var out := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += "."
		out += s[i]
	return out + "₫"


static func find(id: String) -> int:
	for i in PRODUCTS.size():
		if String(PRODUCTS[i]["id"]) == id:
			return i
	return -1


static func owned(save: SaveData, id: String) -> bool:
	return save.purchased.has(id)


## Cấp quyền lợi của sản phẩm: thêm trang phục và đồ trang trí chưa có. Gọi nhiều lần không nhân đôi.
static func grant(save: SaveData, id: String) -> void:
	var i := find(id)
	if i < 0:
		return
	var p: Dictionary = PRODUCTS[i]
	if not save.purchased.has(id):
		save.purchased.append(id)
	for k in p["gear"]:
		if not save.owned.has(String(k)):
			save.owned.append(String(k))
	for k in p["decor"]:
		if not save.decor_owned.has(String(k)):
			save.decor_owned.append(String(k))
	save.save()


## Mua một sản phẩm. Trả về "ok", "owned" (đã có), "disabled" (gói tạm khóa), "unavailable" (chưa nối cổng thanh toán) hoặc "unknown".
static func purchase(save: SaveData, id: String) -> String:
	if find(id) < 0:
		return "unknown"
	if save.purchased.has(id):
		return "owned"
	if not packs_enabled:
		return "disabled"
	if not test_mode:
		# Chưa có cổng thanh toán thật: không cấp gì.
		return "unavailable"
	grant(save, id)
	return "ok"


## Khôi phục giao dịch: cấp lại mọi sản phẩm đã mua (cửa hàng yêu cầu có nút này). Trả về số sản phẩm.
static func restore(save: SaveData) -> int:
	var n := 0
	for id in save.purchased.duplicate():
		grant(save, String(id))
		n += 1
	return n
