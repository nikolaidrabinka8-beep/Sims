extends Node3D
## Ділянка: підлога, стіни, меблі, сітка проходів.

const Data = preload("res://scripts/data.gd")
const Catalog = preload("res://scripts/catalog.gd")
const Furn = preload("res://scripts/furn.gd")
var GW := 32
var GH := 26
var public_lot := false
var lot_kind := "empty"
var ground_root: Node3D = null
var ground_big: MeshInstance3D = null
var ground_lot: MeshInstance3D = null
var season_cols: Array = [Color("6f9a5a"), Color("7fae66")]
const WALL_H := 2.6
const WALL_T := 0.12
const DOOR_FILES := ["door_s1", "door_s2", "door_s3", "door_s4", "door_s5", "door_s6", "door_s7", "door_s8"]
## файл, масштаб, висота підвіконня, ширина й висота моделі (до масштабу)
const WIN_STYLES := [["win_small", 0.92, 0.85, 0.928, 1.238], ["win_large", 0.46, 1.0, 1.832, 1.698], ["win_round", 0.93, 0.55, 0.906, 1.55]]
static var _edge_scenes: Dictionary = {}
var door_t := 0.0
var door_moving: Dictionary = {}


static func _edge_scene(nm: String) -> PackedScene:
	if not _edge_scenes.has(nm):
		var p := "res://assets/models/hp/%s.glb" % nm
		_edge_scenes[nm] = load(p) if ResourceLoader.exists(p) else null
	return _edge_scenes[nm]

const FLOOR_TYPES := {
	"wood": {"name": "Паркет", "color": Color("b9895a"), "price": 6},
	"tile": {"name": "Плитка", "color": Color("c4d2dc"), "price": 8},
	"carpet": {"name": "Килимове", "color": Color("9a4a52"), "price": 7},
	"stone": {"name": "Камінь", "color": Color("8a8a90"), "price": 7},
	"lawn": {"name": "Двір", "color": Color("a89a78"), "price": 3},
}
const WALL_COLORS := [Color("efe6d6"), Color("d9c7a3"), Color("b8d0e0"), Color("c9e0c0"), Color("e0b8b8"), Color("9a8ab8"), Color("6a7a8a"), Color("2f3a4a")]
const SURFACE := {"table": 0.75, "desk": 0.75, "counter": 0.9, "ktable_1": 0.9, "nightstand": 0.61, "dresser": 1.06,
	"cabinet_2": 0.82, "cabinet_3": 0.65, "cabinet_4": 0.43, "shelf_1": 1.2, "shelf_2": 0.9, "shelf_3": 0.92, "tv": 0.55, "desk_2": 0.81, "ctable_1": 0.5, "dresser_2": 1.01, "kcab_1": 1.14, "washer_1": 0.85, "hamper_1": 0.71}
const FOUND_H := 0.2
const SLOT_OFF := 0.22
const SMALL_PREFIX := ["books_", "kitem_", "prop_", "planter_", "lamp_", "pillow_", "music_1", "music_2", "music_3", "bath_1", "bath_2", "bath_3", "bath_6", "med_1", "med_3", "med_4", "gym_3", "gym_5", "shelf_4", "micro_", "tv_", "glass_", "bottle_", "ketchup_", "fruit_", "plunger_", "camera_", "towel_", "gym_6", "gym_7", "gym_8"]
const SMALL_IDS := ["plant", "plant2", "plant3", "table_lamp"]

var floors := {}
var edges := {}
var furn: Array = []
var occ := {}
var tops := {}
var walls_mode := 0
var astar := AStar2D.new()
var nav_dirty := true
var floor_mi := {}
var wall_nodes := {}
var wobj := {}
var obj_nodes := {}
var pick_u := 0.0
const DBL_BASE := {9: 1, 10: 4}
var furn_root: Node3D
var wall_root: Node3D
var floor_root: Node3D
var sel_mark: MeshInstance3D
var lamp_lights: Array = []
var mat_cache := {}
var night := 0.0
const LEVEL_H := 2.8
const MAX_LEVELS := 2
var lvls: Array = []
var cur_lv := 0
var roof_style := 0
var roof_hm := 1.0
var plat := {}
const PLAT_STEP := 0.2
const PLAT_MAX := 3
var roof_ov := 0.45
const ROOF_NAMES := ["двосхилий", "вальмовий", "плоский", "односхилий", "без даху"]
var roof_mi: MeshInstance3D
var roofs: Array = []
var loading := false
var _lv_stack: Array = []


func _ready() -> void:
	for i in MAX_LEVELS:
		var root := Node3D.new()
		root.position.y = float(i) * LEVEL_H
		add_child(root)
		var fr := Node3D.new()
		root.add_child(fr)
		var wr := Node3D.new()
		root.add_child(wr)
		var fu := Node3D.new()
		root.add_child(fu)
		var ur := Node3D.new()
		root.add_child(ur)
		lvls.append({"root": root, "floors": {}, "edges": {}, "furn": [], "occ": {}, "tops": {}, "wall_nodes": {}, "wobj": {}, "obj_nodes": {}, "floor_mi": {},
			"astar": AStar2D.new(), "nav_dirty": true, "floor_root": fr, "wall_root": wr, "furn_root": fu, "unit_root": ur})
	_bind(0)
	_build_ground()
	sel_mark = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1, 0.04, 1)
	sel_mark.mesh = bm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.3, 0.8, 1.0, 0.5)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sel_mark.material_override = sm
	sel_mark.visible = false
	add_child(sel_mark)


# ============================================================ РІВНІ (ПОВЕРХИ)

func _bind(i: int) -> void:
	if not lvls.is_empty() and cur_lv < lvls.size():
		lvls[cur_lv]["nav_dirty"] = nav_dirty
	cur_lv = i
	var d: Dictionary = lvls[i]
	floors = d["floors"]
	edges = d["edges"]
	furn = d["furn"]
	occ = d["occ"]
	tops = d["tops"]
	wall_nodes = d["wall_nodes"]
	wobj = d["wobj"]
	obj_nodes = d["obj_nodes"]
	floor_mi = d["floor_mi"]
	astar = d["astar"]
	nav_dirty = bool(d["nav_dirty"])
	floor_root = d["floor_root"]
	wall_root = d["wall_root"]
	furn_root = d["furn_root"]


func push_level(i: int) -> void:
	_lv_stack.append(cur_lv)
	if i != cur_lv:
		_bind(i)


func pop_level() -> void:
	var p: int = _lv_stack.pop_back()
	if p != cur_lv:
		_bind(p)


func unit_root(i: int) -> Node3D:
	return lvls[i]["unit_root"]


func set_view(i: int) -> void:
	i = clampi(i, 0, MAX_LEVELS - 1)
	_bind(i)
	for j in lvls.size():
		(lvls[j]["root"] as Node3D).visible = j <= i
	sel_mark.visible = false
	_update_roof()


func top_level() -> int:
	var t := 0
	for i in lvls.size():
		if not (lvls[i]["floors"] as Dictionary).is_empty():
			t = i
	return t


func stairs_info(f: Furn) -> Dictionary:
	var d := front_dir(f.rot)
	var landing := Vector2i(f.x0 + (f.nx if d.x > 0 else (-1 if d.x < 0 else 0)), f.z0 + (f.nz if d.y > 0 else (-1 if d.y < 0 else 0)))
	var entry := Vector2i(f.x0 + (-1 if d.x > 0 else (f.nx if d.x < 0 else 0)), f.z0 + (-1 if d.y > 0 else (f.nz if d.y < 0 else 0)))
	return {"entry": entry, "landing": landing}


func find_stairs(level: int) -> Furn:
	# сходи, що ведуть між level і level+1 (розташовані на нижчому рівні)
	var lo: int = mini(level, 1)
	for f: Furn in (lvls[lo]["furn"] as Array):
		if str(f.id) == "stairs":
			return f
	return null


func auto_roofs() -> void:
	# стартові будинки: готовий дах над верхнім поверхом (гравець будує свій сам)
	roofs.clear()
	var top := top_level()
	var fl: Dictionary = lvls[top]["floors"]
	var seen := {}
	for t0 in fl:
		if seen.has(t0):
			continue
		var x0 := 999
		var x1 := -999
		var z0 := 999
		var z1 := -999
		var stack: Array = [t0]
		seen[t0] = true
		while not stack.is_empty():
			var tt: Vector2i = stack.pop_back()
			x0 = mini(x0, tt.x)
			x1 = maxi(x1, tt.x)
			z0 = mini(z0, tt.y)
			z1 = maxi(z1, tt.y)
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nt: Vector2i = tt + (d as Vector2i)
				if fl.has(nt) and not seen.has(nt):
					seen[nt] = true
					stack.append(nt)
		roofs.append({"x0": x0, "z0": z0, "x1": x1, "z1": z1, "lv": top, "st": roof_style})
	_update_roof()


func change_plat(t: Vector2i, dlt: int) -> bool:
	if cur_lv != 0 or not floors.has(t) or str(floors[t]) == "lawn":
		return false
	var v := clampi(int(plat.get(t, 0)) + dlt, 0, PLAT_MAX)
	if v == int(plat.get(t, 0)):
		return false
	plat[t] = v
	_floors_dirty = true
	return true


func add_roof(x0: int, z0: int, x1: int, z1: int, lv: int, st: int) -> void:
	roofs.append({"x0": x0, "z0": z0, "x1": x1, "z1": z1, "lv": lv, "st": st, "hm": roof_hm, "ov": roof_ov})
	_update_roof()


func remove_roofs_in(x0: int, z0: int, x1: int, z1: int, lv: int) -> int:
	var n := 0
	for r in roofs.duplicate():
		if int(r["lv"]) != lv:
			continue
		if int(r["x1"]) < x0 or int(r["x0"]) > x1 or int(r["z1"]) < z0 or int(r["z0"]) > z1:
			continue
		roofs.erase(r)
		n += 1
	_update_roof()
	return n


func _roof_wall_h(r: Dictionary) -> float:
	var best := 0.0
	var ed: Dictionary = lvls[int(r["lv"])]["edges"]
	for k in ed:
		var kk: Vector3i = k
		var inside := false
		if kk.y == 0:
			inside = kk.x >= int(r["x0"]) and kk.x <= int(r["x1"]) and kk.z >= int(r["z0"]) and kk.z <= int(r["z1"]) + 1
		else:
			inside = kk.x >= int(r["x0"]) and kk.x <= int(r["x1"]) + 1 and kk.z >= int(r["z0"]) and kk.z <= int(r["z1"])
		if inside:
			best = maxf(best, float((ed[k] as Dictionary).get("h", WALL_H)))
	return best if best > 0.0 else WALL_H


func set_wall_h(x0: int, z0: int, x1: int, z1: int, h: float) -> int:
	var n := 0
	for k in edges.keys():
		var kk: Vector3i = k
		var inside := false
		if kk.y == 0:
			inside = kk.x >= x0 and kk.x <= x1 and kk.z >= z0 and kk.z <= z1 + 1
		else:
			inside = kk.x >= x0 and kk.x <= x1 + 1 and kk.z >= z0 and kk.z <= z1
		if inside and absf(float(edges[kk].get("h", WALL_H)) - h) > 0.01:
			edges[kk]["h"] = h
			_make_edge(kk)
			_remake_around(kk)
			n += 1
	if n > 0:
		_update_roof()
	return n


func _update_roof() -> void:
	if roof_mi != null:
		roof_mi.queue_free()
		roof_mi = null
	if roofs.is_empty() or walls_mode != 0:
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any := false
	var saved := roof_style
	for r in roofs:
		if int(r["lv"]) != cur_lv:
			continue
		var y0 := float(int(r["lv"])) * LEVEL_H + _roof_wall_h(r)
		roof_style = int(r["st"])
		if roof_style >= 4:
			continue
		_roof_gable(st, float(r["x0"]), float(int(r["x1"]) + 1), float(r["z0"]), float(int(r["z1"]) + 1), y0, float(r.get("hm", 1.0)), float(r.get("ov", 0.45)))
		any = true
	roof_style = saved
	if not any:
		return
	roof_mi = MeshInstance3D.new()
	roof_mi.mesh = st.commit()
	roof_mi.material_override = mat(Color("a8503c"), 0.8)
	add_child(roof_mi)


func _pt(ax: bool, u: float, y: float, v: float) -> Vector3:
	return Vector3(u, y, v) if ax else Vector3(v, y, u)


func _pn(ax: bool, nu: float, ny: float, nv: float) -> Vector3:
	return (Vector3(nu, ny, nv) if ax else Vector3(nv, ny, nu)).normalized()


func _roof_gable(st: SurfaceTool, bx0: float, bx1: float, bz0: float, bz1: float, y0: float, hm := 1.0, ov := 0.45) -> void:
	var ax := (bx1 - bx0) >= (bz1 - bz0)
	var a0 := (bx0 - ov) if ax else (bz0 - ov)
	var a1 := (bx1 + ov) if ax else (bz1 + ov)
	var b0 := (bz0 - ov) if ax else (bx0 - ov)
	var b1 := (bz1 + ov) if ax else (bx1 + ov)
	var half := (b1 - b0) / 2.0
	var mv := (b0 + b1) / 2.0
	var rh := minf(maxf(a1 - a0, b1 - b0) * 0.32, 2.2) * hm
	var yr := y0 + rh
	match roof_style:
		0:
			_quad(st, _pt(ax, a0, y0, b0), _pt(ax, a1, y0, b0), _pt(ax, a1, yr, mv), _pt(ax, a0, yr, mv), _pn(ax, 0, half, -rh))
			_quad(st, _pt(ax, a0, y0, b1), _pt(ax, a1, y0, b1), _pt(ax, a1, yr, mv), _pt(ax, a0, yr, mv), _pn(ax, 0, half, rh))
			_tri(st, _pt(ax, a0, y0, b0), _pt(ax, a0, y0, b1), _pt(ax, a0, yr, mv), _pn(ax, -1, 0, 0))
			_tri(st, _pt(ax, a1, y0, b0), _pt(ax, a1, y0, b1), _pt(ax, a1, yr, mv), _pn(ax, 1, 0, 0))
		1:
			var hh := minf(half * 0.9, 2.2) * hm
			yr = y0 + hh
			var r0 := a0 + half
			var r1 := a1 - half
			if r1 < r0:
				r0 = (a0 + a1) / 2.0
				r1 = r0
			_quad(st, _pt(ax, a0, y0, b0), _pt(ax, a1, y0, b0), _pt(ax, r1, yr, mv), _pt(ax, r0, yr, mv), _pn(ax, 0, half, -hh))
			_quad(st, _pt(ax, a0, y0, b1), _pt(ax, a1, y0, b1), _pt(ax, r1, yr, mv), _pt(ax, r0, yr, mv), _pn(ax, 0, half, hh))
			_tri(st, _pt(ax, a0, y0, b0), _pt(ax, a0, y0, b1), _pt(ax, r0, yr, mv), _pn(ax, -hh, half, 0))
			_tri(st, _pt(ax, a1, y0, b0), _pt(ax, a1, y0, b1), _pt(ax, r1, yr, mv), _pn(ax, hh, half, 0))
		2:
			_sbox(st, _pt(ax, a0 + 0.2, y0, b0 + 0.2), _pt(ax, a1 - 0.2, y0 + 0.22, b1 - 0.2))
		3:
			var yh := y0 + minf((b1 - b0) * 0.35, 1.6) * hm
			_quad(st, _pt(ax, a0, y0, b0), _pt(ax, a1, y0, b0), _pt(ax, a1, yh, b1), _pt(ax, a0, yh, b1), _pn(ax, 0, b1 - b0, -(yh - y0)))
			_quad(st, _pt(ax, a0, y0, b1), _pt(ax, a1, y0, b1), _pt(ax, a1, yh, b1), _pt(ax, a0, yh, b1), _pn(ax, 0, 0, 1))
			_tri(st, _pt(ax, a0, y0, b0), _pt(ax, a0, y0, b1), _pt(ax, a0, yh, b1), _pn(ax, -1, 0, 0))
			_tri(st, _pt(ax, a1, y0, b0), _pt(ax, a1, y0, b1), _pt(ax, a1, yh, b1), _pn(ax, 1, 0, 0))


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward: Vector3) -> void:
	var n := (b - a).cross(c - a)
	var v := [a, c, b] if n.dot(outward) > 0.0 else [a, b, c]
	for p in v:
		st.set_normal(outward)
		st.add_vertex(p)


func mat(c: Color, rough := 0.85) -> StandardMaterial3D:
	var key := c.to_html() + str(rough)
	if mat_cache.has(key):
		return mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	mat_cache[key] = m
	return m


func _box(parent: Node, size: Vector3, pos: Vector3, c: Color, shadow := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat(c)
	mi.position = pos
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func set_lot(w: int, h: int, kind: String) -> void:
	GW = w
	GH = h
	lot_kind = kind
	public_lot = kind == "park" or kind == "shop" or kind == "gym" or kind == "cafe" or kind == "hospital"
	for l in lvls:
		l["nav_dirty"] = true
	nav_dirty = true
	_floors_dirty = true
	_build_ground()


func add_tree(x: float, z: float, s: float) -> void:
	_tree(Vector3(x, 0, z), s)


## Колір трави залежить від пори року (великий фон і сама ділянка).
func set_season_tint(big: Color, lot: Color) -> void:
	season_cols = [big, lot]
	apply_season_tint()


func apply_season_tint() -> void:
	if ground_big != null and is_instance_valid(ground_big):
		ground_big.material_override = mat(season_cols[0])
	if ground_lot != null and is_instance_valid(ground_lot):
		ground_lot.material_override = mat(season_cols[1])


func _build_ground() -> void:
	if ground_root != null:
		ground_root.queue_free()
	ground_root = Node3D.new()
	add_child(ground_root)
	var cx := float(GW) / 2.0
	var cz := float(GH) / 2.0
	ground_big = _box(ground_root, Vector3(260, 0.2, 260), Vector3(cx, -0.1, cz), Color("6f9a5a"), false)
	ground_lot = _box(ground_root, Vector3(GW, 0.04, GH), Vector3(cx, 0.0, cz), Color("7fae66"), false)
	apply_season_tint()
	# тротуар і дорога
	_box(ground_root, Vector3(260, 0.05, 2.0), Vector3(cx, 0.02, GH + 1.0), Color("b5b2aa"), false)
	_box(ground_root, Vector3(260, 0.05, 7.0), Vector3(cx, 0.02, GH + 5.5), Color("46484e"), false)
	_box(ground_root, Vector3(260, 0.05, 2.0), Vector3(cx, 0.02, GH + 10.0), Color("b5b2aa"), false)
	for i in range(-6, 14):
		_box(ground_root, Vector3(2.0, 0.06, 0.18), Vector3(float(i) * 5.0, 0.03, GH + 5.5), Color("e8e0b0"), false)
	# огорожа ділянки
	var fc := Color("8a6a46")
	_box(ground_root, Vector3(GW, 0.5, 0.1), Vector3(cx, 0.25, -0.05), fc)
	_box(ground_root, Vector3(0.1, 0.5, GH), Vector3(-0.05, 0.25, cz), fc)
	_box(ground_root, Vector3(0.1, 0.5, GH), Vector3(GW + 0.05, 0.25, cz), fc)
	# дерева
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 26:
		var tx := rng.randf_range(-20.0, float(GW) + 20.0)
		var tz := rng.randf_range(-20.0, -2.0) if i % 2 == 0 else rng.randf_range(float(GH) + 12.0, float(GH) + 22.0)
		_tree(Vector3(tx, 0, tz), rng.randf_range(0.8, 1.4))
	for i in 5:
		_tree(Vector3(-3.0 - rng.randf() * 3.0, 0, rng.randf_range(2.0, float(GH))), rng.randf_range(0.8, 1.3))
		_tree(Vector3(float(GW) + 3.0 + rng.randf() * 3.0, 0, rng.randf_range(2.0, float(GH))), rng.randf_range(0.8, 1.3))
	# будинки сусідів через дорогу
	var hcols := [Color("d9c7a3"), Color("b8d0e0"), Color("e0b8b8"), Color("c9e0c0")]
	for i in 5:
		var hx := -6.0 + float(i) * 9.0
		_box(ground_root, Vector3(6.5, 3.2, 5.0), Vector3(hx, 1.6, GH + 15.0), hcols[i % 4])
		_box(ground_root, Vector3(7.0, 0.5, 5.6), Vector3(hx, 3.45, GH + 15.0), Color("8a4a3a"))


func _tree(p: Vector3, s: float) -> void:
	_box(ground_root, Vector3(0.3, 1.6, 0.3) * s, p + Vector3(0, 0.8 * s, 0), Color("6a4a2a"))
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.3 * s
	sm.height = 2.4 * s
	sm.radial_segments = 8
	sm.rings = 4
	mi.mesh = sm
	mi.material_override = mat(Color("4f8a45"))
	mi.position = p + Vector3(0, 2.4 * s, 0)
	ground_root.add_child(mi)


# ============================================================ ПІДЛОГА

func set_floor(t: Vector2i, type: String) -> void:
	if t.x < 0 or t.y < 0 or t.x >= GW or t.y >= GH:
		return
	if type == "":
		floors.erase(t)
	else:
		floors[t] = type
	_floors_dirty = true


var _floors_dirty := false


func _quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, outward: Vector3) -> void:
	var n := (p1 - p0).cross(p2 - p0)
	var idx: Array = [0, 2, 1, 0, 3, 2] if n.dot(outward) > 0.0 else [0, 1, 2, 0, 2, 3]
	var v := [p0, p1, p2, p3]
	for i in idx:
		st.set_normal(outward)
		st.add_vertex(v[i])


func _sbox(st: SurfaceTool, a: Vector3, b: Vector3) -> void:
	var x0: float = minf(a.x, b.x)
	var x1: float = maxf(a.x, b.x)
	var y0: float = minf(a.y, b.y)
	var y1: float = maxf(a.y, b.y)
	var z0: float = minf(a.z, b.z)
	var z1: float = maxf(a.z, b.z)
	_quad(st, Vector3(x0, y1, z0), Vector3(x0, y1, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3.UP)
	_quad(st, Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x0, y1, z0), Vector3.FORWARD)
	_quad(st, Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3.BACK)
	_quad(st, Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x0, y1, z0), Vector3.LEFT)
	_quad(st, Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3.RIGHT)


func rebuild_floors() -> void:
	_floors_dirty = false
	for k in floor_mi:
		(floor_mi[k] as Node).queue_free()
	floor_mi.clear()
	var by: Dictionary = {}
	for t in floors:
		var ty: String = floors[t]
		if not by.has(ty):
			by[ty] = []
		(by[ty] as Array).append(t)
	for ty in by:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for t in by[ty]:
			var x0 := float((t as Vector2i).x)
			var z0 := float((t as Vector2i).y)
			var y := base_h(t) + 0.01 if ty != "lawn" else 0.03
			_quad(st, Vector3(x0, y, z0), Vector3(x0 + 1, y, z0), Vector3(x0 + 1, y, z0 + 1), Vector3(x0, y, z0 + 1), Vector3.UP)
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		var def: Dictionary = FLOOR_TYPES[ty]
		mi.material_override = mat(def["color"], 0.7)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		floor_root.add_child(mi)
		floor_mi[ty] = mi
	# фундамент: боки + сходинки біля дверей
	var fs := SurfaceTool.new()
	fs.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any := false
	var dirs := [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]
	for t in floors:
		var tt: Vector2i = t
		if base_h(tt) <= 0.0:
			continue
		any = true
		var x0 := float(tt.x)
		var z0 := float(tt.y)
		var h := base_h(tt)
		for d: Vector2i in dirs:
			var y0 := base_h(tt + d)
			if y0 >= h:
				continue
			if d == Vector2i(0, -1):
				_quad(fs, Vector3(x0, y0, z0), Vector3(x0 + 1, y0, z0), Vector3(x0 + 1, h, z0), Vector3(x0, h, z0), Vector3.FORWARD)
			elif d == Vector2i(0, 1):
				_quad(fs, Vector3(x0, y0, z0 + 1), Vector3(x0 + 1, y0, z0 + 1), Vector3(x0 + 1, h, z0 + 1), Vector3(x0, h, z0 + 1), Vector3.BACK)
			elif d == Vector2i(-1, 0):
				_quad(fs, Vector3(x0, y0, z0), Vector3(x0, y0, z0 + 1), Vector3(x0, h, z0 + 1), Vector3(x0, h, z0), Vector3.LEFT)
			else:
				_quad(fs, Vector3(x0 + 1, y0, z0), Vector3(x0 + 1, y0, z0 + 1), Vector3(x0 + 1, h, z0 + 1), Vector3(x0 + 1, h, z0), Vector3.RIGHT)
	if cur_lv > 0:
		for t in floors:
			var sx := float((t as Vector2i).x)
			var sz := float((t as Vector2i).y)
			_sbox(fs, Vector3(sx, -0.2, sz), Vector3(sx + 1.0, 0.0, sz + 1.0))
			any = true
	for k in wobj:
		var ok: Vector3i = k
		var ovd: Dictionary = wobj[k]
		if cur_lv > 0 or (str(ovd["kind"]) != "door" and str(ovd["kind"]) != "arch"):
			continue
		var op := float(ok.x) / 4.0
		var hw: float = float(obj_dims(str(ovd["kind"]), int(ovd["st"]))["w"]) / 2.0 - 0.1
		var ta: Vector2i
		var tb: Vector2i
		if ok.y == 0:
			ta = Vector2i(floori(op), ok.z - 1)
			tb = Vector2i(floori(op), ok.z)
		else:
			ta = Vector2i(ok.z - 1, floori(op))
			tb = Vector2i(ok.z, floori(op))
		var fa := base_h(ta) > 0.0
		var fb := base_h(tb) > 0.0
		if fa == fb:
			continue
		any = true
		var sgn := 1.0 if fa else -1.0
		if ok.y == 0:
			var zl := float(ok.z)
			_sbox(fs, Vector3(op - hw, 0.0, zl), Vector3(op + hw, 0.14, zl + 0.3 * sgn))
			_sbox(fs, Vector3(op - hw, 0.0, zl + 0.3 * sgn), Vector3(op + hw, 0.07, zl + 0.6 * sgn))
		else:
			var xl := float(ok.z)
			_sbox(fs, Vector3(xl, 0.0, op - hw), Vector3(xl + 0.3 * sgn, 0.14, op + hw))
			_sbox(fs, Vector3(xl + 0.3 * sgn, 0.0, op - hw), Vector3(xl + 0.6 * sgn, 0.07, op + hw))
	if any:
		var fm := MeshInstance3D.new()
		fm.mesh = fs.commit()
		fm.material_override = mat(Color("9d9a92"), 0.9)
		floor_root.add_child(fm)
		floor_mi["_foundation"] = fm
	for f: Furn in furn:
		_position_node(f)


# ============================================================ СТІНИ

func wall_scale() -> float:
	return [1.0, 0.42, 0.07][clampi(walls_mode, 0, 2)]


func set_edge(key: Vector3i, type: String, col := 0, st := -1) -> void:
	if type == "":
		edges.erase(key)
		_drop_objs_on(key)
	else:
		var old: Dictionary = edges.get(key, {})
		edges[key] = {"type": "wall", "col": int(old.get("col", col)) if col < 0 else col, "h": float(old.get("h", WALL_H)), "st": 0}
	_make_edge(key)
	_remake_around(key)
	if type == "door" or type == "window" or type == "arch":
		var ln: int = key.z if key.y == 0 else key.x
		var sx: int = key.x if key.y == 0 else key.z
		add_obj(key.y, ln, float(sx) + 0.5, type, maxi(st, 0))
	nav_dirty = true


func _drop_objs_on(key: Vector3i) -> void:
	var ln: int = key.z if key.y == 0 else key.x
	var sx: int = key.x if key.y == 0 else key.z
	for k in wobj.keys():
		var kk: Vector3i = k
		if kk.y != key.y or kk.z != ln:
			continue
		var p := float(kk.x) / 4.0
		if p >= float(sx) and p <= float(sx + 1) and not (edges.has(_edge_at(kk.y, ln, p - 0.01)) or edges.has(_edge_at(kk.y, ln, p + 0.01))):
			remove_obj(k)


func _edge_at(o: int, line: int, u: float) -> Vector3i:
	var s := floori(u)
	return Vector3i(s, 0, line) if o == 0 else Vector3i(line, 1, s)


func obj_key(o: int, line: int, p: float) -> Vector3i:
	return Vector3i(roundi(p * 4.0), o, line)


func obj_dims(kind: String, st: int) -> Dictionary:
	if kind == "window":
		if st > 0 and _edge_scene(str(WIN_STYLES[(st - 1) % WIN_STYLES.size()][0])) != null:
			var wd: Array = WIN_STYLES[(st - 1) % WIN_STYLES.size()]
			var sc: float = float(wd[1])
			var sill: float = float(wd[2])
			return {"w": float(wd[3]) * sc, "sill": sill, "top": minf(sill + float(wd[4]) * sc, WALL_H)}
		return {"w": 0.8, "sill": 0.9, "top": 2.1}
	if kind == "door" and st >= 9:
		return {"w": 1.8, "sill": 0.0, "top": 2.1}
	return {"w": 0.9, "sill": 0.0, "top": 2.1}


## Знайти об'єкт, чий проріз накриває позицію p уздовж стіни.
func obj_at(o: int, line: int, p: float) -> Vector3i:
	for k in wobj:
		var kk: Vector3i = k
		if kk.y != o or kk.z != line:
			continue
		var dm := obj_dims(str(wobj[k]["kind"]), int(wobj[k]["st"]))
		if absf(float(kk.x) / 4.0 - p) <= float(dm["w"]) / 2.0:
			return kk
	return Vector3i(-1, -1, -1)


func can_obj(o: int, line: int, p: float, kind: String, st: int) -> bool:
	p = roundf(p * 4.0) / 4.0
	var key := obj_key(o, line, p)
	var dm := obj_dims(kind, st)
	var hw: float = float(dm["w"]) / 2.0
	if not edges.has(_edge_at(o, line, p)) and not edges.has(_edge_at(o, line, p - 0.01)):
		return false
	# проріз має лежати на стіні по всій довжині
	for s in range(floori(p - hw + 0.01), floori(p + hw - 0.01) + 1):
		if not edges.has(_edge_at(o, line, float(s) + 0.5)):
			return false
	# у проріз не повинні потрапляти перпендикулярні стіни
	for vs in range(ceili(p - hw + 0.01), floori(p + hw - 0.01) + 1):
		var v := Vector2i(vs, line) if o == 0 else Vector2i(line, vs)
		for tk in _touching(v):
			if (tk as Vector3i).y != o:
				return false
	if kind == "door" or kind == "arch":
		var ok := false
		for s in range(floori(p - hw), floori(p + hw) + 1):
			if absf(p - (float(s) + 0.5)) <= hw - 0.2 and edges.has(_edge_at(o, line, float(s) + 0.5)):
				ok = true
		if not ok:
			return false
	for k in wobj:
		var kk: Vector3i = k
		if kk == key or kk.y != o or kk.z != line:
			continue
		var d2 := obj_dims(str(wobj[k]["kind"]), int(wobj[k]["st"]))
		if absf(float(kk.x) / 4.0 - p) < hw + float(d2["w"]) / 2.0 - 0.001:
			return false
	return true


func add_obj(o: int, line: int, p: float, kind: String, st: int) -> bool:
	if not can_obj(o, line, p, kind, st):
		return false
	p = roundf(p * 4.0) / 4.0
	var key := obj_key(o, line, p)
	wobj[key] = {"kind": kind, "st": st}
	_make_obj(key)
	_remake_span(key)
	_floors_dirty = true
	nav_dirty = true
	return true


func remove_obj(key: Vector3i) -> void:
	if not wobj.has(key):
		return
	wobj.erase(key)
	if obj_nodes.has(key):
		(obj_nodes[key] as Node).queue_free()
		obj_nodes.erase(key)
	_remake_span(key)
	_floors_dirty = true
	nav_dirty = true


func _remake_span(key: Vector3i) -> void:
	var p := float(key.x) / 4.0
	var hw := 0.9
	for s in range(floori(p - hw), floori(p + hw) + 1):
		var ek := _edge_at(key.y, key.z, float(s) + 0.5)
		if edges.has(ek):
			_make_edge(ek)


func _passage(a: Vector2i, b: Vector2i) -> bool:
	var k := edge_between(a, b)
	var o := k.y
	var line: int = k.z if o == 0 else k.x
	var mid := float(k.x if o == 0 else k.z) + 0.5
	for kk in wobj:
		var v: Vector3i = kk
		if v.y != o or v.z != line:
			continue
		var kind: String = str(wobj[kk]["kind"])
		if kind != "door" and kind != "arch":
			continue
		var hw: float = float(obj_dims(kind, int(wobj[kk]["st"]))["w"]) / 2.0
		if absf(float(v.x) / 4.0 - mid) <= hw - 0.2:
			return true
	return false


func paint_edge(key: Vector3i, col: int) -> void:
	if edges.has(key):
		edges[key]["col"] = col
		_make_edge(key)
		_remake_around(key)


func _wbox(n: Node3D, x0: float, x1: float, y0: float, y1: float, col: Color) -> void:
	if x1 - x0 > 0.004 and y1 - y0 > 0.004:
		_box(n, Vector3(x1 - x0, y1 - y0, WALL_T), Vector3((x0 + x1) / 2.0, (y0 + y1) / 2.0, 0), col)


func _cuts_for(key: Vector3i) -> Array:
	var o := key.y
	var line: int = key.z if o == 0 else key.x
	var s: int = key.x if o == 0 else key.z
	var cx := float(s) + 0.5
	var out: Array = []
	for k in wobj:
		var kk: Vector3i = k
		if kk.y != o or kk.z != line:
			continue
		var dm := obj_dims(str(wobj[k]["kind"]), int(wobj[k]["st"]))
		var p := float(kk.x) / 4.0
		var hw: float = float(dm["w"]) / 2.0
		if p + hw <= float(s) or p - hw >= float(s + 1):
			continue
		out.append([p - hw - cx, p + hw - cx, float(dm["sill"]), float(dm["top"])])
	out.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	return out


func _make_edge(key: Vector3i) -> void:
	if wall_nodes.has(key):
		(wall_nodes[key] as Node).queue_free()
		wall_nodes.erase(key)
	if not edges.has(key):
		return
	var d: Dictionary = edges[key]
	var n := Node3D.new()
	n.position = Vector3(float(key.x) + 0.5, 0, float(key.z)) if key.y == 0 else Vector3(float(key.x), 0, float(key.z) + 0.5)
	if key.y == 1:
		n.rotation.y = -PI / 2.0
	var col: Color = WALL_COLORS[int(d["col"]) % WALL_COLORS.size()]
	var L := 1.0 - WALL_T
	var half := L / 2.0
	var WH: float = float(d.get("h", WALL_H))
	var cur := -half
	for c: Array in _cuts_for(key):
		var lo := maxf(float(c[0]), -half)
		var hi := minf(float(c[1]), half)
		if hi <= lo:
			continue
		_wbox(n, cur, lo, 0.0, WH, col)
		_wbox(n, lo, hi, 0.0, minf(float(c[2]), WH), col)
		_wbox(n, lo, hi, minf(float(c[3]), WH), WH, col)
		cur = maxf(cur, hi)
	_wbox(n, cur, half, 0.0, WH, col)
	# кутові стовпчики на вершинах: стіни не перекриваються, тому на стиках немає мерехтіння
	var ends := _edge_ends(key)
	var ln: int = key.z if key.y == 0 else key.x
	for ei in 2:
		var tk := _touching(ends[ei])
		var owner: Vector3i = tk[0]
		var ph := 0.0
		for kk in tk:
			if _key_less(kk, owner):
				owner = kk
			ph = maxf(ph, float((edges[kk] as Dictionary).get("h", WALL_H)))
		if owner == key:
			var vs: float = float(ends[ei].x if key.y == 0 else ends[ei].y)
			var sill := 0.0
			var top := 0.0
			var hit := false
			for k in wobj:
				var ov: Vector3i = k
				if ov.y != key.y or ov.z != ln:
					continue
				var dm := obj_dims(str(wobj[k]["kind"]), int(wobj[k]["st"]))
				if absf(float(ov.x) / 4.0 - vs) < float(dm["w"]) / 2.0 - 0.01:
					hit = true
					sill = float(dm["sill"])
					top = float(dm["top"])
			var px := -0.5 if ei == 0 else 0.5
			if not hit:
				_wbox(n, px - WALL_T / 2.0, px + WALL_T / 2.0, 0.0, ph, col)
			else:
				_wbox(n, px - WALL_T / 2.0, px + WALL_T / 2.0, 0.0, sill, col)
				_wbox(n, px - WALL_T / 2.0, px + WALL_T / 2.0, minf(top, ph), ph, col)
	n.scale.y = wall_scale()
	wall_root.add_child(n)
	wall_nodes[key] = n


func _make_obj(k: Vector3i) -> void:
	if obj_nodes.has(k):
		(obj_nodes[k] as Node).queue_free()
		obj_nodes.erase(k)
	if not wobj.has(k):
		return
	var kind: String = str(wobj[k]["kind"])
	var st: int = int(wobj[k]["st"])
	if kind == "arch":
		return
	var n := Node3D.new()
	var p := float(k.x) / 4.0
	n.position = Vector3(p, 0, float(k.z)) if k.y == 0 else Vector3(float(k.z), 0, p)
	if k.y == 1:
		n.rotation.y = -PI / 2.0
	var dark := Color("5a4636")
	if kind == "window":
		var dm := obj_dims("window", st)
		if st > 0 and _edge_scene(str(WIN_STYLES[(st - 1) % WIN_STYLES.size()][0])) != null:
			var wd: Array = WIN_STYLES[(st - 1) % WIN_STYLES.size()]
			var wm := (_edge_scene(str(wd[0])).instantiate()) as Node3D
			wm.scale = Vector3.ONE * float(wd[1])
			wm.position = Vector3(0, float(dm["sill"]), 0)
			n.add_child(wm)
		else:
			_box(n, Vector3(0.84, 0.06, WALL_T + 0.02), Vector3(0, 0.93, 0), dark)
			_box(n, Vector3(0.84, 0.06, WALL_T + 0.02), Vector3(0, 2.07, 0), dark)
			_box(n, Vector3(0.06, 1.2, WALL_T + 0.02), Vector3(-0.4, 1.5, 0), dark)
			_box(n, Vector3(0.06, 1.2, WALL_T + 0.02), Vector3(0.4, 1.5, 0), dark)
			var gl := _box(n, Vector3(0.78, 1.14, 0.03), Vector3(0, 1.5, 0), Color(0.6, 0.8, 1.0, 0.35), false)
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.6, 0.8, 1.0, 0.3)
			gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			gm.roughness = 0.1
			gl.material_override = gm
	else:
		var base_st := int(DBL_BASE.get(st, st))
		var dsc: PackedScene = null
		if base_st > 0:
			dsc = _edge_scene(str(DOOR_FILES[(base_st - 1) % DOOR_FILES.size()]))
		var leaves: Array = []
		var hinges: Array = [0.43]
		if st >= 9:
			hinges = [0.88, -0.88]
		for hi in hinges.size():
			var pv := Node3D.new()
			pv.position = Vector3(float(hinges[hi]), 0, 0)
			if hi == 1:
				pv.rotation.y = PI
				pv.set_meta("base", PI)
			n.add_child(pv)
			if dsc != null:
				var dm2 := dsc.instantiate() as Node3D
				dm2.scale = Vector3(0.488, 0.488, 0.34)
				pv.add_child(dm2)
				leaves.append(pv)
			else:
				pv.position = Vector3(-0.44, 0, 0)
				pv.rotation.y = -1.25
				_box(pv, Vector3(0.84, 2.0, 0.05), Vector3(0.42, 1.0, 0), Color("8a5a3a"))
		if not leaves.is_empty():
			n.set_meta("leaves", leaves)
	n.scale.y = wall_scale()
	wall_root.add_child(n)
	obj_nodes[k] = n


func _edge_ends(k: Vector3i) -> Array:
	if k.y == 0:
		return [Vector2i(k.x, k.z), Vector2i(k.x + 1, k.z)]
	return [Vector2i(k.x, k.z), Vector2i(k.x, k.z + 1)]


func _touching(v: Vector2i) -> Array:
	var out: Array = []
	for k in [Vector3i(v.x - 1, 0, v.y), Vector3i(v.x, 0, v.y), Vector3i(v.x, 1, v.y - 1), Vector3i(v.x, 1, v.y)]:
		if edges.has(k):
			out.append(k)
	return out


func _key_less(a: Vector3i, b: Vector3i) -> bool:
	if a.x != b.x:
		return a.x < b.x
	if a.y != b.y:
		return a.y < b.y
	return a.z < b.z


func _remake_around(key: Vector3i) -> void:
	for v in _edge_ends(key):
		for k in _touching(v):
			if k != key:
				_make_edge(k)


func apply_walls_mode() -> void:
	var s := wall_scale()
	for i in lvls.size():
		for k in (lvls[i]["wall_nodes"] as Dictionary):
			((lvls[i]["wall_nodes"] as Dictionary)[k] as Node3D).scale.y = s
		for k in (lvls[i]["obj_nodes"] as Dictionary):
			((lvls[i]["obj_nodes"] as Dictionary)[k] as Node3D).scale.y = s
	_update_roof()


func edge_between(a: Vector2i, b: Vector2i) -> Vector3i:
	if b.x != a.x:
		return Vector3i(maxi(a.x, b.x), 1, a.y)
	return Vector3i(a.x, 0, maxi(a.y, b.y))


func edge_blocks(a: Vector2i, b: Vector2i) -> bool:
	var k := edge_between(a, b)
	if not edges.has(k):
		return false
	return not _passage(a, b)


# ============================================================ МЕБЛІ

## Стіна (ребро) під пальцем: перетин променя з площиною кожної стіни, береться найближче до камери.
func pick_edge(o: Vector3, d: Vector3) -> Vector3i:
	var y0 := float(cur_lv) * LEVEL_H
	var best := 1e9
	var bk := Vector3i(-1, -1, -1)
	for k in edges.keys():
		var kk: Vector3i = k
		var t: float
		var u: float
		var lo: float
		var hi: float
		if kk.y == 0:
			if absf(d.z) < 1e-6:
				continue
			t = (float(kk.z) - o.z) / d.z
			u = o.x + d.x * t
			lo = float(kk.x)
		else:
			if absf(d.x) < 1e-6:
				continue
			t = (float(kk.x) - o.x) / d.x
			u = o.z + d.z * t
			lo = float(kk.z)
		if t < 0.0:
			continue
		hi = lo + 1.0
		var py := o.y + d.y * t
		if py < y0 - 0.1 or py > y0 + LEVEL_H + 0.1:
			continue
		if u < lo - 0.12 or u > hi + 0.12:
			continue
		var score := t
		if u < lo or u > hi:
			score += 5.0
		if score < best:
			best = score
			bk = kk
			pick_u = u
	return bk


func footprint(id: String, rot: int) -> Vector2i:
	var inf: Dictionary = Catalog.info(id)
	var nx: int = maxi(1, roundi(float(inf["w"])))
	var nz: int = maxi(1, roundi(float(inf["d"])))
	if rot % 2 == 1:
		return Vector2i(nz, nx)
	return Vector2i(nx, nz)


func tiles_of(f: Furn) -> Array:
	var out: Array = []
	for z in range(int(f.z0), int(f.z0) + int(f.nz)):
		for x in range(int(f.x0), int(f.x0) + int(f.nx)):
			out.append(Vector2i(x, z))
	return out


func is_small(id: String) -> bool:
	if SMALL_IDS.has(id):
		return true
	for p in SMALL_PREFIX:
		if id.begins_with(p):
			return true
	return false


func surface_h(id: String) -> float:
	if SURFACE.has(id):
		return float(SURFACE[id])
	return -1.0


func base_h(t: Vector2i) -> float:
	if cur_lv == 0 and floors.has(t) and str(floors[t]) != "lawn":
		return FOUND_H + PLAT_STEP * float(int(plat.get(t, 0)))
	return 0.0


func slot_pos(slot: int) -> Vector2:
	return Vector2(float(slot % 2) * 2.0 - 1.0, float(slot / 2) * 2.0 - 1.0) * SLOT_OFF


func free_slot(t: Vector2i, fx: float, fz: float, ignore: Furn) -> int:
	var pref := (1 if fx >= 0.5 else 0) + (2 if fz >= 0.5 else 0)
	var best := -1
	var bd := 1e9
	for sl in 4:
		var o: Variant = tops.get(Vector3i(t.x, t.y, sl))
		if o != null and o != ignore:
			continue
		var sp := slot_pos(sl)
		var d := Vector2(fx - 0.5, fz - 0.5).distance_to(sp)
		if sl == pref:
			d -= 1.0
		if d < bd:
			bd = d
			best = sl
	return best


func _tile_tops(t: Vector2i, ignore: Furn) -> bool:
	for sl in 4:
		var o: Variant = tops.get(Vector3i(t.x, t.y, sl))
		if o != null and o != ignore:
			return true
	return false


func _erase_tops(f: Furn) -> void:
	for k in tops.keys():
		if tops[k] == f:
			tops.erase(k)


func can_place(id: String, x0: int, z0: int, rot: int, ignore: Furn = null, slot := -2) -> bool:
	var fp := footprint(id, rot)
	if x0 < 0 or z0 < 0 or x0 + fp.x > GW or z0 + fp.y > GH:
		return false
	if id == "stairs":
		if cur_lv != 0:
			return false
		var d0 := front_dir(rot)
		var ld := Vector2i(x0 + (fp.x if d0.x > 0 else (-1 if d0.x < 0 else 0)), z0 + (fp.y if d0.y > 0 else (-1 if d0.y < 0 else 0)))
		var en := Vector2i(x0 + (-1 if d0.x > 0 else (fp.x if d0.x < 0 else 0)), z0 + (-1 if d0.y > 0 else (fp.y if d0.y < 0 else 0)))
		if ld.x < 0 or ld.y < 0 or ld.x >= GW or ld.y >= GH or en.x < 0 or en.y < 0 or en.x >= GW or en.y >= GH:
			return false
		if find_stairs(0) != null and find_stairs(0) != ignore:
			return false
	if Catalog.is_wall_item(id) and not wall_behind(x0, z0, fp, rot):
		return false
	if Catalog.is_ceiling(id):
		return true
	if fp.x == 1 and fp.y == 1 and is_small(id):
		var t := Vector2i(x0, z0)
		if occ.has(t) and occ[t] != ignore:
			var host: Furn = occ[t]
			if surface_h(host.id) < 0.0:
				return false
			if slot >= 0:
				var o: Variant = tops.get(Vector3i(t.x, t.y, slot))
				return o == null or o == ignore
			return free_slot(t, 0.5, 0.5, ignore) >= 0
	for z in range(z0, z0 + fp.y):
		for x in range(x0, x0 + fp.x):
			var t := Vector2i(x, z)
			if occ.has(t) and occ[t] != ignore:
				return false
			if _tile_tops(t, ignore):
				return false
			if x + 1 < x0 + fp.x and edge_blocks(t, Vector2i(x + 1, z)):
				return false
			if z + 1 < z0 + fp.y and edge_blocks(t, Vector2i(x, z + 1)):
				return false
	return true


## Чи за спиною предмета (з боку, протилежного фронту) скрізь є стіна чи вікно.
func wall_behind(x0: int, z0: int, fp: Vector2i, rot: int) -> bool:
	var ks: Array = []
	match rot % 4:
		0:
			for x in range(x0, x0 + fp.x):
				ks.append(Vector3i(x, 0, z0))
		2:
			for x in range(x0, x0 + fp.x):
				ks.append(Vector3i(x, 0, z0 + fp.y))
		1:
			for z in range(z0, z0 + fp.y):
				ks.append(Vector3i(x0, 1, z))
		_:
			for z in range(z0, z0 + fp.y):
				ks.append(Vector3i(x0 + fp.x, 1, z))
	for k in ks:
		if not edges.has(k):
			return false
		var kk: Vector3i = k
		var ea: Vector2i = Vector2i(kk.x, kk.z - 1) if kk.y == 0 else Vector2i(kk.x - 1, kk.z)
		var eb: Vector2i = Vector2i(kk.x, kk.z)
		if _passage(ea, eb):
			return false
	return true


## Зсув моделі настінного предмета: упритул до стіни й на потрібній висоті.
func wall_offset(id: String, rot: int) -> Vector3:
	if not Catalog.is_wall_item(id):
		return Vector3.ZERO
	var fd := front_dir(rot)
	var back := 0.445 + Catalog.back_z(id)
	return Vector3(-float(fd.x) * back, Catalog.wall_y(id), -float(fd.y) * back)


func _crosses_wall(f: Furn) -> bool:
	for z in range(int(f.z0), int(f.z0) + int(f.nz)):
		for x in range(int(f.x0), int(f.x0) + int(f.nx)):
			var t := Vector2i(x, z)
			if x + 1 < int(f.x0) + int(f.nx) and edge_blocks(t, Vector2i(x + 1, z)):
				return true
			if z + 1 < int(f.z0) + int(f.nz) and edge_blocks(t, Vector2i(x, z + 1)):
				return true
	return false


## Переставляє меблі, що перетинають стіну (напр. ванна «крізь» стіну), на найближче вільне місце.
func fix_bad_furniture() -> int:
	var fixed := 0
	for f in furn.duplicate():
		if f.host != null or Catalog.is_wall_item(f.id) or int(f.level) != cur_lv or not _crosses_wall(f):
			continue
		var id: String = f.id
		var tint: Color = f.tint
		var rot0: int = f.rot
		var x0: int = f.x0
		var z0: int = f.z0
		remove(f)
		var done := false
		for r in range(0, 6):
			for dz in range(-r, r + 1):
				for dx in range(-r, r + 1):
					if maxi(absi(dx), absi(dz)) != r:
						continue
					for k in 4:
						var rr := (rot0 + k) % 4
						if can_place(id, x0 + dx, z0 + dz, rr):
							place(id, x0 + dx, z0 + dz, rr, tint)
							done = true
							break
					if done:
						break
				if done:
					break
			if done:
				break
		if done:
			fixed += 1
		else:
			place(id, x0, z0, rot0, tint)
	return fixed


func blocking(id: String) -> bool:
	if Catalog.is_wall_item(id):
		return false
	var inf: Dictionary = Catalog.info(id)
	return float(inf["h"]) > 0.12 and not (float(inf["w"]) * float(inf["d"]) <= 0.2 and float(inf["h"]) < 0.8 and false)


func apply_tint(node: Node, c: Color) -> void:
	if c.is_equal_approx(Color.WHITE):
		return
	for ch in node.get_children():
		if ch is MeshInstance3D:
			var mi := ch as MeshInstance3D
			for s in mi.mesh.get_surface_count():
				var m: Material = mi.get_active_material(s)
				if m is StandardMaterial3D:
					var m2 := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
					m2.albedo_color = c
					mi.set_surface_override_material(s, m2)
		apply_tint(ch, c)


func place(id: String, x0: int, z0: int, rot: int, tint: Color = Color.WHITE, slot := -1, fo := Vector2.ZERO) -> Furn:
	var fp := footprint(id, rot)
	var f := Furn.new()
	f.id = id
	f.x0 = x0
	f.z0 = z0
	f.rot = rot
	f.nx = fp.x
	f.nz = fp.y
	f.tint = tint
	f.level = cur_lv
	f.ox = fo.x
	f.oz = fo.y
	var node := Catalog.build(id, Catalog.default_tint(id))
	apply_tint(node, tint)
	furn_root.add_child(node)
	f.node = node
	var t0 := Vector2i(x0, z0)
	var ceil_it := Catalog.is_ceiling(id)
	var stacked := fp.x == 1 and fp.y == 1 and is_small(id) and occ.has(t0) and not ceil_it
	if stacked:
		var host: Furn = occ[t0]
		f.host = host
		f.y = maxf(surface_h(host.id), 0.0)
		f.slot = slot if slot >= 0 else maxi(free_slot(t0, 0.5, 0.5, null), 0)
		tops[Vector3i(t0.x, t0.y, f.slot)] = f
	elif not ceil_it:
		for t in tiles_of(f):
			occ[t] = f
	_position_node(f)
	furn.append(f)
	_add_lamp_light(f)
	nav_dirty = true
	if id == "stairs":
		node.scale.y = (LEVEL_H - base_h(Vector2i(x0, z0))) / 2.6
		if not loading:
			var lt: Vector2i = stairs_info(f)["landing"]
			var uf: Dictionary = lvls[1]["floors"]
			if not uf.has(lt):
				uf[lt] = "wood"
				_floors_dirty = true
	return f


func _position_node(f: Furn) -> void:
	var n: Node3D = f.node
	var off := Vector2.ZERO
	if f.host != null and f.slot >= 0:
		off = slot_pos(f.slot)
	var fo3 := Vector3(f.ox, 0, f.oz) if f.host == null else Vector3.ZERO
	n.position = Vector3(float(f.x0) + float(f.nx) / 2.0 + off.x, f.y + base_h(Vector2i(f.x0, f.z0)), float(f.z0) + float(f.nz) / 2.0 + off.y) + wall_offset(f.id, f.rot) + fo3
	n.rotation.y = float(f.rot) * PI / 2.0


func remove(f: Furn) -> void:
	for t in tiles_of(f):
		if occ.has(t) and occ[t] == f:
			occ.erase(t)
	_erase_tops(f)
	# предмети на цьому столі
	var del: Array = []
	for g: Furn in furn:
		if g.host == f:
			del.append(g)
	for g in del:
		remove(g)
	for i in range(lamp_lights.size() - 1, -1, -1):
		if lamp_lights[i]["f"] == f:
			lamp_lights.remove_at(i)
	furn.erase(f)
	(f.node as Node).queue_free()
	nav_dirty = true


func move_to(f: Furn, x0: int, z0: int, rot: int, slot := -1, fo := Vector2.ZERO) -> void:
	var ox := f.x0
	var oz := f.z0
	var orot := f.rot
	for t in tiles_of(f):
		if occ.has(t) and occ[t] == f:
			occ.erase(t)
	_erase_tops(f)
	var kids: Array = []
	for g: Furn in furn:
		if g.host == f:
			kids.append(g)
			_erase_tops(g)
	var fp := footprint(str(f.id), rot)
	f.x0 = x0
	f.z0 = z0
	f.rot = rot
	f.nx = fp.x
	f.nz = fp.y
	f.host = null
	f.slot = -1
	f.y = 0.0
	f.ox = fo.x
	f.oz = fo.y
	var t0 := Vector2i(x0, z0)
	if Catalog.is_ceiling(str(f.id)):
		pass
	elif fp.x == 1 and fp.y == 1 and is_small(str(f.id)) and occ.has(t0):
		var host: Furn = occ[t0]
		f.host = host
		f.y = maxf(surface_h(str(host.id)), 0.0)
		f.slot = slot if slot >= 0 else maxi(free_slot(t0, 0.5, 0.5, f), 0)
		tops[Vector3i(t0.x, t0.y, f.slot)] = f
	else:
		for t in tiles_of(f):
			occ[t] = f
	_position_node(f)
	var ht: Array = tiles_of(f)
	var n := 0
	for g in kids:
		if rot == orot:
			g.x0 += x0 - ox
			g.z0 += z0 - oz
		else:
			var tt: Vector2i = ht[n % ht.size()]
			g.x0 = tt.x
			g.z0 = tt.y
			g.slot = maxi(free_slot(tt, 0.5, 0.5, g), 0)
			n += 1
		tops[Vector3i(g.x0, g.z0, g.slot)] = g
		g.y = maxf(surface_h(str(f.id)), 0.0)
		_position_node(g)


## Малює рослини на грядці за станом f.crop (росток → зріла → зів'яла).
func refresh_tree(f: Furn) -> void:
	if f.node == null or not is_instance_valid(f.node):
		return
	var st: int = Data.tree_stage(f.crop)
	if f.crop.has("stg") and int(f.crop["stg"]) == st and f.node.get_child_count() > 0 and bool(f.node.get_meta("tree_built", false)):
		return
	f.crop["stg"] = st
	for ch in f.node.get_children():
		f.node.remove_child(ch)
		ch.queue_free()
	var fresh := Catalog.orange_node(st)
	for ch in fresh.get_children():
		fresh.remove_child(ch)
		f.node.add_child(ch)
	fresh.queue_free()
	f.node.set_meta("tree_built", true)


func refresh_crop(f: Furn) -> void:
	if str(f.id) == "orange_tree":
		refresh_tree(f)
		return
	if f.node == null or not is_instance_valid(f.node):
		return
	var old := f.node.get_node_or_null("crop")
	if old != null:
		f.node.remove_child(old)
		old.queue_free()
	if f.crop.is_empty():
		return
	var cd: Dictionary = Data.CROPS.get(str(f.crop.get("id", "")), {})
	if cd.is_empty():
		return
	var root := Node3D.new()
	root.name = "crop"
	var g: float = float(f.crop.get("g", 0.0))
	var dead: bool = bool(f.crop.get("dead", false))
	var col := Color(str(cd["color"]))
	for ix in 4:
		for iz in 2:
			var m := MeshInstance3D.new()
			var sp := SphereMesh.new()
			var r := 0.05
			var c := Color("5fbf4a")
			var y := 0.3
			if dead:
				r = 0.06
				c = Color("6a4a2a")
			elif g >= 1.0:
				r = 0.13
				c = col
				y = 0.4
			elif g >= 0.5:
				r = 0.1
				c = Color("4fae3e")
				y = 0.36
			elif g >= 0.2:
				r = 0.07
				c = Color("5fbf4a")
				y = 0.33
			sp.radius = r
			sp.height = r * 2.0
			sp.radial_segments = 6
			sp.rings = 3
			m.mesh = sp
			m.material_override = mat(c)
			m.position = Vector3(-0.55 + float(ix) * 0.37, y, -0.2 + float(iz) * 0.4)
			root.add_child(m)
	f.node.add_child(root)


func recolor(f: Furn, c: Color) -> void:
	f.tint = c
	var node: Node3D = f.node
	for ch in node.get_children():
		ch.queue_free()
	var fresh := Catalog.build(str(f.id), Catalog.default_tint(str(f.id)))
	for ch in fresh.get_children():
		fresh.remove_child(ch)
		node.add_child(ch)
	fresh.queue_free()
	apply_tint(node, c)
	refresh_crop(f)


func _add_lamp_light(f: Furn) -> void:
	var id: String = f.id
	if not (id.begins_with("lamp") or id == "table_lamp" or id.begins_with("floorlamp") or id.begins_with("sconce") or id.begins_with("lantern_")):
		return
	var l := OmniLight3D.new()
	l.position = Vector3(0, float(Catalog.info(id)["h"]) * 0.85, 0)
	if Catalog.is_ceiling(id):
		l.position = Vector3(0, WALL_H - 0.45, 0)
	l.light_color = Color("ffd9a0")
	l.omni_range = 5.5
	l.light_energy = 0.0
	l.shadow_enabled = false
	l.distance_fade_enabled = true
	l.distance_fade_begin = 25.0
	l.distance_fade_length = 10.0
	(f.node as Node3D).add_child(l)
	lamp_lights.append({"f": f, "l": l})


var power_on := true


func set_night(n: float) -> void:
	night = n
	for rec in lamp_lights:
		var l: OmniLight3D = rec["l"]
		l.light_energy = clampf(n * 1.8, 0.0, 1.8) if power_on else 0.0
		l.visible = n > 0.05 and power_on


func furn_at(t: Vector2i) -> Furn:
	for sl in 4:
		var o: Variant = tops.get(Vector3i(t.x, t.y, sl))
		if o != null:
			return o as Furn
	if occ.has(t):
		return occ[t]
	return null


func pick_furn(ro: Vector3, rd: Vector3) -> Furn:
	var best: Furn = null
	var bd := 1e9
	ro = ro - Vector3(0, float(cur_lv) * LEVEL_H, 0)
	for f: Furn in furn:
		var inf: Dictionary = Catalog.info(f.id)
		var h: float = maxf(float(inf["h"]), 0.3)
		var by := float(f.y) + base_h(Vector2i(f.x0, f.z0))
		if Catalog.is_ceiling(str(f.id)):
			by += WALL_H - h
		var bb := AABB(Vector3(float(f.x0), by, float(f.z0)), Vector3(float(f.nx), h, float(f.nz)))
		var hit: Variant = bb.intersects_ray(ro, rd)
		if hit != null:
			var dd: float = ro.distance_to(hit as Vector3)
			if dd < bd:
				bd = dd
				best = f
	return best


func show_sel(f: Furn) -> void:
	if f == null:
		sel_mark.visible = false
		return
	sel_mark.visible = true
	sel_mark.scale = Vector3(float(f.nx) + 0.1, 1, float(f.nz) + 0.1)
	sel_mark.position = Vector3(float(f.x0) + float(f.nx) / 2.0, float(cur_lv) * LEVEL_H + base_h(Vector2i(f.x0, f.z0)) + 0.06, float(f.z0) + float(f.nz) / 2.0)


# сторони: 0 перед (+Z локально) ...
func front_dir(rot: int) -> Vector2i:
	return [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)][rot % 4]


func slot_tiles(f: Furn) -> Array:
	var out: Array = []
	var fd := front_dir(f.rot)
	var cx: int = f.x0 + f.nx / 2
	var cz: int = f.z0 + f.nz / 2
	var tiles := tiles_of(f)
	var ring: Array = []
	for t in tiles:
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = (t as Vector2i) + (d as Vector2i)
			if not tiles.has(q) and not ring.has(q):
				ring.append(q)
	ring.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var sa: int = (a.x - cx) * fd.x + (a.y - cz) * fd.y
		var sb: int = (b.x - cx) * fd.x + (b.y - cz) * fd.y
		return sa > sb)
	for q in ring:
		if q.x >= 0 and q.y >= 0 and q.x < GW and q.y < GH:
			out.append(q)
	return out


# ============================================================ НАВІГАЦІЯ

func tile_free(t: Vector2i) -> bool:
	return t.x >= 0 and t.y >= 0 and t.x < GW and t.y < GH and not occ.has(t)


func _orth_ok(a: Vector2i, b: Vector2i) -> bool:
	return tile_free(b) and not edge_blocks(a, b)


func rebuild_nav() -> void:
	nav_dirty = false
	astar.clear()
	for z in GH:
		for x in GW:
			astar.add_point(z * GW + x, Vector2(x, z))
	for z in GH:
		for x in GW:
			var p := Vector2i(x, z)
			if occ.has(p):
				astar.set_point_disabled(z * GW + x, true)
				continue
			for d in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, -1)]:
				var q: Vector2i = p + (d as Vector2i)
				if q.x < 0 or q.y < 0 or q.x >= GW or q.y >= GH or not tile_free(q):
					continue
				var ok := false
				if d.x == 0 or d.y == 0:
					ok = _orth_ok(p, q)
				else:
					var m1 := Vector2i(p.x + d.x, p.y)
					var m2 := Vector2i(p.x, p.y + d.y)
					ok = _orth_ok(p, m1) and _orth_ok(p, m2) and _orth_ok(m1, q) and _orth_ok(m2, q)
				if ok:
					astar.connect_points(z * GW + x, q.y * GW + q.x)


func find_path_l(level: int, from: Vector2i, to: Vector2i) -> Array:
	push_level(level)
	var r := find_path(from, to)
	pop_level()
	return r


func find_path(from: Vector2i, to: Vector2i) -> Array:
	if nav_dirty:
		rebuild_nav()
	var a := clampi(from.y, 0, GH - 1) * GW + clampi(from.x, 0, GW - 1)
	var b := clampi(to.y, 0, GH - 1) * GW + clampi(to.x, 0, GW - 1)
	if astar.is_point_disabled(a):
		a = astar.get_closest_point(Vector2(from), false)
	if astar.is_point_disabled(b):
		return []
	var pts := astar.get_point_path(a, b)
	var out: Array = []
	for p in pts:
		out.append(Vector2i(roundi(p.x), roundi(p.y)))
	return out


func nearest_free(t: Vector2i) -> Vector2i:
	for r in range(0, 8):
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var q := Vector2i(t.x + dx, t.y + dz)
				if tile_free(q):
					return q
	return t


func is_indoor(t: Vector2i) -> bool:
	return floors.has(t) and floors[t] != "lawn"


func comfort_at(t: Vector2i) -> float:
	var sc := 0.0
	for f: Furn in furn:
		var dx: float = absf(float(f.x0) - float(t.x))
		var dz: float = absf(float(f.z0) - float(t.y))
		if dx + dz <= 7.0:
			sc += Data_comfort(f.id)
	var base := 30.0 if is_indoor(t) else 22.0
	return clampf(base + minf(sc, 48.0), 0.0, 100.0)


func Data_comfort(id: String) -> float:
	return preload("res://scripts/data.gd").comfort_value(id)


# ============================================================ ЗБЕРЕЖЕННЯ

func _level_dict() -> Dictionary:
	var fl: Array = []
	for t in floors:
		fl.append([(t as Vector2i).x, (t as Vector2i).y, floors[t]])
	var ed: Array = []
	for k in edges:
		ed.append([(k as Vector3i).x, (k as Vector3i).y, (k as Vector3i).z, edges[k]["type"], edges[k]["col"], float((edges[k] as Dictionary).get("h", WALL_H)), int((edges[k] as Dictionary).get("st", 0))])
	var fu: Array = []
	for f: Furn in furn:
		fu.append([f.id, f.x0, f.z0, f.rot, f.tint.to_html(), f.slot, f.ox, f.oz, f.crop])
	var ob: Array = []
	for k in wobj:
		ob.append([(k as Vector3i).x, (k as Vector3i).y, (k as Vector3i).z, str(wobj[k]["kind"]), int(wobj[k]["st"])])
	return {"floors": fl, "edges": ed, "furn": fu, "objs": ob}


func to_dict() -> Dictionary:
	var keep := cur_lv
	var out: Array = []
	for i in lvls.size():
		_bind(i)
		out.append(_level_dict())
	_bind(keep)
	var pl: Array = []
	for t in plat:
		if int(plat[t]) > 0:
			pl.append([(t as Vector2i).x, (t as Vector2i).y, int(plat[t])])
	return {"levels": out, "walls_mode": walls_mode, "roof_style": roof_style, "roofs": roofs.duplicate(true), "plat": pl}


func _clear_level() -> void:
	for f: Furn in furn.duplicate():
		if f in furn:
			remove(f)
	for k in wall_nodes.keys():
		(wall_nodes[k] as Node).queue_free()
	wall_nodes.clear()
	for k in obj_nodes.keys():
		(obj_nodes[k] as Node).queue_free()
	obj_nodes.clear()
	wobj.clear()
	edges.clear()
	floors.clear()
	occ.clear()
	tops.clear()
	furn.clear()
	nav_dirty = true


func clear_all() -> void:
	var keep := cur_lv
	for i in lvls.size():
		_bind(i)
		_clear_level()
	_bind(keep)
	lamp_lights.clear()
	roofs.clear()
	plat.clear()
	_floors_dirty = true


func _level_load(d: Dictionary) -> void:
	for a in d.get("floors", []):
		floors[Vector2i(int(a[0]), int(a[1]))] = str(a[2])
	for a in d.get("edges", []):
		var key := Vector3i(int(a[0]), int(a[1]), int(a[2]))
		edges[key] = {"type": str(a[3]), "col": int(a[4]), "h": float(a[5]) if a.size() > 5 else WALL_H, "st": int(a[6]) if a.size() > 6 else 0}
	for a in d.get("objs", []):
		wobj[Vector3i(int(a[0]), int(a[1]), int(a[2]))] = {"kind": str(a[3]), "st": int(a[4])}
	# міграція старих дверей/вікон/арок (тип ребра) у окремі об'єкти по центру ребра
	for k in edges.keys():
		var et: String = str(edges[k]["type"])
		if et != "wall":
			var kk: Vector3i = k
			var ln: int = kk.z if kk.y == 0 else kk.x
			var sx: int = kk.x if kk.y == 0 else kk.z
			wobj[Vector3i(sx * 4 + 2, kk.y, ln)] = {"kind": et, "st": int((edges[k] as Dictionary).get("st", 0))}
			edges[k]["type"] = "wall"
	for k in edges.keys():
		_make_edge(k)
	for k in wobj.keys():
		_make_obj(k)
	var items: Array = d.get("furn", [])
	for pass_i in 2:
		for a in items:
			var id := str(a[0])
			var small := is_small(id)
			if (pass_i == 0) == small:
				continue
			if Catalog.ITEMS.has(id):
				var pf := place(id, int(a[1]), int(a[2]), int(a[3]), Color(str(a[4])), int(a[5]) if a.size() > 5 else -1, Vector2(float(a[6]), float(a[7])) if a.size() > 7 else Vector2.ZERO)
				if pf != null and a.size() > 8 and a[8] is Dictionary:
					pf.crop = a[8]
					refresh_crop(pf)


func from_dict(d: Dictionary) -> void:
	clear_all()
	loading = true
	walls_mode = int(d.get("walls_mode", 0))
	roof_style = int(d.get("roof_style", 0))
	plat.clear()
	for a in d.get("plat", []):
		plat[Vector2i(int(a[0]), int(a[1]))] = int(a[2])
	if d.has("levels"):
		var ls: Array = d["levels"]
		for i in mini(ls.size(), lvls.size()):
			_bind(i)
			_level_load(ls[i])
	else:
		_bind(0)
		_level_load(d)
	_bind(0)
	loading = false
	if cur_lv == 0:
		fix_bad_furniture()
	for i in lvls.size():
		_bind(i)
		rebuild_floors()
		nav_dirty = true
	_bind(0)
	if d.has("roofs"):
		roofs = (d["roofs"] as Array).duplicate(true)
	elif not public_lot:
		auto_roofs()
	apply_walls_mode()
	set_view(0)


func _door_scan() -> void:
	var sims: Array = get_tree().get_nodes_in_group("sims")
	for k in obj_nodes:
		var nd: Node3D = obj_nodes[k]
		if not is_instance_valid(nd) or not nd.has_meta("leaves"):
			continue
		var key: Vector3i = k
		var cx: float = float(key.x) / 4.0 if key.y == 0 else float(key.z)
		var cz: float = float(key.z) if key.y == 0 else float(key.x) / 4.0
		var near := 99.0
		var side := 0.0
		for s in sims:
			if not is_instance_valid(s) or int(s.get("lv")) != cur_lv:
				continue
			var p: Vector3 = (s as Node3D).position
			var dd := Vector2(p.x - cx, p.z - cz).length()
			if dd < near:
				near = dd
				var lz: float = p.z - cz if key.y == 0 else p.x - cx
				side = -1.0 if lz >= 0.0 else 1.0
		var open_now := bool(nd.get_meta("open", false))
		var want: bool = near < (1.6 if open_now else 1.1)
		if want and not open_now:
			nd.set_meta("open", true)
			for pv: Node3D in nd.get_meta("leaves"):
				pv.set_meta("tgt", 1.65 * side)
			door_moving[k] = true
		elif not want and open_now:
			nd.set_meta("open", false)
			for pv: Node3D in nd.get_meta("leaves"):
				pv.set_meta("tgt", 0.0)
			door_moving[k] = true


func _process(dt: float) -> void:
	door_t -= dt
	if door_t <= 0.0:
		door_t = 0.1
		_door_scan()
	if not door_moving.is_empty():
		for k in door_moving.keys():
			var nd: Variant = obj_nodes.get(k)
			if nd == null or not is_instance_valid(nd) or not (nd as Node3D).has_meta("leaves"):
				door_moving.erase(k)
				continue
			var done := true
			for pv: Node3D in (nd as Node3D).get_meta("leaves"):
				var base: float = float(pv.get_meta("base", 0.0))
				var tg: float = base + float(pv.get_meta("tgt", 0.0))
				pv.rotation.y = lerpf(pv.rotation.y, tg, minf(1.0, dt * 8.0))
				if absf(pv.rotation.y - tg) < 0.01:
					pv.rotation.y = tg
				else:
					done = false
			if done:
				door_moving.erase(k)
	if _floors_dirty:
		var keep := cur_lv
		for i in lvls.size():
			_bind(i)
			rebuild_floors()
		_bind(keep)
		_update_roof()
