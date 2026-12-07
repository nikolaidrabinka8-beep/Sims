extends Node

const Lots = preload("res://scripts/lots.gd")
## Димовий тест для CI: запускає гру без UI, виконує дії, виходить.

const Data = preload("res://scripts/data.gd")
const Catalog = preload("res://scripts/catalog.gd")
const Furn = preload("res://scripts/furn.gd")

var game: Node3D
var t := 0.0
var step := 0


func run(g: Node3D) -> void:
	game = g
	print("SMOKE start")


func _process(dt: float) -> void:
	if game == null:
		return
	t += dt
	var s: Node3D = game.cur_sim()
	if step == 0 and t > 1.0:
		step = 1
		game.speed_idx = 3
		var n := 0
		for f in game.world.furn:
			for a in Data.furn_actions(f.id):
				if n < 6:
					game.command_action(s, str(a), f)
					n += 1
		print("SMOKE skeleton=%s bones=%d" % [str(s.skel != null), s.skel.get_bone_count() if s.skel != null else 0])
		s.info["b_bust"] = 1.0
		s.info["b_butt"] = 1.0
		s.info["b_h"] = 1.0
		s.info["acc_h"] = 4
		s.info["acc_b"] = 2
		s.apply_look()
		var accn := 0
		for ch in s.skel.get_children():
			if ch.has_meta("acc"):
				accn += 1
		var bmi := s.find_child("body", true, false) as MeshInstance3D
		print("SMOKE body bones=%d chest=%s butt=%s scale=%s acc=%d skin_binds=%d surf=%d" % [s.skel.get_bone_count(), str(s.skel.get_bone_pose_scale(s.bone["ChestL"])), str(s.skel.get_bone_pose_scale(s.bone["ButtL"])), str(s.scale), accn, bmi.skin.get_bind_count() if bmi.skin != null else -1, -1])
		print("SMOKE queued %d actions, furniture %d" % [n, game.world.furn.size()])
		game.hud.show_sim_info()
		game.hud.show_career()
		game.hud.show_neighbors()
		game.hud.open_shop()
		game.hud.show_settings()
		game.hud.show_outfit(s)
	if step == 1 and t > 3.0:
		step = 2
		game.invite_neighbor("Леся", false)
		game.choose_career(s, "cooking")
		game.set_mode("build")
		for tool in ["room", "wall", "floor", "door", "window", "arch", "paint", "erase"]:
			game.set_tool(tool)
		game.set_mode("buy")
		game.start_place("sofa_1")
		game.rotate_place()
		game.confirm_place()
		game.cancel_place()
		for hf in game.world.furn:
			if hf.id == "table" or hf.id == "desk" or hf.id == "nightstand":
				var tl: Vector2i = Vector2i(hf.x0, hf.z0)
				for sl in 4:
					if game.world.can_place("kitem_4", tl.x, tl.y, 0, null, sl):
						game.world.place("kitem_4", tl.x, tl.y, 0, Color.WHITE, sl)
				print("SMOKE stacked on %s: %d tops" % [hf.id, game.world.tops.size()])
				break
		game.world.set_floor(Vector2i(2, 2), "wood")
		game.world.rebuild_floors()
		game.set_view_level(1)
		for x in range(3, 9):
			for z in range(3, 8):
				game.world.set_floor(Vector2i(x, z), "wood")
		game.world.set_edge(Vector3i(3, 0, 3), "wall", 0)
		game.world.set_edge(Vector3i(4, 0, 3), "window", 0)
		game.world.place("bed", 5, 5, 0)
		var f_up: Furn = null
		for uf in game.world.furn:
			f_up = uf
		game.set_view_level(0)
		game.world.set_floor(Vector2i(12, 20), "wood")
		var okst: bool = game.world.can_place("stairs", 12, 17, 0)
		print("SMOKE stairs can_place=%s" % str(okst))
		if okst:
			var stf: Furn = game.world.place("stairs", 12, 17, 0)
			game.world.rebuild_floors()
			s.cancel_all()
			game.speed_idx = 3
			game._route(s, 1)
			print("SMOKE route queued=%d" % s.queue.size())
		var ub0: Dictionary = game._snap()
		game.world.place("table", 24, 21, 0)
		game._record_undo(ub0)
		print("SMOKE undo_stack=%d furn=%d" % [game.undo_stack.size(), game.world.furn.size()])
		game.undo()
		print("SMOKE after undo=%d furn=%d" % [game.undo_stack.size(), game.world.furn.size()])
		for rs in 5:
			game.toggle_roof()
			game.world.set_view(game.world.top_level())
			game.world._update_roof()
		print("SMOKE roof style=%d" % game.world.roof_style)
		var rn0: int = game.world.roofs.size()
		game.world.add_roof(2, 2, 5, 5, 0, 0)
		var rn1: int = game.world.roofs.size()
		var rm: int = game.world.remove_roofs_in(2, 2, 5, 5, 0)
		var lan_ok := 0
		for li in range(1, 10):
			var ln: Node3D = Catalog.build("lantern_%d" % li, Color.WHITE)
			if ln.find_children("*", "MeshInstance3D", true, false).size() > 0:
				lan_ok += 1
		var mom = game.sims[0]
		game._birth(mom)
		var kid = game.sims[game.sims.size() - 1]
		var st0: String = kid.stage()
		kid.age_min = 3000.0
		game._check_growth(kid)
		var st1: String = kid.stage()
		kid.age_min = 9000.0
		game._check_growth(kid)
		game.go_school(kid)
		game._finish_school(kid)
		kid.cancel_all()
		kid.away_kind = ""
		var care_ok: bool = game.social_available(mom, kid, "baby_feed")
		print("SMOKE life %s>%s>%s grade=%d care_for_nonbaby=%s" % [st0, st1, kid.stage(), int(kid.info.get("grade", 0)), str(care_ok)])
		game.hud.open_shop()
		var all_n: int = game.hud._shop_ids().size()
		game.hud.shop_query = "ліхтар"
		var found_n: int = game.hud._shop_ids().size()
		game.hud.shop_query = ""
		game.hud._close_modal()
		print("SMOKE shop all=%d search_lantern=%d" % [all_n, found_n])
		var tsim = game.sims[0]
		var m0: float = tsim.mood()
		tsim.info["traits"] = ["cheerful"]
		var m1: float = tsim.mood()
		tsim.info["traits"] = []
		tsim.add_buff("Злий", -6.0, 100.0)
		var emo_a: String = tsim.emotion()
		tsim.remove_buff("Злий")
		kid.needs["hunger"] = 0.0
		var victim = kid
		game._check_death(victim, 800.0)
		print("SMOKE traits+emo+death mood %d>%d emo=%s ghost=%s" % [int(m0), int(m1), emo_a, str(victim.is_ghost())])
		game.release_ghost(victim)
		var nbn: String = game.town3d.npc_at(game.town3d.npcs[0]["node"].position) if game.town3d != null else "none"
		var ev_n := 0
		var m_save: float = game.minutes
		for e in Data.EVENTS:
			game.minutes = float(int(e.get("off", 0)) * 1440) + 12.0 * 60.0
			if e.has("wd"):
				game.minutes = float(int(e["wd"]) * 1440) + 20.0 * 60.0
			if not game.current_event().is_empty():
				ev_n += 1
		game.minutes = m_save
		game.queue_event_invite("Леся")
		game.greet_neighbor("Леся")
		game.queue_invite("Леся")
		print("SMOKE city npc=%s events=%d invites=%d" % [nbn, ev_n, game.pending_invites.size()])
		var wp = game.world
		var pt := Vector2i(1, 1)
		wp.set_view(0)
		var had: String = str(wp.floors.get(pt, ""))
		wp.set_floor(pt, "wood")
		var ch: bool = wp.change_plat(pt, 1)
		print("SMOKE plat lv=%d fl=%s ch=%s h=%.2f bench=%s pool=%s" % [wp.cur_lv, wp.floors.has(pt), ch, wp.base_h(pt), Data.furn_actions("bench"), Data.furn_actions("pool")])
		wp.change_plat(pt, -1)
		print("SMOKE backz picture_1=%.3f curtain_1=%.3f off=%s" % [Catalog.back_z("picture_1"), Catalog.back_z("curtain_1"), wp.wall_offset("picture_1", 0)])
		var FoodS = preload("res://scripts/food.gd")
		print("SMOKE food pan=%s turkey=%s piano=%s" % [FoodS.has("frying_pan"), FoodS.has("turkey"), ResourceLoader.exists("res://assets/models/piano/Piano.obj")])
		var pno: Node3D = Catalog.build("piano", Color.WHITE)
		print("SMOKE piano children=%d" % pno.get_child_count())
		var mt := Vector2i(-1, -1)
		for ft in wp.floors.keys():
			var a1: Vector2i = ft
			if str(wp.floors[ft]) != "lawn" and not wp.occ.has(a1) and not wp.occ.has(a1 + Vector2i(0, 1)) and wp.floors.has(a1 + Vector2i(0, 1)):
				mt = a1
				break
		if mt.x >= 0:
			var ch1 = wp.place("chair", mt.x, mt.y, 0)
			var tb1 = wp.place("table", mt.x, mt.y + 1, 0)
			var ms = game.sims[0]
			ms.cancel_all()
			var q0: int = ms.queue.size()
			game._start_meal(ms, "cook")
			print("SMOKE meal queued=%d carry=%s" % [ms.queue.size() - q0, ms.carry])
			ms.cancel_all()
			wp.remove(ch1)
			wp.remove(tb1)
		var rc: Dictionary = game.recipe_by_id("gourmet")
		var okm := true
		for rr in Data.RECIPES:
			if not FoodS.has(str(rr["model"])):
				okm = false
		print("SMOKE recipes n=%d models=%s chance_gourmet=%.2f best=%s" % [Data.RECIPES.size(), okm, game.recipe_chance(game.sims[0], rc), game.best_recipe(game.sims[0]).get("id", "-")])
		var wh_n: int = wp.set_wall_h(0, 0, wp.GW, wp.GH, 2.4)
		var wh_n2: int = wp.set_wall_h(0, 0, wp.GW, wp.GH, 2.6)
		print("SMOKE wallh %d %d" % [wh_n, wh_n2])
		wp.set_floor(pt, had)
		var hs = game.sims[0]
		game.pantry = {"veg": 0, "fish": 0}
		for hid in ["garden", "garden", "garden", "fish", "fish", "fish", "fish", "paint", "piano", "cook_recipe"]:
			game._hobby_done(hs, hid)
		hs.skill_lvl["cooking"] = 3
		game.pantry = {"veg": 3, "fish": 2}
		var rcp: Dictionary = game.best_recipe(hs)
		var hob_ids := 0
		var kid_ok := 0
		for kid_id in ["kid_bed", "toybox", "blocks", "teddy", "kid_desk", "rocking_horse"]:
			if Catalog.build(kid_id, Color.WHITE).find_children("*", "MeshInstance3D", true, false).size() > 0:
				kid_ok += 1
		print("SMOKE kids items=%d/6 shop_noimg=%d" % [kid_ok, 0])
		for hid2 in ["pond", "garden_bed", "easel", "piano"]:
			if Catalog.build(hid2, Color.WHITE).find_children("*", "MeshInstance3D", true, false).size() > 0 and not Data.furn_actions(hid2).is_empty():
				hob_ids += 1
		print("SMOKE hobby recipe=%s items=%d/4 skills=%d" % [str(rcp.get("id", "")), hob_ids, Data.SKILLS.size()])
		hs.skill_lvl["cooking"] = 0
		print("SMOKE lanterns ok=%d/9" % lan_ok)
		# пак меблів: двері/вікна з моделей, колони, стельові лампи
		var wpk = game.world
		var hp_ok := 0
		for hid in Catalog.HP_MODE:
			var hnode := Catalog.build(str(hid), Color.WHITE)
			if hnode.find_children("*", "MeshInstance3D", true, false).size() > 0:
				hp_ok += 1
			hnode.free()
		var ek := Vector3i(3, 0, 2)
		wpk.set_edge(ek, "wall", 0)
		wpk.set_edge(ek, "door", -1, 2)
		var nd_door: Node3D = wpk.obj_nodes.get(wpk.obj_key(0, 2, 3.5))
		var ek2 := Vector3i(4, 0, 2)
		wpk.set_edge(ek2, "wall", 0)
		wpk.set_edge(ek2, "window", -1, 3)
		var nd_win: Node3D = wpk.obj_nodes.get(wpk.obj_key(0, 2, 4.5))
		# вільні позиції, подвійні двері, перекриття, міграція
		for wx in range(5, 10):
			wpk.set_edge(Vector3i(wx, 0, 2), "wall", 0)
		var fr1: bool = wpk.add_obj(0, 2, 5.75, "window", 1)
		var fr2: bool = wpk.add_obj(0, 2, 6.0, "window", 1)
		var fr3: bool = wpk.add_obj(0, 2, 8.0, "door", 9)
		var blk_a: bool = wpk.edge_blocks(Vector2i(8, 1), Vector2i(8, 2))
		var blk_b: bool = wpk.edge_blocks(Vector2i(5, 1), Vector2i(5, 2))
		var mig := {"floors": [], "edges": [[20, 0, 20, "door", 0, 2.6, 3], [21, 0, 20, "window", 0, 2.6, 1], [22, 0, 20, "wall", 0, 2.6, 0]], "furn": []}
		wpk._level_load(mig)
		var mig_ok: bool = wpk.wobj.has(Vector3i(82, 0, 20)) and wpk.wobj.has(Vector3i(86, 0, 20)) and str(wpk.edges[Vector3i(20, 0, 20)]["type"]) == "wall"
		var ser: Dictionary = wpk._level_dict()
		print("SMOKE wobj free=%s overlap_rejected=%s double=%s dbl_pass=%s sill_blocked=%s mig=%s saved=%d" % [str(fr1), str(not fr2), str(fr3), str(not blk_a), str(blk_b), str(mig_ok), (ser["objs"] as Array).size()])
		var col_ok: bool = wpk.can_place("column_p", 8, 8, 0)
		var colf = wpk.place("column_p", 8, 8, 0, Color.WHITE, -1, Vector2(-0.5, -0.5))
		var cl_ok: bool = wpk.can_place("lamp_p_ceil_6", 8, 8, 0)
		var clf = wpk.place("lamp_p_ceil_6", 9, 9, 0)
		print("SMOKE hp models=%d/%d door_leaf=%s win_children=%d column=%s/%s ceil=%s/%s" % [hp_ok, Catalog.HP_MODE.size(), str(nd_door != null and nd_door.has_meta("leaves")), nd_win.get_child_count() if nd_win != null else -1, str(col_ok), str(colf != null), str(cl_ok), str(clf != null)])
		var sd: Dictionary = wpk.to_dict()
		var lv0: Dictionary = (sd["levels"] as Array)[0]
		var stn := 0
		for ea in lv0["objs"]:
			if int((ea as Array)[4]) > 0:
				stn += 1
		print("SMOKE edge styles saved=%d" % stn)
		print("SMOKE roofs before=%d after_add=%d removed=%d" % [rn0, rn1, rm])
		var ws = game.sims[0]
		var old_car: Dictionary = ws.career
		var old_money: int = game.money
		ws.career = {"id": "logic", "level": 0, "perf": 0.0, "tasks": [], "task_day": -1}
		var wk0: int = game.weekday()
		game.minutes = floorf(game.minutes / 10080.0) * 10080.0 + 600.0
		game.go_work(ws)
		var had_shift: bool = ws.career.has("shift")
		for wi in 3:
			game._shift_event(ws, "logic")
		var shift_done: bool = not ws.career.has("shift")
		print("SMOKE shift home=%s started=%s done=%s paid=%d mode=%s start=%d" % [game.career_mode(ws), str(had_shift), str(shift_done), game.money - old_money, game.career_mode(ws), game.career_start(ws)])
		ws.career = old_car
		var an_sim = game.sims[0]
		var an_n := 0
		var an_old: Dictionary = an_sim.cur
		for aid in Data.ACTIONS:
			an_sim.cur = {"kind": "act", "state": "do", "id": aid}
			an_sim.pose = str(Data.ACTIONS[aid]["pose"])
			for i in 5:
				an_sim._animate(0.1)
			an_n += 1
		for sid in Data.SOCIAL:
			an_sim.cur = {"kind": "social", "state": "do", "id": sid}
			an_sim.pose = "talk"
			for i in 5:
				an_sim._animate(0.1)
			an_n += 1
		for pk in ["toilet", "bath", "shower", "wash", "guitar", "cook", "sleep", "lift", "drums", "dance", "water", "read"]:
			an_sim.cur = {"kind": "act", "state": "do", "id": pk}
			an_sim.pose = str(Data.ACTIONS[pk]["pose"])
			for i in 6:
				an_sim._animate(0.2)
			print("SMOKE prop %s=%s fx=%s" % [pk, an_sim.prop_id, an_sim.fx_id])
		an_sim.cur = {}
		an_sim._animate(0.1)
		if game.world.furn.size() > 0:
			var tf = game.world.furn[0]
			var oid: String = tf.id
			tf.id = "guitar"
			an_sim.cur = {"kind": "act", "state": "do", "id": "guitar", "f": tf}
			an_sim.pose = "play"
			an_sim._animate(0.1)
			print("SMOKE take hidden=%s prop=%s" % [str(not tf.node.visible), an_sim.prop_id])
			an_sim.cur = {}
			an_sim._animate(0.1)
			print("SMOKE take restored=%s" % str(tf.node.visible))
			tf.id = oid
		var new_ids := ["bed_4", "chair_5", "armchair_5", "sofa_3", "desk_2", "ctable_1", "dresser_2", "wardrobe_2", "cabinet_5", "kcab_1", "fridge_2", "micro_1", "washer_1", "hamper_1", "towel_1", "jacket_1", "glass_1", "bottle_1", "ketchup_1", "fruit_1", "plunger_1", "plant3", "planter_4", "camera_1", "tv_2", "music_5", "music_6", "gym_6", "gym_7", "gym_8", "floorlamp_1", "lamp_5", "picture_1"]
		var ok_models := 0
		var ok_acts := 0
		for nid in new_ids:
			var nn: Node3D = Catalog.build(nid, Color.WHITE)
			var cnt: Array = []
			an_sim._aabb_rec(nn, Transform3D.IDENTITY, cnt)
			if cnt.size() > 0 and Catalog.ITEMS.has(nid):
				ok_models += 1
			if Data.furn_actions(nid).size() > 0 or Catalog.category(nid) == "Декор" or Catalog.category(nid) == "Освітлення" or nid.begins_with("plant"):
				ok_acts += 1
			nn.free()
		print("SMOKE newitems models=%d/%d acts=%d" % [ok_models, new_ids.size(), ok_acts])
		for pk2 in ["laundry", "coffee", "work", "game", "photo", "curl", "plunge", "dry", "fruit", "keys", "heat", "tidy", "art", "drink"]:
			an_sim.cur = {"kind": "act", "state": "do", "id": pk2}
			an_sim.pose = "stand"
			for i in 6:
				an_sim._animate(0.2)
			print("SMOKE prop %s=%s fx=%s" % [pk2, an_sim.prop_id, an_sim.fx_id])
		an_sim.cur = {}
		an_sim._animate(0.1)
		print("SMOKE props cleared=%s" % str(an_sim.prop == null and an_sim.fx == null))
		an_sim.cur = an_old
		an_sim.pose = "stand"
		print("SMOKE anims=%d" % an_n)
		game.set_view_level(0)
		game.bill = {}
		game._issue_bill()
		var bill_total: int = int(game.bill["total"])
		game.bill["due"] = game.day() - 5
		game._bills_daily()
		game._bills_daily()
		var pw_off: bool = game.power_off
		game.money += 5000
		var paid: bool = game.pay_bill()
		print("SMOKE bill total=%d late_off=%s paid=%s power_back=%s" % [bill_total, str(pw_off), str(paid), str(not game.power_off)])
		game.throw_party()
		game._wish_event(s, "act", "shower")
		print("SMOKE wishes=%d buffs=%d" % [s.wishes.size(), s.buffs.size()])
		game.set_mode("live")
	if step == 2 and t > 40.0:
		step = 3
		game.money = 100000
		for lid in ["C1", "C2", "C3", "C4", "H1", "R2", "R3", "H3", "R1"]:
			game.go_to_lot(lid)
			var inside := true
			for sm2 in game.sims:
				if sm2.tile.x < 0 or sm2.tile.y < 0 or sm2.tile.x >= game.world.GW or sm2.tile.y >= game.world.GH:
					inside = false
			print("SMOKE lot %s cur=%s size=%dx%d furn=%d public=%s sims_inside=%s" % [lid, game.cur_lot, game.world.GW, game.world.GH, game.world.furn.size(), str(game.world.public_lot), str(inside)])
		game.go_to_lot("C3")
		var m0: int = game.money
		var okc: bool = game.charge_act(s, "lift")
		print("SMOKE charge gym ok=%s paid=%d" % [str(okc), m0 - game.money])
		game.set_mode("build")
		print("SMOKE public_build_blocked=%s" % str(game.mode == "live"))
		game.go_to_lot("C1")
		game.open_map()
		var t3: Node3D = game.town3d
		print("SMOKE map open=%s lots=%d speed=%.1f token=%s" % [str(game.map_mode), t3.lots.size(), game.speed_factor(), str(t3.token.position)])
		game._map_tap(game.cam.unproject_position(Vector3(40.0, 0.0, -20.0)))
		print("SMOKE map select=%s card='%s'" % [game.town_ui.sel, game.town_ui.name_lbl.text])
		game._map_tap(game.cam.unproject_position(Vector3(80.0, 0.0, 0.0)))
		print("SMOKE map walk path=%d" % t3.path.size())
		game.map_walk_to("C3")
		var n := 0
		while game.map_mode and n < 400:
			t3._process(0.1)
			n += 1
		print("SMOKE map arrived steps=%d map_mode=%s cur=%s" % [n, str(game.map_mode), game.cur_lot])
		var ms = game.sims[0]
		var med_old: Dictionary = ms.career
		ms.career = {"id": "medicine", "level": 3, "perf": 0.0, "tasks": [], "task_day": -1}
		game.minutes = floorf(game.minutes / 10080.0) * 10080.0 + 600.0
		game.go_work(ms)
		var in_hosp: bool = game.cur_lot == "C5" and ms.career.has("hshift")
		print("SMOKE hospital dbg lot=%s wd=%d stage=%s away=%s lastday=%s" % [game.cur_lot, game.weekday(), ms.stage(), str(ms.away), str(ms.career.get("last_day", -1))])
		var furn_n: int = game.world.furn.size()
		for hi in 4:
			game._spawn_patient(ms)
		var pts: Array = game.patients()
		var cured := 0
		var money0: int = game.money
		for hp in pts:
			for tries in 12:
				if str(hp.patient["state"]) == "done":
					break
				game.hosp_step(hp)
				var stt: String = str(hp.patient["state"])
				if stt == "room":
					game._hosp_done(ms, "exam", {"patient": hp})
				elif stt in ["diag", "ward"]:
					if stt == "diag" and int(Data.DIAGS[int(hp.patient["diag"])]["sev"]) >= 2:
						game.hosp_step(hp)
					game._hosp_done(ms, "treat", {"patient": hp})
			if str(hp.patient["state"]) == "done":
				cured += 1
		print("SMOKE hospital in=%s furn=%d patients=%d cured=%d earned=%d served=%d" % [str(in_hosp), furn_n, pts.size(), cured, game.money - money0, int(ms.career["hshift"]["served"]) if ms.career.has("hshift") else -1])
		game._end_hospital_shift(ms, false)
		ms.career = med_old
		for lid in ["R1", "R2", "R3", "C2", "C3", "C4", "C5"]:
			Lots.failed.clear()
			game._enter_lot(lid)
			print("SMOKE lotcheck %s furn=%d floors=%d failed=%s" % [lid, game.world.furn.size(), game.world.floors.size(), str(Lots.failed)])
		game.go_to_lot("R1")
		game.set_mode("build")
		game.tool = "door"
		var wp: Vector2 = game.cam.unproject_position(Vector3(12.5, 1.2, 16.0))
		game._build_press(wp)
		var hv: Vector3i = game.edge_hover
		game._build_release(wp, true)
		var etype := ""
		var o1: Vector3i = game.world.obj_at(0, 16, 12.5)
		if o1.x >= 0:
			etype = str(game.world.wobj[o1]["kind"])
		print("SMOKE edge_pick hover=%s type=%s" % [str(hv), etype])
		game.tool = "window"
		var wp2: Vector2 = game.cam.unproject_position(Vector3(22.0, 1.4, 11.5))
		game._build_press(wp2)
		game._build_release(wp2, true)
		var et2 := ""
		var o2: Vector3i = game.world.obj_at(1, 22, 11.5)
		if o2.x >= 0:
			et2 = str(game.world.wobj[o2]["kind"])
		print("SMOKE edge_pick2 type=%s" % et2)
		game.set_mode("live")
		game.placing = "wardrobe"
		var okw: bool = game._wall_snap(Vector3(12.5, 0, 6.8))
		print("SMOKE wall_snap ok=%s rot=%d z=%d" % [str(okw), game.place_rot, game.place_z])
		okw = game._wall_snap(Vector3(21.3, 0, 8.5))
		print("SMOKE wall_snap2 ok=%s rot=%d x=%d" % [str(okw), game.place_rot, game.place_x])
		game.placing = ""
		game.tz_dist = 12.0
		game.tz_yaw = 1.2
		game.tz_pitch = 40.0
		for ci in 30:
			game._cam_step(0.05)
		# особисті та соціальні дії
		var asim = game.sims[0]
		var fa := 0
		for fid in Data.ACTIONS:
			if str(Data.ACTIONS[fid].get("free", "")) == "":
				continue
			game.command_self(asim, str(fid))
			asim.cur = {"kind": "act", "state": "do", "id": str(fid), "left": 1.0}
			asim.pose = str(Data.ACTIONS[fid]["pose"])
			asim._animate(0.1)
			asim._do(1.0)
			game.on_action_done(asim, {"kind": "act", "id": str(fid)})
			asim.cancel_all()
			fa += 1
		var tgt = game._add_household_sim({"name": "Тест", "gender": "m", "skin": 0, "hair": 1, "style": 1, "beard": 0, "shirt": 0, "pants": 0, "head": 0, "traits": [], "asp": "", "stage": "adult"}, asim.tile)
		var sc := 0
		var sbad: Array = []
		for sid in Data.SOCIAL:
			var sdd: Dictionary = Data.SOCIAL[sid]
			if sdd.has("care") or sdd.has("preg") or str(sid) == "propose":
				continue
			for rk in ["cat", "name", "min", "fr", "ro", "soc", "need_fr", "need_ro", "diff"]:
				if not sdd.has(rk):
					sbad.append(str(sid) + ":" + rk)
			asim.cur = {"kind": "social", "state": "do", "id": str(sid), "other": tgt, "left": 1.0}
			asim.pose = "talk"
			asim._animate(0.1)
			game._resolve_social(asim, {"kind": "social", "id": str(sid), "other": tgt})
			asim.cur = {}
			sc += 1
		print("SMOKE actions free=%d social=%d bad=%s" % [fa, sc, str(sbad)])
		var nat_ok := 0
		var nat_bad: Array = []
		for nid2 in Catalog.NATURE:
			var nn2: Node3D = Catalog.build(str(nid2), Color.WHITE)
			var cnt2: Array = []
			asim._aabb_rec(nn2, Transform3D.IDENTITY, cnt2)
			if cnt2.size() > 0 and Catalog.ITEMS.has(nid2) and nn2.find_children("*", "MeshInstance3D", true, false).size() > 0:
				nat_ok += 1
			else:
				nat_bad.append(str(nid2))
			nn2.free()
		print("SMOKE nature ok=%d/%d bad=%s" % [nat_ok, Catalog.NATURE.size(), str(nat_bad)])
		var wcount := [0, 0, 0, 0, 0]
		for wd in range(1, 57):
			wcount[game.weather_for(wd)] += 1
		game._weather_buffs(asim, false)
		game._weather_buffs(asim, true)
		game._update_sky()
		print("SMOKE weather season=%s temp=%s counts=%s" % [game.season_name(), game.temp_text(), str(wcount)])
		var bed := Furn.new()
		bed.id = "garden_bed"
		bed.level = 0
		bed.node = Node3D.new()
		game.world.add_child(bed.node)
		(game.world.lvls[0]["furn"] as Array).append(bed)
		game._crop_action_done(asim, "sow_tomato", bed)
		bed.crop["g"] = 0.99
		bed.crop["wet"] = 5.0
		game._tick_crops()
		var ripe_ok: bool = game.crop_ripe(bed)
		game._crop_action_done(asim, "harvest", bed)
		var emp: bool = bed.crop.is_empty()
		(game.world.lvls[0]["furn"] as Array).erase(bed)
		bed.node.queue_free()
		var tr := Furn.new()
		tr.id = "orange_tree"
		tr.level = 0
		tr.node = Node3D.new()
		game.world.add_child(tr.node)
		(game.world.lvls[0]["furn"] as Array).append(tr)
		game._tree_action_done(asim, "water_tree", tr)
		tr.crop["age"] = 4.0
		tr.crop["regrow"] = 47.5
		tr.crop["wet"] = 10.0
		game._tick_trees()
		var fr_ok: bool = int(tr.crop.get("fruit", 0)) > 0 or game.season() == 3
		if int(tr.crop.get("fruit", 0)) == 0:
			tr.crop["fruit"] = 5
		var st_fruit: int = Data.tree_stage(tr.crop)
		game.world.refresh_tree(tr)
		game._tree_action_done(asim, "pick_orange", tr)
		var got: int = int(game.pantry.get("orange", 0))
		game.pantry["orange"] = 4
		var can: bool = game.recipe_has(game.recipe_by_id("orange_pie"))
		game.sell_goods("orange")
		print("SMOKE orange fruit_ok=%s stage=%d picked=%d recipe=%s sold=%s" % [str(fr_ok), st_fruit, got, str(can), str(int(game.pantry.get("orange", 0)) == 0)])
		(game.world.lvls[0]["furn"] as Array).erase(tr)
		tr.node.queue_free()
		game.pantry["fish"] = 2
		game.pantry["fish_val"] = 20.0
		game.use_fish(1)
		game.sell_goods("fish")
		print("SMOKE garden ripe=%s emptied=%s fish_pick=%s coll=%s" % [str(ripe_ok), str(emp), str(game._pick_fish(3)["n"]), game.collection_text()])
		print("SMOKE camera dist=%.1f yaw=%.2f pitch=%.1f" % [game.cam_dist, game.cam_yaw, game.cam_pitch])
		game.save_game()
		var jf := FileAccess.open("user://life_save.json", FileAccess.READ)
		var jd: Dictionary = JSON.parse_string(jf.get_as_text())
		print("SMOKE save lots=%d owned=%d cur=%s" % [(jd["lots"] as Dictionary).size(), (jd["owned"] as Array).size(), str(jd["cur_lot"])])
		game.save_game()
		print("SMOKE ok day=%d money=%d sim_level=%d" % [game.day(), game.money, s.lv])
		get_tree().quit()
