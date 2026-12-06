extends Node3D
## Карта міста в 3D: вулиця, ділянки з будівлями, парк, магазин; фігурка гравця ходить по тротуарах.

const Town = preload("res://scripts/town.gd")
const Data = preload("res://scripts/data.gd")

signal arrived(lot_id: String)

var lots: Dictionary = {}
var token: Node3D
var token_body: Node3D
var path: Array = []
var target_lot := ""
var hl: MeshInstance3D
var dest_mark: MeshInstance3D
var mats: Dictionary = {}
var walk_t := 0.0
var built := false
var npcs: Array = []
var garland: MultiMeshInstance3D


func _mat(c: Color, unshaded := false) -> StandardMaterial3D:
	var key := c.to_html() + ("u" if unshaded else "")
	if mats.has(key):
		return mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mats[key] = m
	return m


var _bt: Node3D = null
var _bs: Dictionary = {}


## Збирає статичні примітиви в один меш на матеріал (менше draw call на телефоні).
func _bq(parent: Node3D, mesh: Mesh, xf: Transform3D, col: Color) -> bool:
	if parent != _bt or _bt == null:
		return false
	var key := col.to_html()
	if not _bs.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_bs[key] = {"st": st, "col": col}
	((_bs[key] as Dictionary)["st"] as SurfaceTool).append_from(mesh, 0, xf)
	return true


func _batch_begin(n: Node3D) -> void:
	_bt = n
	_bs = {}


func _batch_end() -> void:
	if _bt == null:
		return
	var am := ArrayMesh.new()
	var idx := 0
	for key in _bs:
		var e: Dictionary = _bs[key]
		(e["st"] as SurfaceTool).commit(am)
		am.surface_set_material(idx, _mat(e["col"]))
		idx += 1
	if idx > 0:
		var mi := MeshInstance3D.new()
		mi.mesh = am
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_bt.add_child(mi)
	_bt = null
	_bs = {}


## pos — центр основи, size — розміри
func _box(parent: Node3D, pos: Vector3, size: Vector3, col: Color) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	if _bq(parent, bm, Transform3D(Basis(), pos + Vector3(0, size.y * 0.5, 0)), col):
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = _mat(col)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos + Vector3(0, size.y * 0.5, 0)
	parent.add_child(mi)
	return mi


func _cyl(parent: Node3D, pos: Vector3, r_top: float, r_bot: float, h: float, col: Color) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 8
	cm.rings = 1
	if _bq(parent, cm, Transform3D(Basis(), pos + Vector3(0, h * 0.5, 0)), col):
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = _mat(col)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos + Vector3(0, h * 0.5, 0)
	parent.add_child(mi)
	return mi


func _ball(parent: Node3D, pos: Vector3, r: float, col: Color) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 8
	sm.rings = 4
	if _bq(parent, sm, Transform3D(Basis(), pos), col):
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.material_override = _mat(col)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	parent.add_child(mi)
	return mi


func _roof(parent: Node3D, pos: Vector3, size: Vector3, col: Color) -> MeshInstance3D:
	var pm := PrismMesh.new()
	pm.size = size
	if _bq(parent, pm, Transform3D(Basis(), pos + Vector3(0, size.y * 0.5, 0)), col):
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = _mat(col)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos + Vector3(0, size.y * 0.5, 0)
	parent.add_child(mi)
	return mi


func _tree(parent: Node3D, pos: Vector3, sc := 1.0) -> void:
	_cyl(parent, pos, 0.25 * sc, 0.32 * sc, 2.2 * sc, Color("6b4a2e"))
	var g := Color("4f9a45") if int(absf(pos.x * 7.0 + pos.z * 3.0)) % 2 == 0 else Color("3f8a3d")
	_ball(parent, pos + Vector3(0, 3.4 * sc, 0), 1.7 * sc, g)


func _label(parent: Node3D, text: String, pos: Vector3, size: float, col: Color) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = 40
	l.pixel_size = size * 1.6
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.shaded = false
	l.modulate = col
	l.outline_size = 6
	l.outline_modulate = Color(0.05, 0.07, 0.1, 0.95)
	l.position = pos
	parent.add_child(l)
	return l


func build() -> void:
	if built:
		return
	built = true
	_batch_begin(self)
	# земля
	_box(self, Vector3(103.0, -0.12, 0.0), Vector3(330.0, 0.12, 230.0), Color("6fae58"))
	# головна вулиця
	var x0 := Town.ROAD_X0
	var x1 := Town.ROAD_X1
	var cxm := (x0 + x1) * 0.5
	var rlen := x1 - x0
	_box(self, Vector3(cxm, 0.0, 0.0), Vector3(rlen, 0.04, 8.0), Color("3a3d44"))
	_box(self, Vector3(cxm, 0.0, -5.0), Vector3(rlen, 0.06, 2.0), Color("b9b5aa"))
	_box(self, Vector3(cxm, 0.0, 5.0), Vector3(rlen, 0.06, 2.0), Color("b9b5aa"))
	var x := x0 + 3.0
	while x < x1 - 3.0:
		_box(self, Vector3(x, 0.04, 0.0), Vector3(3.0, 0.01, 0.25), Color("e8e4c8"))
		x += 7.0
	# бічні вулиці
	for sx in [-2.0, 208.0]:
		_box(self, Vector3(sx, 0.0, 0.0), Vector3(8.0, 0.04, 120.0), Color("3a3d44"))
		for k in 7:
			_box(self, Vector3(sx, 0.04, -50.0 + 15.0 * float(k) + 5.0), Vector3(0.25, 0.01, 3.0), Color("e8e4c8"))
		_box(self, Vector3(sx - 5.0, 0.0, 0.0), Vector3(2.0, 0.06, 120.0), Color("b9b5aa"))
		_box(self, Vector3(sx + 5.0, 0.0, 0.0), Vector3(2.0, 0.06, 120.0), Color("b9b5aa"))
	# ліхтарі й дерева вздовж тротуарів
	var lx := 10.0
	var i := 0
	while lx < x1 - 6.0:
		for sz in [-6.2, 6.2]:
			_cyl(self, Vector3(lx, 0.0, sz), 0.08, 0.1, 4.2, Color("45494f"))
			_ball(self, Vector3(lx, 4.4, sz), 0.28, Color("ffe9a8"))
		if i % 3 == 1:
			_tree(self, Vector3(lx + 8.0, 0.0, -6.0), 0.8)
		lx += 16.0
		i += 1
	_batch_end()
	# ділянки
	var lay := Town.layout()
	for id in lay:
		_build_lot(str(id), lay[id])
	# підсвітка вибраної ділянки
	hl = MeshInstance3D.new()
	var hb := BoxMesh.new()
	hb.size = Vector3(1, 0.4, 1)
	hl.mesh = hb
	hl.material_override = _mat(Color(1.0, 0.85, 0.2, 0.38), true)
	hl.visible = false
	add_child(hl)
	# мітка призначення
	dest_mark = MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 0.7
	dm.bottom_radius = 0.7
	dm.height = 0.05
	dest_mark.mesh = dm
	dest_mark.material_override = _mat(Color(1.0, 0.85, 0.2, 0.7), true)
	dest_mark.visible = false
	add_child(dest_mark)
	_make_token()
	_make_npcs()
	_make_garland()


const NPC_SHIRTS := [Color("e0584a"), Color("4f8fe0"), Color("5fbf6a"), Color("e8b84a"), Color("a66ee0"), Color("e07fb0")]


func _make_npcs() -> void:
	var i := 0
	for nb in Data.NEIGHBORS:
		var n := Node3D.new()
		add_child(n)
		var body := Node3D.new()
		n.add_child(body)
		var cap := MeshInstance3D.new()
		var cm := CapsuleMesh.new()
		cm.radius = 0.4
		cm.height = 1.6
		cap.mesh = cm
		cap.material_override = _mat(NPC_SHIRTS[i % NPC_SHIRTS.size()])
		cap.position = Vector3(0, 0.8, 0)
		body.add_child(cap)
		_ball(body, Vector3(0, 1.88, 0), 0.33, Color("f1c9a5"))
		_label(n, str(nb["name"]), Vector3(0, 3.0, 0), 0.014, Color("ffffff"))
		n.position = Vector3(12.0 + float(i) * 33.0, 0.0, -4.4 if i % 2 == 0 else 4.4)
		npcs.append({"node": n, "body": body, "name": str(nb["name"]), "tgt": n.position, "wait": randf() * 3.0, "t": randf() * 6.0})
		i += 1


func _make_garland() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var sm := SphereMesh.new()
	sm.radius = 0.2
	sm.height = 0.4
	sm.radial_segments = 6
	sm.rings = 3
	mm.mesh = sm
	var cols := [Color("ff4a4a"), Color("ffd84a"), Color("4aff7a"), Color("4ab0ff"), Color("ff7aff")]
	var xs: Array = []
	var xx := 0.0
	while xx < 208.0:
		xs.append(xx)
		xx += 3.0
	mm.instance_count = xs.size() * 2
	var k := 0
	for side in [-5.0, 5.0]:
		for xv in xs:
			var sag := absf(sin(float(xv) * 0.6)) * 0.25
			mm.set_instance_transform(k, Transform3D(Basis(), Vector3(float(xv), 3.6 - sag, side)))
			mm.set_instance_color(k, cols[k % cols.size()])
			k += 1
	garland = MultiMeshInstance3D.new()
	garland.multimesh = mm
	var gm := StandardMaterial3D.new()
	gm.vertex_color_use_as_albedo = true
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	garland.material_override = gm
	garland.visible = false
	add_child(garland)


func set_garland(on: bool) -> void:
	if garland != null:
		garland.visible = on


func npc_at(p: Vector3) -> String:
	var best := ""
	var bd := 2.0
	for n in npcs:
		if not (n["node"] as Node3D).visible:
			continue
		var q: Vector3 = (n["node"] as Node3D).position
		var dd := Vector2(q.x - p.x, q.z - p.z).length()
		if dd < bd:
			bd = dd
			best = str(n["name"])
	return best


func _update_npcs(dt: float) -> void:
	for n in npcs:
		var nd: Node3D = n["node"]
		var body: Node3D = n["body"]
		if float(n.get("inside", 0.0)) > 0.0:
			n["inside"] = float(n["inside"]) - dt
			if float(n["inside"]) <= 0.0:
				nd.visible = true
				n["tgt"] = Vector3(nd.position.x, 0.0, -4.4 if nd.position.z < 0.0 else 4.4)
			continue
		if float(n["wait"]) > 0.0:
			n["wait"] = float(n["wait"]) - dt
			body.position.y = lerpf(body.position.y, 0.0, 0.3)
			continue
		var tgt: Vector3 = n["tgt"]
		var dv := tgt - nd.position
		dv.y = 0.0
		if dv.length() < 0.3:
			if str(n.get("enter", "")) != "":
				n["enter"] = ""
				n["inside"] = randf_range(8.0, 20.0)
				nd.visible = false
				continue
			if randf() < 0.35 and not lots.is_empty():
				var keys := lots.keys()
				var lid := str(keys[randi() % keys.size()])
				var dpos: Vector3 = door_of(lid)
				n["enter"] = lid
				n["tgt"] = Vector3(dpos.x, 0.0, dpos.z)
				continue
			var nx := clampf(nd.position.x + randf_range(-30.0, 30.0), 2.0, 205.0)
			n["tgt"] = Vector3(nx, 0.0, -4.4 if randf() < 0.5 else 4.4)
			n["wait"] = randf_range(1.0, 6.0)
			continue
		var dir := dv.normalized()
		nd.position += dir * 1.7 * dt
		nd.rotation.y = lerp_angle(nd.rotation.y, atan2(dir.x, dir.z), 0.2)
		n["t"] = float(n["t"]) + dt
		body.position.y = absf(sin(float(n["t"]) * 7.0)) * 0.1


func _make_token() -> void:
	token = Node3D.new()
	add_child(token)
	token_body = Node3D.new()
	token.add_child(token_body)
	var cap := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.45
	cm.height = 1.7
	cap.mesh = cm
	cap.material_override = _mat(Color("ff8a3d"))
	cap.position = Vector3(0, 0.85, 0)
	token_body.add_child(cap)
	_ball(token_body, Vector3(0, 2.0, 0), 0.36, Color("f1c9a5"))
	var ring := _cyl(token, Vector3(0, 0.02, 0), 0.9, 0.9, 0.04, Color(1, 1, 1, 0.5))
	ring.material_override = _mat(Color(1, 1, 1, 0.5), true)
	_label(token, "Ви", Vector3(0, 3.4, 0), 0.016, Color("fff1c0"))


func _build_lot(id: String, ent: Dictionary) -> void:
	var l := Town.lot(id)
	var r: Rect2 = ent["rect"]
	var south: bool = ent["south"]
	var root := Node3D.new()
	root.position = Vector3(r.position.x + r.size.x * 0.5, 0.0, r.position.y + r.size.y * 0.5)
	if south:
		root.rotation.y = PI
	add_child(root)
	# у локальних координатах: фасад (до вулиці) — це +z
	var w := r.size.x
	var h := r.size.y
	var kind := str(l["kind"])
	var ground := Color("7dbb62")
	_batch_begin(root)
	match kind:
		"empty":
			ground = Color("c9b98a")
		"park":
			ground = Color("5fae52")
		"shop", "gym", "cafe", "hospital":
			ground = Color("9c9fa6")
	_box(root, Vector3(0, 0, 0), Vector3(w, 0.08, h), ground)
	# паркан (з трьох боків)
	var fc := Color("efe9dc")
	_box(root, Vector3(-w * 0.5 + 0.15, 0.08, 0), Vector3(0.3, 0.7, h), fc)
	_box(root, Vector3(w * 0.5 - 0.15, 0.08, 0), Vector3(0.3, 0.7, h), fc)
	_box(root, Vector3(0, 0.08, -h * 0.5 + 0.15), Vector3(w, 0.7, 0.3), fc)
	# живопліт з фасаду (з проходом по центру)
	var hw := (w - 5.0) * 0.5
	_box(root, Vector3(-w * 0.5 + hw * 0.5, 0.08, h * 0.5 - 0.4), Vector3(hw, 0.9, 0.7), Color("4a8f3f"))
	_box(root, Vector3(w * 0.5 - hw * 0.5, 0.08, h * 0.5 - 0.4), Vector3(hw, 0.9, 0.7), Color("4a8f3f"))
	# доріжка від входу
	_box(root, Vector3(0, 0.08, h * 0.25), Vector3(2.4, 0.04, h * 0.5), Color("d9cba4"))
	match kind:
		"empty":
			_decor_empty(root, w, h)
		"ready":
			_decor_house(root, w, h, str(l.get("built", "cozy")))
		"park":
			_decor_park(root, w, h)
		"shop":
			_decor_shop(root, w, h)
		"gym":
			_decor_gym(root, w, h)
		"cafe":
			_decor_cafe(root, w, h)
		"hospital":
			_decor_hospital(root, w, h)
	_batch_end()
	var lab := _label(root, str(l["name"]), Vector3(0, 11.0, 0), 0.05, Color.WHITE)
	var sub := _label(root, "", Vector3(0, 7.6, 0), 0.04, Color("bfe7ff"))
	ent["label"] = lab
	ent["sub"] = sub
	ent["root"] = root
	ent["fest"] = _build_fest(root, kind, w, h)
	lots[id] = ent


func _lit_tree(parent: Node3D, pos: Vector3, col: Color) -> void:
	_cyl(parent, pos + Vector3(0, 0.6, 0), 0.0, 0.8, 1.6, Color("2f8f4a"))
	_cyl(parent, pos + Vector3(0, 1.5, 0), 0.0, 0.55, 1.2, Color("2f8f4a"))
	_ball(parent, pos + Vector3(0, 2.2, 0), 0.22, Color("ffe066"))
	for k in 4:
		var a := float(k) * 1.6
		_ball(parent, pos + Vector3(cos(a) * 0.5, 0.9 + float(k) * 0.3, sin(a) * 0.5), 0.12, col)


func _build_fest(root: Node3D, kind: String, w: float, h: float) -> Dictionary:
	var out := {}
	var ny := Node3D.new()
	ny.visible = false
	root.add_child(ny)
	_lit_tree(ny, Vector3(-2.2, 0.08, h * 0.5 - 1.6), Color("ff4a4a"))
	_lit_tree(ny, Vector3(2.2, 0.08, h * 0.5 - 1.6), Color("4ab0ff"))
	out["ny"] = ny
	if kind == "shop":
		var fair := Node3D.new()
		fair.visible = false
		root.add_child(fair)
		var cols := [Color("ff5a4a"), Color("ffd84a"), Color("4ab0ff"), Color("5fd37a")]
		for k in 3:
			var sx := -6.0 + float(k) * 6.0
			_box(fair, Vector3(sx, 0.08, h * 0.5 - 3.5), Vector3(3.6, 1.0, 1.6), Color("b0875a"))
			_box(fair, Vector3(sx, 2.4, h * 0.5 - 3.5), Vector3(4.0, 0.2, 2.2), cols[k % cols.size()])
			_box(fair, Vector3(sx - 1.8, 1.2, h * 0.5 - 3.5), Vector3(0.1, 2.4, 0.1), Color("6a4a2a"))
			_box(fair, Vector3(sx + 1.8, 1.2, h * 0.5 - 3.5), Vector3(0.1, 2.4, 0.1), Color("6a4a2a"))
		for k in 8:
			var bx := -w * 0.5 + 1.5 + float(k) * (w - 3.0) / 7.0
			_box(fair, Vector3(bx, 4.2, h * 0.5 - 1.0), Vector3(0.9, 0.9, 0.05), cols[k % cols.size()])
		out["fair"] = fair
	if kind == "park":
		var con := Node3D.new()
		con.visible = false
		root.add_child(con)
		_box(con, Vector3(0, 0.1, -h * 0.25), Vector3(12.0, 0.8, 5.0), Color("5a4a8a"))
		_box(con, Vector3(0, 3.6, -h * 0.25 - 2.3), Vector3(12.0, 5.8, 0.3), Color("3a2f66"))
		var lc := [Color("ff4aff"), Color("4affff"), Color("ffe84a")]
		for k in 3:
			_ball(con, Vector3(-4.0 + float(k) * 4.0, 5.0, -h * 0.25 + 1.0), 0.45, lc[k])
		for k in 12:
			_ball(con, Vector3(-7.0 + float(k) * 1.3, 0.5, -h * 0.25 + 5.5 + float(k % 3) * 1.2), 0.3, Color("f1c9a5"))
		out["concert"] = con
	return out


func set_event(ev: String) -> void:
	for id in lots:
		var f: Dictionary = (lots[id] as Dictionary).get("fest", {})
		if f.has("ny"):
			(f["ny"] as Node3D).visible = ev == "newyear"
		if f.has("fair"):
			(f["fair"] as Node3D).visible = ev == "fair"
		if f.has("concert"):
			(f["concert"] as Node3D).visible = ev == "concert"
	if garland != null:
		garland.visible = ev != ""
		var pal := {"newyear": [Color("ff4a4a"), Color("ffd84a"), Color("4aff7a"), Color("4ab0ff"), Color("ff7aff")], "fair": [Color("ffd84a"), Color("ff9a3a"), Color("ffe9a0")], "concert": [Color("b04aff"), Color("4a9aff"), Color("ff4aff")]}
		if pal.has(ev):
			var cols: Array = pal[ev]
			for k in garland.multimesh.instance_count:
				garland.multimesh.set_instance_color(k, cols[k % cols.size()])

func _decor_empty(root: Node3D, w: float, h: float) -> void:
	# табличка «Продається» і кілька дерев
	_cyl(root, Vector3(w * 0.5 - 4.0, 0.0, h * 0.5 - 2.5), 0.1, 0.1, 2.6, Color("6b4a2e"))
	_box(root, Vector3(w * 0.5 - 4.0, 2.0, h * 0.5 - 2.5), Vector3(2.6, 1.3, 0.15), Color("d84a3a"))
	for k in 4:
		_tree(root, Vector3(-w * 0.5 + 3.0 + float(k) * (w - 6.0) / 3.0, 0.0, -h * 0.5 + 3.0), 1.0)
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		_box(root, Vector3(c.x * (w * 0.5 - 2.0), 0.0, c.y * (h * 0.5 - 2.0)), Vector3(0.25, 1.2, 0.25), Color("e8c24a"))


func _decor_house(root: Node3D, w: float, h: float, style: String) -> void:
	var wall := Color("ecdcbc")
	var roof := Color("b5513a")
	var bw := minf(w * 0.58, 20.0)
	var bd := minf(h * 0.42, 13.0)
	var hgt := 5.4
	match style:
		"studio":
			wall = Color("c9d9ea")
			roof = Color("5a6a88")
			bw = w * 0.6
			bd = h * 0.4
			hgt = 4.6
		"family":
			wall = Color("f2e6c8")
			roof = Color("8a4a3a")
			bw = minf(w * 0.6, 24.0)
			bd = minf(h * 0.4, 14.0)
			hgt = 6.2
	var cz := -h * 0.5 + bd * 0.5 + h * 0.12
	_box(root, Vector3(0, 0.08, cz), Vector3(bw, hgt, bd), wall)
	_roof(root, Vector3(0, 0.08 + hgt, cz), Vector3(bw + 1.2, hgt * 0.62, bd + 1.2), roof)
	if style == "family":
		# прибудова
		_box(root, Vector3(bw * 0.5 + 2.2, 0.08, cz + 1.5), Vector3(5.0, 3.6, bd * 0.6), wall)
		_roof(root, Vector3(bw * 0.5 + 2.2, 3.68, cz + 1.5), Vector3(6.0, 2.2, bd * 0.6 + 1.0), roof)
	var fz := cz + bd * 0.5 + 0.1
	_box(root, Vector3(0, 0.08, fz), Vector3(1.8, 3.0, 0.25), Color("6b4a2e"))
	for sx in [-1.0, 1.0]:
		_box(root, Vector3(sx * bw * 0.28, 1.6, fz), Vector3(2.2, 1.8, 0.25), Color("9fd4f0"))
	# доріжка до дверей
	_box(root, Vector3(0, 0.08, (fz + h * 0.5) * 0.5), Vector3(2.0, 0.05, h * 0.5 - fz), Color("cdbf98"))
	for k in 3:
		_tree(root, Vector3(-w * 0.5 + 3.0 + float(k) * 4.0, 0.0, -h * 0.5 + 3.0), 0.9)
	_tree(root, Vector3(w * 0.5 - 3.5, 0.0, h * 0.25), 0.9)
	_box(root, Vector3(-w * 0.5 + 3.5, 0.08, h * 0.25), Vector3(2.6, 0.5, 1.2), Color("c75a8a"))


func _decor_park(root: Node3D, w: float, h: float) -> void:
	_box(root, Vector3(0, 0.08, 0), Vector3(w - 2.0, 0.05, 3.0), Color("d9cba4"))
	_box(root, Vector3(0, 0.08, 0), Vector3(3.0, 0.05, h - 2.0), Color("d9cba4"))
	_cyl(root, Vector3(-w * 0.25, 0.08, -h * 0.2), 5.5, 5.5, 0.12, Color("5aa8d8"))
	_cyl(root, Vector3(0, 0.08, 0), 1.6, 1.6, 0.9, Color("a8adb5"))
	_cyl(root, Vector3(0, 0.98, 0), 0.5, 0.5, 1.6, Color("7ec4e8"))
	for k in 14:
		var a := float(k) * 2.4 + 0.5
		var rr := 9.0 + float(k % 4) * 2.0
		var px := clampf(cos(a) * rr * 1.4, -w * 0.5 + 2.5, w * 0.5 - 2.5)
		var pz := clampf(sin(a) * rr * 0.95, -h * 0.5 + 2.5, h * 0.5 - 4.0)
		if absf(px) < 3.0 or absf(pz) < 3.0:
			continue
		if Vector2(px + w * 0.25, pz + h * 0.2).length() < 7.5:
			continue
		_tree(root, Vector3(px, 0.0, pz), 1.0 + float(k % 3) * 0.15)
	for b in [Vector3(-5, 0, 2.6), Vector3(5, 0, -2.6), Vector3(-5, 0, -2.6), Vector3(5, 0, 2.6)]:
		_box(root, Vector3(b.x, 0.08, b.z), Vector3(2.2, 0.55, 0.7), Color("8a5a36"))
	# майданчик
	_box(root, Vector3(w * 0.28, 0.08, -h * 0.22), Vector3(8.0, 0.06, 6.0), Color("c8624a"))
	_box(root, Vector3(w * 0.28, 0.14, -h * 0.22 - 2.0), Vector3(5.0, 2.0, 0.2), Color("e8c24a"))


func _decor_shop(root: Node3D, w: float, h: float) -> void:
	var bw := w * 0.84
	var bd := h * 0.4
	var cz := -h * 0.5 + bd * 0.5 + 1.5
	_box(root, Vector3(0, 0.08, cz), Vector3(bw, 5.2, bd), Color("f3ead2"))
	_box(root, Vector3(0, 5.28, cz), Vector3(bw + 0.6, 0.5, bd + 0.6), Color("e8a24a"))
	var fz := cz + bd * 0.5 + 0.1
	_box(root, Vector3(0, 0.08, fz), Vector3(bw * 0.7, 2.6, 0.2), Color("9fd4f0"))
	_box(root, Vector3(0, 2.7, fz + 0.8), Vector3(bw * 0.8, 0.3, 1.8), Color("d8503a"))
	for k in 5:
		_box(root, Vector3(-bw * 0.4 + float(k) * bw * 0.2 + bw * 0.1, 2.72, fz + 0.9), Vector3(bw * 0.1, 0.32, 1.8), Color.WHITE)
	for k in 3:
		_box(root, Vector3(-w * 0.3 + float(k) * w * 0.3, 0.08, h * 0.28), Vector3(2.0, 1.5, 4.2), [Color("d85a5a"), Color("5a8ad8"), Color("e8e8e8")][k])


func _decor_hospital(root: Node3D, w: float, h: float) -> void:
	var bw := w * 0.8
	var bd := h * 0.45
	var cz := -h * 0.5 + bd * 0.5 + 1.5
	_box(root, Vector3(0, 0.08, cz), Vector3(bw, 7.0, bd), Color("f4f6f8"))
	_box(root, Vector3(0, 7.08, cz), Vector3(bw + 0.5, 0.4, bd + 0.5), Color("c9d2da"))
	var fz := cz + bd * 0.5 + 0.1
	_box(root, Vector3(0, 0.08, fz), Vector3(bw * 0.3, 2.8, 0.2), Color("9fd4f0"))
	for k in 4:
		_box(root, Vector3(-bw * 0.38 + float(k) * bw * 0.25, 3.4, fz), Vector3(1.6, 1.4, 0.2), Color("9fd4f0"))
		_box(root, Vector3(-bw * 0.38 + float(k) * bw * 0.25, 5.2, fz), Vector3(1.6, 1.4, 0.2), Color("9fd4f0"))
	# червоний хрест
	_box(root, Vector3(0, 8.6, cz + bd * 0.5), Vector3(3.2, 1.0, 0.4), Color("e0383e"))
	_box(root, Vector3(0, 8.6, cz + bd * 0.5), Vector3(1.0, 3.2, 0.4), Color("e0383e"))


func _decor_gym(root: Node3D, w: float, h: float) -> void:
	var bw := w * 0.7
	var bd := h * 0.42
	var cz := -h * 0.5 + bd * 0.5 + 1.5
	_box(root, Vector3(0, 0.08, cz), Vector3(bw, 6.0, bd), Color("6f7f95"))
	_box(root, Vector3(0, 4.2, cz + bd * 0.5 + 0.05), Vector3(bw, 1.6, 0.2), Color("d85a5a"))
	var fz := cz + bd * 0.5 + 0.1
	_box(root, Vector3(0, 0.08, fz), Vector3(3.0, 2.8, 0.2), Color("9fd4f0"))
	# гантель на даху
	_box(root, Vector3(0, 6.2, cz), Vector3(5.0, 0.5, 0.5), Color("303338"))
	for sx in [-2.8, 2.8]:
		_box(root, Vector3(sx, 6.0, cz), Vector3(0.7, 1.4, 1.4), Color("303338"))
	_box(root, Vector3(-w * 0.3, 0.08, h * 0.28), Vector3(5.0, 0.05, 8.0), Color("c8624a"))


func _decor_cafe(root: Node3D, w: float, h: float) -> void:
	var bw := w * 0.6
	var bd := h * 0.4
	var cz := -h * 0.5 + bd * 0.5 + 1.5
	_box(root, Vector3(0, 0.08, cz), Vector3(bw, 4.4, bd), Color("f1d9b0"))
	_roof(root, Vector3(0, 4.48, cz), Vector3(bw + 1.0, 2.4, bd + 1.0), Color("b9633a"))
	var fz := cz + bd * 0.5 + 0.1
	_box(root, Vector3(0, 0.08, fz), Vector3(1.8, 2.8, 0.2), Color("6b4a2e"))
	_box(root, Vector3(-bw * 0.3, 0.9, fz), Vector3(2.6, 1.6, 0.2), Color("9fd4f0"))
	_box(root, Vector3(bw * 0.3, 0.9, fz), Vector3(2.6, 1.6, 0.2), Color("9fd4f0"))
	for k in 3:
		var tx := -w * 0.28 + float(k) * w * 0.28
		_cyl(root, Vector3(tx, 0.08, h * 0.22), 0.06, 0.06, 1.8, Color("45494f"))
		_cyl(root, Vector3(tx, 1.8, h * 0.22), 0.0, 1.5, 0.5, [Color("d8503a"), Color("e8c24a"), Color("5aa8d8")][k])
		_cyl(root, Vector3(tx, 0.08, h * 0.22), 0.7, 0.7, 0.8, Color("e8e4d8"))


# ---------------------------------------------------------------- стан

func refresh(owned: Array, cur_lot: String, money: int) -> void:
	for id in lots:
		var ent: Dictionary = lots[id]
		var l := Town.lot(str(id))
		var sub: Label3D = ent["sub"]
		var txt := ""
		var col := Color("bfe7ff")
		if Town.is_home(l):
			if owned.has(str(id)):
				txt = "ваша ділянка"
				col = Color("9fe39a")
			else:
				txt = "§%d" % int(l["price"])
				col = Color("ffd98a") if money >= int(l["price"]) else Color("ff9a8a")
		else:
			txt = str(Town.KIND_NAMES.get(str(l["kind"]), ""))
		if str(id) == cur_lot:
			txt += "\n(ви тут)"
		sub.text = txt
		sub.modulate = col


func lot_at(p: Vector3) -> String:
	for id in lots:
		var r: Rect2 = (lots[id] as Dictionary)["rect"]
		if r.grow(0.5).has_point(Vector2(p.x, p.z)):
			return str(id)
	return ""


func select_lot(id: String) -> void:
	if id == "" or not lots.has(id):
		hl.visible = false
		return
	var r: Rect2 = (lots[id] as Dictionary)["rect"]
	hl.visible = true
	hl.position = Vector3(r.position.x + r.size.x * 0.5, 0.2, r.position.y + r.size.y * 0.5)
	hl.scale = Vector3(r.size.x, 1.0, r.size.y)


func door_of(id: String) -> Vector3:
	return (lots[id] as Dictionary)["door"]


func place_token(id: String) -> void:
	path.clear()
	target_lot = ""
	dest_mark.visible = false
	if lots.has(id):
		token.position = door_of(id)
	else:
		token.position = Vector3(100.0, 0.0, 4.6)
	token.rotation.y = 0.0


func walk_to(p: Vector3, lot_id := "") -> void:
	var q := Vector2(clampf(p.x, Town.WALK.position.x, Town.WALK.end.x), clampf(p.z, Town.WALK.position.y, Town.WALK.end.y))
	var dest := Vector3(q.x, 0.0, q.y)
	path = [dest]
	target_lot = lot_id
	dest_mark.visible = lot_id == ""
	dest_mark.position = dest + Vector3(0, 0.1, 0)


func walk_to_lot(id: String) -> void:
	if lots.has(id):
		walk_to(door_of(id), id)


func is_walking() -> bool:
	return not path.is_empty()


var cull_t := 0.0
var npc_t := 0.0


func _cull_lots() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var cp := cam.global_position
	for id in lots:
		var rt: Node3D = lots[id]["root"]
		var d := Vector2(rt.position.x - cp.x, rt.position.z - cp.z).length()
		var vis := d < 95.0
		if rt.visible != vis:
			rt.visible = vis


func _process(dt: float) -> void:
	if not visible or token == null:
		return
	cull_t -= dt
	if cull_t <= 0.0:
		cull_t = 0.3
		_cull_lots()
	npc_t += dt
	if npc_t >= 0.05:
		_update_npcs(npc_t)
		npc_t = 0.0
	if path.is_empty():
		token_body.position.y = lerpf(token_body.position.y, 0.0, 0.3)
		return
	var tgt: Vector3 = path[0]
	var d := tgt - token.position
	d.y = 0.0
	var step := 11.0 * dt
	walk_t += dt
	token_body.position.y = absf(sin(walk_t * 11.0)) * 0.16
	if d.length() <= step:
		token.position = tgt
		path.pop_front()
		if path.is_empty():
			dest_mark.visible = false
			var tl := target_lot
			target_lot = ""
			if tl != "":
				arrived.emit(tl)
		return
	var dir := d.normalized()
	token.position += dir * step
	token.rotation.y = lerp_angle(token.rotation.y, atan2(dir.x, dir.z), 0.3)
