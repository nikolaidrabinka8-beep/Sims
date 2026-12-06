extends RefCounted
## Будівники ділянок: готові будинки й громадські місця.

const Catalog = preload("res://scripts/catalog.gd")


static var failed: Array = []


static func put(W: Node3D, id: String, x: int, z: int, rot: int) -> bool:
	if not Catalog.ITEMS.has(id):
		failed.append("%s?" % id)
		return false
	if W.can_place(id, x, z, rot):
		W.place(id, x, z, rot, Color.WHITE)
		return true
	failed.append("%s@%d,%d" % [id, x, z])
	return false


static func shell(W: Node3D, x0: int, z0: int, x1: int, z1: int, floor_t: String) -> void:
	for x in range(x0, x1):
		W.set_edge(Vector3i(x, 0, z0), "wall", 0)
		W.set_edge(Vector3i(x, 0, z1), "wall", 0)
	for z in range(z0, z1):
		W.set_edge(Vector3i(x0, 1, z), "wall", 0)
		W.set_edge(Vector3i(x1, 1, z), "wall", 0)
	for z in range(z0, z1):
		for x in range(x0, x1):
			W.set_floor(Vector2i(x, z), floor_t)


static func windows(W: Node3D, keys: Array) -> void:
	for k in keys:
		W.set_edge(k, "window", 0)


## Об'єкт на стіні: o — орієнтація (0 вздовж x, 1 вздовж z), line — координата лінії, p — позиція вздовж неї.
static func obj(W: Node3D, o: int, line: int, p: float, kind: String, st: int) -> void:
	W.add_obj(o, line, p, kind, st)


## Масив [o, line, p, стиль] -> вікна різних стилів.
static func wins(W: Node3D, list: Array) -> void:
	for a in list:
		W.add_obj(int(a[0]), int(a[1]), float(a[2]), "window", int(a[3]))


static func finish(W: Node3D) -> void:
	W.fix_bad_furniture()
	W.rebuild_floors()
	if W.public_lot:
		W.roofs.clear()
	else:
		W.auto_roofs()
	W._update_roof()


static func build(W: Node3D, lot: Dictionary) -> void:
	match str(lot.get("built", lot["kind"])):
		"cozy":
			house_cozy(W, 0, 0)
		"studio":
			house_studio(W)
		"family":
			house_cozy(W, 6, 3)
			garden(W, 40, 32)
		"park":
			park(W)
		"shop":
			shop(W)
		"gym":
			gym(W)
		"cafe":
			cafe(W)
		"hospital":
			hospital(W)
	finish(W)


static func house_cozy(W: Node3D, ox: int, oz: int) -> void:
	for x in range(8, 22):
		W.set_edge(Vector3i(x + ox, 0, 6 + oz), "wall", 0)
		W.set_edge(Vector3i(x + ox, 0, 16 + oz), "wall", 0)
	for z in range(6, 16):
		W.set_edge(Vector3i(8 + ox, 1, z + oz), "wall", 0)
		W.set_edge(Vector3i(22 + ox, 1, z + oz), "wall", 0)
	for z in range(6, 11):
		W.set_edge(Vector3i(14 + ox, 1, z + oz), "wall", 1)
		W.set_edge(Vector3i(18 + ox, 1, z + oz), "wall", 1)
	for x in range(8, 18):
		W.set_edge(Vector3i(x + ox, 0, 11 + oz), "wall", 1)
	# двері: спальня-вітальня, ванна-вітальня, подвійний вхід з півдня
	obj(W, 0, 11 + oz, 11.5 + ox, "door", 2)
	obj(W, 0, 11 + oz, 15.5 + ox, "door", 4)
	obj(W, 0, 16 + oz, 15.0 + ox, "door", 9)
	# вікна у довільних місцях стін
	wins(W, [[0, 6 + oz, 10.5 + ox, 1], [0, 6 + oz, 16.0 + ox, 3], [0, 6 + oz, 20.0 + ox, 2],
		[0, 16 + oz, 10.5 + ox, 2], [0, 16 + oz, 12.5 + ox, 1], [0, 16 + oz, 19.5 + ox, 1],
		[1, 22 + ox, 8.5 + oz, 1], [1, 22 + ox, 13.0 + oz, 2], [1, 8 + ox, 8.5 + oz, 1], [1, 8 + ox, 13.5 + oz, 2]])
	for z in range(6, 16):
		for x in range(8, 22):
			var ty := "wood"
			if x >= 14 and x <= 17 and z <= 10:
				ty = "tile"
			elif x >= 18 and z >= 11:
				ty = "tile"
			W.set_floor(Vector2i(x + ox, z + oz), ty)
	# веранда з колонами
	for z in range(17, 19):
		for x in range(13, 18):
			W.set_floor(Vector2i(x + ox, z + oz), "wood")
	for cx in [13, 18]:
		if W.can_place("column_p", cx + ox, 18 + oz, 0):
			W.place("column_p", cx + ox, 18 + oz, 0, Color.WHITE, -1, Vector2(-0.5, -0.5))
	W.rebuild_floors()
	var items := [
		# спальня
		["bed_p_king", 8, 6, 0], ["nightstand_p_1", 10, 6, 0], ["dresser_p_2", 11, 6, 0], ["wardrobe", 13, 6, 0],
		["rug_p_1", 9, 8, 0], ["lamp_p_ceil_6", 10, 8, 0], ["plant_p_3", 12, 10, 0],
		# ванна
		["toilet_p", 14, 6, 0], ["sink_p_bath", 15, 6, 0], ["washer_p", 16, 6, 0], ["bathtub_p", 17, 6, 0],
		["bin_p_3", 14, 9, 0], ["lamp_p_ceil_2", 15, 8, 0],
		# вітальня
		["tv", 9, 11, 0], ["sofa_p_large", 9, 15, 2], ["rug_p_round", 10, 13, 0], ["fireplace_p", 12, 11, 0],
		["table_p_round_1", 14, 13, 0], ["chair_p_1", 14, 12, 0], ["chair_p_1", 14, 14, 2], ["chair_p_1", 13, 13, 1],
		["lamp_p_ceil_4", 11, 13, 0], ["lamp_p_floor_2", 8, 14, 0], ["plant_p_4", 8, 11, 0],
		# кухня
		["stove_p", 21, 12, 3], ["sink_p_kitchen", 21, 13, 3], ["counter", 21, 14, 3], ["fridge_p", 21, 15, 3],
		["table_p_round_2", 19, 13, 0], ["chair_p_2", 19, 12, 0], ["chair_p_2", 19, 14, 2], ["lamp_p_ceil_3", 19, 13, 0],
		# кабінет
		["desk", 19, 7, 0], ["office_chair", 19, 8, 2], ["shelf_p_large", 21, 7, 3], ["lamp_p_ceil_7", 19, 9, 0],
		["guitar", 20, 10, 0], ["plant_p_5", 18, 10, 0],
	]
	for it in items:
		put(W, str(it[0]), int(it[1]) + ox, int(it[2]) + oz, int(it[3]))


static func house_studio(W: Node3D) -> void:
	shell(W, 3, 3, 17, 12, "wood")
	for z in range(3, 7):
		for x in range(3, 8):
			W.set_floor(Vector2i(x, z), "tile")
	for x in range(3, 8):
		W.set_edge(Vector3i(x, 0, 7), "wall", 1)
	for z in range(3, 7):
		W.set_edge(Vector3i(8, 1, z), "wall", 1)
	obj(W, 0, 7, 5.5, "door", 3)
	obj(W, 0, 12, 10.0, "door", 10)
	wins(W, [[0, 3, 11.5, 1], [0, 3, 14.5, 3], [1, 17, 7.5, 2], [1, 3, 10.0, 1], [0, 12, 14.5, 2], [0, 12, 5.5, 1]])
	W.rebuild_floors()
	var items := [
		["toilet_p", 3, 3, 0], ["sink_p_bath", 4, 3, 0], ["bathtub_p", 6, 3, 0], ["lamp_p_ceil_2", 5, 5, 0],
		["bed_p_single", 14, 3, 0], ["nightstand_p_2", 13, 3, 0], ["dresser_p_1", 10, 3, 0], ["wardrobe", 11, 3, 0],
		["stove_p", 16, 8, 3], ["sink_p_kitchen", 16, 9, 3], ["fridge_p", 16, 10, 3],
		["sofa_p_medium", 4, 10, 2], ["tv", 5, 8, 0], ["rug_p_round", 5, 9, 0], ["table_p_round_1", 11, 8, 0],
		["chair_p_stool", 11, 7, 0], ["chair_p_stool", 11, 9, 2], ["lamp_p_ceil_5", 11, 6, 0], ["lamp_p_ceil_6", 6, 9, 0],
		["lamp_p_floor_1", 8, 11, 0], ["plant_p_4", 9, 4, 0], ["plant_p_cactus", 12, 11, 0],
	]
	for it in items:
		put(W, str(it[0]), int(it[1]), int(it[2]), int(it[3]))


static func garden(W: Node3D, gw: int, gh: int) -> void:
	for p in [[3, 3], [36, 3], [3, 28], [36, 28], [20, 29], [10, 29], [30, 29]]:
		W.add_tree(float(p[0]), float(p[1]), 1.0)
	for p in [["planter_1", 8, 1], ["planter_2", 12, 1], ["planter_3", 30, 1], ["plant3", 33, 2], ["planter_4", 6, 29]]:
		put(W, str(p[0]), int(p[1]), int(p[2]), 0)
	for x in range(18, 21):
		for z in range(24, 30):
			W.set_floor(Vector2i(x, z), "stone")


static func park(W: Node3D) -> void:
	var gw: int = W.GW
	var gh: int = W.GH
	var cx := gw / 2
	var cz := gh / 2
	for x in range(0, gw):
		W.set_floor(Vector2i(x, cz), "stone")
		W.set_floor(Vector2i(x, cz + 1), "stone")
	for z in range(0, gh):
		W.set_floor(Vector2i(cx, z), "stone")
		W.set_floor(Vector2i(cx + 1, z), "stone")
	W.rebuild_floors()
	for p in [[3, 3], [8, 5], [14, 3], [30, 4], [38, 3], [4, 12], [40, 14], [6, 28], [14, 30], [32, 29], [39, 27], [26, 5], [12, 14], [34, 12]]:
		W.add_tree(float(p[0]), float(p[1]), 1.1)
	# лавки уздовж доріжок
	for p in [[cx - 6, cz - 1, 2], [cx + 5, cz - 1, 2], [cx - 6, cz + 3, 0], [cx + 5, cz + 3, 0], [cx - 3, cz - 8, 0], [cx - 3, cz + 7, 2]]:
		put(W, "sofa_2", int(p[0]), int(p[1]), int(p[2]))
	# пікнік
	for p in [[6, cz + 6], [cx + 10, cz - 9]]:
		put(W, "table", int(p[0]), int(p[1]), 0)
		put(W, "chair_1", int(p[0]), int(p[1]) - 1, 0)
		put(W, "chair_2", int(p[0]) + 1, int(p[1]) + 2, 2)
	# хобі: ставок, грядки, мольберт, піаніно
	put(W, "pond", cx - 13, cz - 9, 0)
	put(W, "pond", cx - 13, cz - 6, 0)
	put(W, "garden_bed", 4, cz + 3, 0)
	put(W, "garden_bed", 4, cz + 5, 0)
	put(W, "easel", cx + 13, cz - 5, 0)
	put(W, "piano", cx - 14, cz + 6, 0)
	# спортмайданчик
	put(W, "gym_4", cx + 6, cz + 6, 0)
	put(W, "gym_4", cx + 9, cz + 6, 0)
	put(W, "gym_3", cx + 6, cz + 10, 0)
	put(W, "gym_5", cx + 8, cz + 10, 0)
	put(W, "gym_6", cx + 11, cz + 10, 0)
	put(W, "music_2", cx - 8, cz + 10, 0)
	put(W, "music_5", cx - 10, cz + 10, 0)
	for p in [["planter_1", cx - 2, cz - 4], ["planter_2", cx + 3, cz - 4], ["plant", cx - 2, cz + 5], ["plant3", cx + 3, cz + 5], ["planter_4", 4, 4], ["planter_3", gw - 5, 4]]:
		put(W, str(p[0]), int(p[1]), int(p[2]), 0)


static func shop(W: Node3D) -> void:
	var gw: int = W.GW
	var gh: int = W.GH
	shell(W, 3, 3, gw - 3, gh - 4, "tile")
	var dx := gw / 2
	obj(W, 0, gh - 4, float(dx), "door", 9)
	var wk: Array = []
	for x in range(6, gw - 5, 5):
		wk.append([0, 3, float(x) + 0.5, 2])
	for x in range(8, gw - 6, 6):
		wk.append([0, gh - 4, float(x), 2 if x % 12 == 0 else 1])
	wk.append([1, 3, 10.5, 1])
	wk.append([1, gw - 3, 10.5, 1])
	wins(W, wk)
	W.rebuild_floors()
	# холодильники й продукти вздовж задньої стіни
	var x := 5
	while x < gw - 6:
		put(W, "fridge_2", x, 3, 0)
		x += 2
	# стелажі з товарами
	for row in [8, 12]:
		for sx in range(6, gw - 8, 4):
			put(W, "shelf_1", sx, row, 0)
			put(W, "kitem_" + str(1 + (sx + row) % 11), sx + 1, row, 0)
	# каса
	put(W, "counter", dx - 3, gh - 8, 0)
	put(W, "counter", dx + 2, gh - 8, 0)
	# одяг
	put(W, "wardrobe_2", gw - 8, 4, 0)
	put(W, "jacket_1", gw - 10, 7, 0)
	put(W, "wardrobe", gw - 6, 4, 0)
	put(W, "plant", 4, gh - 6, 0)
	put(W, "plant3", gw - 5, gh - 6, 0)
	put(W, "floorlamp_1", 5, 6, 0)


static func gym(W: Node3D) -> void:
	var gw: int = W.GW
	var gh: int = W.GH
	shell(W, 3, 3, gw - 3, gh - 4, "wood")
	obj(W, 0, gh - 4, float(gw / 2), "door", 9)
	var wk: Array = []
	for x in range(6, gw - 12, 4):
		wk.append([0, 3, float(x) + 0.5, 2])
	for x in range(8, gw - 6, 6):
		wk.append([0, gh - 4, float(x), 1])
	wins(W, wk)
	# роздягальня з душем
	for x in range(gw - 9, gw - 3):
		W.set_edge(Vector3i(x, 0, 9), "wall", 1)
	for z in range(3, 9):
		W.set_edge(Vector3i(gw - 9, 1, z), "wall", 1)
		for x in range(gw - 9, gw - 3):
			W.set_floor(Vector2i(x, z), "tile")
	obj(W, 0, 9, float(gw - 6) + 0.5, "door", 3)
	W.rebuild_floors()
	put(W, "bath_7", gw - 8, 3, 0)
	put(W, "bath_7", gw - 6, 3, 0)
	put(W, "toilet", gw - 4, 3, 0)
	put(W, "sink", gw - 5, 3, 0)
	for p in [["gym_4", 5, 4], ["gym_4", 8, 4], ["gym_4", 11, 4], ["gym_1", 5, 10], ["gym_1", 8, 10], ["gym_3", 12, 10], ["gym_5", 14, 10], ["gym_6", 16, 10], ["gym_7", 18, 10], ["gym_8", 20, 10]]:
		put(W, str(p[0]), int(p[1]), int(p[2]), 0)
	put(W, "music_5", 6, 14, 0)
	put(W, "music_5", gw - 14, 14, 0)
	put(W, "music_3", 10, 14, 0)
	put(W, "sofa_3", gw / 2 - 1, gh - 7, 2)
	put(W, "plant", 4, gh - 6, 0)
	put(W, "plant3", gw - 5, gh - 6, 0)


static func cafe(W: Node3D) -> void:
	var gw: int = W.GW
	var gh: int = W.GH
	shell(W, 3, 3, gw - 3, gh - 3, "wood")
	obj(W, 0, gh - 3, float(gw / 2), "door", 10)
	var wk: Array = []
	for x in range(6, gw - 5, 5):
		wk.append([0, 3, float(x) + 0.5, 2])
	for x in range(8, gw - 6, 5):
		wk.append([0, gh - 3, float(x), 1])
	wk.append([1, 3, 9.5, 1])
	wk.append([1, gw - 3, 9.5, 1])
	wins(W, wk)
	W.rebuild_floors()
	put(W, "counter", 5, 4, 0)
	put(W, "counter", 7, 4, 0)
	put(W, "stove", 9, 4, 0)
	put(W, "fridge_2", 11, 4, 0)
	put(W, "fridge", 13, 4, 0)
	for p in [[6, 9], [11, 9], [16, 9], [6, 13], [11, 13], [16, 13]]:
		put(W, "ktable_1", int(p[0]), int(p[1]), 0)
		put(W, "chair_1", int(p[0]), int(p[1]) - 1, 0)
		put(W, "chair_2", int(p[0]), int(p[1]) + 1, 2)
	put(W, "ctable_1", gw - 7, 6, 0)
	put(W, "armchair_5", gw - 8, 8, 2)
	put(W, "sofa_3", gw - 8, 4, 0)
	put(W, "floorlamp_1", gw - 5, 4, 0)
	put(W, "plant", 4, gh - 5, 0)
	put(W, "plant3", gw - 5, gh - 5, 0)
	put(W, "music_5", gw - 5, 12, 0)
	put(W, "picture_1", 18, 3, 0)


## Точки лікарні для пацієнтів: очікування, кабінети, палата.
static func hospital_spots() -> Dictionary:
	return {
		"wait": [Vector2i(6, 23), Vector2i(8, 23), Vector2i(29, 23), Vector2i(31, 23), Vector2i(13, 22), Vector2i(25, 22)],
		"exam": [Vector2i(7, 6), Vector2i(18, 6)],
		"ward": [Vector2i(27, 6), Vector2i(30, 6), Vector2i(33, 6), Vector2i(36, 6)],
	}


static func hospital(W: Node3D) -> void:
	var gw: int = W.GW
	var gh: int = W.GH
	shell(W, 3, 3, gw - 3, gh - 4, "tile")
	# перегородка між кабінетами/палатою і холом
	for x in range(3, gw - 3):
		W.set_edge(Vector3i(x, 0, 11), "wall", 0)
	for z in range(3, 11):
		W.set_edge(Vector3i(14, 1, z), "wall", 0)
		W.set_edge(Vector3i(25, 1, z), "wall", 0)
	obj(W, 0, 11, 8.5, "door", 3)
	obj(W, 0, 11, 19.5, "door", 3)
	obj(W, 0, 11, 31.0, "door", 9)
	obj(W, 0, gh - 4, 20.0, "door", 9)
	wins(W, [[0, 3, 6.5, 1], [0, 3, 19.5, 1], [0, 3, 30.0, 2], [0, 3, 34.5, 1],
		[0, gh - 4, 12.0, 2], [0, gh - 4, 28.0, 2], [0, gh - 4, 6.0, 1], [0, gh - 4, 34.0, 1],
		[1, 3, 18.0, 2], [1, gw - 3, 18.0, 2], [1, 3, 22.0, 1], [1, gw - 3, 22.0, 1]])
	W.rebuild_floors()
	var items := [
		# кабінет 1
		["bed_p_single", 5, 3, 0], ["nightstand_p_1", 7, 3, 0], ["shelf_p_large", 10, 3, 0], ["sink_p_bath", 12, 3, 0],
		["desk", 9, 10, 2], ["office_chair", 9, 9, 0], ["lamp_p_ceil_4", 8, 6, 0], ["plant_p_3", 4, 9, 0],
		# кабінет 2
		["bed_p_single", 16, 3, 0], ["nightstand_p_1", 18, 3, 0], ["shelf_p_large", 21, 3, 0], ["sink_p_bath", 23, 3, 0],
		["desk", 20, 10, 2], ["office_chair", 20, 9, 0], ["lamp_p_ceil_4", 19, 6, 0], ["plant_p_3", 15, 9, 0],
		# палата
		["bed_p_single", 26, 3, 0], ["bed_p_single", 29, 3, 0], ["bed_p_single", 32, 3, 0], ["bed_p_single", 35, 3, 0],
		["nightstand_p_2", 27, 3, 0], ["nightstand_p_2", 30, 3, 0], ["nightstand_p_2", 33, 3, 0],
		["lamp_p_ceil_6", 28, 8, 0], ["lamp_p_ceil_6", 34, 8, 0], ["plant_p_4", 26, 9, 0],
		# хол: реєстратура й очікування
		["table_p_large", 18, 17, 0], ["office_chair", 18, 16, 0], ["lamp_p_ceil_6", 20, 14, 0],
		["sofa_p_large", 5, 25, 2], ["sofa_p_large", 9, 25, 2], ["sofa_p_large", 28, 25, 2], ["sofa_p_large", 32, 25, 2],
		["plant_p_4", 4, 12, 0], ["plant_p_4", 35, 12, 0], ["fridge_p", 35, 17, 3], ["washer_p", 35, 19, 3],
		["lamp_p_ceil_5", 12, 20, 0], ["lamp_p_ceil_5", 27, 20, 0], ["lamp_p_ceil_6", 20, 22, 0],
		["bin_p_2", 14, 24, 0], ["bin_p_2", 26, 24, 0], ["toilet_p", 4, 17, 1], ["sink_p_bath", 4, 19, 1],
	]
	for it in items:
		put(W, str(it[0]), int(it[1]), int(it[2]), int(it[3]))
