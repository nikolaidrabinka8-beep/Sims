extends RefCounted
## Будівники ділянок: готові будинки й громадські місця.

const Catalog = preload("res://scripts/catalog.gd")


static func put(W: Node3D, id: String, x: int, z: int, rot: int) -> bool:
	if not Catalog.ITEMS.has(id):
		return false
	if W.can_place(id, x, z, rot):
		W.place(id, x, z, rot, Color.WHITE)
		return true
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
	W.set_edge(Vector3i(11 + ox, 0, 11 + oz), "door", 1)
	W.set_edge(Vector3i(15 + ox, 0, 11 + oz), "door", 1)
	W.set_edge(Vector3i(15 + ox, 0, 16 + oz), "door", 0)
	for k in [Vector3i(10, 0, 6), Vector3i(16, 0, 6), Vector3i(20, 0, 6), Vector3i(10, 0, 16), Vector3i(19, 0, 16), Vector3i(22, 1, 9), Vector3i(22, 1, 13), Vector3i(8, 1, 13)]:
		W.set_edge(Vector3i(k.x + ox, k.y, k.z + oz), "window", 0)
	for z in range(6, 16):
		for x in range(8, 22):
			var ty := "wood"
			if x >= 14 and x <= 17 and z <= 10:
				ty = "tile"
			elif x >= 18 and z >= 11:
				ty = "tile"
			W.set_floor(Vector2i(x + ox, z + oz), ty)
	W.rebuild_floors()
	var items := [
		["bed", 8, 6, 0], ["nightstand", 10, 6, 0], ["wardrobe", 12, 6, 0],
		["toilet", 14, 6, 0], ["sink", 15, 6, 0], ["bath_7", 16, 6, 0], ["bathtub", 17, 6, 0],
		["tv", 9, 11, 0], ["sofa", 9, 14, 2], ["armchair", 12, 13, 2], ["table", 14, 13, 0],
		["stove", 21, 12, 3], ["counter", 21, 13, 3], ["fridge", 21, 15, 3],
		["desk", 19, 7, 0], ["office_chair", 19, 8, 2], ["bookshelf", 21, 6, 3],
		["lamp", 8, 10, 0], ["plant", 13, 12, 0], ["guitar", 20, 10, 0],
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
	W.set_edge(Vector3i(5, 0, 7), "door", 1)
	W.set_edge(Vector3i(10, 0, 12), "door", 0)
	windows(W, [Vector3i(11, 0, 3), Vector3i(14, 0, 3), Vector3i(17, 1, 7), Vector3i(3, 1, 10)])
	W.rebuild_floors()
	var items := [
		["toilet", 3, 3, 0], ["sink", 4, 3, 0], ["bath_7", 5, 3, 0],
		["bed", 14, 3, 0], ["nightstand", 12, 3, 0], ["wardrobe", 10, 3, 0],
		["stove", 16, 8, 3], ["counter", 16, 9, 3], ["fridge", 16, 10, 3],
		["sofa", 5, 10, 2], ["tv", 5, 8, 0], ["table", 10, 8, 0], ["chair_1", 10, 10, 2],
		["lamp", 8, 11, 0], ["plant", 9, 4, 0],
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
	W.set_edge(Vector3i(dx, 0, gh - 4), "door", 0)
	var wk: Array = []
	for x in range(6, gw - 5, 5):
		wk.append(Vector3i(x, 0, 3))
	wk.append(Vector3i(3, 1, 10))
	wk.append(Vector3i(gw - 3, 1, 10))
	windows(W, wk)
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
	W.set_edge(Vector3i(gw / 2, 0, gh - 4), "door", 0)
	var wk: Array = []
	for x in range(6, gw - 5, 5):
		wk.append(Vector3i(x, 0, 3))
	windows(W, wk)
	# роздягальня з душем
	for x in range(gw - 9, gw - 3):
		W.set_edge(Vector3i(x, 0, 9), "wall", 1)
	for z in range(3, 9):
		W.set_edge(Vector3i(gw - 9, 1, z), "wall", 1)
		for x in range(gw - 9, gw - 3):
			W.set_floor(Vector2i(x, z), "tile")
	W.set_edge(Vector3i(gw - 6, 0, 9), "door", 1)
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
	W.set_edge(Vector3i(gw / 2, 0, gh - 3), "door", 0)
	var wk: Array = []
	for x in range(6, gw - 5, 5):
		wk.append(Vector3i(x, 0, 3))
	wk.append(Vector3i(3, 1, 9))
	wk.append(Vector3i(gw - 3, 1, 9))
	windows(W, wk)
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
