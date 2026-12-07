extends Node3D
## Ігрова логіка: час, камера, введення, персонажі, будівництво, робота, спілкування, збереження.

const Catalog = preload("res://scripts/catalog.gd")
const Data = preload("res://scripts/data.gd")
const World = preload("res://scripts/world.gd")
const Loading = preload("res://scripts/loading.gd")
const Town = preload("res://scripts/town.gd")
const Lots = preload("res://scripts/lots.gd")
const Sim = preload("res://scripts/sim.gd")
const Furn = preload("res://scripts/furn.gd")
const Hud = preload("res://scripts/hud.gd")
const Town3D = preload("res://scripts/town3d.gd")
const TownUi = preload("res://scripts/town_ui.gd")

signal exit_to_menu
signal new_sim_requested

var world: World
var hud: Hud
var settings: Node
var sfx: Node
var cam: Camera3D
var rig: Node3D
var sun: DirectionalLight3D
var env: Environment
var sky_mat: ProceduralSkyMaterial
var rain: CPUParticles3D
var rain_k := 0.0
var snow: CPUParticles3D
var sky_season := -1
var undo_stack: Array = []
var grid_mi: MeshInstance3D

var sims: Array = []
var visitors: Array = []
var lots_saved: Dictionary = {}
var owned: Array = []
var cur_lot := ""
var home_lot := ""
var sel: int = 0
var money: int = 5000
var minutes: float = 480.0
var speed_idx: int = 1
var world_t := 0.0
var sky_key := -1
var hud_t := 0.0
var save_t := 0.0
var visit_t := 0.0
var last_day := 1

# режими: live, build, buy
var mode := "live"
var tool := "hand"
var floor_sel := "wood"
var wall_col_sel := 0
var focus := Vector3(16, 0, 12)
var cam_min := Vector2(-6.0, -6.0)
var cam_max := Vector2(38.0, 34.0)
var dist_cap := 48.0
var map_mode := false
var town3d: Node3D
var town_ui: Control
var saved_cam: Dictionary = {}
var cam_yaw := 0.6
var cam_dist := 20.0
var cam_pitch := 55.0
var tz_dist := 20.0
var tz_yaw := 0.6
var tz_pitch := 55.0
var focus_goal: Variant = null
var pan_vel := Vector3.ZERO
var pan_last_t := 0
var grab_pt: Variant = null
var pinch_pitch0 := 55.0
var pinch_mid0 := Vector2.ZERO
var rmb := false
var mmb := false
var place_free_rot := false
var grid_snap := true
var free_off := Vector2.ZERO
var place_fo := Vector2.ZERO
var edge_hover := Vector3i(-1, -1, -1)
var edge_u := 0.0

# введення
var touches: Dictionary = {}
var pinch0 := 0.0
var pinch_yaw0 := 0.0
var pinch_dist0 := 0.0
var pinch_ang0 := 0.0
var multi := false
var mdown := false
var mpos := Vector2.ZERO
var mstart := Vector2.ZERO
var mt0 := 0
var moved := false

# розстановка
var placing := ""
var place_move: Furn = null
var place_fx := 0.5
var place_fz := 0.5
var place_slot := -2
var place_rot := 0
var place_x := 0
var place_z := 0
var place_ok := false
var place_tint := Color.WHITE
var ghost: Node3D = null
var sel_furn: Furn = null
var drag_a := Vector2i(-1, -1)
var drag_vert := Vector2i(-1, -1)
var drag_active := false
var drag_b := Vector2i(-1, -1)
var prev_mi: MeshInstance3D
var ghost_mat: StandardMaterial3D
var started := false


func _ready() -> void:
	pass


func start(new_game: bool, start_type: String, first_info: Dictionary, sfx_node: Node, settings_node: Node) -> void:
	sfx = sfx_node
	settings = settings_node
	_setup_env()
	world = World.new()
	add_child(world)
	_setup_camera()
	hud = Hud.new()
	hud.game = self
	add_child(hud)
	prev_mi = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1, 0.05, 1)
	prev_mi.mesh = bm
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.3, 0.8, 1.0, 0.45)
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	prev_mi.material_override = pm
	prev_mi.visible = false
	add_child(prev_mi)
	ghost_mat = StandardMaterial3D.new()
	ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if new_game:
		minutes = 480.0
		var lid := start_type
		if lid == "town":
			lid = "C1"
		elif lid == "house":
			lid = "R1"
		elif lid == "lot":
			lid = "H2"
		var l0 := Town.lot(lid)
		lid = str(l0["id"])
		if start_type == "town":
			money = Town.START_MONEY
			owned = []
			home_lot = ""
		else:
			money = 5000 if start_type == "house" else Town.START_MONEY - int(l0["price"])
			owned = [lid]
			home_lot = lid
		_enter_lot(lid)
		_add_household_sim(first_info, _spawn_tile(l0))
		_gen_tasks_all()
	else:
		_load_save()
	last_day = day()
	hud.build_ui()
	hud.on_lot_changed()
	started = true
	apply_settings()
	select_sim(0)
	if sfx != null:
		sfx.start_music()
	if new_game and start_type == "town":
		open_map()
		toast("Оберіть будинок або ділянку, щоб оселитися")


func _setup_env() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky_mat = ProceduralSkyMaterial.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("e8eef8")
	env.ambient_light_energy = 0.9
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)


func _setup_camera() -> void:
	rig = Node3D.new()
	add_child(rig)
	cam = Camera3D.new()
	cam.fov = 50.0
	cam.near = 0.3
	cam.far = 200.0
	rig.add_child(cam)
	_update_cam()


func _update_cam() -> void:
	focus.x = clampf(focus.x, cam_min.x, cam_max.x)
	focus.z = clampf(focus.z, cam_min.y, cam_max.y)
	cam_dist = clampf(cam_dist, 6.0, dist_cap)
	cam_pitch = clampf(cam_pitch, 25.0, 80.0)
	rig.position = focus
	rig.rotation = Vector3(-deg_to_rad(cam_pitch), cam_yaw, 0.0)
	cam.position = Vector3(0, 0, cam_dist)


func apply_settings() -> void:
	if settings == null:
		return
	cam.far = settings.draw_dist
	sun.shadow_enabled = settings.shadows > 0
	sun.directional_shadow_max_distance = 30.0 if settings.shadows < 2 else 55.0
	settings.apply(get_viewport())
	if not settings.show_fps:
		hud.set_fps(-1)


# ============================================================ ЧАС

var pending_invites: Array = []
var pantry: Dictionary = {"veg": 0, "fish": 0}
var greet_day: Dictionary = {}


func _event_active(e: Dictionary, hour_check := true) -> bool:
	var ok := false
	if e.has("wd"):
		ok = weekday() == int(e["wd"])
	else:
		ok = (day() - 1) % int(e["every"]) == int(e["off"])
	if not ok:
		return false
	if hour_check:
		var h := int(clock_min() / 60.0)
		return h >= int(e["h0"]) and h < int(e["h1"])
	return true


func current_event() -> Dictionary:
	for e in Data.EVENTS:
		if _event_active(e):
			return e
	return {}


func pantry_text() -> String:
	return "Комора: овочі %d, риба %d, апельсини %d" % [int(pantry.get("veg", 0)), int(pantry.get("fish", 0)), int(pantry.get("orange", 0))]


func best_recipe(s: Sim) -> Dictionary:
	for r in Data.RECIPES:
		if s.level("cooking") >= int(r["lvl"]) and recipe_has(r):
			return r
	return {}


func recipe_has(r: Dictionary) -> bool:
	return int(pantry.get("veg", 0)) >= int(r["veg"]) and int(pantry.get("fish", 0)) >= int(r["fish"]) and int(pantry.get("orange", 0)) >= int(r.get("orange", 0))


## Шанс, що страва вдасться: залежить від різниці між навичкою й рівнем рецепта.
func recipe_chance(s: Sim, r: Dictionary) -> float:
	var diff: int = s.level("cooking") - int(r["lvl"])
	if diff >= 0:
		return clampf(0.88 + 0.04 * float(diff), 0.1, 0.97)
	return clampf(0.5 + 0.2 * float(diff), 0.08, 0.5)


func recipe_by_id(id: String) -> Dictionary:
	for r in Data.RECIPES:
		if str(r["id"]) == id:
			return r
	return {}


func cook_order(s: Sim, f: Furn, rid: String) -> void:
	s.info["order"] = rid
	hud.close_menus()
	if s.queue.size() >= 5:
		toast("Черга заповнена")
		return
	if not _route(s, f.level):
		return
	s.enqueue({"kind": "act", "id": "cook_recipe", "f": f, "left": float(Data.ACTIONS["cook_recipe"]["min"])})


## Як у Sims: приготував — несе страву до столу й сидить їсть.
func _start_meal(s: Sim, id: String) -> void:
	var dish := str(s.info.get("dish", ""))
	s.info.erase("dish")
	if dish == "":
		dish = "egg_cooked" if id == "cook" else str(Data.SNACKS[randi() % Data.SNACKS.size()])
	if s.stage() == "baby" or s.is_ghost():
		return
	var best: Furn = null
	var best_t: Furn = null
	var bd := 1e9
	for f: Furn in (world.lvls[s.lv]["furn"] as Array):
		if f.user != null or not (str(f.id) == "chair" or str(f.id).begins_with("chair_")):
			continue
		var fd: Vector2i = world.front_dir(f.rot)
		var tf: Variant = (world.lvls[s.lv]["occ"] as Dictionary).get(Vector2i(f.x0, f.z0) + fd)
		if tf == null:
			continue
		var tid := str((tf as Furn).id)
		if not (tid == "table" or tid.begins_with("ktable")):
			continue
		var d := Vector2(float(f.x0) - float(s.tile.x), float(f.z0) - float(s.tile.y)).length()
		if d < bd:
			bd = d
			best = f
			best_t = tf as Furn
	if best == null:
		return
	s.carry = dish
	s.enqueue({"kind": "act", "id": "eat_meal", "f": best, "left": float(Data.ACTIONS["eat_meal"]["min"]), "dish": dish, "table": best_t})


# ---------------------------------------------------------------- грядки, риболовля, колекції

var collection: Dictionary = {"fish": {}, "crops": {}}


func crop_ripe(f: Furn) -> bool:
	return not f.crop.is_empty() and float(f.crop.get("g", 0.0)) >= 1.0 and not bool(f.crop.get("dead", false))


func bed_frozen(f: Furn) -> bool:
	if season() != 3:
		return false
	world.push_level(f.level)
	var inside: bool = world.is_indoor(Vector2i(f.x0, f.z0))
	world.pop_level()
	return not inside


## Чи доступна дія для цієї грядки зараз.
func action_ok(f: Furn, aid: String) -> bool:
	if f.id == "orange_tree":
		var c: Dictionary = f.crop if not f.crop.is_empty() else Data.tree_new()
		var dead: bool = bool(c.get("dead", false))
		if aid == "replant_tree":
			return dead
		if aid == "pick_orange" or aid == "eat_orange":
			return not dead and int(c.get("fruit", 0)) > 0
		if aid == "water_tree" or aid == "prune_tree":
			return not dead
		return true
	if f.id != "garden_bed":
		return true
	var empty: bool = f.crop.is_empty()
	if aid.begins_with("sow_"):
		return empty
	if aid == "harvest":
		return not empty and (crop_ripe(f) or bool(f.crop.get("dead", false)))
	if aid == "water_bed" or aid == "garden":
		return not empty and not crop_ripe(f) and not bool(f.crop.get("dead", false))
	return true


func tree_status(f: Furn) -> String:
	var c: Dictionary = f.crop if not f.crop.is_empty() else Data.tree_new()
	var st: int = Data.tree_stage(c)
	if st == 5:
		return "засохло"
	var names := ["саджанець", "молоде деревце", "підростає", "доросле, чекає плоди", "плоди: %d" % int(c.get("fruit", 0))]
	var t := str(names[st])
	if st < 3:
		t += " (%d%%)" % int(minf(1.0, float(c.get("age", 0.0)) / Data.TREE_DAYS) * 100.0)
	if float(c.get("wet", 0.0)) <= 0.0:
		t += ", потрібен полив"
	return t


func _tick_trees() -> void:
	for li in World.MAX_LEVELS:
		for f: Furn in (world.lvls[li]["furn"] as Array):
			if str(f.id) != "orange_tree":
				continue
			if f.crop.is_empty():
				f.crop = Data.tree_new()
			if bool(f.crop.get("dead", false)):
				continue
			var c: Dictionary = f.crop
			world.push_level(li)
			var inside: bool = world.is_indoor(Vector2i(f.x0, f.z0))
			world.pop_level()
			if (is_raining() or is_snowing()) and not inside:
				c["wet"] = 24.0
			var winter: bool = season() == 3 and not inside
			var mult := 0.0 if winter else (1.2 if season() == 1 else 1.0)
			if float(c.get("wet", 0.0)) > 0.0:
				if not winter:
					c["wet"] = float(c["wet"]) - 1.0
				c["dry"] = 0.0
				c["age"] = float(c.get("age", 0.0)) + mult * (1.0 + float(c.get("care", 0.0))) / 24.0
			elif not winter:
				c["dry"] = float(c.get("dry", 0.0)) + 1.0
				if float(c["dry"]) >= 72.0:
					c["dead"] = true
					toast("🥀 Апельсинове дерево засохло без поливу")
			if not bool(c.get("dead", false)) and float(c.get("age", 0.0)) >= Data.TREE_DAYS and int(c.get("fruit", 0)) == 0 and float(c.get("wet", 0.0)) > 0.0:
				c["regrow"] = float(c.get("regrow", 0.0)) + mult * (1.0 + float(c.get("care", 0.0)))
				if float(c["regrow"]) >= 48.0:
					c["regrow"] = 0.0
					c["fruit"] = 5 + (2 if float(c.get("care", 0.0)) >= 0.3 else 0)
					toast("🍊 На апельсиновому дереві достигли плоди")
			world.refresh_tree(f)


func _tree_action_done(s: Sim, id: String, f: Furn) -> void:
	if f.crop.is_empty():
		f.crop = Data.tree_new()
	var c: Dictionary = f.crop
	var nm := str(s.info["name"])
	if id == "water_tree":
		c["wet"] = 36.0
		c["dry"] = 0.0
		toast("💧 Дерево полито")
	elif id == "prune_tree":
		c["care"] = minf(0.6, float(c.get("care", 0.0)) + 0.15)
		c["wet"] = maxf(float(c.get("wet", 0.0)), 10.0)
	elif id == "pick_orange" and int(c.get("fruit", 0)) > 0:
		var n := int(c["fruit"]) + s.level("gardening") / 4
		c["fruit"] = 0
		pantry["orange"] = int(pantry.get("orange", 0)) + n
		toast("🍊 %s зібрав(ла) апельсини ×%d. %s" % [nm, n, pantry_text()])
	elif id == "eat_orange" and int(c.get("fruit", 0)) > 0:
		c["fruit"] = int(c["fruit"]) - 1
	elif id == "replant_tree":
		money -= 20
		f.crop = Data.tree_new()
		toast("🌱 %s посадив(ла) новий саджанець" % nm)
	world.refresh_tree(f)


func crop_status(f: Furn) -> String:
	if f.crop.is_empty():
		return "порожня"
	var cd: Dictionary = Data.CROPS[str(f.crop["id"])]
	if bool(f.crop.get("dead", false)):
		return "%s: зів'яла" % str(cd["name"])
	if crop_ripe(f):
		return "%s: готово до збору" % str(cd["name"])
	return "%s: %d%%%s" % [str(cd["name"]), int(float(f.crop.get("g", 0.0)) * 100.0), "" if float(f.crop.get("wet", 0.0)) > 0.0 else " (потрібен полив)"]


func _tick_crops() -> void:
	for li in World.MAX_LEVELS:
		for f: Furn in (world.lvls[li]["furn"] as Array):
			if str(f.id) != "garden_bed" or f.crop.is_empty() or bool(f.crop.get("dead", false)):
				continue
			var gb := int(float(f.crop.get("g", 0.0)) * 5.0)
			world.push_level(li)
			var inside: bool = world.is_indoor(Vector2i(f.x0, f.z0))
			world.pop_level()
			if (is_raining() or is_snowing()) and not inside:
				f.crop["wet"] = 24.0
			var cd: Dictionary = Data.CROPS[str(f.crop["id"])]
			var mult := 1.0
			if season() == int(cd["best"]):
				mult = 1.3
			if season() == 3 and not inside:
				mult = 0.0
			if float(f.crop.get("wet", 0.0)) > 0.0:
				f.crop["wet"] = float(f.crop["wet"]) - 1.0
				f.crop["dry"] = 0.0
				f.crop["g"] = minf(1.0, float(f.crop.get("g", 0.0)) + mult * (1.0 + float(f.crop.get("care", 0.0))) / (float(cd["days"]) * 24.0))
			else:
				f.crop["dry"] = float(f.crop.get("dry", 0.0)) + 1.0
				if float(f.crop["dry"]) >= 40.0:
					f.crop["dead"] = true
			var ga := int(float(f.crop.get("g", 0.0)) * 5.0)
			if bool(f.crop.get("dead", false)) or ga != gb:
				world.refresh_crop(f)
			if crop_ripe(f) and ga == 5 and gb < 5:
				toast("🌱 На грядці «%s» можна збирати врожай" % str(cd["name"]))


func _crop_action_done(s: Sim, id: String, f: Furn) -> void:
	if f == null:
		return
	if f.id == "orange_tree":
		_tree_action_done(s, id, f)
		return
	var nm := str(s.info["name"])
	if id.begins_with("sow_"):
		var cid := id.substr(4)
		var cd: Dictionary = Data.CROPS[cid]
		money -= int(cd["seed"])
		f.crop = {"id": cid, "g": 0.0, "wet": 0.0, "dry": 0.0, "care": 0.0, "dead": false}
		world.refresh_crop(f)
		toast("🌱 %s посадив(ла): %s. Не забувайте поливати" % [nm, str(cd["name"])])
	elif id == "water_bed" and not f.crop.is_empty():
		f.crop["wet"] = 30.0
		f.crop["dry"] = 0.0
		toast("💧 Грядку полито")
	elif id == "garden" and not f.crop.is_empty():
		f.crop["care"] = minf(0.6, float(f.crop.get("care", 0.0)) + 0.15)
		f.crop["wet"] = maxf(float(f.crop.get("wet", 0.0)), 8.0)
	elif id == "harvest" and not f.crop.is_empty():
		if bool(f.crop.get("dead", false)):
			toast("🥀 Зів'ялу культуру прибрано")
		else:
			var cd2: Dictionary = Data.CROPS[str(f.crop["id"])]
			var n := int(cd2["yield"]) + s.level("gardening") / 3 + (1 if float(f.crop.get("care", 0.0)) >= 0.3 else 0)
			pantry["veg"] = int(pantry.get("veg", 0)) + n
			var cc: Dictionary = collection["crops"]
			cc[str(cd2["name"])] = int(cc.get(str(cd2["name"]), 0)) + n
			toast("🥕 %s зібрав(ла): %s ×%d. %s" % [nm, str(cd2["name"]), n, pantry_text()])
		f.crop = {}
		world.refresh_crop(f)


func fish_chance(s: Sim) -> float:
	var c := 40.0 + float(s.level("fishing")) * 5.0
	var w := weather()
	if w == 2:
		c += 8.0
	elif w == 3:
		c -= 20.0
	elif w == 4:
		c -= 10.0
	var hh := clock_min() / 60.0
	if (hh >= 5.0 and hh <= 8.0) or (hh >= 17.0 and hh <= 20.0):
		c += 10.0
	if s.has_buff("Зосереджений"):
		c += 5.0
	return clampf(c, 10.0, 92.0)


func _pick_fish(lvl: int) -> Dictionary:
	var wts := [10.0, 5.0, 2.0, 0.7]
	var pool: Array = []
	var total := 0.0
	for fd in Data.FISH2:
		if int(fd["lv"]) <= lvl and (fd["s"] as Array).has(season()):
			pool.append(fd)
			total += float(wts[int(fd["r"])])
	if pool.is_empty():
		return Data.FISH2[0]
	var roll := randf() * total
	for fd in pool:
		roll -= float(wts[int(fd["r"])])
		if roll <= 0.0:
			return fd
	return pool[0]


func use_fish(n: int) -> void:
	var have := int(pantry.get("fish", 0))
	if have <= 0:
		return
	var val := float(pantry.get("fish_val", 0.0))
	pantry["fish_val"] = val * float(maxi(0, have - n)) / float(have)
	pantry["fish"] = maxi(0, have - n)


func sell_goods(kind: String) -> void:
	var gain := 0
	if kind == "fish":
		gain = int(round(float(pantry.get("fish_val", 0.0))))
		pantry["fish"] = 0
		pantry["fish_val"] = 0.0
	elif kind == "orange":
		gain = int(pantry.get("orange", 0)) * Data.ORANGE_PRICE
		pantry["orange"] = 0
	else:
		gain = int(pantry.get("veg", 0)) * Data.VEG_PRICE
		pantry["veg"] = 0
	if gain <= 0:
		return
	money += gain
	toast("💰 Продано на ринку: +§%d" % gain)
	if sfx != null:
		sfx.play("cash")


func collection_text() -> String:
	return "Альбом: риб %d/%d, культур %d/%d" % [(collection["fish"] as Dictionary).size(), Data.FISH2.size(), (collection["crops"] as Dictionary).size(), Data.CROPS.size()]


func _hobby_done(s: Sim, id: String) -> void:
	var nm := str(s.info["name"])
	if id == "fish":
		var lvl := s.level("fishing")
		if randf() * 100.0 < fish_chance(s):
			var fd := _pick_fish(lvl)
			var fc: Dictionary = collection["fish"]
			var first := not fc.has(str(fd["n"]))
			fc[str(fd["n"])] = int(fc.get(str(fd["n"]), 0)) + 1
			if str(fd["n"]) == "Золота рибка":
				money += int(fd["v"])
				toast("🐟 %s упіймав(ла) золоту рибку і продав(ла) за §%d!" % [nm, int(fd["v"])])
			else:
				pantry["fish"] = int(pantry.get("fish", 0)) + 1
				pantry["fish_val"] = float(pantry.get("fish_val", 0.0)) + float(fd["v"])
				toast("🐟 %s упіймав(ла): %s (%s)%s. %s" % [nm, str(fd["n"]), str(Data.RARITY[int(fd["r"])]), " — нова в альбомі!" if first else "", pantry_text()])
			if first:
				s.add_buff("Рибальський успіх", 5.0, 240.0)
		else:
			toast("🎣 %s: сьогодні не клює" % nm)
	elif id == "paint":
		var lv := s.level("painting")
		if lv >= 1:
			var pr := 12 + lv * 16 + randi() % 15
			money += pr
			toast("🎨 %s продав(ла) картину за §%d" % [nm, pr])
	elif id in ["piano", "guitar", "keys", "drums"]:
		if s.level("music") >= 3:
			s.add_buff("Натхненний музикою", 4.0, 240.0)
	elif id == "cook_recipe":
		var r: Dictionary = recipe_by_id(str(s.info.get("order", "")))
		s.info.erase("order")
		if r.is_empty() or not recipe_has(r):
			r = best_recipe(s)
		if r.is_empty():
			return
		pantry["veg"] = int(pantry.get("veg", 0)) - int(r["veg"])
		pantry["orange"] = int(pantry.get("orange", 0)) - int(r.get("orange", 0))
		use_fish(int(r["fish"]))
		if randf() <= recipe_chance(s, r):
			s.info["dish"] = str(r["model"])
			s.add_need("hunger", float(r["hunger"]))
			s.add_need("fun", float(r["fun"]))
			if str(r["buff"]) != "":
				s.add_buff(str(r["buff"]), float(r["bv"]), 360.0)
			toast("🍽️ %s приготував(ла): %s. %s" % [nm, str(r["name"]), pantry_text()])
		else:
			s.info["dish"] = "burnt_" + str(r["model"])
			s.add_need("hunger", float(r["hunger"]) * 0.3)
			s.add_need("fun", -4.0)
			s.add_buff("Підгорів обід", -6.0, 180.0)
			toast("🔥 %s не впорався(лась): %s підгоріло! Потрібен вищий рівень готування" % [nm, str(r["name"])])


func greet_neighbor(nm: String) -> void:
	var s: Sim = sims[sel]
	var r: Dictionary = get_rel(s, nm)
	var first: bool = not bool(r["known"])
	r["known"] = true
	if int(greet_day.get(nm + str(s.info["name"]), -1)) != day():
		greet_day[nm + str(s.info["name"])] = day()
		r["fr"] = mini(100, int(r["fr"]) + (6 if first else 3))
		s.add_need("social", 10.0)
		s.add_xp("charisma", 4.0)
	toast("👋 %s вітається з %s (дружба %d)" % [str(s.info["name"]), nm, int(r["fr"])])


func queue_invite(nm: String) -> void:
	if Town.is_home(Town.lot(cur_lot)):
		invite_neighbor(nm, false)
		toast("📨 %s вже йде до вас у гості" % nm)
		return
	if not pending_invites.has(nm):
		pending_invites.append(nm)
	toast("📨 %s прийде в гості, коли ви будете вдома" % nm)


var event_invites: Array = []


func today_event() -> Dictionary:
	for e in Data.EVENTS:
		if str(e["lot"]) != "" and _event_active(e, false):
			return e
	return {}


func queue_event_invite(nm: String) -> void:
	var e := today_event()
	if e.is_empty():
		toast("Сьогодні немає свят, на які можна покликати")
		return
	if not event_invites.has(nm):
		event_invites.append(nm)
	toast("📨 %s обіцяє прийти на «%s»" % [nm, str(e["name"])])


func _flush_invites() -> void:
	if pending_invites.is_empty() or not Town.is_home(Town.lot(cur_lot)):
		return
	var list := pending_invites.duplicate()
	pending_invites.clear()
	for nm in list:
		invite_neighbor(str(nm), false)


func _event_bonus(lot_id: String) -> void:
	var e := current_event()
	if e.is_empty() or str(e["lot"]) != lot_id:
		return
	for s in sims:
		s.add_buff(str(e["buff"]), float(e["bv"]), 360.0)
		if e.has("fun"):
			s.add_need("fun", float(e["fun"]))
		if e.has("social"):
			s.add_need("social", float(e["social"]))
	for nm in event_invites:
		var ri: Dictionary = get_rel(sims[sel], str(nm))
		ri["known"] = true
		ri["fr"] = mini(100, int(ri["fr"]) + 8)
		ri["ro"] = mini(100, int(ri["ro"]) + 2)
		toast("🎉 %s приєднався(лась) до вас" % str(nm))
	event_invites.clear()
	if str(e["id"]) == "concert":
		for nb in Data.NEIGHBORS:
			var r: Dictionary = get_rel(sims[sel], str(nb["name"]))
			r["known"] = true
			r["fr"] = mini(100, int(r["fr"]) + 3)
	toast("%s %s: чудова атмосфера!" % [str(e["emoji"]), str(e["name"])])


func day() -> int:
	return int(minutes / 1440.0) + 1


func weekday() -> int:
	return (day() - 1) % 7


func clock_min() -> float:
	return fmod(minutes, 1440.0)


func speed_factor() -> float:
	if map_mode:
		return 0.0
	return [0.0, 1.0, 2.0, 3.0][clampi(speed_idx, 0, 3)]


func dm_of(dt: float) -> float:
	return dt * speed_factor() * (settings.time_speed if settings != null else 1.0)


func autonomy_on() -> bool:
	return not map_mode and settings != null and settings.autonomy


func world_item_h(id: String) -> float:
	return float(Catalog.info(id)["h"])


func entrance_tile() -> Vector2i:
	return Vector2i(world.GW / 2, world.GH - 1)


func toast(t: String) -> void:
	if hud != null:
		hud.toast(t)


func sfx_ding() -> void:
	if sfx != null:
		sfx.play("done")


func cur_sim() -> Sim:
	if sims.is_empty():
		return null
	return sims[clampi(sel, 0, sims.size() - 1)]


func select_sim(i: int) -> void:
	if sims.is_empty():
		return
	i = clampi(i, 0, sims.size() - 1)
	if (sims[i] as Sim).is_ghost():
		toast("Привид не слухається команд")
		return
	if (sims[i] as Sim).stage() == "baby":
		toast("Немовля ще не може діяти самостійно. Торкніться його, щоб доглянути")
		return
	sel = i
	for j in sims.size():
		(sims[j] as Sim).set_selected(j == sel)
	var s: Sim = cur_sim()
	if s != null and not s.away:
		if s.lv != world.cur_lv:
			set_view_level(s.lv)
		focus_goal = Vector3(s.position.x, float(world.cur_lv) * World.LEVEL_H, s.position.z)
	hud.refresh()


func set_view_level(i: int) -> void:
	if placing != "":
		cancel_place()
	world.set_view(i)
	focus.y = float(world.cur_lv) * World.LEVEL_H
	sel_furn = null
	_update_cam()
	update_grid()
	hud.on_level()


func toggle_level() -> void:
	set_view_level((world.cur_lv + 1) % World.MAX_LEVELS)


func toggle_roof() -> void:
	world.roof_style = (world.roof_style + 1) % World.ROOF_NAMES.size()
	world._update_roof()
	hud.on_level()


func on_sim_level_changed(s: Sim) -> void:
	if s == cur_sim() and s.lv != world.cur_lv:
		set_view_level(s.lv)


func _process(dt: float) -> void:
	if not started:
		return
	if map_mode and town3d != null and town3d.is_walking():
		focus_goal = town3d.token.position
	_cam_step(dt)
	var dm := dm_of(dt)
	minutes += dm
	if dm > 0.0:
		for s in sims.duplicate():
			s.decay(dm)
			_check_death(s, dm)
			if s.stage() != "adult":
				s.age_min += dm
				_check_growth(s)
			if s.preg_min > 0.0:
				s.preg_min -= dm
				if s.preg_min <= 0.0:
					_birth(s)
			if s.career.has("hshift"):
				_hosp_tick(s, dm)
			if s.career.has("shift"):
				s.career["shift"]["left"] = float(s.career["shift"]["left"]) - dm
				if float(s.career["shift"]["left"]) <= 0.0:
					_end_home_shift(s)
			if s.away:
				s.away_left -= dm
				if s.away_left <= 0.0:
					if s.away_kind == "visit":
						_finish_visit(s)
					elif s.away_kind == "school":
						_finish_school(s)
					else:
						_finish_shift(s)
		_tick_hour(dm)
	if day() != last_day:
		last_day = day()
		_gen_tasks_all()
		toast("Новий день: %s, день %d" % [Data.DAYS[weekday()], day()])
		_bills_daily()
		if money < 0:
			for s in sims:
				s.add_buff("Борги", -10.0, 1440.0)
	world_t -= dt
	if world_t <= 0.0:
		world_t = 0.3
		_update_sky()
	hud_t -= dt
	if hud_t <= 0.0:
		hud_t = 0.25
		hud.refresh()
		if settings != null and settings.show_fps:
			hud.set_fps(int(Engine.get_frames_per_second()))
	save_t += dt
	if save_t > 45.0:
		save_t = 0.0
		save_game()
	if placing != "":
		_update_ghost()
	elif drag_active:
		_update_preview()


var _hour_acc := 0.0


func _tick_hour(dm: float) -> void:
	_hour_acc += dm
	if _hour_acc < 60.0:
		return
	_hour_acc -= 60.0
	_check_aspiration()
	_tick_crops()
	_tick_trees()
	var hh := int(clock_min() / 60.0)
	if hh == 8:
		for e in Data.EVENTS:
			if _event_active(e, false):
				toast("%s %s" % [str(e["emoji"]), str(e["ann"])])
				if str(e["id"]) == "newyear":
					for s0 in sims:
						s0.add_buff(str(e["buff"]), float(e["bv"]), 600.0)
					money += int(e["gift"])
	if town3d != null:
		town3d.set_event(str(current_event().get("id", "")))
	for s in sims:
		_wish_event(s, "tick", "")
		_emotion_roll(s)
		_work_schedule(s, hh)
		if s.stage() == "baby" and not s.away:
			if float(s.needs["hunger"]) < 25.0 or float(s.needs["hygiene"]) < 20.0 or float(s.needs["fun"]) < 15.0:
				toast("👶 %s плаче! Погодуйте або доглядіть" % str(s.info["name"]))
				for o in sims:
					if o != s and o.stage() != "baby":
						o.add_buff("Плач немовляти", -4.0, 90.0)
		elif (s.stage() == "child" or s.stage() == "teen") and hh == 8 and weekday() < 5 and not s.away and int(s.info.get("school_day", -1)) != day():
			go_school(s)
		if not s.away:
			world.push_level(s.lv)
			var inside: bool = world.is_indoor(s.tile)
			world.pop_level()
			_weather_buffs(s, inside)
	# випадкові візити сусідів
	var h := int(clock_min() / 60.0)
	if h >= 10 and h <= 20 and visitors.is_empty() and not world.public_lot and randf() < 0.12:
		var nb: Dictionary = Data.NEIGHBORS[randi() % Data.NEIGHBORS.size()]
		invite_neighbor(str(nb["name"]), true)


const SEASON_NAMES := ["Весна", "Літо", "Осінь", "Зима"]
const SEASON_ICONS := ["🌱", "☀️", "🍂", "❄️"]
const WEATHER_NAMES := ["Ясно", "Хмарно", "Дощ", "Гроза", "Сніг"]
const SEASON_GROUND := [[Color("6f9a5a"), Color("7fae66")], [Color("5f9a48"), Color("6fbf55")], [Color("a08a50"), Color("b8a560")], [Color("dfe8ec"), Color("eef3f6")]]


## Пора року: 7 днів на сезон, рік = 28 днів.
func season() -> int:
	return ((day() - 1) / 7) % 4


func season_name() -> String:
	return SEASON_NAMES[season()]


## Погода дня: 0 ясно, 1 хмарно, 2 дощ, 3 гроза, 4 сніг (залежить від пори року).
func weather_for(d: int) -> int:
	var h := (d * 7919 + 13) % 20
	match ((d - 1) / 7) % 4:
		0:
			return 0 if h < 9 else (1 if h < 13 else (2 if h < 19 else 3))
		1:
			return 0 if h < 12 else (1 if h < 15 else (2 if h < 18 else 3))
		2:
			return 0 if h < 6 else (1 if h < 12 else (2 if h < 19 else 3))
	return 0 if h < 7 else (1 if h < 12 else 4)


func weather() -> int:
	return weather_for(day())


func is_raining() -> bool:
	var cm := clock_min()
	var w := weather()
	if w == 2:
		return cm >= 600.0 and cm <= 1200.0 and (settings == null or settings.rain_on)
	if w == 3:
		return cm >= 540.0 and cm <= 1260.0 and (settings == null or settings.rain_on)
	return false


func is_snowing() -> bool:
	var cm := clock_min()
	return weather() == 4 and cm >= 480.0 and cm <= 1320.0 and (settings == null or settings.rain_on)


func is_storm() -> bool:
	return weather() == 3 and is_raining()


## Температура повітря, °C: сезон + добовий хід + погода.
func temperature() -> float:
	var base: float = [11.0, 24.0, 8.0, -5.0][season()]
	var d := day()
	var daily := float((d * 31 + 7) % 9) - 4.0
	var hh := clock_min() / 60.0
	var diurnal := sin((hh - 9.0) / 24.0 * TAU) * 4.0
	var wt: float = [1.5, 0.0, -2.0, -3.0, -1.5][weather()]
	return base + daily + diurnal + wt


func temp_text() -> String:
	return "%d°" % int(round(temperature()))


func weather_name() -> String:
	if is_raining():
		return "Гроза" if weather() == 3 else "Дощ"
	if is_snowing():
		return "Сніг"
	var w := weather()
	return "Хмарно" if w >= 2 else WEATHER_NAMES[w]


## Вплив погоди й температури на персонажа (щогодини). inside — чи він у приміщенні.
func _weather_buffs(s: Sim, inside: bool) -> void:
	if s.mood() < 28.0:
		s.add_buff("Сумний", -3.0, 180.0)
	var t := temperature()
	if inside:
		if is_raining() or is_snowing():
			s.add_buff("Затишно вдома в негоду", 3.0, 90.0)
		return
	var nature: bool = s.has_trait("outdoorsy")
	if is_storm() and not s.has_trait("brave"):
		s.add_buff("Гроза лякає", -6.0, 90.0)
	elif is_raining():
		if nature:
			s.add_buff("Любить дощ", 4.0, 90.0)
		else:
			s.add_buff("Промок під дощем", -6.0, 120.0)
	elif is_snowing():
		if nature or s.has_trait("cheerful"):
			s.add_buff("Радість від снігу", 5.0, 90.0)
		elif t < 0.0:
			s.add_buff("Замело", -3.0, 90.0)
	if t <= -6.0:
		s.add_buff("Мороз", -9.0 if not nature else -5.0, 120.0)
	elif t <= 3.0:
		s.add_buff("Холодно", -5.0 if not nature else -2.0, 120.0)
	elif t >= 30.0:
		s.add_buff("Спека", -6.0 if not nature else -3.0, 120.0)
	elif t >= 16.0 and t < 29.0 and weather() <= 1:
		s.add_buff("Свіже повітря", 5.0 if nature else 3.0, 120.0)


func _setup_rain() -> void:
	rain = CPUParticles3D.new()
	rain.amount = 220
	rain.lifetime = 0.9
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(16, 0.5, 16)
	rain.direction = Vector3(0.15, -1, 0)
	rain.spread = 2.0
	rain.initial_velocity_min = 16.0
	rain.initial_velocity_max = 20.0
	rain.gravity = Vector3.ZERO
	var bm := BoxMesh.new()
	bm.size = Vector3(0.02, 0.5, 0.02)
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(0.7, 0.8, 1.0, 0.6)
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.material = rm
	rain.mesh = bm
	rain.emitting = false
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain)
	snow = CPUParticles3D.new()
	snow.amount = 320
	snow.lifetime = 5.0
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(16, 0.5, 16)
	snow.direction = Vector3(0.2, -1, 0.1)
	snow.spread = 12.0
	snow.initial_velocity_min = 1.6
	snow.initial_velocity_max = 2.6
	snow.gravity = Vector3.ZERO
	var sm := SphereMesh.new()
	sm.radius = 0.04
	sm.height = 0.08
	sm.radial_segments = 4
	sm.rings = 2
	var snm := StandardMaterial3D.new()
	snm.albedo_color = Color(1, 1, 1, 0.9)
	snm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.material = snm
	snow.mesh = sm
	snow.emitting = false
	snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(snow)


func _update_sky() -> void:
	if rain == null:
		_setup_rain()
	var wk := 0.0
	if weather() >= 1:
		wk = 0.35
	if is_raining():
		wk = 0.95 if is_storm() else 0.7
	if is_snowing():
		wk = 0.5
	rain_k = lerpf(rain_k, wk, 0.2)
	var fx_on: bool = settings == null or settings.quality > 0
	rain.emitting = is_raining() and fx_on
	rain.amount = 420 if is_storm() else 220
	rain.position = focus + Vector3(0, 11, 0)
	snow.emitting = is_snowing() and fx_on
	snow.position = focus + Vector3(0, 9, 0)
	var sg: Array = SEASON_GROUND[season()]
	if sky_season != season() * 2 + (1 if is_snowing() else 0):
		sky_season = season() * 2 + (1 if is_snowing() else 0)
		var sc0: Color = sg[0]
		var sc1: Color = sg[1]
		if is_snowing() and season() != 3:
			sc0 = sc0.lerp(Color("dfe8ec"), 0.6)
			sc1 = sc1.lerp(Color("eef3f6"), 0.6)
		world.set_season_tint(sc0, sc1)
	world.power_on = not (power_off and not world.public_lot)
	var skey := int(clock_min() / 12.0) * 100 + int(rain_k * 20.0) + (7 if power_off else 0) * 1000000
	if skey == sky_key:
		return
	sky_key = skey
	var t := clock_min() / 1440.0
	var ang := t * TAU - PI / 2.0
	var h := sin(ang)
	var daylight := clampf(h * 3.0 + 0.5, 0.0, 1.0)
	sun.rotation_degrees = Vector3(-rad_to_deg(ang) - 0.0, -35.0, 0.0)
	sun.light_energy = clampf(h * 1.6, 0.0, 1.1) * (1.0 - rain_k * 0.6)
	var dusk := clampf(1.0 - absf(h) * 4.0, 0.0, 1.0)
	var hor := Color("2a2540").lerp(Color("a9c8e8"), daylight).lerp(Color("f0a060"), dusk * 0.7 * (1.0 - rain_k)).lerp(Color("8a929c"), rain_k * daylight)
	sky_mat.sky_top_color = Color("1f2a52").lerp(Color("4a7fc0"), daylight).lerp(Color("6f7a88"), rain_k * daylight)
	sky_mat.sky_horizon_color = hor
	sky_mat.ground_horizon_color = hor
	sky_mat.ground_bottom_color = Color("10131c").lerp(Color("4a5560"), daylight)
	env.ambient_light_color = Color("46507a").lerp(Color("eef2fa"), daylight)
	world.set_night(1.0 - daylight)


# ============================================================ ПЕРСОНАЖІ

func _add_household_sim(info: Dictionary, t: Vector2i) -> Node3D:
	var s := Sim.new()
	world.unit_root(0).add_child(s)
	s.ctx = self
	s.setup(info, false)
	s.apply_stage()
	s.apply_ghost()
	world.push_level(0)
	var ft := world.nearest_free(t)
	world.pop_level()
	s.place_at(ft)
	sims.append(s)
	return s


func request_new_sim() -> void:
	if sims.size() >= 4:
		toast("На ділянці максимум 4 персонажі")
		return
	save_game()
	emit_signal("new_sim_requested")


func add_sim_from_cas(info: Dictionary) -> void:
	if sims.size() >= 4:
		return
	var s := _add_household_sim(info, Vector2i(world.GW / 2, world.GH - 3))
	s.cancel_all()
	_gen_tasks(s)
	select_sim(sims.size() - 1)
	toast("%s приєднується до родини" % str(info["name"]))


func _build_starter() -> void:
	Lots.house_cozy(world, 0, 0)


# ============================================================ МІСТО, ДІЛЯНКИ

func _spawn_tile(l: Dictionary) -> Vector2i:
	if l.has("spawn"):
		var sp: Array = l["spawn"]
		return Vector2i(int(sp[0]), int(sp[1]))
	return Vector2i(world.GW / 2, world.GH - 3)


func _enter_lot(id: String) -> void:
	var l := Town.lot(id)
	cur_lot = id
	if world.cur_lv != 0:
		world.set_view(0)
	world.clear_all()
	world.set_lot(int(l["w"]), int(l["h"]), str(l["kind"]))
	if Town.is_home(l):
		if lots_saved.has(id):
			world.from_dict(lots_saved[id])
		elif l.has("built"):
			Lots.build(world, l)
	else:
		Lots.build(world, l)
	undo_stack.clear()
	if grid_mi != null:
		grid_mi.queue_free()
		grid_mi = null
	_lot_cam_bounds()
	focus = Vector3(float(world.GW) / 2.0, 0, float(world.GH) / 2.0)
	cam_dist = clampf(maxf(float(world.GW), float(world.GH)) * 0.7, 16.0, 40.0)
	if rig != null:
		_update_cam()
		_cam_snap()


func _lot_cam_bounds() -> void:
	cam_min = Vector2(-6.0, -6.0)
	cam_max = Vector2(float(world.GW) + 6.0, float(world.GH) + 8.0)
	dist_cap = 48.0


func lot_kind() -> String:
	return str(Town.lot(cur_lot)["kind"])


func go_to_lot(id: String) -> bool:
	if id == cur_lot:
		toast("Ви вже тут")
		return false
	for s in sims:
		if s.away:
			toast("Дочекайтесь, поки %s повернеться" % str(s.info["name"]))
			return false
	var l := Town.lot(id)
	if Town.is_home(l) and not owned.has(id):
		var pr := int(l["price"])
		if money < pr:
			toast("Не вистачає коштів (§%d)" % pr)
			return false
		money -= pr
		owned.append(id)
		toast("Куплено ділянку «%s» за §%d" % [str(l["name"]), pr])
	if placing != "":
		cancel_place()
	for hs in sims:
		if hs.career.has("hshift") and id != HOSP_ID:
			_end_hospital_shift(hs, true)
	if Town.is_home(Town.lot(cur_lot)):
		lots_saved[cur_lot] = world.to_dict()
	for v in visitors:
		if is_instance_valid(v):
			v.queue_free()
	visitors.clear()
	for s in sims:
		s.cancel_all()
	_enter_lot(id)
	var base := _spawn_tile(l)
	var k := 0
	for s in sims:
		if s.lv != 0:
			s.set_level(0)
		world.push_level(0)
		var ft := world.nearest_free(base + Vector2i(k, 0))
		world.pop_level()
		s.place_at(ft)
		k += 1
	mode = "live"
	update_grid()
	sel_furn = null
	world.show_sel(null)
	if hud != null:
		hud.on_mode("live")
		hud.on_lot_changed()
	toast("Ви на ділянці «%s»" % str(l["name"]))
	_event_bonus(id)
	_flush_invites()
	save_game()
	return true


# ============================================================ КАРТА МІСТА

func open_map() -> void:
	if map_mode:
		return
	for s in sims:
		if s.away:
			toast("Дочекайтесь, поки %s повернеться" % str(s.info["name"]))
			return
	if placing != "":
		cancel_place()
	if mode != "live":
		set_mode("live")
	hud.close_menus()
	hud._close_modal()
	for s in sims:
		s.cancel_all()
	saved_cam = {"focus": focus, "dist": tz_dist, "yaw": tz_yaw, "pitch": tz_pitch}
	map_mode = true
	world.visible = false
	world.process_mode = Node.PROCESS_MODE_DISABLED
	hud.visible = false
	hud.process_mode = Node.PROCESS_MODE_DISABLED
	sun.shadow_enabled = false
	if town3d == null:
		town3d = Town3D.new()
		add_child(town3d)
		town3d.build()
		town3d.arrived.connect(_map_arrived)
	town3d.visible = true
	town3d.place_token(cur_lot)
	cam_min = Vector2(-12.0, -40.0)
	cam_max = Vector2(222.0, 40.0)
	dist_cap = 70.0
	focus = town3d.token.position
	focus_goal = null
	pan_vel = Vector3.ZERO
	tz_dist = 46.0
	tz_pitch = 52.0
	tz_yaw = 0.0
	cam_yaw = 0.0
	cam_dist = 46.0
	cam_pitch = 52.0
	_update_cam()
	_cam_snap()
	town_ui = TownUi.new()
	town_ui.game = self
	add_child(town_ui)
	town_ui.z_index = 10
	town3d.refresh(owned, cur_lot, money)
	town3d.set_event(str(current_event().get("id", "")))


func close_map() -> void:
	if not map_mode:
		return
	map_mode = false
	if town_ui != null:
		town_ui.queue_free()
		town_ui = null
	if town3d != null:
		town3d.visible = false
		town3d.select_lot("")
	world.visible = true
	world.process_mode = Node.PROCESS_MODE_INHERIT
	hud.visible = true
	hud.process_mode = Node.PROCESS_MODE_INHERIT
	sun.shadow_enabled = settings.shadows > 0 if settings != null else true
	_lot_cam_bounds()
	focus = Vector3(float(world.GW) / 2.0, 0, float(world.GH) / 2.0)
	focus_goal = null
	tz_dist = clampf(maxf(float(world.GW), float(world.GH)) * 0.7, 16.0, 40.0)
	tz_yaw = 0.6
	tz_pitch = 55.0
	cam_yaw = 0.6
	cam_pitch = 55.0
	cam_dist = tz_dist
	_update_cam()
	_cam_snap()
	hud.on_lot_changed()
	hud.refresh()
	_flush_invites()


func _map_tap(p: Vector2) -> void:
	var o := cam.project_ray_origin(p)
	var d := cam.project_ray_normal(p)
	var g: Variant = Plane(Vector3.UP, 0.0).intersects_ray(o, d)
	if g == null or town3d == null:
		return
	var v := g as Vector3
	var nn: String = town3d.npc_at(v)
	if nn != "":
		town_ui.show_npc(nn)
		return
	var id: String = town3d.lot_at(v)
	if id != "":
		town_ui.select(id)
		return
	town_ui.select("")
	town3d.walk_to(v)


func map_walk_to(id: String) -> void:
	town3d.walk_to_lot(id)


func _map_arrived(id: String) -> void:
	if id == cur_lot:
		close_map()
		return
	var l := Town.lot(id)
	await Loading.run(self, "Завантаження: %s" % str(l["name"]), func() -> void:
		if go_to_lot(id):
			close_map()
		elif town_ui != null:
			town_ui.select(id))


func open_map_loading() -> void:
	if map_mode:
		return
	await Loading.run(self, "Завантаження міста…", open_map)


func charge_act(_s: Node3D, id: String) -> bool:
	var tbl: Dictionary = Town.PRICES.get(lot_kind(), {})
	var p := int(tbl.get(id, 0))
	if p <= 0:
		return true
	if money < p:
		toast("Не вистачає §%d" % p)
		return false
	money -= p
	toast("-§%d" % p)
	return true


# ============================================================ ВВЕДЕННЯ

func _unhandled_input(ev: InputEvent) -> void:
	if not started:
		return
	if ev is InputEventScreenTouch:
		var te := ev as InputEventScreenTouch
		if te.pressed:
			touches[te.index] = te.position
			if touches.size() == 2:
				_pinch_begin()
		else:
			touches.erase(te.index)
			if touches.size() < 2:
				pinch0 = 0.0
	elif ev is InputEventScreenDrag:
		var de := ev as InputEventScreenDrag
		touches[de.index] = de.position
		if touches.size() == 2:
			_pinch_update()
	elif ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			tz_dist = clampf(tz_dist * 0.88, 5.0, dist_cap + 7.0)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			tz_dist = clampf(tz_dist * 1.14, 5.0, dist_cap + 7.0)
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			rmb = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			mmb = mb.pressed
			if mb.pressed:
				grab_pt = ground_at(mb.position)
				pan_vel = Vector3.ZERO
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				mdown = true
				mpos = mb.position
				mstart = mb.position
				mt0 = Time.get_ticks_msec()
				moved = false
				multi = touches.size() >= 2
				_press(mb.position)
			else:
				if mdown:
					mdown = false
					_release(mb.position)
	elif ev is InputEventKey:
		var ke := ev as InputEventKey
		if ke.pressed and not ke.echo:
			match ke.keycode:
				KEY_R:
					rotate_place()
				KEY_ESCAPE:
					if placing != "":
						cancel_place()
					else:
						hud.close_menus()
				KEY_DELETE:
					if sel_furn != null and mode != "live":
						sell_furn(sel_furn)
				KEY_Z:
					if ke.ctrl_pressed or ke.meta_pressed:
						undo()
	elif ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		if rmb:
			tz_yaw -= mm.relative.x * 0.006 * settings.rot_speed
			tz_pitch = clampf(tz_pitch + mm.relative.y * 0.2, 22.0, 85.0)
			return
		if mmb:
			_pan_ground(mm.position)
			return
		if mdown:
			if touches.size() >= 2:
				multi = true
				moved = true
				return
			if mm.position.distance_to(mstart) > 14.0:
				moved = true
			_drag(mm.position, mm.relative)
			mpos = mm.position


func _pinch_begin() -> void:
	var ks := touches.keys()
	var a: Vector2 = touches[ks[0]]
	var b: Vector2 = touches[ks[1]]
	pinch0 = a.distance_to(b)
	pinch_dist0 = tz_dist
	pinch_ang0 = (b - a).angle()
	pinch_yaw0 = tz_yaw
	pinch_pitch0 = tz_pitch
	pinch_mid0 = (a + b) / 2.0
	grab_pt = ground_at(pinch_mid0)
	pan_vel = Vector3.ZERO
	multi = true
	moved = true


func _pinch_update() -> void:
	if pinch0 <= 1.0:
		return
	var ks := touches.keys()
	var a: Vector2 = touches[ks[0]]
	var b: Vector2 = touches[ks[1]]
	var d := a.distance_to(b)
	tz_dist = clampf(pinch_dist0 * pinch0 / maxf(d, 8.0), 5.0, dist_cap + 7.0)
	tz_yaw = pinch_yaw0 - angle_difference(pinch_ang0, (b - a).angle()) * settings.rot_speed
	_pan_ground((a + b) / 2.0)


func ground_at(p: Vector2) -> Variant:
	var o := cam.project_ray_origin(p)
	var d := cam.project_ray_normal(p)
	return Plane(Vector3.UP, float(world.cur_lv) * World.LEVEL_H).intersects_ray(o, d)


func tile_at(p: Vector2) -> Vector2i:
	var g: Variant = ground_at(p)
	if g == null:
		return Vector2i(-1, -1)
	var v := g as Vector3
	return Vector2i(floori(v.x), floori(v.z))


## Перетягування світу: точка під пальцем залишається під пальцем (як у Sims).
func _pan_ground(p: Vector2) -> void:
	if grab_pt == null:
		grab_pt = ground_at(p)
		return
	var g1: Variant = ground_at(p)
	if g1 == null:
		return
	var dlt: Vector3 = (grab_pt as Vector3) - (g1 as Vector3)
	dlt.y = 0.0
	focus += dlt
	focus_goal = null
	var now := Time.get_ticks_msec()
	var dts := maxf(float(now - pan_last_t) / 1000.0, 0.008)
	pan_last_t = now
	pan_vel = pan_vel.lerp(dlt / dts, 0.4)
	_update_cam()


func _cam_snap() -> void:
	tz_dist = cam_dist
	tz_yaw = cam_yaw
	tz_pitch = cam_pitch
	focus_goal = null
	pan_vel = Vector3.ZERO


func _cam_step(dt: float) -> void:
	var k := 1.0 - exp(-14.0 * dt)
	var right := Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
	var fwd := Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
	var kv := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		kv.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		kv.y -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		kv.x += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		kv.x -= 1.0
	if kv != Vector2.ZERO:
		focus += (right * kv.x + fwd * kv.y) * cam_dist * 0.9 * dt
		focus_goal = null
	if Input.is_key_pressed(KEY_Q):
		tz_yaw += 1.8 * dt
	if Input.is_key_pressed(KEY_E):
		tz_yaw -= 1.8 * dt
	if not mdown and not mmb and pan_vel.length() > 0.05:
		if pan_vel.length() > 35.0:
			pan_vel = pan_vel.normalized() * 35.0
		focus += pan_vel * dt
		pan_vel *= exp(-5.0 * dt)
	elif pan_vel.length() <= 0.05:
		pan_vel = Vector3.ZERO
	if focus_goal != null:
		focus = focus.lerp(focus_goal as Vector3, k)
		if focus.distance_to(focus_goal as Vector3) < 0.05:
			focus_goal = null
	cam_dist = lerpf(cam_dist, tz_dist, k)
	cam_yaw = lerp_angle(cam_yaw, tz_yaw, k)
	cam_pitch = lerpf(cam_pitch, tz_pitch, k)
	_update_cam()


func _press(p: Vector2) -> void:
	if multi:
		return
	grab_pt = ground_at(p)
	pan_vel = Vector3.ZERO
	pan_last_t = Time.get_ticks_msec()
	if placing != "":
		_ghost_to(p)
		return
	if mode == "build":
		_build_press(p)


func _drag(p: Vector2, rel: Vector2) -> void:
	if multi:
		return
	if placing != "":
		_ghost_to(p)
		return
	if mode == "build" and drag_active:
		_build_drag(p)
		return
	_pan_ground(p)


func _release(p: Vector2) -> void:
	if multi:
		if touches.is_empty():
			multi = false
		return
	if Time.get_ticks_msec() - pan_last_t > 90:
		pan_vel = Vector3.ZERO
	var is_tap := not moved and Time.get_ticks_msec() - mt0 < 600
	if placing != "":
		return
	if mode == "build":
		_build_release(p, is_tap)
		return
	if is_tap:
		_tap(p)


func _tap(p: Vector2) -> void:
	if map_mode:
		_map_tap(p)
		return
	# персонажі
	var best: Node3D = null
	var bd := 70.0
	var all: Array = sims.duplicate()
	all.append_array(visitors)
	for s in all:
		if (s as Node3D).is_visible_in_tree() and not (s as Sim).away:
			var sp := cam.unproject_position((s as Node3D).global_position + Vector3(0, 0.9, 0))
			var dd := sp.distance_to(p)
			if dd < bd:
				bd = dd
				best = s
	if best != null:
		hud.close_menus()
		if sims.has(best):
			if best == cur_sim():
				hud.show_self_menu()
			else:
				select_sim(sims.find(best))
		else:
			hud.show_social_menu(best)
		return
	var o := cam.project_ray_origin(p)
	var d := cam.project_ray_normal(p)
	var f: Furn = world.pick_furn(o, d)
	if f != null:
		sel_furn = f
		world.show_sel(f)
		if mode == "buy":
			hud.show_furn_panel(f)
		else:
			hud.show_action_menu(f)
		return
	sel_furn = null
	world.show_sel(null)
	hud.close_menus()
	var t := tile_at(p)
	var s: Sim = cur_sim()
	if s != null and t.x >= 0 and mode == "live" and not s.away:
		if t.x < world.GW and t.y < world.GH and world.tile_free(t):
			s.cancel_all()
			s.enqueue({"kind": "go", "tile": t})
			hud.mark_target(t)


# ============================================================ БУДІВНИЦТВО

const COST_WALL := 20
const COST_DOOR := 60
const COST_COLUMN := 40
var door_style := 1
var window_style := 1
const COST_WINDOW := 80
const COST_ARCH := 40
const COST_PAINT := 5
const COST_ROOF := 15


func set_mode(m: String) -> void:
	if world.public_lot and (m == "build" or m == "buy"):
		toast("На громадній ділянці будувати не можна")
		m = "live"
	if placing != "":
		cancel_place()
	mode = m
	update_grid()
	sel_furn = null
	world.show_sel(null)
	drag_active = false
	prev_mi.visible = false
	hud.on_mode(m)


func set_tool(t: String) -> void:
	tool = t
	drag_active = false
	prev_mi.visible = false
	hud.on_tool()


func spend(n: int) -> bool:
	if money < n:
		toast("Не вистачає грошей (§%d)" % n)
		if sfx != null:
			sfx.play("error")
		return false
	money -= n
	return true


func _edge_at(p: Vector2) -> Vector3i:
	var g: Variant = ground_at(p)
	if g == null:
		return Vector3i(-1, -1, -1)
	var v := g as Vector3
	var rz := roundf(v.z)
	var rx := roundf(v.x)
	var dh := absf(v.z - rz)
	var dv := absf(v.x - rx)
	if dh <= dv and dh < 0.42:
		return Vector3i(floori(v.x), 0, int(rz))
	if dv < 0.42:
		return Vector3i(int(rx), 1, floori(v.z))
	return Vector3i(-1, -1, -1)


func _vert_at(p: Vector2) -> Vector2i:
	var g: Variant = ground_at(p)
	if g == null:
		return Vector2i(-1, -1)
	var v := g as Vector3
	return Vector2i(roundi(v.x), roundi(v.z))


func _pick_edge(p: Vector2) -> Vector3i:
	var o := cam.project_ray_origin(p)
	var d := cam.project_ray_normal(p)
	var k := world.pick_edge(o, d)
	if k.x >= 0:
		edge_u = world.pick_u
		return k
	var k2 := _edge_at(p)
	if k2.x >= 0 and world.edges.has(k2):
		edge_u = float(k2.x if k2.y == 0 else k2.z) + 0.5
		return k2
	return Vector3i(-1, -1, -1)


func _obj_kind_st() -> Array:
	if tool == "door":
		return ["door", door_style]
	if tool == "window":
		return ["window", window_style]
	if tool == "arch":
		return ["arch", 0]
	return ["", 0]


## Позиція об'єкта вздовж стіни: крок 0.25 м; для дверей шукаємо найближчу допустиму.
func _obj_pos(k: Vector3i, kind: String, st: int) -> float:
	var ln: int = k.z if k.y == 0 else k.x
	var base := roundf(edge_u * 4.0) / 4.0
	var best := base
	var bd := 1e9
	for i in range(-6, 7):
		var p := base + float(i) * 0.25
		if absf(p - edge_u) >= bd:
			continue
		if _obj_ok(k.y, ln, p, kind, st):
			bd = absf(p - edge_u)
			best = p
	return best


func _obj_ok(o: int, ln: int, p: float, kind: String, st: int) -> bool:
	var W := world
	if W.can_obj(o, ln, p, kind, st):
		return true
	var ov := W.obj_at(o, ln, p)
	if ov.x < 0:
		return false
	var keep: Dictionary = W.wobj[ov]
	W.wobj.erase(ov)
	var ok := W.can_obj(o, ln, p, kind, st)
	W.wobj[ov] = keep
	return ok


func _show_edge_hover() -> void:
	var k := edge_hover
	if k.x < 0:
		prev_mi.visible = false
		return
	prev_mi.visible = true
	var y0 := float(world.cur_lv) * World.LEVEL_H
	var ks := _obj_kind_st()
	var w := 1.04
	var c := float(k.x if k.y == 0 else k.z) + 0.5
	if ks[0] != "":
		var dm := world.obj_dims(str(ks[0]), int(ks[1]))
		w = float(dm["w"]) + 0.06
		c = _obj_pos(k, str(ks[0]), int(ks[1]))
	if k.y == 0:
		prev_mi.scale = Vector3(w, 50.0, 0.3)
		prev_mi.position = Vector3(c, y0 + 1.25, float(k.z))
	else:
		prev_mi.scale = Vector3(0.3, 50.0, w)
		prev_mi.position = Vector3(float(k.x), y0 + 1.25, c)


func _build_press(p: Vector2) -> void:
	if tool == "hand":
		drag_active = false
		return
	if tool in ["door", "window", "arch", "paint"]:
		edge_hover = _pick_edge(p)
		drag_active = edge_hover.x >= 0
		_show_edge_hover()
		return
	if tool == "erase":
		edge_hover = _pick_edge(p)
	if tool in ["room", "floor", "erase", "roof", "plat", "wallh"]:
		drag_a = tile_at(p)
		drag_b = drag_a
		drag_active = drag_a.x >= 0
	elif tool == "wall" or tool == "column":
		drag_vert = _vert_at(p)
		drag_b = drag_vert
		drag_active = drag_vert.x >= 0
	_update_preview()


func _build_drag(p: Vector2) -> void:
	if tool in ["door", "window", "arch", "paint"]:
		edge_hover = _pick_edge(p)
		_show_edge_hover()
		return
	if tool == "erase":
		edge_hover = Vector3i(-1, -1, -1)
	if tool == "wall" or tool == "column":
		drag_b = _vert_at(p)
	else:
		drag_b = tile_at(p)
	_update_preview()


func _update_preview() -> void:
	if not drag_active:
		prev_mi.visible = false
		return
	prev_mi.visible = true
	if tool == "wall" or tool == "column":
		var a := drag_vert
		var b := drag_b
		var dx := b.x - a.x
		var dz := b.y - a.y
		if absi(dx) >= absi(dz):
			var x0 := minf(float(a.x), float(b.x))
			prev_mi.scale = Vector3(absf(float(dx)) + 0.2, 1, 0.2)
			prev_mi.position = Vector3(x0 + absf(float(dx)) / 2.0, 0.1 + float(world.cur_lv) * World.LEVEL_H, float(a.y))
		else:
			var z0 := minf(float(a.y), float(b.y))
			prev_mi.scale = Vector3(0.2, 1, absf(float(dz)) + 0.2)
			prev_mi.position = Vector3(float(a.x), 0.1 + float(world.cur_lv) * World.LEVEL_H, z0 + absf(float(dz)) / 2.0)
	else:
		var x0 := mini(drag_a.x, drag_b.x)
		var x1 := maxi(drag_a.x, drag_b.x)
		var z0 := mini(drag_a.y, drag_b.y)
		var z1 := maxi(drag_a.y, drag_b.y)
		prev_mi.scale = Vector3(float(x1 - x0 + 1), 1, float(z1 - z0 + 1))
		prev_mi.position = Vector3(float(x0) + float(x1 - x0 + 1) / 2.0, 0.1 + float(world.cur_lv) * World.LEVEL_H, float(z0) + float(z1 - z0 + 1) / 2.0)


func _build_release(p: Vector2, is_tap: bool) -> void:
	var was := drag_active
	drag_active = false
	prev_mi.visible = false
	if tool in ["door", "window", "arch", "paint"]:
		var ek := edge_hover
		edge_hover = Vector3i(-1, -1, -1)
		if ek.x >= 0:
			var b0 := _snap()
			_edge_tool(ek)
			_record_undo(b0)
		elif is_tap:
			toast("Торкніться стіни, куди ставити")
		return
	if tool == "erase" and is_tap and edge_hover.x >= 0 and world.edges.has(edge_hover):
		var b4 := _snap()
		var eln: int = edge_hover.z if edge_hover.y == 0 else edge_hover.x
		var ov := world.obj_at(edge_hover.y, eln, edge_u)
		if ov.x >= 0:
			world.remove_obj(ov)
			money += COST_DOOR / 2
			toast("Об'єкт прибрано, стіна залишилась")
		else:
			world.set_edge(edge_hover, "")
			money += COST_WALL / 2
		edge_hover = Vector3i(-1, -1, -1)
		if sfx != null:
			sfx.play("place")
		_record_undo(b4)
		return
	if not was:
		return
	var b1 := _snap()
	if tool == "wall":
		_commit_wall()
	elif tool == "column":
		_commit_column()
	elif tool == "room":
		_commit_room()
	elif tool == "floor":
		_commit_floor()
	elif tool == "roof":
		_commit_roof()
	elif tool == "plat":
		_commit_plat()
	elif tool == "wallh":
		_commit_wallh()
	elif tool == "erase":
		_commit_erase()
	_record_undo(b1)


func _edge_tool(k: Vector3i) -> void:
	if k.x < 0:
		return
	var W := world
	if tool == "paint":
		if W.edges.has(k):
			if spend(COST_PAINT):
				W.paint_edge(k, wall_col_sel)
		return
	if not W.edges.has(k):
		toast("Торкніться стіни, куди ставити")
		return
	var cost := {"door": COST_DOOR, "window": COST_WINDOW, "arch": COST_ARCH}[tool] as int
	var ks := _obj_kind_st()
	var ln: int = k.z if k.y == 0 else k.x
	var p := _obj_pos(k, str(ks[0]), int(ks[1]))
	if not _obj_ok(k.y, ln, p, str(ks[0]), int(ks[1])):
		toast("Тут не поміститься")
		return
	var ov := W.obj_at(k.y, ln, p)
	if ov.x >= 0:
		cost = cost / 2
	if spend(cost):
		if ov.x >= 0:
			W.remove_obj(ov)
		W.add_obj(k.y, ln, p, str(ks[0]), int(ks[1]))
		if sfx != null:
			sfx.play("place")


## Колони по лінії (кожні 2 м) або одна колона в точці сітки.
func _commit_column() -> void:
	var a := drag_vert
	var b := drag_b
	var pts: Array = []
	if a == b:
		pts.append(a)
	else:
		var horiz := absi(b.x - a.x) >= absi(b.y - a.y)
		var len_n: int = absi(b.x - a.x) if horiz else absi(b.y - a.y)
		var sg: int = (1 if b.x >= a.x else -1) if horiz else (1 if b.y >= a.y else -1)
		var k := 0
		while k <= len_n:
			pts.append(Vector2i(a.x + k * sg, a.y) if horiz else Vector2i(a.x, a.y + k * sg))
			k += 2
		var last: Vector2i = Vector2i(a.x + len_n * sg, a.y) if horiz else Vector2i(a.x, a.y + len_n * sg)
		if pts.back() != last:
			pts.append(last)
	var placed := 0
	for v in pts:
		var vv: Vector2i = v
		var done := false
		for tt in [Vector2i(vv.x, vv.y), Vector2i(vv.x - 1, vv.y), Vector2i(vv.x, vv.y - 1), Vector2i(vv.x - 1, vv.y - 1)]:
			var t: Vector2i = tt
			if t.x < 0 or t.y < 0 or t.x >= world.GW or t.y >= world.GH:
				continue
			if not world.can_place("column_p", t.x, t.y, 0):
				continue
			if not spend(COST_COLUMN):
				return
			world.place("column_p", t.x, t.y, 0, Color.WHITE, -1, Vector2(float(vv.x) - (float(t.x) + 0.5), float(vv.y) - (float(t.y) + 0.5)))
			placed += 1
			done = true
			break
		if not done:
			continue
	if placed > 0:
		if sfx != null:
			sfx.play("place")
	else:
		toast("Тут не можна поставити колону")


func _add_wall_edge(k: Vector3i, col: int) -> int:
	if k.x < 0 or k.z < 0:
		return 0
	if k.y == 0 and (k.x >= world.GW or k.z > world.GH):
		return 0
	if k.y == 1 and (k.x > world.GW or k.z >= world.GH):
		return 0
	if world.edges.has(k):
		return 0
	world.set_edge(k, "wall", col)
	return COST_WALL


func _commit_wall() -> void:
	var a := drag_vert
	var b := drag_b
	var keys: Array = []
	if absi(b.x - a.x) >= absi(b.y - a.y):
		for x in range(mini(a.x, b.x), maxi(a.x, b.x)):
			keys.append(Vector3i(x, 0, a.y))
	else:
		for z in range(mini(a.y, b.y), maxi(a.y, b.y)):
			keys.append(Vector3i(a.x, 1, z))
	var n := 0
	for k in keys:
		if not world.edges.has(k):
			n += 1
	if n == 0:
		return
	if spend(n * COST_WALL):
		for k in keys:
			_add_wall_edge(k, wall_col_sel)
		if sfx != null:
			sfx.play("place")


func _rect_tiles() -> Array:
	var out: Array = []
	var x0 := clampi(mini(drag_a.x, drag_b.x), 0, world.GW - 1)
	var x1 := clampi(maxi(drag_a.x, drag_b.x), 0, world.GW - 1)
	var z0 := clampi(mini(drag_a.y, drag_b.y), 0, world.GH - 1)
	var z1 := clampi(maxi(drag_a.y, drag_b.y), 0, world.GH - 1)
	for z in range(z0, z1 + 1):
		for x in range(x0, x1 + 1):
			out.append(Vector2i(x, z))
	return out


func _commit_room() -> void:
	var x0 := clampi(mini(drag_a.x, drag_b.x), 0, world.GW - 1)
	var x1 := clampi(maxi(drag_a.x, drag_b.x), 0, world.GW - 1)
	var z0 := clampi(mini(drag_a.y, drag_b.y), 0, world.GH - 1)
	var z1 := clampi(maxi(drag_a.y, drag_b.y), 0, world.GH - 1)
	var keys: Array = []
	for x in range(x0, x1 + 1):
		keys.append(Vector3i(x, 0, z0))
		keys.append(Vector3i(x, 0, z1 + 1))
	for z in range(z0, z1 + 1):
		keys.append(Vector3i(x0, 1, z))
		keys.append(Vector3i(x1 + 1, 1, z))
	var nw := 0
	for k in keys:
		if not world.edges.has(k):
			nw += 1
	var tiles := _rect_tiles()
	var fp: int = int(World.FLOOR_TYPES[floor_sel]["price"])
	var nf := 0
	for t in tiles:
		if world.floors.get(t, "") != floor_sel:
			nf += 1
	var cost := nw * COST_WALL + nf * fp
	if cost == 0:
		return
	if spend(cost):
		for k in keys:
			_add_wall_edge(k, wall_col_sel)
		for t in tiles:
			world.set_floor(t, floor_sel)
		if sfx != null:
			sfx.play("place")
		toast("Кімнату збудовано (§%d)" % cost)


func _commit_floor() -> void:
	var tiles := _rect_tiles()
	var fp: int = int(World.FLOOR_TYPES[floor_sel]["price"])
	var nf := 0
	for t in tiles:
		if world.floors.get(t, "") != floor_sel:
			nf += 1
	if nf == 0:
		return
	if spend(nf * fp):
		for t in tiles:
			world.set_floor(t, floor_sel)
		if sfx != null:
			sfx.play("place")


var plat_dir := 1
var wallh_sel := 1
const WALL_HEIGHTS := [2.4, 2.6, 3.2]


func _commit_wallh() -> void:
	var h: float = WALL_HEIGHTS[wallh_sel]
	if h > 2.7 and world.cur_lv != world.top_level():
		toast("Високі стіни — лише на верхньому поверсі")
		return
	var x0 := clampi(mini(drag_a.x, drag_b.x), 0, world.GW - 1)
	var x1 := clampi(maxi(drag_a.x, drag_b.x), 0, world.GW - 1)
	var z0 := clampi(mini(drag_a.y, drag_b.y), 0, world.GH - 1)
	var z1 := clampi(maxi(drag_a.y, drag_b.y), 0, world.GH - 1)
	if world.set_wall_h(x0, z0, x1, z1, h) == 0:
		toast("Тут немає стін, які можна змінити")
	elif sfx != null:
		sfx.play("place")


func _commit_plat() -> void:
	if world.cur_lv != 0:
		toast("Підвищення — лише на першому поверсі")
		return
	var n := 0
	for t in _rect_tiles():
		if world.change_plat(t, plat_dir):
			n += 1
	if n == 0:
		toast("Тут це не змінити (потрібна підлога, до 3 рівнів)")
		return
	if spend(n * 10):
		if sfx != null:
			sfx.play("place")
	else:
		for t in _rect_tiles():
			world.change_plat(t, -plat_dir)


func _commit_roof() -> void:
	var x0 := clampi(mini(drag_a.x, drag_b.x), 0, world.GW - 1)
	var x1 := clampi(maxi(drag_a.x, drag_b.x), 0, world.GW - 1)
	var z0 := clampi(mini(drag_a.y, drag_b.y), 0, world.GH - 1)
	var z1 := clampi(maxi(drag_a.y, drag_b.y), 0, world.GH - 1)
	var n := (x1 - x0 + 1) * (z1 - z0 + 1)
	if n < 2:
		toast("Проведіть по ділянці, щоб накрити її дахом")
		return
	if world.roof_style >= 4:
		toast("Оберіть стиль даху")
		return
	if spend(n * COST_ROOF):
		world.add_roof(x0, z0, x1, z1, world.cur_lv, world.roof_style)
		if sfx != null:
			sfx.play("place")


func _commit_erase() -> void:
	var x0 := clampi(mini(drag_a.x, drag_b.x), 0, world.GW - 1)
	var x1 := clampi(maxi(drag_a.x, drag_b.x), 0, world.GW - 1)
	var z0 := clampi(mini(drag_a.y, drag_b.y), 0, world.GH - 1)
	var z1 := clampi(maxi(drag_a.y, drag_b.y), 0, world.GH - 1)
	var refund := 0
	refund += world.remove_roofs_in(x0, z0, x1, z1, world.cur_lv) * COST_ROOF * 2
	for k in world.edges.keys():
		var kk: Vector3i = k
		var inside := false
		if kk.y == 0:
			inside = kk.x >= x0 and kk.x <= x1 and kk.z >= z0 and kk.z <= z1 + 1
		else:
			inside = kk.x >= x0 and kk.x <= x1 + 1 and kk.z >= z0 and kk.z <= z1
		if inside:
			world.set_edge(kk, "")
			refund += COST_WALL / 2
	for z in range(z0, z1 + 1):
		for x in range(x0, x1 + 1):
			var t := Vector2i(x, z)
			if world.floors.has(t):
				world.set_floor(t, "")
			var f: Furn = world.furn_at(t)
			while f != null:
				refund += _sell_value(f)
				world.remove(f)
				f = world.furn_at(t)
	money += refund
	if sfx != null:
		sfx.play("place")


func _sell_value(f: Furn) -> int:
	return int(float(Catalog.info(f.id)["price"]) * 0.6)


# ---------------------------------------------------------------- меблі

func start_place(id: String, move_f: Furn = null) -> void:
	cancel_place()
	hud.close_menus()
	placing = id
	place_free_rot = false
	place_move = move_f
	free_off = Vector2(move_f.ox, move_f.oz) if (move_f != null and not grid_snap) else Vector2.ZERO
	place_rot = move_f.rot if move_f != null else 0
	place_tint = move_f.tint if move_f != null else Color.WHITE
	ghost = Catalog.build(id, Catalog.default_tint(id))
	_ghostify(ghost)
	add_child(ghost)
	var t := tile_at(Vector2(get_viewport().get_visible_rect().size / 2.0))
	if t.x < 0:
		t = Vector2i(int(focus.x), int(focus.z))
	var fp := world.footprint(id, place_rot)
	place_x = clampi(t.x - fp.x / 2, 0, world.GW - fp.x)
	place_z = clampi(t.y - fp.y / 2, 0, world.GH - fp.y)
	_update_ghost()
	hud.on_place(true)


func _ghostify(n: Node) -> void:
	for ch in n.get_children():
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).material_override = ghost_mat
			(ch as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_ghostify(ch)


const SNAP_PREFIX := ["wardrobe", "bookshelf", "dresser", "vitrine", "nightstand", "bed", "sofa", "tv", "fridge", "stove", "counter", "kcab", "sink", "toilet", "bath", "stove", "desk", "shelf", "cabinet", "music", "armchair", "washer", "hamper", "bathtub"]


func toggle_grid() -> void:
	grid_snap = not grid_snap
	free_off = Vector2.ZERO
	if placing != "":
		_update_ghost()
	hud.on_place(placing != "")


func _snap_eligible(id: String) -> bool:
	if Catalog.is_wall_item(id):
		return not place_free_rot
	if not grid_snap or world.is_small(id) or place_free_rot:
		return false
	for pr in SNAP_PREFIX:
		if id.begins_with(pr):
			return true
	return false


## Як у Sims: меблі самі прилипають спинкою до найближчої стіни й повертаються до кімнати.
func _wall_snap(v: Vector3) -> bool:
	var best_d := 1.5
	var best_k := Vector3i(-1, -1, -1)
	for k in world.edges.keys():
		var kk: Vector3i = k
		var d: float
		if kk.y == 0:
			var cx := clampf(v.x, float(kk.x), float(kk.x + 1))
			d = Vector2(v.x - cx, v.z - float(kk.z)).length()
		else:
			var cz := clampf(v.z, float(kk.z), float(kk.z + 1))
			d = Vector2(v.x - float(kk.x), v.z - cz).length()
		if d < best_d:
			best_d = d
			best_k = kk
	if best_k.x < 0:
		return false
	var r: int
	if best_k.y == 0:
		r = 2 if v.z < float(best_k.z) else 0
	else:
		r = 3 if v.x < float(best_k.x) else 1
	var fp := world.footprint(placing, r)
	place_rot = r
	if best_k.y == 0:
		place_x = roundi(v.x - float(fp.x) / 2.0)
		place_z = best_k.z if r == 0 else best_k.z - fp.y
	else:
		place_z = roundi(v.z - float(fp.y) / 2.0)
		place_x = best_k.x if r == 1 else best_k.x - fp.x
	return true


func _ghost_to(p: Vector2) -> void:
	var g: Variant = ground_at(p)
	if g == null:
		return
	var v := g as Vector3
	free_off = Vector2.ZERO
	if _snap_eligible(placing) and _wall_snap(v):
		place_fx = 0.5
		place_fz = 0.5
		if not grid_snap:
			var wf := world.footprint(placing, place_rot)
			if place_rot % 2 == 0:
				free_off.x = clampf(v.x - (float(place_x) + float(wf.x) / 2.0), -0.5, 0.5)
			else:
				free_off.y = clampf(v.z - (float(place_z) + float(wf.y) / 2.0), -0.5, 0.5)
		_update_ghost()
		return
	var fp := world.footprint(placing, place_rot)
	place_x = clampi(roundi(v.x - float(fp.x) / 2.0), 0, world.GW - fp.x)
	place_z = clampi(roundi(v.z - float(fp.y) / 2.0), 0, world.GH - fp.y)
	place_fx = clampf(v.x - float(place_x), 0.0, 0.999)
	place_fz = clampf(v.z - float(place_z), 0.0, 0.999)
	if not grid_snap:
		free_off = Vector2(clampf(v.x - (float(place_x) + float(fp.x) / 2.0), -0.5, 0.5), clampf(v.z - (float(place_z) + float(fp.y) / 2.0), -0.5, 0.5))
	_update_ghost()


func _update_ghost() -> void:
	if ghost == null:
		return
	var fp := world.footprint(placing, place_rot)
	place_x = clampi(place_x, 0, world.GW - fp.x)
	place_z = clampi(place_z, 0, world.GH - fp.y)
	var t0 := Vector2i(place_x, place_z)
	place_slot = -2
	var stack_try: bool = fp.x == 1 and fp.y == 1 and world.is_small(placing) and world.occ.has(t0) and world.occ[t0] != place_move
	if stack_try:
		place_slot = world.free_slot(t0, place_fx, place_fz, place_move)
	place_ok = world.can_place(placing, place_x, place_z, place_rot, place_move, place_slot)
	var y := world.base_h(t0)
	var off := Vector2.ZERO
	if stack_try and place_ok:
		var host: Furn = world.occ[t0]
		y += maxf(world.surface_h(host.id), 0.0)
		off = world.slot_pos(place_slot)
	place_fo = free_off if (place_slot < 0 and grid_snap == false) else Vector2.ZERO
	ghost.position = Vector3(float(place_x) + float(fp.x) / 2.0 + off.x, y + float(world.cur_lv) * World.LEVEL_H, float(place_z) + float(fp.y) / 2.0 + off.y) + world.wall_offset(placing, place_rot) + Vector3(place_fo.x, 0, place_fo.y)
	ghost.rotation.y = float(place_rot) * PI / 2.0
	var price := int(Catalog.info(placing)["price"])
	var afford := place_move != null or money >= price
	ghost_mat.albedo_color = Color(0.3, 1.0, 0.4, 0.55) if (place_ok and afford) else Color(1.0, 0.3, 0.3, 0.55)


func rotate_place() -> void:
	if placing == "":
		return
	place_rot = (place_rot + 1) % 4
	place_free_rot = true
	_update_ghost()


func cancel_place() -> void:
	if ghost != null:
		ghost.queue_free()
		ghost = null
	placing = ""
	place_move = null
	hud.on_place(false)


func confirm_place() -> void:
	if placing == "" or not place_ok:
		if sfx != null:
			sfx.play("error")
		return
	var id := placing
	if place_move != null:
		world.move_to(place_move, place_x, place_z, place_rot, place_slot, place_fo)
		world.show_sel(place_move)
		cancel_place()
		return
	var price := int(Catalog.info(id)["price"])
	var b2 := _snap()
	if not spend(price):
		return
	world.place(id, place_x, place_z, place_rot, place_tint, place_slot, place_fo)
	_record_undo(b2)
	for sm_ in sims:
		sm_.add_buff("Нова річ в домі", 4.0, 120.0)
	if sfx != null:
		sfx.play("place")
	_update_ghost()


func sell_furn(f: Furn) -> void:
	var b3 := _snap()
	money += _sell_value(f)
	for s in sims:
		if s.cur.get("f") == f:
			s.cancel_all()
	world.remove(f)
	_record_undo(b3)
	sel_furn = null
	world.show_sel(null)
	hud.close_menus()
	if sfx != null:
		sfx.play("cash")


func recolor_furn(f: Furn, c: Color) -> void:
	world.recolor(f, c)


# ============================================================ ДІЇ ПЕРСОНАЖІВ

func command_action(s: Sim, aid: String, f: Furn) -> void:
	if s == null or s.away:
		return
	var a: Dictionary = Data.ACTIONS[aid]
	if aid == "outfit":
		hud.show_outfit(s)
		return
	if aid == "cook_recipe":
		hud.show_recipes(s, f)
		return
	if s.queue.size() >= 5:
		toast("Черга заповнена")
		return
	if f.id == "orange_tree":
		if not action_ok(f, aid):
			toast("Зараз це неможливо: %s" % tree_status(f))
			return
		if aid == "replant_tree" and money < 20:
			toast("Не вистачає §20 на саджанець")
			return
	if f.id == "garden_bed":
		if not action_ok(f, aid):
			toast("Зараз це неможливо: %s" % crop_status(f))
			return
		if aid.begins_with("sow_"):
			if money < int(Data.CROPS[aid.substr(4)]["seed"]):
				toast("Не вистачає §%d на насіння" % int(Data.CROPS[aid.substr(4)]["seed"]))
				return
			if bed_frozen(f):
				toast("Взимку просто неба нічого не росте — потрібне приміщення")
				return
	var left := float(a["min"])
	if not _route(s, f.level):
		return
	s.enqueue({"kind": "act", "id": aid, "f": f, "left": left})
	if sfx != null:
		sfx.play("click")


func _route(s: Sim, target_level: int) -> bool:
	var cur_l := s.planned_level()
	if cur_l == target_level:
		return true
	var st: Furn = world.find_stairs(0)
	if st == null:
		toast("Потрібні сходи між поверхами")
		return false
	s.enqueue({"kind": "climb", "f": st, "up": target_level > cur_l})
	return true


func cancel_current(s: Sim) -> void:
	if s != null:
		s.cancel_all()


func command_social(s: Sim, other: Sim, sid: String) -> void:
	if s == null or other == null or s.away:
		return
	var sd: Dictionary = Data.SOCIAL[sid]
	if sd.has("cost") and money < int(sd["cost"]):
		toast("Не вистачає §%d" % int(sd["cost"]))
		return
	if not _route(s, other.lv):
		return
	s.enqueue({"kind": "social", "id": sid, "other": other, "left": float(sd["min"])})


func _wedding_party() -> void:
	for h in sims:
		if not h.away:
			h.add_buff("Весілля!", 10.0, 600.0)
			h.add_need("fun", 35.0)
			h.add_need("social", 35.0)
	money += 500
	toast("🎉 Весілля! Гості подарували §500")


func _try_pregnancy(a: Sim, b: Sim, pct: float) -> void:
	var f: Sim = null
	if str(a.info["gender"]) == "f" and str(b.info["gender"]) == "m":
		f = a
	elif str(b.info["gender"]) == "f" and str(a.info["gender"]) == "m":
		f = b
	toast("💞 Усамітнилися. Шанс завагітніти: %d%%" % int(pct))
	if f == null or f.is_npc or f.preg_min > 0.0:
		return
	if randf() * 100.0 < pct:
		f.preg_min = 4320.0
		f.add_buff("Вагітна", 4.0, 4320.0)
		toast("🤰 %s вагітна! Пологи через 3 дні" % str(f.info["name"]))


func _birth(mom: Sim) -> void:
	mom.preg_min = 0.0
	var boy := randf() < 0.5
	var names_b := ["Максим", "Данило", "Ярослав", "Тарас"]
	var names_g := ["Софія", "Оля", "Злата", "Яна"]
	var nm: String = (names_b if boy else names_g)[randi() % 4]
	var info := {"name": nm, "gender": "m" if boy else "f", "skin": int(mom.info.get("skin", 0)), "hair": int(mom.info.get("hair", 1)), "style": 1, "beard": 0, "shirt": randi() % 8, "pants": 0, "head": 0, "traits": [], "asp": "", "stage": "baby"}
	var c := _add_household_sim(info, mom.tile)
	mom.add_buff("Щаслива мама", 15.0, 2880.0)
	toast("👶 Народилась дитина: %s!" % nm)


func get_rel(s: Sim, name: String) -> Dictionary:
	if not s.rel.has(name):
		s.rel[name] = {"fr": 0, "ro": 0, "known": false}
	return s.rel[name]


func social_available(s: Sim, other: Sim, sid: String) -> bool:
	var sd: Dictionary = Data.SOCIAL[sid]
	var r: Dictionary = get_rel(s, str(other.info["name"]))
	if int(r["fr"]) < int(sd["need_fr"]):
		return false
	if int(r["ro"]) < int(sd["need_ro"]):
		return false
	if sd.has("emo") and s.emotion() != str(sd["emo"]):
		return false
	if sd.has("oemo") and other.emotion() != str(sd["oemo"]):
		return false
	if other.is_ghost() or s.is_ghost():
		return false
	var os := other.stage()
	if sd.has("care"):
		return os == "baby"
	if os == "baby" or s.stage() == "baby":
		return false
	if int(sd["cat"]) == 1 and (os != "adult" or s.stage() != "adult"):
		return false
	var g: String = str(sd.get("gate", ""))
	if g == "single" and (bool(r.get("married", false)) or s.info.get("spouse", "") != ""):
		return false
	if g == "married" and not bool(r.get("married", false)):
		return false
	if sd.has("preg") and (s.preg_min > 0.0 or other.preg_min > 0.0):
		return false
	return true


func on_action_done(s: Sim, a: Dictionary) -> void:
	var kind: String = a.get("kind", "")
	if kind == "social":
		_resolve_social(s, a)
		_task_event(s, "social", "")
		_wish_event(s, "social", "")
		return
	if kind == "act":
		var id: String = a["id"]
		var ad: Dictionary = Data.ACTIONS[id]
		if id == "exam" or id == "treat":
			_hosp_done(s, id, a)
			return
		_hobby_done(s, id)
		if id.begins_with("sow_") or id in ["water_bed", "garden", "harvest", "water_tree", "prune_tree", "pick_orange", "eat_orange", "replant_tree"]:
			_crop_action_done(s, id, a.get("f"))
		if id in ["cook", "cook_recipe", "snack"]:
			_start_meal(s, id)
		if id == "homework":
			s.info["hw_day"] = day()
			if s.stage() != "adult":
				s.info["grade"] = clampf(float(s.info.get("grade", 50.0)) + 5.0, 0.0, 100.0)
		for sk in (ad.get("sk", {}) as Dictionary):
			_task_event(s, "skill", str(sk))
			_shift_event(s, str(sk))
		if id in ["shower", "bath"]:
			_task_event(s, "wash", "")
		if id in ["cook", "dine"]:
			_task_event(s, "meal", "")
		if id == "sleep":
			toast("%s виспався(лась)" % str(s.info["name"]))
			s.add_buff("Виспався", 10.0, 480.0)
		if id in ["cook", "dine"]:
			s.add_buff("Смачна їжа", 8.0, 240.0)
		if id in ["shower", "bath"]:
			s.add_buff("Свіжий після води", 8.0, 240.0)
		if id in ["guitar", "drums", "dance", "write", "puzzle", "keys", "photo"]:
			s.add_buff("Творчий підйом", 6.0, 240.0)
		if id in ["lift", "train", "ball", "curl"]:
			s.add_buff("Енергія після спорту", 6.0, 240.0)
		if ad.has("buff"):
			var eb: Array = ad["buff"]
			s.add_buff(str(eb[0]), float(eb[1]), float(eb[2]))
		for cb in (ad.get("clear", []) as Array):
			s.remove_buff(str(cb))
		if id == "laundry":
			s.add_buff("Чистий одяг", 5.0, 480.0)
		if id == "coffee":
			s.add_buff("Бадьорий після чаю", 4.0, 180.0)
		_wish_event(s, "act", id)


func _resolve_social(s: Sim, a: Dictionary) -> void:
	var o: Sim = a.get("other")
	if o == null or not is_instance_valid(o):
		return
	var sid: String = a["id"]
	var sd: Dictionary = Data.SOCIAL[sid]
	if sd.has("care"):
		for k in (sd["care"] as Dictionary):
			o.add_need(str(k), float(sd["care"][k]))
		s.add_buff("Піклується про малюка", 5.0, 120.0)
		s.add_xp("charisma", 3.0)
		toast("👶 %s: «%s» — готово" % [str(s.info["name"]), str(sd["name"])])
		if sfx != null:
			sfx.play("click")
		return
	var r: Dictionary = get_rel(s, str(o.info["name"]))
	var rr: Dictionary = {}
	if not o.is_npc:
		rr = get_rel(o, str(s.info["name"]))
	r["known"] = true
	if not rr.is_empty():
		rr["known"] = true
	var chance := 60.0 - float(sd["diff"]) + float(s.level("charisma")) * 4.0 + (s.mood() - 50.0) * 0.3
	chance += float(r["fr"]) * 0.15
	if int(sd["cat"]) == 1:
		chance += float(r["ro"]) * 0.2
	if s.has_trait("social"):
		chance += 8.0
	if s.has_trait("kind") and int(sd["cat"]) == 0:
		chance += 6.0
	if s.has_trait("loner") and float(r["fr"]) < 30.0:
		chance -= 10.0
	if s.has_buff("Грайливий"):
		chance += 12.0
	if s.has_trait("romantic") and int(sd["cat"]) == 1:
		chance += 10.0
	if s.has_buff("Злий") and int(sd["cat"]) != 2:
		chance -= 15.0
	if o.has_buff("Злий") and int(sd["cat"]) == 0:
		chance -= 8.0
	chance = clampf(chance, 5.0, 95.0)
	var ok := randf() * 100.0 < chance
	var dfr := int(sd["fr"])
	var dro := int(sd["ro"])
	var n: String = str(o.info["name"])
	if sid == "tease" or sid == "insult":
		ok = false
	if sid == "rant":
		ok = false
		s.remove_buff("Злий")
		s.add_need("social", 10.0)
		o.add_buff("Наляканий", -4.0, 120.0)
	if sid == "inspire":
		ok = true
		s.remove_buff("Натхненний")
		o.add_buff("Натхненний", 6.0, 240.0)
		o.add_xp("creativity", 10.0)
	if sid == "cheer_up":
		ok = true
		o.add_buff("Підбадьорений", 8.0, 240.0)
		o.remove_buff("Незручна розмова")
	if sid == "confess":
		ok = ok or randf() < 0.5
		if ok:
			s.remove_buff("Закоханий")
			o.add_buff("Закоханий", 8.0, 360.0)
	var fo: String = str(sd.get("force", ""))
	if fo == "ok":
		ok = true
	elif fo == "never":
		ok = false
	elif fo == "mixed":
		ok = randf() < 0.5
		dfr = 3 if ok else -3
	if sid == "prank":
		if ok:
			s.add_need("fun", 10.0)
			o.add_need("fun", 8.0)
		else:
			dfr = -6
			dro = 0
	elif not ok:
		dfr = -2 if dfr > 0 else dfr
		dro = -2 if dro > 0 else dro
	elif sid == "joke":
		s.add_need("fun", 8.0)
	if sid == "tease":
		s.add_need("fun", 10.0)
	if ok and sid == "propose":
		r["married"] = true
		if not rr.is_empty():
			rr["married"] = true
		s.add_buff("Одружені!", 20.0, 2880.0)
		o.add_buff("Одружені!", 20.0, 2880.0)
		s.info["spouse"] = n
		o.info["spouse"] = str(s.info["name"])
		toast("💍 %s і %s тепер у шлюбі!" % [str(s.info["name"]), n])
		_wedding_party()
	if ok and sd.has("preg"):
		_try_pregnancy(s, o, float(sd["preg"]))
	if ok:
		_social_extras(s, o, sd)
	if ok and int(sd["cat"]) == 1 and sid != "confess" and sid != "breakup":
		s.add_buff("Закоханий", 8.0, 360.0)
		o.add_buff("Закоханий", 8.0, 360.0)
	r["fr"] = clampi(int(r["fr"]) + dfr, -100, 100)
	r["ro"] = clampi(int(r["ro"]) + dro, 0, 100)
	if not rr.is_empty():
		rr["fr"] = clampi(int(rr["fr"]) + dfr, -100, 100)
		rr["ro"] = clampi(int(rr["ro"]) + dro, 0, 100)
	if ok:
		s.add_xp("charisma", 8.0)
		s.add_buff("Приємна розмова", 6.0, 180.0)
		toast("%s: «%s» — вдало! Дружба з %s: %d" % [str(s.info["name"]), str(sd["name"]), n, int(r["fr"])])
	else:
		s.add_buff("Незручна розмова", -6.0, 180.0)
		if sid != "rant" and (s.has_trait("hothead") or randf() < 0.15):
			s.add_buff("Злий", -6.0, 180.0)
		toast("%s: «%s» — не вийшло. Дружба з %s: %d" % [str(s.info["name"]), str(sd["name"]), n, int(r["fr"])])
	if sfx != null:
		sfx.play("click" if ok else "error")


## Додаткові ефекти вдалої соціальної дії, описані даними (потреби, навички, настрій, гроші).
func _social_extras(s: Sim, o: Sim, sd: Dictionary) -> void:
	var sn: Dictionary = sd.get("sn", {})
	for k in sn:
		s.add_need(str(k), float(sn[k]))
	var on: Dictionary = sd.get("on", {})
	for k in on:
		o.add_need(str(k), float(on[k]))
	var xp: Dictionary = sd.get("xp", {})
	for k in xp:
		s.add_xp(str(k), float(xp[k]))
	var oxp: Dictionary = sd.get("oxp", {})
	if not oxp.is_empty():
		var ks: Array = oxp.keys()
		var pk: String = str(ks[randi() % ks.size()])
		o.add_xp(pk, float(oxp[pk]))
		toast("📚 %s навчився(лась): %s" % [str(o.info["name"]), str(Data.SKILLS.get(pk, pk))])
	if sd.has("ob"):
		var ob: Array = sd["ob"]
		o.add_buff(str(ob[0]), float(ob[1]), float(ob[2]))
	if sd.has("sb"):
		var sb: Array = sd["sb"]
		s.add_buff(str(sb[0]), float(sb[1]), float(sb[2]))
	if sd.has("clear"):
		s.remove_buff(str(sd["clear"]))
	if sd.has("clear_o"):
		o.remove_buff(str(sd["clear_o"]))
	if sd.has("cost"):
		money = maxi(0, money - int(sd["cost"]))
	if sd.has("money"):
		money += int(sd["money"])


## Особиста дія без меблів: персонаж робить її де стоїть.
func command_self(s: Sim, aid: String) -> void:
	if s == null or s.away or s.is_ghost() or s.stage() == "baby":
		return
	if not Data.ACTIONS.has(aid):
		return
	if s.queue.size() >= 5:
		toast("Черга заповнена")
		return
	s.enqueue({"kind": "act", "id": aid, "left": float(Data.ACTIONS[aid]["min"])})
	if sfx != null:
		sfx.play("click")


# ---------------------------------------------------------------- автономія

func autonomy(s: Sim) -> void:
	_autonomy_inner(s)


func _autonomy_inner(s: Sim) -> void:
	if s.stage() == "baby" or s.is_ghost():
		return
	var worst := ""
	var wv := 28.0
	for n in ["energy", "hunger", "hygiene", "fun", "social", "comfort"]:
		if float(s.needs[n]) < wv:
			wv = float(s.needs[n])
			worst = n
	if worst == "":
		return
	if worst == "social":
		var cands: Array = []
		for o in sims:
			if o != s and not o.away and o.lv == s.lv and o.stage() != "baby":
				cands.append(o)
		cands.append_array(visitors if s.lv == 0 else [])
		if not cands.is_empty():
			var o2: Sim = cands[randi() % cands.size()]
			s.enqueue({"kind": "social", "id": "chat", "other": o2, "left": 15.0})
		return
	var best: Furn = null
	var best_a := ""
	var best_sc := -1e9
	for li in World.MAX_LEVELS:
		var pen := 0.0 if li == s.lv else 12.0
		if li != s.lv and world.find_stairs(0) == null:
			continue
		for f: Furn in (world.lvls[li]["furn"] as Array):
			if f.user != null or str(f.id) == "stairs":
				continue
			for aid in Data.furn_actions(f.id):
				if aid == "outfit" or str(aid).begins_with("sow_") or str(aid) == "replant_tree" or not action_ok(f, str(aid)):
					continue
				var ad: Dictionary = Data.ACTIONS[aid]
				var gain: float = float((ad.get("eff", {}) as Dictionary).get(worst, 0.0))
				if gain <= 0.0:
					continue
				var dist := absf(float(f.x0) - float(s.tile.x)) + absf(float(f.z0) - float(s.tile.y)) + pen
				var sc := gain * 3.0 - dist
				if sc > best_sc:
					best_sc = sc
					best = f
					best_a = aid
	if best != null:
		var ad2: Dictionary = Data.ACTIONS[best_a]
		if _route(s, best.level):
			s.enqueue({"kind": "act", "id": best_a, "f": best, "left": float(ad2["min"])})


# ---------------------------------------------------------------- сусіди

func invite_neighbor(name: String, random_visit: bool) -> void:
	for v in visitors:
		if str(v.info["name"]) == name:
			toast("%s вже в гостях" % name)
			return
	var def: Dictionary = {}
	for nb in Data.NEIGHBORS:
		if str(nb["name"]) == name:
			def = nb
	if def.is_empty():
		return
	var info := {"name": name, "gender": def["gender"], "skin": def["skin"], "hair": def["hair"], "style": def["style"], "beard": def["beard"],
		"shirt": def["shirt"], "pants": def["pants"], "head": def["head"], "traits": [], "asp": ""}
	var v := Sim.new()
	world.unit_root(0).add_child(v)
	v.ctx = self
	v.setup(info, true)
	v.place_at(Vector2i(world.GW / 2 - 2, world.GH))
	v.position = Vector3(float(world.GW) / 2.0, 0, float(world.GH) + 4.0)
	v.visit_left = 240.0
	visitors.append(v)
	var gate := entrance_tile()
	world.push_level(0)
	var target := world.nearest_free(Vector2i(gate.x, gate.y - 6))
	var s: Sim = cur_sim()
	if s != null and not s.away and s.lv == 0:
		target = world.nearest_free(Vector2i(s.tile.x + 2, s.tile.y))
	world.pop_level()
	v.path = [Vector3(float(gate.x) + 0.5, 0, float(gate.y) + 0.5)]
	v.enqueue({"kind": "go", "tile": target})
	if random_visit:
		toast("До вас у гості прийшов(ла) %s" % name)
	else:
		toast("%s вирушає до вас" % name)
	for sm in sims:
		get_rel(sm, name)


func npc_leave(v: Sim) -> void:
	v.cancel_all()
	v.enqueue({"kind": "leave"})
	v.visit_left = 0.0
	toast("%s йде додому" % str(v.info["name"]))


func sim_left_lot(s: Sim) -> void:
	if s.is_npc:
		visitors.erase(s)
		s.queue_free()
		return
	s.away = true
	s.visible = false
	if s.away_kind == "visit":
		s.away_left = 180.0
		toast("%s пішов(ла) в гості до сусіда: %s" % [str(s.info["name"]), s.away_who])
	elif s.away_kind == "school":
		s.away_left = 360.0
		toast("%s пішов(ла) до школи" % str(s.info["name"]))
	else:
		s.away_left = career_hours(s) * 60.0
		toast("%s пішов(ла) на роботу" % str(s.info["name"]))
	s.away_total = maxf(s.away_left, 1.0)


# ============================================================ РОБОТА І ЗАВДАННЯ

func choose_career(s: Sim, cid: String) -> void:
	s.career = {"id": cid, "level": 0, "perf": 0.0, "tasks": [], "task_day": -1}
	_gen_tasks(s)
	toast("%s: нова кар'єра — %s" % [str(s.info["name"]), str(Data.CAREERS[cid]["name"])])


func _emotion_roll(s: Sim) -> void:
	if s.away or s.is_npc or s.stage() == "baby":
		return
	if s.is_ghost():
		for o in sims:
			if o != s and not o.is_ghost() and not o.away and o.lv == s.lv and randf() < 0.2:
				o.add_buff("Наляканий", -5.0, 120.0)
				toast("👻 %s лякає %s" % [str(s.info["name"]), str(o.info["name"])])
				break
		return
	var m := s.mood()
	var pa := 0.25 if s.has_trait("hothead") else (0.05 if s.has_trait("cheerful") else 0.12)
	if m < 38.0 and not s.has_buff("Злий") and randf() < pa * 2.0:
		s.add_buff("Злий", -6.0, 180.0)
		toast("😠 %s розлютився(лась)" % str(s.info["name"]))
	elif m > 80.0 and not s.has_buff("Натхненний") and randf() < 0.2:
		s.add_buff("Натхненний", 6.0, 240.0)
		toast("✨ %s відчуває натхнення" % str(s.info["name"]))
	elif s.has_trait("hothead") and not s.has_buff("Злий") and randf() < 0.06:
		s.add_buff("Злий", -6.0, 120.0)
		toast("😠 %s розлютився(лась)" % str(s.info["name"]))


func _check_death(s: Sim, dm: float) -> void:
	if s.is_ghost() or s.is_npc or s.away:
		return
	if float(s.needs["hunger"]) <= 0.5:
		s.starve_min += dm
	else:
		s.starve_min = maxf(0.0, s.starve_min - dm * 2.0)
	if s.starve_min >= 720.0:
		die(s, "від голоду")


func die(s: Sim, cause: String) -> void:
	s.cancel_all()
	s.starve_min = 0.0
	s.info["ghost"] = true
	s.buffs.clear()
	for n in Data.NEEDS:
		s.needs[n] = 70.0
	s.apply_ghost()
	toast("💀 %s помер(ла) %s. Тепер це привид" % [str(s.info["name"]), cause])
	var sp := str(s.info.get("spouse", ""))
	for o in sims:
		if o == s or o.is_ghost():
			continue
		if str(o.info["name"]) == sp:
			o.add_buff("Горе", -15.0, 2880.0)
		else:
			o.add_buff("Горе", -6.0, 1440.0)
	if sel < sims.size() and sims[sel] == s:
		for j in sims.size():
			if not (sims[j] as Sim).is_ghost() and (sims[j] as Sim).stage() != "baby":
				select_sim(j)
				break


func release_ghost(s: Sim) -> void:
	if not s.is_ghost():
		return
	var i := sims.find(s)
	if i < 0 or sims.size() <= 1:
		return
	sims.remove_at(i)
	s.queue_free()
	sel = clampi(sel, 0, sims.size() - 1)
	toast("🕊️ Привид відпущено")


func _check_growth(s: Sim) -> void:
	var st := s.stage()
	if not Data.STAGE_AT.has(st):
		return
	if s.age_min < float(Data.STAGE_AT[st]):
		return
	var nxt := {"baby": "child", "child": "teen", "teen": "adult"}[st] as String
	s.info["stage"] = nxt
	s.apply_stage()
	s.add_buff("День народження!", 12.0, 600.0)
	toast("🎂 %s подорослішав(ла): %s" % [str(s.info["name"]), str(Data.STAGE_NAMES[nxt])])
	if nxt == "adult":
		var gr := float(s.info.get("grade", 50.0))
		if gr >= 70.0:
			s.add_xp("logic", 60.0)
			toast("🎓 %s закінчив(ла) школу з відзнакою" % str(s.info["name"]))
		else:
			toast("🎓 %s закінчив(ла) школу" % str(s.info["name"]))


func go_school(s: Sim) -> void:
	s.info["school_day"] = day()
	s.cancel_all()
	if not _route(s, 0):
		return
	s.away_kind = "school"
	s.enqueue({"kind": "leave"})


func _finish_school(s: Sim) -> void:
	s.away = false
	s.visible = true
	s.set_level(0)
	world.push_level(0)
	s.place_at(world.nearest_free(Vector2i(world.GW / 2, world.GH - 3)))
	world.pop_level()
	s.position.y = 0.0
	var g := 4.0
	if s.mood() >= 62.0:
		g += 4.0
	if int(s.info.get("hw_day", -1)) == day() - 1 or int(s.info.get("hw_day", -1)) == day():
		g += 6.0
	s.info["grade"] = clampf(float(s.info.get("grade", 50.0)) + g - 3.0, 0.0, 100.0)
	s.add_need("fun", -8.0)
	s.add_need("energy", -15.0)
	s.add_need("hunger", -20.0)
	s.add_xp("logic", 6.0)
	toast("🎒 %s повернувся(лась) зі школи. Успішність: %d" % [str(s.info["name"]), int(s.info["grade"])])


## Графік: нагадування на початку зміни; якщо за годину не пішли — сам вирушає (як у Sims).
func _work_schedule(s: Sim, hh: int) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if s.is_npc or s.away or s.stage() != "adult" or str(s.career["id"]) == "" or weekday() >= 5:
		return
	if int(s.career.get("last_day", -1)) == day() or s.career.has("shift") or s.career.has("hshift"):
		return
	var st := career_start(s)
	if hh == st:
		toast("🕘 %s: час на роботу (%s)" % [str(s.info["name"]), str(Data.CAREERS[str(s.career["id"])]["name"])])
	elif hh > st and hh < st + int(career_hours(s)) - 1 and career_mode(s) != "hospital":
		go_work(s)


# ============================================================ ЛІКАРНЯ

const HOSP_ID := "C5"
var hosp_next := 0.0


func patients() -> Array:
	var out: Array = []
	for v in visitors:
		if is_instance_valid(v) and not (v as Sim).patient.is_empty() and str((v as Sim).patient["state"]) != "done":
			out.append(v)
	return out


func hosp_medic() -> Sim:
	for s in sims:
		if s.career.has("hshift"):
			return s
	return null


func _start_hospital_shift(s: Sim) -> void:
	if cur_lot != HOSP_ID:
		if not go_to_lot(HOSP_ID):
			return
	var total := career_hours(s) * 60.0
	s.career["hshift"] = {"left": total, "total": total, "served": 0, "missed": 0}
	s.career["go_day"] = day()
	hosp_next = 15.0
	toast("%s: зміна в лікарні розпочата. Приймайте пацієнтів із панелі зліва" % str(s.info["name"]))


func _hosp_tick(s: Sim, dm: float) -> void:
	var hs: Dictionary = s.career["hshift"]
	hs["left"] = float(hs["left"]) - dm
	if float(hs["left"]) <= 0.0:
		_end_hospital_shift(s, false)
		return
	if cur_lot != HOSP_ID:
		return
	hosp_next -= dm
	var ps := patients()
	if hosp_next <= 0.0:
		if ps.size() < 4 and float(hs["left"]) > 60.0:
			_spawn_patient(s)
			hosp_next = randf_range(25.0, 55.0)
		else:
			hosp_next = 10.0
	for p in ps:
		var pd: Dictionary = (p as Sim).patient
		pd["patience"] = float(pd["patience"]) - dm
		if float(pd["patience"]) <= 0.0:
			_patient_leaves(p, s, false)


func _spawn_patient(medic: Sim) -> void:
	var male := randf() < 0.5
	var names: Array = Data.NAMES_M if male else Data.NAMES_F
	var info := {"name": str(names[randi() % names.size()]), "gender": "m" if male else "f", "skin": randi() % Data.SKIN_TONES.size(),
		"hair": randi() % Data.HAIR_COLORS.size(), "style": randi() % 3, "beard": randi() % 3 if male else 0, "shirt": randi() % Data.SHIRT_COLORS.size(),
		"pants": randi() % Data.PANTS_COLORS.size(), "head": 0, "traits": [], "asp": ""}
	var pool: Array = []
	for i in Data.DIAGS.size():
		if int((Data.DIAGS[i] as Dictionary)["lvl"]) <= int(medic.career["level"]):
			pool.append(i)
	var di: int = pool[randi() % pool.size()]
	var v := Sim.new()
	world.unit_root(0).add_child(v)
	v.ctx = self
	v.setup(info, true)
	v.place_at(Vector2i(world.GW / 2, world.GH))
	v.position = Vector3(float(world.GW) / 2.0, 0, float(world.GH) + 3.0)
	var sev := int((Data.DIAGS[di] as Dictionary)["sev"])
	v.patient = {"diag": di, "state": "wait", "known": false, "patience": 260.0 - 40.0 * float(sev), "spot": Vector2i(-1, -1)}
	visitors.append(v)
	var gate := entrance_tile()
	v.path = [Vector3(float(gate.x) + 0.5, 0, float(gate.y) + 0.5)]
	var spot := _free_spot("wait")
	if spot.x >= 0:
		v.patient["spot"] = spot
		v.enqueue({"kind": "go", "tile": spot})
	toast("🏥 Новий пацієнт: %s — %s" % [str(info["name"]), str((Data.DIAGS[di] as Dictionary)["complaint"])])


func _free_spot(kind: String) -> Vector2i:
	var all: Array = Lots.hospital_spots()[kind]
	var used: Array = []
	for p in patients():
		used.append((p as Sim).patient["spot"])
	for t in all:
		if not used.has(t):
			world.push_level(0)
			var ft := world.nearest_free(t as Vector2i)
			world.pop_level()
			return ft if kind == "wait" else (t as Vector2i)
	return Vector2i(-1, -1)


func hosp_btn(p: Sim) -> String:
	var pd: Dictionary = p.patient
	var dg: Dictionary = Data.DIAGS[int(pd["diag"])]
	match str(pd["state"]):
		"wait":
			return "У кабінет"
		"room":
			return "Оглянути"
		"diag":
			return "У палату" if int(dg["sev"]) >= 2 else str(dg["treat"])
		"ward":
			return str(dg["treat"])
	return ""


func hosp_step(p: Sim) -> void:
	var m := hosp_medic()
	if m == null or p == null or not is_instance_valid(p) or p.patient.is_empty():
		return
	if m.away:
		return
	var pd: Dictionary = p.patient
	var dg: Dictionary = Data.DIAGS[int(pd["diag"])]
	match str(pd["state"]):
		"wait":
			var spot := _free_spot("exam")
			if spot.x < 0:
				toast("Усі кабінети зайняті")
				return
			pd["spot"] = spot
			pd["state"] = "room"
			p.cancel_all()
			p.enqueue({"kind": "go", "tile": spot})
		"room":
			_medic_to(m, p)
			m.enqueue({"kind": "act", "id": "exam", "left": maxf(10.0, 26.0 - 2.0 * float(m.level("medicine"))), "patient": p})
		"diag":
			if int(dg["sev"]) >= 2:
				var ws := _free_spot("ward")
				if ws.x < 0:
					toast("Усі ліжка в палаті зайняті")
					return
				pd["spot"] = ws
				pd["state"] = "ward"
				p.cancel_all()
				p.enqueue({"kind": "go", "tile": ws})
			else:
				_medic_to(m, p)
				m.enqueue({"kind": "act", "id": "treat", "left": float(dg["min"]), "patient": p})
		"ward":
			_medic_to(m, p)
			m.enqueue({"kind": "act", "id": "treat", "left": float(dg["min"]), "patient": p})


func _medic_to(m: Sim, p: Sim) -> void:
	m.cancel_all()
	var t: Vector2i = p.patient["spot"]
	world.push_level(0)
	var q := world.nearest_free(t + Vector2i(1, 0))
	world.pop_level()
	m.enqueue({"kind": "go", "tile": q})


func _hosp_done(s: Sim, id: String, a: Dictionary) -> void:
	var p: Variant = a.get("patient")
	if p == null or not is_instance_valid(p) or (p as Sim).patient.is_empty() or not s.career.has("hshift"):
		return
	var pd: Dictionary = (p as Sim).patient
	var dg: Dictionary = Data.DIAGS[int(pd["diag"])]
	if id == "exam":
		pd["known"] = true
		pd["state"] = "diag"
		toast("Діагноз (%s): %s. Лікування: %s" % [str(info_name(p)), str(dg["name"]), str(dg["treat"])])
		return
	var chance := clampf(0.74 + 0.04 * float(s.level("medicine")) - 0.08 * float(int(dg["sev"]) - 1), 0.35, 0.96)
	if randf() > chance:
		pd["patience"] = float(pd["patience"]) - 20.0
		toast("Лікування не допомогло — спробуйте ще раз")
		return
	var pay := int(round(float(dg["pay"]) * (1.0 + 0.05 * float(s.level("medicine")))))
	money += pay
	var hs: Dictionary = s.career["hshift"]
	hs["served"] = int(hs["served"]) + 1
	pd["state"] = "done"
	(p as Sim).cancel_all()
	(p as Sim).enqueue({"kind": "leave"})
	toast("✅ %s вилікуваний(а): +§%d" % [str(info_name(p)), pay])
	if sfx != null:
		sfx.play("cash")


func info_name(p: Variant) -> String:
	return str((p as Sim).info["name"])


func _patient_leaves(p: Sim, medic: Sim, silent: bool) -> void:
	if p.patient.is_empty() or str(p.patient["state"]) == "done":
		return
	p.patient["state"] = "done"
	p.cancel_all()
	p.enqueue({"kind": "leave"})
	if not silent and medic != null and medic.career.has("hshift"):
		medic.career["hshift"]["missed"] = int(medic.career["hshift"]["missed"]) + 1
		toast("%s не дочекався(лась) допомоги й пішов(ла)" % info_name(p))


func _end_hospital_shift(s: Sim, aborted: bool) -> void:
	var hs: Dictionary = s.career["hshift"]
	s.career.erase("hshift")
	for p in patients():
		_patient_leaves(p, s, true)
	if aborted:
		s.career["perf"] = maxf(0.0, float(s.career["perf"]) - 5.0)
		toast("%s залишив(ла) зміну в лікарні раніше" % str(s.info["name"]))
		return
	var served := int(hs["served"])
	var mult := 0.4 + 0.3 * float(mini(2, served)) - 0.1 * float(int(hs["missed"]))
	_shift_result(s, mini(3, served), maxf(0.2, mult), "завершив(ла) зміну в лікарні (пацієнтів: %d)" % served)


func go_work(s: Sim) -> void:
	if s.stage() != "adult":
		toast("Працювати можна лише дорослим")
		return
	if str(s.career["id"]) == "":
		return
	if weekday() >= 5:
		toast("Сьогодні вихідний")
		return
	if int(s.career.get("last_day", -1)) == day() or s.career.has("shift") or s.career.has("hshift"):
		toast("Сьогодні ви вже працювали")
		return
	if career_mode(s) == "home":
		_start_home_shift(s)
		return
	if career_mode(s) == "hospital":
		_start_hospital_shift(s)
		return
	s.cancel_all()
	if not _route(s, 0):
		return
	s.away_kind = "work"
	s.enqueue({"kind": "leave"})
	s.career["go_day"] = day()


func _finish_shift(s: Sim) -> void:
	s.away = false
	s.visible = true
	s.set_level(0)
	world.push_level(0)
	s.place_at(world.nearest_free(Vector2i(world.GW / 2, world.GH - 3)))
	world.pop_level()
	s.position.y = 0.0
	var done := 0
	for t in (s.career["tasks"] as Array):
		if int(t["prog"]) >= int(t["need"]):
			done += 1
	_shift_result(s, done, 0.8 + 0.07 * float(done), "повернувся(лась)")


func career_mode(s: Sim) -> String:
	if str(s.career["id"]) == "":
		return "away"
	return str(Data.CAREERS[str(s.career["id"])].get("mode", "away"))


func career_hours(s: Sim) -> float:
	if str(s.career["id"]) == "":
		return 8.0
	return float(Data.CAREERS[str(s.career["id"])].get("hours", 8))


func career_start(s: Sim) -> int:
	if str(s.career["id"]) == "":
		return 9
	return int(Data.CAREERS[str(s.career["id"])].get("start", 9))


## Активна робота вдома: потрібно виконати кілька дій з навички кар'єри до кінця зміни.
func _start_home_shift(s: Sim) -> void:
	var cdef: Dictionary = Data.CAREERS[str(s.career["id"])]
	var goal := 3 + int(s.career["level"])
	var total := career_hours(s) * 60.0
	s.career["shift"] = {"left": total, "total": total, "goal": goal, "prog": 0}
	s.career["go_day"] = day()
	toast("%s: зміна розпочата. Виконайте %d занять «%s» до кінця дня" % [str(s.info["name"]), goal, str(Data.SKILLS[str(cdef["skill"])])])


func _shift_event(s: Sim, skill: String) -> void:
	if not s.career.has("shift") or str(s.career["id"]) == "":
		return
	if skill != str(Data.CAREERS[str(s.career["id"])]["skill"]):
		return
	var sh: Dictionary = s.career["shift"]
	sh["prog"] = int(sh["prog"]) + 1
	toast("Робоче завдання %d/%d" % [mini(int(sh["prog"]), int(sh["goal"])), int(sh["goal"])])
	if int(sh["prog"]) >= int(sh["goal"]):
		_end_home_shift(s)


func _end_home_shift(s: Sim) -> void:
	var sh: Dictionary = s.career["shift"]
	var frac := clampf(float(sh["prog"]) / maxf(float(sh["goal"]), 1.0), 0.0, 1.0)
	s.career.erase("shift")
	_shift_result(s, int(round(frac * 3.0)), 0.3 + 0.8 * frac if frac > 0.0 else 0.0, "завершив(ла) зміну")


func _shift_result(s: Sim, done: int, pay_mult: float, verb: String) -> void:
	var cdef: Dictionary = Data.CAREERS[str(s.career["id"])]
	var lv: int = int(s.career["level"])
	var level: Dictionary = (cdef["levels"] as Array)[lv]
	var pay_k := 1.0
	if s.has_trait("ambitious"):
		pay_k += 0.1
	if s.has_buff("Впевнений"):
		pay_k += 0.1
	var pay := int(round(float(level["pay"]) * pay_mult * pay_k))
	var perf_gain := 6.0 + 10.0 * float(done)
	if s.has_trait("ambitious"):
		perf_gain *= 1.3
	if s.mood() >= 62.0:
		perf_gain += 6.0
	money += pay
	s.career["perf"] = minf(100.0, float(s.career["perf"]) + perf_gain)
	s.career["last_day"] = day()
	s.add_xp(str(cdef["skill"]), 20.0)
	s.add_need("fun", -10.0)
	s.add_need("energy", -25.0)
	s.add_need("hunger", -20.0)
	var msg := "%s %s: +§%d, виконано завдань: %d" % [str(s.info["name"]), verb, pay, done]
	if float(s.career["perf"]) >= 100.0:
		var levels: Array = cdef["levels"]
		if lv < levels.size() - 1:
			var nxt: Dictionary = levels[lv + 1]
			if s.level(str(cdef["skill"])) >= int(nxt["req"]):
				s.career["level"] = lv + 1
				s.career["perf"] = 0.0
				msg = "Підвищення! %s тепер — %s" % [str(s.info["name"]), str(nxt["t"])]
			else:
				msg += ". Для підвищення потрібен %d рівень навички «%s»" % [int(nxt["req"]), str(Data.SKILLS[str(cdef["skill"])])]
	toast(msg)
	if sfx != null:
		sfx.play("cash")


func _gen_tasks_all() -> void:
	for s in sims:
		_gen_tasks(s)


func _gen_tasks(s: Sim) -> void:
	var tasks: Array = []
	var cid: String = str(s.career["id"])
	var main_skill := "logic"
	if cid != "":
		main_skill = str(Data.CAREERS[cid]["skill"])
	else:
		main_skill = (Data.SKILLS.keys() as Array)[randi() % Data.SKILLS.size()]
	tasks.append({"type": "skill", "skill": main_skill, "need": 2, "prog": 0, "text": "Потренувати «%s» (2 заняття)" % str(Data.SKILLS[main_skill])})
	var pool: Array = [
		{"type": "social", "skill": "", "need": 2, "prog": 0, "text": "Поспілкуватися з кимось (2 рази)"},
		{"type": "wash", "skill": "", "need": 1, "prog": 0, "text": "Прийняти душ або ванну"},
		{"type": "meal", "skill": "", "need": 1, "prog": 0, "text": "Приготувати або з'їсти обід"},
	]
	pool.shuffle()
	tasks.append(pool[0])
	tasks.append(pool[1])
	s.career["tasks"] = tasks
	s.career["task_day"] = day()


func _task_event(s: Sim, type: String, skill: String) -> void:
	for t in (s.career["tasks"] as Array):
		if str(t["type"]) != type:
			continue
		if type == "skill" and str(t["skill"]) != skill:
			continue
		if int(t["prog"]) < int(t["need"]):
			t["prog"] = int(t["prog"]) + 1
			if int(t["prog"]) >= int(t["need"]):
				toast("Завдання виконано: %s" % str(t["text"]))


# ---------------------------------------------------------------- мрія

func aspiration_progress(s: Sim) -> Array:
	var asp: String = str(s.info.get("asp", ""))
	if asp == "":
		return [0, 1]
	var d: Dictionary = Data.ASPIRATIONS[asp]
	if asp == "socialite":
		var n := 0
		for k in s.rel:
			if int(s.rel[k]["fr"]) >= 60:
				n += 1
		return [n, int(d["goal"])]
	if asp == "tycoon":
		return [money, int(d["goal"])]
	return [s.level(str(d["skill"])), int(d["goal"])]


func _check_aspiration() -> void:
	for s in sims:
		if s.aspiration_done or str(s.info.get("asp", "")) == "":
			continue
		var p := aspiration_progress(s)
		if int(p[0]) >= int(p[1]):
			s.aspiration_done = true
			money += 3000
			toast("Мрія здійснилася: %s! Нагорода §3000" % str(Data.ASPIRATIONS[str(s.info["asp"])]["name"]))
			if sfx != null:
				sfx.play("done")


# ============================================================ ЗБЕРЕЖЕННЯ

const SAVE_PATH := "user://life_save.json"


static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	if not started:
		return
	var sl: Array = []
	for s in sims:
		var d: Dictionary = s.to_dict()
		sl.append(d)
	if Town.is_home(Town.lot(cur_lot)):
		lots_saved[cur_lot] = world.to_dict()
	var data := {"money": money, "minutes": minutes, "speed": speed_idx, "lots": lots_saved, "cur_lot": cur_lot, "home_lot": home_lot, "owned": owned, "pantry": pantry, "coll": collection, "bill": bill, "bill_hist": bill_hist, "auto_pay": auto_pay, "power_off": power_off, "sims": sl,
		"focus": [focus.x, focus.z], "yaw": cam_yaw, "dist": cam_dist}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))


func _load_save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		_add_household_sim({"name": "Гість", "gender": "m", "skin": 1, "hair": 1, "style": 1, "beard": 0, "shirt": 1, "pants": 0, "head": 0, "traits": [], "asp": ""}, Vector2i(16, 20))
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed
	money = int(d.get("money", 5000))
	minutes = float(d.get("minutes", 480.0))
	speed_idx = int(d.get("speed", 1))
	if d.has("lots"):
		lots_saved = d["lots"]
		owned = d.get("owned", [])
		pantry = d.get("pantry", {"veg": 0, "fish": 0})
		collection = d.get("coll", {"fish": {}, "crops": {}})
		bill = d.get("bill", {})
		bill_hist = d.get("bill_hist", [])
		auto_pay = bool(d.get("auto_pay", false))
		power_off = bool(d.get("power_off", false))
		home_lot = str(d.get("home_lot", "R1"))
		_enter_lot(str(d.get("cur_lot", home_lot)))
	else:
		lots_saved = {"R1": d.get("world", {})}
		owned = ["R1"]
		home_lot = "R1"
		cur_lot = ""
		_enter_lot("R1")
	var fc: Array = d.get("focus", [16, 12])
	focus = Vector3(float(fc[0]), 0, float(fc[1]))
	cam_yaw = float(d.get("yaw", 0.6))
	cam_dist = float(d.get("dist", 20.0))
	_update_cam()
	_cam_snap()
	for sd in d.get("sims", []):
		var info: Dictionary = (sd as Dictionary)["info"]
		var tl: Array = (sd as Dictionary).get("tile", [16, 20])
		var s := _add_household_sim(info, Vector2i(int(tl[0]), int(tl[1])))
		s.from_dict(sd)
	if sims.is_empty():
		_add_household_sim({"name": "Гість", "gender": "m", "skin": 1, "hair": 1, "style": 1, "beard": 0, "shirt": 1, "pants": 0, "head": 0, "traits": [], "asp": ""}, Vector2i(16, 20))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		save_game()


func leave_to_menu() -> void:
	save_game()
	emit_signal("exit_to_menu")


# ============================================================ ПОБАЖАННЯ, РАХУНКИ

const WISH_ACTS := ["shower", "cook", "dine", "read", "guitar", "dance", "lift", "puzzle", "tv", "mirror", "nap", "drums", "ball"]
const WISH_REWARD := 150


func _wish_pool(s: Sim) -> Array:
	var pool: Array = []
	for a in WISH_ACTS:
		if Data.ACTIONS.has(a):
			pool.append({"kind": "act", "id": a, "text": "Хочу: %s" % str(Data.ACTIONS[a]["name"]).to_lower()})
	pool.append({"kind": "social", "id": "", "text": "Хочу поспілкуватися з кимось"})
	for sk in Data.SKILLS:
		var lv: int = s.level(str(sk))
		if lv < 10:
			pool.append({"kind": "skill", "id": str(sk), "target": lv + 1, "text": "Хочу покращити «%s» до %d" % [str(Data.SKILLS[sk]), lv + 1]})
	return pool


func _fill_wishes(s: Sim) -> void:
	var pool := _wish_pool(s)
	pool.shuffle()
	for w in pool:
		if s.wishes.size() >= 2:
			break
		var dup := false
		for e in s.wishes:
			if str(e["text"]) == str(w["text"]):
				dup = true
		if not dup:
			s.wishes.append(w)


func _wish_event(s: Sim, kind: String, id: String) -> void:
	if s.is_npc:
		return
	_fill_wishes(s)
	for i in range(s.wishes.size() - 1, -1, -1):
		var w: Dictionary = s.wishes[i]
		var done := false
		if str(w["kind"]) == "act" and kind == "act" and str(w["id"]) == id:
			done = true
		elif str(w["kind"]) == "social" and kind == "social":
			done = true
		elif str(w["kind"]) == "skill" and s.level(str(w["id"])) >= int(w["target"]):
			done = true
		if done:
			s.wishes.remove_at(i)
			money += WISH_REWARD
			s.add_buff("Бажання здійснилось", 12.0, 360.0)
			toast("%s: бажання здійснилось! +§%d" % [str(s.info["name"]), WISH_REWARD])
			if sfx != null:
				sfx.play("cash")
	_fill_wishes(s)


# ---------------------------------------------------------------- рахунки й фінанси

var bill: Dictionary = {}
var bill_hist: Array = []
var auto_pay := false
var power_off := false
const BILL_EVERY := 7
const BILL_GRACE := 3


func property_value() -> int:
	var v := 0
	for f: Furn in world.furn:
		if Catalog.ITEMS.has(f.id):
			v += int(Catalog.ITEMS[f.id]["price"])
	return v


## Склад наступного рахунку: світло, вода, податок на майно.
func bill_preview() -> Array:
	var lamps := world.lamp_lights.size()
	var items: Array = [
		["Електрика", 10 + 2 * lamps + world.furn.size() / 2],
		["Вода", 6 + 7 * sims.size()],
		["Податок на майно", int(float(property_value()) * 0.012)],
	]
	var k := 1.0
	for fs in sims:
		if fs.has_trait("frugal"):
			k = 0.75
			break
	for it in items:
		it[1] = int(float(it[1]) * k)
	return items


func _issue_bill() -> void:
	var items := bill_preview()
	var total := 0
	for it in items:
		total += int(it[1])
	if bill.is_empty():
		bill = {"items": items, "total": total, "issued": day(), "due": day() + BILL_GRACE, "late": false}
	else:
		for it in items:
			(bill["items"] as Array).append(it)
		bill["total"] = int(bill["total"]) + total
	toast("📬 Новий рахунок: §%d. Сплатити до дня %d (Меню → Фінанси)" % [int(bill["total"]), int(bill["due"])])
	if sfx != null:
		sfx.play("click")
	if auto_pay:
		pay_bill()


func pay_bill() -> bool:
	if bill.is_empty():
		return false
	var total := int(bill["total"])
	if money < total:
		toast("Не вистачає §%d, щоб сплатити рахунок" % (total - money))
		return false
	money -= total
	bill_hist.push_front([day(), total, bool(bill.get("late", false))])
	while bill_hist.size() > 8:
		bill_hist.pop_back()
	bill = {}
	if power_off:
		power_off = false
		toast("💡 Електрику відновлено")
	toast("✅ Рахунок сплачено: −§%d" % total)
	if sfx != null:
		sfx.play("cash")
	return true


func _bills_daily() -> void:
	var d := day()
	if d > 1 and d % BILL_EVERY == 1:
		_issue_bill()
	if bill.is_empty():
		return
	if d > int(bill["due"]):
		if not bool(bill.get("late", false)):
			bill["late"] = true
			bill["total"] = int(bill["total"]) + int(float(bill["total"]) * 0.15)
			toast("⚠️ Рахунок прострочено: пеня 15%. Нова сума §%d" % int(bill["total"]))
		for s in sims:
			s.add_buff("Борги", -8.0, 1440.0)
		if d >= int(bill["due"]) + 2 and not power_off:
			power_off = true
			toast("💡 Електрику відключено за борги! Сплатіть рахунок (Меню → Фінанси)")


# ---------------------------------------------------------------- сусіди: візити й вечірки

func visit_neighbor(s: Sim, name: String) -> void:
	if s == null or s.away:
		return
	s.cancel_all()
	if not _route(s, 0):
		return
	s.away_kind = "visit"
	s.away_who = name
	s.enqueue({"kind": "leave"})


func _finish_visit(s: Sim) -> void:
	s.away = false
	s.visible = true
	s.set_level(0)
	world.push_level(0)
	s.place_at(world.nearest_free(Vector2i(world.GW / 2, world.GH - 3)))
	world.pop_level()
	s.away_kind = "work"
	var r: Dictionary = get_rel(s, s.away_who)
	r["known"] = true
	r["fr"] = mini(100, int(r["fr"]) + 12)
	r["ro"] = mini(100, int(r["ro"]) + (3 if int(r["fr"]) > 40 else 0))
	s.add_need("social", 45.0)
	s.add_need("fun", 30.0)
	s.add_buff("Весело в гостях", 8.0, 360.0)
	var msg := "%s повернувся(лась) із гостей. Дружба з %s: %d" % [str(s.info["name"]), s.away_who, int(r["fr"])]
	if int(r["fr"]) >= 40 and randf() < 0.5:
		var gift := 60 + randi() % 90
		money += gift
		msg += ". Подарунок: +§%d" % gift
	toast(msg)
	_wish_event(s, "social", "")


func throw_party() -> void:
	var s: Sim = cur_sim()
	if s == null:
		return
	if money < 150:
		toast("Для вечірки потрібно §150")
		return
	var guests: Array = []
	for nb in Data.NEIGHBORS:
		var r: Dictionary = get_rel(s, str(nb["name"]))
		if bool(r["known"]) or guests.size() < 2:
			guests.append(str(nb["name"]))
		if guests.size() >= 3:
			break
	money -= 150
	for gname in guests:
		invite_neighbor(str(gname), false)
	for sm_ in sims:
		sm_.add_buff("Вечірка вдома", 8.0, 300.0)
		sm_.add_need("fun", 25.0)
		sm_.add_need("social", 25.0)
	toast("Вечірка! Гості: %s" % ", ".join(PackedStringArray(guests)))


# ============================================================ БУДІВНИЦТВО: СКАСУВАННЯ І СІТКА

func _snap() -> Dictionary:
	return {"w": world.to_dict(), "m": money}


func _record_undo(before: Dictionary) -> void:
	var after := _snap()
	if JSON.stringify(after["w"]) == JSON.stringify(before["w"]) and int(after["m"]) == int(before["m"]):
		return
	undo_stack.append(before)
	if undo_stack.size() > 10:
		undo_stack.pop_front()
	hud.on_tool()


func undo() -> void:
	if undo_stack.is_empty():
		toast("Нічого скасовувати")
		return
	var st: Dictionary = undo_stack.pop_back()
	var lv_keep := world.cur_lv
	for s in sims:
		s.cancel_all()
	for v in visitors:
		v.cancel_all()
	world.from_dict(st["w"])
	money = int(st["m"])
	set_view_level(lv_keep)
	sel_furn = null
	world.show_sel(null)
	toast("Скасовано")
	hud.on_tool()


func _ensure_grid() -> void:
	if grid_mi != null:
		return
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	for x in range(0, world.GW + 1):
		im.surface_add_vertex(Vector3(float(x), 0, 0))
		im.surface_add_vertex(Vector3(float(x), 0, float(world.GH)))
	for z in range(0, world.GH + 1):
		im.surface_add_vertex(Vector3(0, 0, float(z)))
		im.surface_add_vertex(Vector3(float(world.GW), 0, float(z)))
	im.surface_end()
	grid_mi = MeshInstance3D.new()
	grid_mi.mesh = im
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.albedo_color = Color(1, 1, 1, 0.22)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	grid_mi.material_override = gm
	grid_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grid_mi)


func update_grid() -> void:
	_ensure_grid()
	grid_mi.visible = mode != "live"
	grid_mi.position.y = float(world.cur_lv) * World.LEVEL_H + (0.23 if world.cur_lv == 0 else 0.03)
