extends SceneTree
## Chụp mọi màn có khung giao diện (làng, sổ, thắng; võ đài; Chợ Lá; đuổi bắt; thủ thành; kết; Bãi Cỏ Sương) để kiểm khung của họa sĩ.
##   godot --path godot --resolution 1280x720 -s tests/shot_ui.gd -- <thư-mục-xuất> --nosave   (--nosave: không ghi đè file lưu thật)

var main: Node
var out_dir := "."
var shots: Array = []
var at := -1
var t := 0.0


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_dir = args[0]
	main = load("res://main.tscn").instantiate()
	main.skip_title = true
	root.add_child(main)
	main.save.persist = false
	shots = [
		["x0", func(): pass],
		["village", func(): main.village.enter("study"); main.village.msg = "v_start"; main.village.until = main.village.now + 1.0e9],
		["village_win", func(): main.village.mode = "win"],
		["diary_journal", func(): main.village.mode = "journal"; main.village.book_t = 5.0; main.village.jr.save.visited.assign(["pasture"]); main.village.jr.chapter = 1],
		["diary_journal0", func(): main.village.jr.chapter = 0],
		["diary_map", func(): main.village.mode = "map"],
		["cavemap", func(): main.village.press("jr-zoom")],
		["cavemap_in", func(): main.village.press("mz+"); main.village.jr.map_zoom_by(1.3)],
		["diary_quest", func(): main.village.mode = "quest"; main.village.jr.save.stats = {"pasture_grass": 3, "pasture_dew": 1}],
		["diary_reward", func(): main.village.jr.mission = 0; main.village.jr.claim(0)],
		["diary_bag", func(): main.village.jr.reward = -1; main.village.mode = "bag"],
		["diary_gear", func(): main.village.jr.gear = true; main.village.jr.detail = "hat"],
		["diary_badges", func(): main.village.mode = "badges"; main.save.duel_won[0] = true; main.save.duel_won[2] = true],
		["shop", func(): main.village.mode = "shop"; main.village.book_t = 5.0; main.village.jr.shop = 0],
		["shop_ask", func(): main.village.jr.act("buy")],
		["shop_done", func(): main.village.jr.act("buy_yes")],
		["shop_owned", func(): main.village.jr.act("sd"); main.village.jr.act("sp1")],
		["bag_decor", func(): main.village.mode = "bag"; main.village.jr.act("decor"); main.village.jr.act("dp")],
		["bag_noel", func(): main.village.jr.act("gear"); main.village.jr.detail = "noel_hat"],
		["gear_noel", func(): main.village.jr.save.owned.append("noel_hat"); main.village.jr.save.owned.append("noel_scarf"); main.village.jr.act("binoel_hat"); main.village.jr.act("slbed"); main.village.jr.act("slneck")],
		["room_tea", func(): main.village.mode = ""; main.village.enter("tea", 700.0)],
		["room_banyan", func(): main.village.enter("banyan", 235.0)],
		["room_locked", func(): main.save.duel_won.assign([false, false, false, false]); main.village.beaten.assign([false, false, false, false]); main.village.enter("workshop", 1000.0)],
		["room_locked2", func(): main.village.enter("meadow", 1000.0)],
		["room_meadow", func(): main.village.enter("meadow", 225.0)],
		["room_meadow_pasture", func(): main.village.beaten[0] = true; main.village.enter("meadow", 1050.0); main.village.dir = "left"],
		["room_field", func(): main.village.enter("field", 960.0); main.village.dir = "left"],
		["room_field_secret", func(): main.village.jr.visit("secret"); main.village.enter("field", 480.0)],
		["room_private", func(): main.village.mode = ""; main.village.enter("private", 500.0)],
		["room_workshop_door", func(): main.village.jr.visit("secret"); main.village.enter("workshop", 1000.0)],
		["room_tunnel2", func(): main.village.enter("tunnel2", 350.0)],
		["field_end", func(): main.chase.open(); main.chase.mode = "field"; main.chase.x = ChaseSim.FIELD_END; main.chase.time = 2.0; main.screen = main.Scr.CHASE],
		["chat_field", func(): main.chat.open("cricket_news"); main.chat.t = 1.0],
		["chat_meadow", func(): main.chat.id = ""; main.screen = main.Scr.VILLAGE; main.village.beaten[0] = true; main.village.enter("meadow", 560.0); main.chat.open("cricket_friend"); main.chat.t = 1.0],
		["chat_off", func(): main.chat.id = ""],
		["room_banyan_cheer", func(): main.screen = main.Scr.VILLAGE; main.save.siege_won = true; main.village.enter("banyan", 235.0)],
		["pantry", func(): main.village.mode = ""; main.village.home.grass = 5; main.village.home.dew = 12; main.village.enter("pantry", 560.0)],
		["home_noel", func(): main.village.mode = ""; for k in JournalSim.DECOR: main.village.jr.save.decor_placed.append(k); main.village.enter("home", 700.0)],
		["village_pause", func(): main.village.mode = "pause"],
		["duel_ready", func(): main.village.mode = ""; main.duel.open_arena(0); main.screen = main.Scr.DUEL],
		["duel_pick", func(): main.duel.press("pick")],
		["duel_pause", func(): main.duel.press("start"); main.duel.page = "pause"],
		["duel_result", func(): main.duel.won_fight = true; main.duel.page = "result"],
		["duel_gift", func(): main.village.home.grass = 3; main.village.home.dew = 2; main.duel.won_fight = false; main.duel.sel = 0; main.duel.stock = {"grass": 3, "dew": 2, "cap": 12, "got_grass": 0, "got_dew": 0, "gift": false}; main.duel.page = "result"],
		["road_market", func(): main.road.open(); main.screen = main.Scr.ROAD],
		["road_market_near", func(): main.road.open(); main.road.pos.x = 1100.0; main.screen = main.Scr.ROAD],
		["road_talk", func(): main.road.mode = "talk"; main.road.page = 6],
		["road_pause", func(): main.road.mode = "pause"],
		["chase_brief", func(): main.chase.open(); main.screen = main.Scr.CHASE],
		["chase_pause", func(): main.chase.mode = "run"; main.chase.paused = true],
		["siege_plan", func(): main.siege.open([1, 1, 1]); main.screen = main.Scr.SIEGE],
		["siege_win", func(): main.siege.phase = "win"],
		["siege_loss", func(): main.siege.phase = "loss"],
		["ending", func(): main.ending.open(); main.screen = main.Scr.ENDING],
		["pasture", func(): main._open_pasture()],
	]


func _process(delta: float) -> bool:
	t += delta
	if t < 0.3:
		return false
	t = 0.0
	if at >= 0:
		root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out_dir, shots[at][0]])
	at += 1
	if at >= shots.size():
		quit()
		return true
	(shots[at][1] as Callable).call()
	return false
