extends Node3D
## Персонаж: зовнішність, потреби, навички, дії та рух.

const Food = preload("res://scripts/food.gd")
const Data = preload("res://scripts/data.gd")
const Furn = preload("res://scripts/furn.gd")

static var _scenes: Dictionary = {}

var info: Dictionary = {}
var needs: Dictionary = {}
var skill_lvl: Dictionary = {}
var skill_xp: Dictionary = {}
var career: Dictionary = {"id": "", "level": 0, "perf": 0.0, "tasks": [], "task_day": -1}
var rel: Dictionary = {}
var is_npc := false
var ctx: Node = null
var skel: Skeleton3D
var bone: Dictionary = {}
var tile := Vector2i(0, 0)
var pose := "stand"
var phase := 0.0
var model_root: Node3D
var sm := {}
var path: Array = []
var queue: Array = []
var carry := ""
var cur: Dictionary = {}
var away := false
var away_left := 0.0
var away_total := 1.0
var away_kind := "work"
var away_who := ""
var idle_t := 0.0
var yaw := 0.0
var ring: MeshInstance3D
var nameplate: Label3D
var bubble: Label3D
var lie := 0.0
var seat_y := 0.0
var lv := 0
var climb_from := Vector3.ZERO
var climb_to := Vector3.ZERO
var climb_y0 := 0.0
var climb_y1 := 0.0
var buffs: Array = []
var preg_min: float = 0.0
var age_min: float = 0.0
var starve_min: float = 0.0


func stage() -> String:
	return str(info.get("stage", "adult"))


func apply_stage() -> void:
	var k: float = {"baby": 0.42, "child": 0.62, "teen": 0.86}.get(stage(), 1.0)
	var hk: float = 1.0 + 0.1 * clampf(float(info.get("b_h", 0.0)), -1.0, 1.0)
	scale = Vector3(k * hk, k * hk, k * hk)
var wishes: Array = []
var enter_t := 1.0
var enter_from := Vector3.ZERO
var enter_to := Vector3.ZERO
var visit_left := 0.0
var patient: Dictionary = {}
var aspiration_done := false
var shift_start := -1


func setup(i: Dictionary, npc: bool) -> void:
	info = i
	is_npc = npc
	add_to_group("sims")
	for n in Data.NEEDS:
		needs[n] = 75.0
	needs["comfort"] = 50.0
	for s in Data.SKILLS:
		skill_lvl[s] = 0
		skill_xp[s] = 0.0
	_build_model()
	ring = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.5
	cm.bottom_radius = 0.5
	cm.height = 0.03
	ring.mesh = cm
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(0.4, 1.0, 0.5, 0.55)
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = rm
	ring.position.y = 0.04
	ring.visible = false
	add_child(ring)
	nameplate = Label3D.new()
	nameplate.text = str(info["name"])
	nameplate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nameplate.no_depth_test = true
	nameplate.fixed_size = true
	nameplate.pixel_size = 0.0009
	nameplate.font_size = 28
	nameplate.outline_size = 8
	nameplate.position.y = 2.1
	add_child(nameplate)
	bubble = Label3D.new()
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.no_depth_test = true
	bubble.fixed_size = true
	bubble.pixel_size = 0.0009
	bubble.font_size = 26
	bubble.outline_size = 8
	bubble.modulate = Color("ffe08a")
	bubble.position.y = 2.45
	add_child(bubble)


static func _scene(gender: String) -> PackedScene:
	if not _scenes.has(gender):
		var p := "res://assets/models/char_%s.glb" % ("female" if gender == "f" else "male")
		_scenes[gender] = load(p)
	return _scenes[gender]


func _build_model() -> void:
	for c in get_children():
		if c.has_meta("model"):
			c.queue_free()
	var root := _scene(str(info["gender"])).instantiate() as Node3D
	root.set_meta("model", true)
	add_child(root)
	model_root = root
	sm.clear()
	skel = _find_skel(root)
	bone.clear()
	if skel != null:
		for bn in ["Hips", "Spine", "Neck", "Head", "LeftArm", "LeftForeArm", "RightArm", "RightForeArm", "LeftUpLeg", "LeftLeg", "RightUpLeg", "RightLeg", "LeftFoot", "RightFoot"]:
			bone[bn] = skel.find_bone(bn)
		_extend_skeleton()
	apply_look()


func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for c in n.get_children():
		var r := _find_skel(c)
		if r != null:
			return r
	return null


func _bp(bn: String, q: Basis) -> void:
	var i: int = int(bone.get(bn, -1))
	if i >= 0:
		skel.set_bone_pose_rotation(i, q.get_rotation_quaternion())


func apply_look() -> void:
	var skin: Color = Data.SKIN_TONES[int(info["skin"]) % Data.SKIN_TONES.size()]
	var hair: Color = Data.HAIR_COLORS[int(info["hair"]) % Data.HAIR_COLORS.size()]
	var shirt: Color = Data.SHIRT_COLORS[int(info["shirt"]) % Data.SHIRT_COLORS.size()]
	var pants: Color = Data.PANTS_COLORS[int(info["pants"]) % Data.PANTS_COLORS.size()]
	var shoes: Color = Data.SHOE_COLORS[int(info.get("shoes", 0)) % Data.SHOE_COLORS.size()]
	var eyes: Color = Data.EYE_COLORS[int(info.get("eyes", 0)) % Data.EYE_COLORS.size()]
	var cols := {"skin": skin, "hair": hair, "shirt": shirt, "pants": pants, "shoes": shoes, "eyes": eyes, "white": Color("f0f0f0")}
	var cache: Dictionary = {}
	for mi in _meshes(self):
		for s in mi.mesh.get_surface_count():
			var m: Material = mi.mesh.surface_get_material(s)
			var nm := m.resource_name if m != null else "skin"
			var c: Color = cols.get(nm, skin)
			if not cache.has(nm):
				var sm := StandardMaterial3D.new()
				sm.albedo_color = c
				sm.roughness = 0.85
				cache[nm] = sm
			mi.set_surface_override_material(s, cache[nm])
	var g := str(info["gender"])
	var style := int(info["style"])
	var beard := int(info["beard"])
	var head := int(info["head"])
	var vis: Dictionary = {}
	if g == "m":
		vis["acc_Hair"] = style == 1 and head == 0
		vis["acc_Cap_Hair"] = head == 1 and style == 1
		vis["acc_Cap"] = head == 1 and style == 0
		vis["acc_Beard"] = beard == 1
		vis["acc_BeardFull"] = beard == 2
		vis["acc_Moustache"] = beard == 3
	else:
		vis["acc_ShortHair_1"] = style == 1
		vis["acc_ShortHair_2"] = style == 2
		vis["acc_PonyTail"] = style == 3
		vis["acc_Hat"] = head == 1
	for k in vis:
		var n := find_child(k, true, false) as Node3D
		if n != null:
			n.visible = bool(vis[k])
	apply_body()
	_apply_accs()
	apply_stage()


## Додаткові кістки: ім'я, батьківська кістка, центр (простір моделі), радіуси впливу, звідки забирати вагу
const EXTRA := [
	["ChestL", "Spine", Vector3(0.065, 1.24, 0.075), Vector3(0.09, 0.09, 0.12), [1]],
	["ChestR", "Spine", Vector3(-0.065, 1.24, 0.075), Vector3(0.09, 0.09, 0.12), [1]],
	["Belly", "Spine", Vector3(0.0, 1.07, 0.06), Vector3(0.14, 0.10, 0.12), [0, 1]],
	["ButtL", "Hips", Vector3(0.065, 0.94, -0.075), Vector3(0.09, 0.11, 0.12), [0, 10, 13]],
	["ButtR", "Hips", Vector3(-0.065, 0.94, -0.075), Vector3(0.09, 0.11, 0.12), [0, 10, 13]],
]
static var _body_mesh: Dictionary = {}
var bone_rest: Dictionary = {}


func _extend_skeleton() -> void:
	var first := skel.get_bone_count()
	var idxs: Array = []
	for e in EXTRA:
		var par: int = skel.find_bone(str(e[1]))
		var gp: Vector3 = skel.get_bone_global_rest(par).origin
		var loc: Vector3 = (e[2] as Vector3) - gp
		var i := skel.get_bone_count()
		skel.add_bone(str(e[0]))
		skel.set_bone_parent(i, par)
		skel.set_bone_rest(i, Transform3D(Basis(), loc))
		skel.reset_bone_pose(i)
		bone[str(e[0])] = i
		bone_rest[str(e[0])] = loc
		idxs.append(i)
	var bm := find_child("body", true, false) as MeshInstance3D
	if bm == null or bm.mesh == null or bm.skin == null or DisplayServer.get_name() == "headless":
		return
	var g := str(info["gender"])
	if not _body_mesh.has(g):
		_body_mesh[g] = _remap_mesh(bm.mesh as ArrayMesh, first)
	if _body_mesh[g] == null:
		return
	var old: Skin = bm.skin
	var ns := Skin.new()
	for k in old.get_bind_count():
		var nm := old.get_bind_name(k)
		if nm == "":
			nm = skel.get_bone_name(old.get_bind_bone(k))
		ns.add_named_bind(nm, old.get_bind_pose(k))
	for e in EXTRA:
		ns.add_named_bind(str(e[0]), skel.get_bone_global_rest(int(bone[str(e[0])])).affine_inverse())
	bm.mesh = _body_mesh[g]
	bm.skin = ns


## Перерозподіляє ваги вершин на нові кістки (один раз на стать)
static func _remap_mesh(src: ArrayMesh, first: int) -> ArrayMesh:
	var out := ArrayMesh.new()
	for sidx in src.get_surface_count():
		var arr: Array = src.surface_get_arrays(sidx)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var bi: PackedInt32Array = arr[Mesh.ARRAY_BONES] if arr[Mesh.ARRAY_BONES] != null else PackedInt32Array()
		var bw: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS] if arr[Mesh.ARRAY_WEIGHTS] != null else PackedFloat32Array()
		var n := verts.size()
		if n > 0 and bi.size() == n * 4 and bw.size() == n * 4 and n > 500:
			for v in n:
				var wd: Dictionary = {}
				for k in 4:
					if bw[v * 4 + k] > 0.0:
						wd[bi[v * 4 + k]] = float(wd.get(bi[v * 4 + k], 0.0)) + bw[v * 4 + k]
				var changed := false
				for ei in EXTRA.size():
					var e: Array = EXTRA[ei]
					var c: Vector3 = e[2]
					var r: Vector3 = e[3]
					var d: Vector3 = verts[v] - c
					var f: float = 1.0 - clampf(Vector3(d.x / r.x, d.y / r.y, d.z / r.z).length(), 0.0, 1.0)
					if f <= 0.0:
						continue
					# груди й живіт — тільки спереду, сідниці — тільки ззаду
					if (ei < 3 and d.z < -0.03) or (ei >= 3 and d.z > 0.03):
						continue
					f = f * f * (3.0 - 2.0 * f)
					var pool := 0.0
					for pj in (e[4] as Array):
						pool += float(wd.get(pj, 0.0))
					if pool <= 0.0:
						continue
					var mv := f * 0.95
					for pj in (e[4] as Array):
						if wd.has(pj):
							wd[pj] = float(wd[pj]) * (1.0 - mv)
					wd[first + ei] = float(wd.get(first + ei, 0.0)) + pool * mv
					changed = true
				if not changed:
					continue
				var keys: Array = wd.keys()
				keys.sort_custom(func(x: int, y: int) -> bool: return float(wd[x]) > float(wd[y]))
				var tot := 0.0
				for k in mini(4, keys.size()):
					tot += float(wd[keys[k]])
				for k in 4:
					if k < keys.size():
						bi[v * 4 + k] = int(keys[k])
						bw[v * 4 + k] = float(wd[keys[k]]) / tot
					else:
						bi[v * 4 + k] = 0
						bw[v * 4 + k] = 0.0
			arr[Mesh.ARRAY_BONES] = bi
			arr[Mesh.ARRAY_WEIGHTS] = bw
		out.add_surface_from_arrays(src.surface_get_primitive_type(sidx), arr)
		out.surface_set_material(sidx, src.surface_get_material(sidx))
		out.surface_set_name(sidx, src.surface_get_name(sidx))
	return out


## Повзунки фігури: масштаб кісток (-1..1)
func apply_body() -> void:
	if skel == null or model_root == null:
		return
	var w: float = clampf(float(info.get("b_w", 0.0)), -1.0, 1.0)
	var bust: float = clampf(float(info.get("b_bust", 0.0)), -1.0, 1.0)
	var butt: float = clampf(float(info.get("b_butt", 0.0)), -1.0, 1.0)
	var sh: float = clampf(float(info.get("b_sh", 0.0)), -1.0, 1.0)
	var hd: float = clampf(float(info.get("b_head", 0.0)), -1.0, 1.0)
	var lg: float = clampf(float(info.get("b_leg", 0.0)), -1.0, 1.0)
	var bl: float = clampf(float(info.get("b_belly", 0.0)), -1.0, 1.0)
	model_root.scale = Vector3(1.0 + 0.12 * w, 1.0, 1.0 + 0.12 * w)
	var spine := Vector3(1.0 + 0.16 * sh, 1.0, 1.0)
	_bs("Spine", spine)
	_bs("Neck", Vector3(1.0 / spine.x, 1.0, 1.0))
	_bs("Head", Vector3.ONE * (1.0 + 0.2 * hd))
	var lk := 1.0 + 0.12 * lg
	for sd in ["Left", "Right"]:
		_bs(sd + "UpLeg", Vector3(lk, 1.0 + 0.1 * lg, lk))
	for sd in ["L", "R"]:
		_bx_pose("Chest" + sd, Vector3.ONE * (1.0 + 0.6 * bust), Vector3(0, 0, 0.02 * bust))
		_bx_pose("Butt" + sd, Vector3.ONE * (1.0 + 0.55 * butt), Vector3(0, 0, -0.02 * butt))
	var bk: float = clampf(bl + 0.6 * w, -1.0, 1.6)
	_bx_pose("Belly", Vector3(1.0 + 0.3 * bk, 1.0, 1.0 + 0.45 * bk), Vector3(0, 0, 0.015 * bk))


func _bx_pose(bn: String, sc: Vector3, off: Vector3) -> void:
	var i: int = int(bone.get(bn, -1))
	if i < 0:
		return
	skel.set_bone_pose_position(i, (bone_rest[bn] as Vector3) + off)
	skel.set_bone_pose_scale(i, sc)


func _bs(bn: String, v: Vector3) -> void:
	var i: int = int(bone.get(bn, -1))
	if i >= 0:
		skel.set_bone_pose_scale(i, v)


func _acc_mesh(par: Node3D, m: Mesh, pos: Vector3, col: Color, rot := Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	var mt := StandardMaterial3D.new()
	mt.albedo_color = col
	mt.roughness = 0.7
	mi.material_override = mt
	mi.position = pos
	mi.rotation = rot
	par.add_child(mi)


func _bx(x: float, y: float, z: float) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = Vector3(x, y, z)
	return b


func _cy(rt: float, rb: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = rt
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = 14
	c.rings = 1
	return c


func _sp(r: float, sy := 1.0) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0 * sy
	m.radial_segments = 14
	m.rings = 8
	return m


func _apply_accs() -> void:
	if skel == null:
		return
	for c in skel.get_children():
		if c.has_meta("acc"):
			c.queue_free()
	var ha: int = int(info.get("acc_h", 0))
	var ba: int = int(info.get("acc_b", 0))
	if ha > 0:
		var at := BoneAttachment3D.new()
		at.set_meta("acc", true)
		at.bone_name = "Head"
		skel.add_child(at)
		var dark := Color("23252b")
		match ha:
			1, 2:
				var lc := Color(0.1, 0.1, 0.12) if ha == 2 else Color(0.75, 0.88, 0.95, 0.6)
				for sx in [-0.036, 0.036]:
					_acc_mesh(at, _bx(0.05, 0.036, 0.008), Vector3(sx, 0.17, 0.095), lc)
				_acc_mesh(at, _bx(0.02, 0.01, 0.008), Vector3(0, 0.178, 0.095), dark)
				_acc_mesh(at, _bx(0.17, 0.008, 0.008), Vector3(0, 0.186, 0.092), dark)
			3:
				_acc_mesh(at, _sp(0.105, 0.8), Vector3(0, 0.2, -0.01), Color("c8362f"))
				_acc_mesh(at, _sp(0.03), Vector3(0, 0.3, -0.01), Color("f0f0f0"))
			4:
				_acc_mesh(at, _cy(0.07, 0.07, 0.14), Vector3(0, 0.29, -0.01), dark)
				_acc_mesh(at, _cy(0.14, 0.14, 0.012), Vector3(0, 0.222, -0.01), dark)
				_acc_mesh(at, _cy(0.072, 0.072, 0.025), Vector3(0, 0.245, -0.01), Color("a8341c"))
			5:
				_acc_mesh(at, _cy(0.1, 0.075, 0.07), Vector3(0, 0.262, -0.01), Color("e0b030"))
				for k in 5:
					var a := float(k) / 5.0 * TAU
					_acc_mesh(at, _cy(0.0, 0.016, 0.04), Vector3(cos(a) * 0.088, 0.315, sin(a) * 0.088 - 0.01), Color("e0b030"))
			6:
				_acc_mesh(at, _bx(0.21, 0.014, 0.014), Vector3(0, 0.285, -0.01), dark)
				for sx in [-0.105, 0.105]:
					_acc_mesh(at, _bx(0.014, 0.14, 0.014), Vector3(sx, 0.215, -0.01), dark)
					_acc_mesh(at, _cy(0.035, 0.035, 0.03), Vector3(sx + signf(sx) * 0.012, 0.15, -0.01), Color("c8362f"), Vector3(0, 0, PI * 0.5))
			7:
				_acc_mesh(at, _cy(0.0, 0.07, 0.17), Vector3(0, 0.31, -0.01), Color("e87aa8"))
				_acc_mesh(at, _sp(0.02), Vector3(0, 0.4, -0.01), Color("ffe066"))
	if ba > 0:
		var sa := BoneAttachment3D.new()
		sa.set_meta("acc", true)
		sa.bone_name = "Spine"
		skel.add_child(sa)
		match ba:
			1:
				_acc_mesh(sa, _cy(0.085, 0.1, 0.07), Vector3(0, 0.3, 0.025), Color("c8362f"))
				_acc_mesh(sa, _bx(0.05, 0.16, 0.025), Vector3(0.03, 0.2, 0.09), Color("c8362f"))
			2:
				_acc_mesh(sa, _bx(0.26, 0.34, 0.12), Vector3(0, 0.15, -0.14), Color("3a5fbf"))
				_acc_mesh(sa, _bx(0.2, 0.12, 0.04), Vector3(0, 0.08, -0.22), Color("2f4a96"))
			3:
				_acc_mesh(sa, _bx(0.05, 0.03, 0.02), Vector3(-0.03, 0.31, 0.09), Color("a8341c"))
				_acc_mesh(sa, _bx(0.05, 0.03, 0.02), Vector3(0.03, 0.31, 0.09), Color("a8341c"))
				_acc_mesh(sa, _sp(0.015), Vector3(0, 0.31, 0.1), Color("7a1f10"))


func _meshes(n: Node) -> Array:
	var out: Array = []
	for c in n.get_children():
		if c is MeshInstance3D:
			out.append(c)
		out.append_array(_meshes(c))
	return out


# ============================================================ ПОТРЕБИ

func level(s: String) -> int:
	return int(skill_lvl.get(s, 0))


func has_trait(t: String) -> bool:
	return (info.get("traits", []) as Array).has(t)


func mood() -> float:
	var sum := 0.0
	var low := 0.0
	for n in Data.NEEDS:
		var v: float = needs[n]
		sum += v
		if v < 20.0:
			low += 8.0
	var bf := 0.0
	for b in buffs:
		bf += float(b["v"])
	if has_trait("cheerful"):
		bf += 6.0
	if has_trait("gloomy"):
		bf -= 5.0
	return clampf(sum / 6.0 - low + bf, 0.0, 100.0)


func has_buff(t: String) -> bool:
	for b in buffs:
		if str(b["t"]) == t:
			return true
	return false


func remove_buff(t: String) -> void:
	for i in range(buffs.size() - 1, -1, -1):
		if str(buffs[i]["t"]) == t:
			buffs.remove_at(i)


func is_ghost() -> bool:
	return bool(info.get("ghost", false))


func apply_ghost() -> void:
	var tr := 0.55 if is_ghost() else 0.0
	for n in find_children("*", "GeometryInstance3D", true, false):
		(n as GeometryInstance3D).transparency = tr


func emotion() -> String:
	if is_ghost():
		return "Привид"
	var lows := {"hunger": "Голодний", "energy": "Виснажений", "hygiene": "Неохайний", "fun": "Нудьгує", "social": "Самотній", "comfort": "Незатишно"}
	var wn := "energy"
	var wv := 100.0
	for n in Data.NEEDS:
		if float(needs[n]) < wv:
			wv = float(needs[n])
			wn = n
	if wv < 22.0:
		return lows[wn]
	for eb in Data.EMO_BUFFS:
		if has_buff(str(eb)):
			return str(eb)
	var m := mood()
	if m >= 82.0:
		return "Щасливий"
	if m >= 62.0:
		return "Бадьорий"
	if m >= 42.0:
		return "Спокійний"
	return "Пригнічений"


func mood_color() -> Color:
	var m := mood()
	if m >= 62.0:
		return Color("5fd37a")
	if m >= 42.0:
		return Color("e8c14a")
	return Color("e8574a")


func mood_mult() -> float:
	return 0.6 + mood() / 100.0 * 0.8


func add_buff(text: String, v: float, mins: float) -> void:
	if has_trait("brave") and (text == "Наляканий" or text == "Гроза лякає"):
		return
	for b in buffs:
		if str(b["t"]) == text:
			b["left"] = mins
			return
	buffs.append({"t": text, "v": v, "left": mins})


func decay(dm: float) -> void:
	for i in range(buffs.size() - 1, -1, -1):
		buffs[i]["left"] = float(buffs[i]["left"]) - dm
		if float(buffs[i]["left"]) <= 0.0:
			buffs.remove_at(i)
	var h := dm / 60.0
	var k := 1.0
	if pose == "sleep":
		k = 0.4
	if away:
		k = 0.6
	if ctx != null and ctx.settings != null:
		k *= float(ctx.settings.need_rate)
	for n in Data.DECAY:
		var f := 1.0
		if n == "energy" and has_trait("active"):
			f = 0.8
		if n == "energy" and has_trait("lazy"):
			f = 1.25
		if n == "energy" and has_trait("hothead") and has_buff("Злий"):
			f = 0.5
		if n == "hunger" and has_trait("foodie"):
			f = 1.25
		if n == "hygiene" and has_trait("neat"):
			f = 1.3
		if n == "social" and has_trait("social"):
			f = 1.3
		if n == "social" and has_trait("loner"):
			f = 0.5
		needs[n] = clampf(float(needs[n]) - float(Data.DECAY[n]) * h * f * k, 0.0, 100.0)
	var target := 40.0
	if ctx != null:
		ctx.world.push_level(lv)
		target = float(ctx.world.comfort_at(tile))
		ctx.world.pop_level()
	var cv: float = needs["comfort"]
	needs["comfort"] = clampf(cv + clampf(target - cv, -6.0 * h, 6.0 * h), 0.0, 100.0)
	if is_npc or is_ghost():
		for n in Data.NEEDS:
			needs[n] = 70.0


func add_need(n: String, v: float) -> void:
	needs[n] = clampf(float(needs[n]) + v, 0.0, 100.0)


func add_xp(s: String, amt: float) -> void:
	var mult := mood_mult()
	if has_trait("lazy"):
		mult *= 0.8
	if s == "creativity" and has_trait("gloomy"):
		mult *= 1.3
	if (s == "fishing" or s == "gardening") and has_trait("outdoorsy"):
		mult *= 1.3
	if (s == "logic" or s == "creativity") and has_trait("bookworm"):
		mult *= 1.15
	if has_buff("Натхненний") and (s == "creativity" or s == "painting" or s == "music"):
		mult *= 1.5
	if has_buff("Зосереджений") and s in ["logic", "cooking", "medicine", "gardening", "fishing"]:
		mult *= 1.4
	if has_buff("Впевнений") and (s == "fitness" or s == "charisma"):
		mult *= 1.3
	if has_buff("Злий") and s == "fitness":
		mult *= 1.2
	if has_buff("Сумний"):
		mult *= 0.85
	if (s == "fitness" and has_trait("active")) or (s == "creativity" and has_trait("creative")) or (s == "logic" and has_trait("smart")) or (s == "cooking" and has_trait("foodie")):
		mult *= 1.3
	if str(info.get("asp", "")) != "" and Data.ASPIRATIONS.get(str(info["asp"]), {}).get("skill", "") == s:
		mult *= 1.15
	if not skill_xp.has(s):
		skill_xp[s] = 0.0
		skill_lvl[s] = 0
	skill_xp[s] = float(skill_xp[s]) + amt * mult
	var lv: int = int(skill_lvl[s])
	while lv < 10 and float(skill_xp[s]) >= Data.xp_needed(lv):
		skill_xp[s] = float(skill_xp[s]) - Data.xp_needed(lv)
		lv += 1
		skill_lvl[s] = lv
		if ctx != null:
			ctx.toast("%s: навичка «%s» — рівень %d!" % [str(info["name"]), str(Data.SKILLS[s]), lv])
			ctx.sfx_ding()
	if lv >= 10:
		skill_xp[s] = 0.0


# ============================================================ ДІЇ

func is_idle() -> bool:
	return cur.is_empty() and queue.is_empty() and path.is_empty() and not away


func enqueue(act: Dictionary) -> void:
	queue.append(act)


func cancel_all() -> void:
	queue.clear()
	carry = ""
	_finish_cur(false)
	path.clear()


func _tile_pos(t: Vector2i) -> Vector3:
	return Vector3(float(t.x) + 0.5, 0.0, float(t.y) + 0.5)


func place_at(t: Vector2i) -> void:
	tile = t
	position = _tile_pos(t)
	path.clear()


func _cur_tile() -> Vector2i:
	return Vector2i(floori(position.x), floori(position.z))


func _set_path_to(t: Vector2i) -> bool:
	var w = ctx.world
	var from := _cur_tile()
	var p: Array = w.find_path_l(lv, from, t)
	if p.is_empty():
		return false
	path.clear()
	for i in range(1, p.size()):
		path.append(_tile_pos(p[i]))
	return true


func _start_next() -> void:
	if queue.is_empty():
		return
	cur = queue.pop_front()
	cur["state"] = "start"
	if not cur.has("left"):
		cur["left"] = 30.0


func _finish_cur(done: bool) -> void:
	if cur.is_empty():
		return
	var a := cur
	cur = {}
	visible = true
	var dn: Variant = a.get("dish_node")
	if dn != null and is_instance_valid(dn):
		(dn as Node).queue_free()
	if a.get("other") != null and is_instance_valid(a["other"]):
		(a["other"] as Node3D).visible = true
	if a.get("kind", "") == "act" and a.get("f") != null:
		(a["f"] as Furn).user = null
	pose = "stand"
	lie = 0.0
	seat_y = 0.0
	rotation.x = 0.0
	position.y = 0.0
	if a.get("kind", "") == "talk":
		return
	if done and ctx != null:
		ctx.on_action_done(self, a)
	elif not done and a.get("kind", "") == "social" and a.get("other") != null:
		var o: Node3D = a["other"]
		if o.cur.get("kind", "") == "talk":
			o.cur = {}
			o.pose = "stand"


func _face_point(p: Vector3) -> void:
	var d := p - position
	if absf(d.x) + absf(d.z) > 0.01:
		yaw = atan2(d.x, d.z)


func _process(dt: float) -> void:
	if ctx == null:
		return
	var sp: float = ctx.speed_factor()
	var sdt := dt * sp
	if away:
		return
	if sp > 0.0:
		_run(sdt, ctx.dm_of(dt))
	_animate(sdt)
	var d := angle_difference(rotation.y, yaw)
	rotation.y += d * clampf(dt * 10.0, 0.0, 1.0)
	if bubble != null:
		bubble.text = bubble_text()


func bubble_text() -> String:
	if cur.is_empty():
		return ""
	if cur.get("kind", "") == "act":
		var a: Dictionary = Data.ACTIONS.get(str(cur.get("id", "")), {})
		if cur.get("state", "") == "do":
			return str(a.get("name", ""))
	elif cur.get("kind", "") == "social" or cur.get("kind", "") == "talk":
		return "Розмова"
	return ""


func planned_level() -> int:
	var p := lv
	if not cur.is_empty() and cur.get("kind", "") == "climb":
		p = 1 if bool(cur["up"]) else 0
	for q in queue:
		if q.get("kind", "") == "climb":
			p = 1 if bool(q["up"]) else 0
	return p


func set_level(nl: int) -> void:
	lv = nl
	var p := get_parent()
	var root: Node3D = ctx.world.unit_root(nl)
	if p != root:
		if p != null:
			p.remove_child(self)
		root.add_child(self)


func _run(sdt: float, dm: float) -> void:
	ctx.world.push_level(lv)
	_run_inner(sdt, dm)
	ctx.world.pop_level()


func _finish_climb() -> void:
	var up: bool = bool(cur["up"])
	var dest := Vector2i(floori(climb_to.x), floori(climb_to.z))
	set_level(1 if up else 0)
	position = Vector3(climb_to.x, 0.0, climb_to.z)
	tile = dest
	_finish_cur(true)
	ctx.on_sim_level_changed(self)


func _run_inner(sdt: float, dm: float) -> void:
	# автономія
	if cur.is_empty() and queue.is_empty() and path.is_empty():
		carry = ""
		idle_t += sdt
		if not is_npc and idle_t > 6.0 and ctx.autonomy_on():
			idle_t = 0.0
			ctx.autonomy(self)
		if is_npc and visit_left > 0.0:
			visit_left -= dm
			if visit_left <= 0.0:
				ctx.npc_leave(self)
	else:
		idle_t = 0.0
	if cur.is_empty() and path.is_empty():
		_start_next()
	if cur.is_empty():
		_walk(sdt)
		return
	var st: String = cur.get("state", "start")
	var kind: String = cur.get("kind", "")
	if kind == "talk":
		pose = "talk"
		cur["left"] = float(cur["left"]) - dm
		if float(cur["left"]) <= 0.0:
			cur = {}
			pose = "stand"
		return
	match st:
		"start":
			_begin(kind)
		"walk":
			if path.is_empty():
				cur["state"] = "enter" if kind == "act" else "do"
				_arrive(kind)
			else:
				_walk(sdt)
		"enter":
			enter_t += sdt * 2.2
			var k := clampf(enter_t, 0.0, 1.0)
			position = enter_from.lerp(enter_to, k)
			if k >= 1.0:
				cur["state"] = "do"
				_on_seated()
		"climb":
			enter_t += sdt * 0.4
			var kc := clampf(enter_t, 0.0, 1.0)
			var pc := climb_from.lerp(climb_to, kc)
			position = Vector3(pc.x, lerpf(climb_y0, climb_y1, kc), pc.z)
			if kc >= 1.0:
				_finish_climb()
		"do":
			_do(dm)
		"exit":
			enter_t += sdt * 2.2
			var k2 := clampf(enter_t, 0.0, 1.0)
			position = enter_from.lerp(enter_to, k2)
			if k2 >= 1.0:
				tile = _cur_tile()
				_finish_cur(true)


func _begin(kind: String) -> void:
	if kind == "go":
		var t: Vector2i = cur["tile"]
		if _set_path_to(t) or _cur_tile() == t:
			cur["state"] = "walk"
		else:
			ctx.toast("%s не може туди пройти" % str(info["name"]))
			cur = {}
		return
	if kind == "climb":
		var stf: Furn = cur["f"]
		var inf: Dictionary = ctx.world.stairs_info(stf)
		var from_t: Vector2i = inf["entry"] if bool(cur["up"]) else inf["landing"]
		if bool(cur["up"]) == (lv == 1):
			cur = {}
			return
		if _cur_tile() == from_t or _set_path_to(from_t):
			cur["state"] = "walk"
		else:
			ctx.toast("%s не може дістатися до сходів" % str(info["name"]))
			cur = {}
			queue.clear()
		return
	if kind == "leave":
		if _set_path_to(ctx.entrance_tile()):
			cur["state"] = "walk"
		else:
			cur = {}
		return
	if kind == "act":
		var f: Furn = cur.get("f")
		if f != null:
			if f.user != null and f.user != self:
				ctx.toast("Зайнято")
				cur = {}
				return
			var ok := false
			for q in ctx.world.slot_tiles(f):
				if ctx.world.tile_free(q) and (_cur_tile() == q or _set_path_to(q)):
					cur["slot"] = q
					ok = true
					break
			if not ok:
				ctx.toast("%s не може дістатися" % str(info["name"]))
				cur = {}
				return
			if not ctx.charge_act(self, str(cur.get("id", ""))):
				cur = {}
				return
			f.user = self
			cur["state"] = "walk"
		else:
			cur["state"] = "do"
		return
	if kind == "social":
		var o: Node3D = cur["other"]
		if o == null or not is_instance_valid(o) or o.away or o.lv != lv:
			cur = {}
			return
		var ot: Vector2i = o._cur_tile()
		var ok2 := false
		for d in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(1, 1), Vector2i(-1, -1)]:
			var q: Vector2i = ot + (d as Vector2i)
			if ctx.world.tile_free(q) and (_cur_tile() == q or _set_path_to(q)):
				ok2 = true
				break
		if ok2:
			cur["state"] = "walk"
		else:
			cur = {}


func _arrive(kind: String) -> void:
	tile = _cur_tile()
	if kind == "climb":
		var stf2: Furn = cur["f"]
		var inf2: Dictionary = ctx.world.stairs_info(stf2)
		var up2: bool = bool(cur["up"])
		var ta: Vector2i = inf2["entry"] if up2 else inf2["landing"]
		var tb: Vector2i = inf2["landing"] if up2 else inf2["entry"]
		climb_from = _tile_pos(ta)
		climb_to = _tile_pos(tb)
		var bh: float = float(ctx.world.base_h(ta)) if lv == 0 else 0.0
		climb_y0 = bh if up2 else 0.0
		climb_y1 = 2.8 if up2 else -2.8
		enter_t = 0.0
		_face_point(climb_to)
		cur["state"] = "climb"
		return
	if kind == "leave":
		cur = {}
		ctx.sim_left_lot(self)
		return
	if kind == "go":
		cur = {}
		return
	if kind == "social":
		var o: Node3D = cur["other"]
		if o == null or not is_instance_valid(o):
			cur = {}
			return
		_face_point(o.position)
		o._face_point(position)
		o.cancel_all()
		o.cur = {"kind": "talk", "left": float(cur["left"]) + 1.0, "with": self}
		pose = "talk"
		cur["state"] = "do"
		return
	if kind == "act":
		var f: Furn = cur.get("f")
		var a: Dictionary = Data.ACTIONS[str(cur["id"])]
		var ps: String = a["pose"]
		var fc := Vector3(float(f.x0) + float(f.nx) / 2.0, f.y, float(f.z0) + float(f.nz) / 2.0)
		enter_t = 0.0
		enter_from = position
		pose = ps
		if ps == "sit" or ps == "sleep" or ps == "bathe" or ps == "swim":
			var fd: Vector2i = ctx.world.front_dir(f.rot)
			var fv := Vector3(float(fd.x), 0, float(fd.y))
			var h: float = float(ctx.world_item_h(f.id))
			if ps == "sit":
				seat_y = -(1.0 - clampf(h * 0.55, 0.38, 0.52))
				enter_to = fc - fv * 0.08 + Vector3(0, seat_y, 0)
				yaw = atan2(fv.x, fv.z)
			elif ps == "swim":
				seat_y = -0.95
				enter_to = fc + Vector3(0, seat_y, 0)
				yaw = atan2(fv.x, fv.z)
			elif ps == "bathe":
				var lax := Vector3(1, 0, 0) if f.nx >= f.nz else Vector3(0, 0, 1)
				var tc := fc
				if f.node != null:
					var tacc: Array = [AABB(), 0]
					Food._aabb(f.node, Transform3D.IDENTITY, tacc)
					if int(tacc[1]) == 1:
						var tb: AABB = tacc[0]
						lax = Vector3(1, 0, 0) if tb.size.x >= tb.size.z else Vector3(0, 0, 1)
						tc = Vector3(tb.position.x + tb.size.x * 0.5, f.y, tb.position.z + tb.size.z * 0.5)
				seat_y = -0.62
				enter_to = tc - lax * 0.4 + Vector3(0, seat_y, 0)
				yaw = atan2(lax.x, lax.z)
			else:
				enter_to = fc + fv * 0.85 + Vector3(0, 0.62, 0)
				yaw = atan2(fv.x, fv.z)
		else:
			var dirv := fc - position
			dirv.y = 0
			if dirv.length() > 0.01:
				enter_to = position + dirv.normalized() * minf(0.35, dirv.length() * 0.4)
			else:
				enter_to = position
			_face_point(fc)
		cur["state"] = "enter"


## Сів їсти: страва ставиться на стіл перед ним.
func _on_seated() -> void:
	if str(cur.get("id", "")) != "eat_meal":
		return
	var dish := str(cur.get("dish", carry))
	carry = ""
	var tb: Variant = cur.get("table")
	var f: Furn = cur.get("f")
	if tb == null or f == null or get_parent() == null:
		return
	var fd: Vector2i = ctx.world.front_dir(f.rot)
	var th: float = float(ctx.world_item_h(str((tb as Furn).id)))
	var dn := Node3D.new()
	var pl := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.17
	cm.bottom_radius = 0.14
	cm.height = 0.02
	pl.mesh = cm
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color("f4f4f0")
	pl.material_override = pm
	pl.position.y = 0.01
	dn.add_child(pl)
	var fm := Food.model(dish, 0.24)
	fm.position.y = 0.02
	dn.add_child(fm)
	dn.position = Vector3(float(f.x0) + float(f.nx) / 2.0 + float(fd.x) * 0.62, th, float(f.z0) + float(f.nz) / 2.0 + float(fd.y) * 0.62)
	get_parent().add_child(dn)
	cur["dish_node"] = dn


func _do(dm: float) -> void:
	var kind: String = cur.get("kind", "")
	if kind == "social":
		pose = "talk"
		cur["left"] = float(cur["left"]) - dm
		var sd: Dictionary = Data.SOCIAL[str(cur["id"])]
		add_need("social", float(sd["soc"]) * dm / maxf(float(sd["min"]), 1.0))
		var o: Node3D = cur["other"]
		if o != null and is_instance_valid(o):
			o.add_need("social", float(sd["soc"]) * dm / maxf(float(sd["min"]), 1.0))
		if sd.has("preg"):
			visible = false
			if o != null and is_instance_valid(o):
				o.visible = false
		if float(cur["left"]) <= 0.0:
			if o != null and is_instance_valid(o) and o.cur.get("kind", "") == "talk":
				o.cur = {}
				o.pose = "stand"
			_finish_cur(true)
		return
	var a: Dictionary = Data.ACTIONS[str(cur["id"])]
	pose = a["pose"]
	var h := dm / 60.0
	var eff: Dictionary = a.get("eff", {})
	for n in eff:
		var v: float = float(eff[n]) * h
		if n == "hunger" and v > 0.0:
			v *= 1.0 + 0.06 * float(level("cooking"))
		if n == "hygiene" and v > 0.0 and has_trait("neat"):
			v *= 1.25
		add_need(n, v)
	var sk: Dictionary = a.get("sk", {})
	for s in sk:
		add_xp(s, float(sk[s]) * h)
	cur["left"] = float(cur["left"]) - dm
	var done := float(cur["left"]) <= 0.0
	if a.has("until"):
		if float(needs[str(a["until"])]) >= 99.0:
			done = true
	if done:
		cur["state"] = "exit"
		enter_t = 0.0
		enter_from = position
		var q: Vector2i = cur.get("slot", _cur_tile())
		enter_to = _tile_pos(q)
		pose = "stand"
		rotation.x = 0.0
		lie = 0.0


func _walk(sdt: float) -> void:
	if path.is_empty():
		return
	var tgt: Vector3 = path[0]
	var d := tgt - position
	d.y = 0
	var spd := 1.9
	if float(needs["energy"]) < 20.0:
		spd = 1.3
	var step := spd * sdt
	if d.length() <= step:
		position = Vector3(tgt.x, 0.0, tgt.z)
		path.pop_front()
		tile = _cur_tile()
	else:
		position += d.normalized() * step
		yaw = atan2(d.x, d.z)
	position.y = 0.0
	pose = "walk"
	if path.is_empty() and cur.is_empty():
		pose = "stand"


# ============================================================ АНІМАЦІЯ

func _animate(sdt: float) -> void:
	if skel == null:
		return
	phase += sdt
	var p := pose
	if p == "walk" and path.is_empty() and cur.get("state", "") != "climb":
		p = "stand"
	var la := 0.0
	var ra := 0.0
	var lla := 0.0
	var lra := 0.0
	var hx := 0.0
	var ty := 0.0
	var lift := 0.0
	var lean := 0.0
	var roll := 0.0
	var yaw := 0.0
	var hy := 0.0
	rotation.x = 0.0
	match p:
		"walk":
			var s := sin(phase * 7.5)
			lla = s * 0.65
			lra = -s * 0.65
			la = -s * 0.5
			ra = s * 0.5
			lift = absf(s) * 0.03
			lean = 0.07
			roll = s * 0.05
			yaw = s * 0.1
			hy = -s * 0.1
		"sit":
			lla = -1.3
			lra = -1.3
			la = -0.35
			ra = -0.35
			position.y = seat_y
		"swim":
			position.y = seat_y
		"bathe":
			lla = -1.45
			lra = -1.45
			la = -0.5
			ra = -0.5
			lean = -0.25
			hx = -0.1
			position.y = seat_y
		"sleep":
			rotation.x = -PI / 2.0
			position.y = enter_to.y
		"stand_watch":
			hx = 0.05
			la = -0.1
			ra = -0.1
		"cook":
			la = -1.0 + sin(phase * 5.0) * 0.25
			ra = -1.0 + sin(phase * 5.0 + 1.5) * 0.25
			hx = 0.25
		"eat":
			ra = -1.5 + sin(phase * 3.0) * 0.45
			la = -0.3
			hx = 0.1
		"wash":
			la = -1.2 + sin(phase * 9.0) * 0.2
			ra = -1.2 + sin(phase * 9.0 + 2.0) * 0.2
			hx = 0.3
		"read":
			la = -1.0
			ra = -1.0
			hx = 0.35
		"play":
			la = -1.0
			ra = -0.9 + sin(phase * 9.0) * 0.35
			ty = sin(phase * 3.0) * 0.1
			lean = 0.1
		"dance":
			la = -2.4 + sin(phase * 5.0) * 0.5
			ra = -2.4 - sin(phase * 5.0) * 0.5
			lla = sin(phase * 5.0) * 0.4
			lra = -sin(phase * 5.0) * 0.4
			ty = sin(phase * 2.5) * 0.35
			roll = sin(phase * 2.5) * 0.12
			yaw = sin(phase * 2.5) * 0.25
			lift = absf(sin(phase * 5.0)) * 0.08
		"workout":
			var w := 0.5 + 0.5 * sin(phase * 4.5)
			la = -2.6 * w
			ra = -2.6 * w
			lift = absf(sin(phase * 4.5)) * 0.06
			lean = 0.12 * w
		"talk":
			ra = -0.7 + sin(phase * 4.0) * 0.45
			la = -0.2 + sin(phase * 3.3 + 1.0) * 0.2
			hx = sin(phase * 2.0) * 0.08
			hy = sin(phase * 1.3) * 0.2
			yaw = sin(phase * 1.3) * 0.08
		_:
			hx = 0.0
			la = 0.0
			ra = 0.0
			lean = sin(phase * 1.6) * 0.012
			hy = sin(phase * 0.45) * 0.35 * maxf(0.0, sin(phase * 0.17))
			la = sin(phase * 1.6) * 0.03
			ra = -sin(phase * 1.6) * 0.03
	var akey := ""
	var ck: String = str(cur.get("kind", ""))
	if ck == "act" and str(cur.get("state", "")) == "do":
		akey = str(cur.get("id", ""))
	elif ck == "social" and str(cur.get("state", "")) == "do":
		akey = "s_" + str(cur.get("id", ""))
	elif ck == "talk":
		var wth: Node3D = cur.get("with")
		if wth != null and is_instance_valid(wth):
			var wc: Dictionary = wth.cur
			akey = "r_" + str(wc.get("id", ""))
	match akey:
		"scream":
			var sc := absf(sin(phase * 6.0))
			la = -2.4 * sc
			ra = -2.4 * sc
			hx = -0.5 * sc
			lean = -0.1 * sc
			ty = sin(phase * 20.0) * 0.03
		"cry":
			la = -2.2
			ra = -2.2
			hx = 0.55
			lean = 0.18
			ty = sin(phase * 8.0) * 0.04
		"calm":
			var cb := 0.5 + 0.5 * sin(phase * 1.0)
			la = -0.4 * cb
			ra = -0.4 * cb
			hx = -0.15 * cb
		"cheer_self":
			la = -0.3
			ra = -2.6 + sin(phase * 4.0) * 0.3
		"stretch":
			var sw := 0.5 + 0.5 * sin(phase * 1.6)
			la = -3.0 * sw
			ra = -3.0 * sw
			hx = -0.25 * sw
			lean = -0.12 * sw
		"breathe":
			var br := 0.5 + 0.5 * sin(phase * 1.2)
			la = -0.5 * br
			ra = -0.5 * br
			hx = -0.2 * br
			lean = -0.05 * br
		"meditate":
			la = -0.9
			ra = -0.9
			hx = 0.2
			hy = 0.0
			lean = sin(phase * 0.8) * 0.02
		"yoga":
			var yw := 0.5 + 0.5 * sin(phase * 0.9)
			la = -3.0 * yw
			ra = -3.0 * yw
			lla = -0.15 * yw
			lra = 0.15 * yw
			lean = 0.1 * (1.0 - yw)
			roll = sin(phase * 0.45) * 0.1
		"daydream", "stargaze":
			la = -0.1
			ra = -0.1
			hx = -0.45
			hy = sin(phase * 0.5) * 0.3
			lean = -0.04
		"think":
			ra = -1.9
			la = -0.3
			hx = 0.2
			hy = sin(phase * 0.8) * 0.2
		"squats":
			var sq := 0.5 + 0.5 * sin(phase * 3.5)
			la = -1.5 * sq
			ra = -1.5 * sq
			lift = -0.1 * sq
			lean = 0.1 * sq
		"jog":
			la = sin(phase * 9.0) * 0.9
			ra = -sin(phase * 9.0) * 0.9
			lla = -sin(phase * 9.0) * 0.8
			lra = sin(phase * 9.0) * 0.8
			lift = absf(sin(phase * 9.0)) * 0.07
		"shadowbox":
			var pw := sin(phase * 7.0)
			ra = -1.6 - maxf(0.0, pw) * 0.9
			la = -1.6 - maxf(0.0, -pw) * 0.9
			yaw = pw * 0.25
			lean = 0.08
			lift = absf(sin(phase * 3.5)) * 0.04
		"jump":
			la = -2.6
			ra = -2.6
			lift = absf(sin(phase * 5.5)) * 0.4
		"laugh":
			hx = -0.2
			lean = sin(phase * 14.0) * 0.06
			la = -0.5 + sin(phase * 14.0) * 0.15
			ra = -0.5 - sin(phase * 14.0) * 0.15
			ty = sin(phase * 14.0) * 0.03
		"sing":
			ra = -1.2 + sin(phase * 2.0) * 0.5
			la = -0.3
			hx = -0.15
			hy = sin(phase * 1.5) * 0.25
			ty = sin(phase * 3.0) * 0.05
		"juggle":
			la = -1.7 + sin(phase * 6.0) * 0.5
			ra = -1.7 - sin(phase * 6.0) * 0.5
			hx = -0.2
			hy = sin(phase * 3.0) * 0.3
		"s_highfive":
			ra = -2.8
			la = -0.1
		"s_handshake":
			ra = -1.5 + sin(phase * 8.0) * 0.12
			la = -0.1
		"s_hug", "s_cuddle", "s_hold_hands":
			la = -1.5
			ra = -1.5
			lean = 0.12
		"s_dance_together", "s_slow_dance":
			la = -2.2 + sin(phase * 3.0) * 0.5
			ra = -2.2 - sin(phase * 3.0) * 0.5
			ty = sin(phase * 2.5) * 0.3
			roll = sin(phase * 2.5) * 0.1
			lift = absf(sin(phase * 5.0)) * 0.05
		"s_arm_wrestle":
			ra = -1.4
			la = -0.2
			lean = 0.22 + sin(phase * 6.0) * 0.05
		"s_tickle", "s_scare", "s_challenge":
			la = -1.8 + sin(phase * 9.0) * 0.4
			ra = -1.8 - sin(phase * 9.0) * 0.4
			lean = 0.1
		"s_fight", "s_slap":
			var fp := sin(phase * 8.0)
			ra = -1.8 - maxf(0.0, fp) * 0.9
			la = -1.8 - maxf(0.0, -fp) * 0.9
			yaw = fp * 0.3
			lean = 0.12
		"s_sing_together", "s_serenade":
			ra = -1.2 + sin(phase * 2.0) * 0.5
			hx = -0.15
			hy = sin(phase * 1.5) * 0.25
		"s_workout_together":
			var ww := 0.5 + 0.5 * sin(phase * 4.5)
			la = -2.6 * ww
			ra = -2.6 * ww
			lift = absf(sin(phase * 4.5)) * 0.06
		"s_massage":
			la = -1.1 + sin(phase * 5.0) * 0.2
			ra = -1.1 - sin(phase * 5.0) * 0.2
			lean = 0.2
		"toilet":
			hx = 0.25
			la = -0.25
			ra = -0.25
			lean = 0.05
		"water":
			var wv := sin(phase * 2.0)
			ra = -1.3 + wv * 0.15
			la = -0.2
			hx = 0.3
			lean = 0.22 + wv * 0.03
		"outfit":
			ra = -2.0 + sin(phase * 4.0) * 0.3
			la = -2.0 - sin(phase * 4.0) * 0.3
			yaw = sin(phase * 1.8) * 0.5
			hy = sin(phase * 1.8) * 0.4
		"tv":
			var bt := maxf(0.0, sin(phase * 0.7))
			la = -0.1 - 0.5 * bt
			ra = -0.1 - 0.5 * bt
			hx = 0.05 - 0.2 * bt
			lean = sin(phase * 14.0) * 0.03 * bt
		"mirror":
			ra = -0.9 + sin(phase * 3.2) * 0.5
			la = -0.6 + sin(phase * 2.4 + 1.0) * 0.4
			hy = sin(phase * 1.1) * 0.25
			hx = sin(phase * 2.2) * 0.1
		"read":
			la = -1.15
			ra = -1.15 + maxf(0.0, sin(phase * 0.8)) * 0.25
			hx = 0.3
			hy = sin(phase * 0.6) * 0.1
		"write":
			la = -0.8
			ra = -0.9 + sin(phase * 8.0) * 0.08
			hx = 0.45
			lean = 0.18
			hy = sin(phase * 2.0) * 0.08
		"research":
			la = -0.9
			ra = -1.9
			hx = 0.15
			hy = sin(phase * 0.9) * 0.3
		"puzzle":
			la = -0.9
			ra = -1.7 + sin(phase * 1.4) * 0.15
			hx = 0.2
			hy = sin(phase * 0.7) * 0.15
		"guitar":
			la = -1.1
			ra = -0.8 + sin(phase * 10.0) * 0.3
			hx = 0.3
			roll = sin(phase * 2.0) * 0.06
			ty = sin(phase * 2.0) * 0.08
		"drums":
			la = -0.9 - 0.7 * absf(sin(phase * 8.0))
			ra = -0.9 - 0.7 * absf(cos(phase * 8.0))
			hx = absf(sin(phase * 4.0)) * 0.1
			ty = sin(phase * 4.0) * 0.1
			lift = absf(sin(phase * 4.0)) * 0.02
		"lift":
			var lw := 0.5 + 0.5 * sin(phase * 2.2)
			la = -1.2 - 1.6 * lw
			ra = -1.2 - 1.6 * lw
			lean = -0.05 * lw
			lift = 0.0
		"train":
			ra = -1.0 - 1.0 * maxf(0.0, sin(phase * 6.0))
			la = -1.0 - 1.0 * maxf(0.0, -sin(phase * 6.0))
			yaw = sin(phase * 3.0) * 0.25
			lift = absf(sin(phase * 6.0)) * 0.03
			lean = 0.1
		"ball":
			la = -1.0 - 0.9 * absf(sin(phase * 4.0))
			ra = -1.0 - 0.9 * absf(sin(phase * 4.0))
			lift = absf(sin(phase * 4.0)) * 0.12
		"shower":
			la = -2.3 + sin(phase * 6.0) * 0.25
			ra = -2.3 - sin(phase * 6.0) * 0.25
			hx = -0.15
			hy = sin(phase * 3.0) * 0.3
		"bath":
			la = -0.8 + sin(phase * 2.0) * 0.4
			ra = -0.8 - sin(phase * 2.0) * 0.4
			hx = -0.05
			roll = sin(phase * 1.2) * 0.05
		"wash":
			la = -1.5 + sin(phase * 5.0) * 0.3
			ra = -1.5 - sin(phase * 5.0) * 0.3
			hx = 0.45 + sin(phase * 5.0) * 0.1
		"snack":
			ra = -1.7 + sin(phase * 5.0) * 0.3
			la = -0.3
			hx = 0.1
			hy = sin(phase * 10.0) * 0.05
		"dine":
			la = -0.9 - sin(phase * 1.8) * 0.2
			ra = -1.5 + sin(phase * 1.8) * 0.5
			hx = 0.2
		"nap":
			hx = 0.5 + sin(phase) * 0.05
			lean = sin(phase * 1.2) * 0.03
			la = -0.5
			ra = -0.5
		"sit":
			hy = sin(phase * 0.5) * 0.4
			la = -0.4 + sin(phase * 0.7) * 0.1
			ra = -0.4 - sin(phase * 0.7) * 0.1
		"sleep":
			lean = sin(phase * 1.1) * 0.025
			la = -0.2
			ra = -0.2
		"work":
			la = -0.95 + sin(phase * 14.0) * 0.06
			ra = -0.95 + sin(phase * 14.0 + 1.7) * 0.06
			hx = 0.3
			hy = sin(phase * 0.8) * 0.1
		"game":
			la = -0.95 + sin(phase * 20.0) * 0.1
			ra = -0.95 + sin(phase * 17.0 + 1.0) * 0.1
			hx = 0.3
			lean = 0.1 + maxf(0.0, sin(phase * 0.9)) * 0.08
			roll = sin(phase * 1.7) * 0.05
		"coffee", "drink", "fruit":
			var sip := maxf(0.0, sin(phase * 1.3))
			ra = -0.9 - 0.8 * sip
			la = -0.3
			hx = -0.12 * sip
			hy = sin(phase * 0.6) * 0.1
		"heat":
			ra = -0.9 + maxf(0.0, sin(phase * 0.5)) * 0.3
			la = -0.2
			hx = 0.1
			hy = sin(phase * 0.7) * 0.2
		"laundry":
			var bd := 0.5 + 0.5 * sin(phase * 1.2)
			lean = 0.45 * bd
			la = -0.9
			ra = -0.9
			hx = 0.2
		"tidy":
			var td := 0.5 + 0.5 * sin(phase * 1.6)
			lean = 0.5 * td
			la = -0.5 - 0.6 * td
			ra = -0.5 - 0.6 * td
			hx = 0.2
		"photo":
			la = -1.6
			ra = -1.6
			hx = -0.08
			hy = sin(phase * 0.7) * 0.25
			yaw = sin(phase * 0.7) * 0.2
		"keys":
			la = -1.0 + sin(phase * 6.0) * 0.15
			ra = -1.0 + sin(phase * 6.0 + 2.0) * 0.15
			hx = 0.25
			ty = sin(phase * 1.5) * 0.1
			roll = sin(phase * 1.5) * 0.05
		"curl":
			var cu := sin(phase * 2.4)
			la = -0.2 - 1.4 * maxf(0.0, cu)
			ra = -0.2 - 1.4 * maxf(0.0, -cu)
			lean = 0.05
		"plunge":
			var pl := 0.5 + 0.5 * sin(phase * 5.0)
			la = -1.0 - 0.5 * pl
			ra = -1.0 - 0.5 * pl
			lean = 0.3
			hx = 0.3
		"dry":
			la = -1.6 + sin(phase * 8.0) * 0.3
			ra = -1.6 - sin(phase * 8.0) * 0.3
			hy = sin(phase * 8.0) * 0.3
			hx = 0.15
		"art":
			la = -0.9
			ra = -1.7
			hx = 0.05
			hy = sin(phase * 0.4) * 0.3
		"swim":
			la = -2.0 + sin(phase * 4.0) * 1.2
			ra = -2.0 - sin(phase * 4.0) * 1.2
			lean = 0.7
			hx = -0.3
			lla = sin(phase * 8.0) * 0.4
			lra = -sin(phase * 8.0) * 0.4
		"eat_meal":
			var bite := maxf(0.0, sin(phase * 2.2))
			ra = -1.1 - 0.9 * bite
			la = -0.9
			hx = 0.2 - 0.12 * bite
			lean = 0.08 + 0.1 * (1.0 - bite)
			hy = sin(phase * 0.9) * 0.08
		"homework":
			la = -0.8
			ra = -0.9 + sin(phase * 7.0) * 0.08
			hx = 0.45
			lean = 0.15
			hy = sin(phase * 1.5) * 0.1
		"fish":
			var fc := maxf(0.0, sin(phase * 0.5))
			ra = -1.1 - 0.9 * pow(fc, 6.0)
			la = -1.0 - 0.9 * pow(fc, 6.0)
			hx = 0.1
			lean = -0.08 * pow(fc, 6.0)
			hy = sin(phase * 0.8) * 0.15
		"garden", "sow_tomato", "sow_carrot", "sow_strawberry", "sow_pumpkin", "sow_cabbage", "water_bed", "harvest", "water_tree", "prune_tree", "pick_orange", "eat_orange", "replant_tree":
			var gd := 0.5 + 0.5 * sin(phase * 2.0)
			lean = 0.55 * gd
			la = -0.6 - 0.7 * gd
			ra = -0.6 - 0.7 * gd
			hx = 0.2
		"paint":
			la = -0.9
			ra = -1.6 + sin(phase * 3.0) * 0.35
			hx = 0.1
			hy = sin(phase * 0.7) * 0.2
			yaw = sin(phase * 0.7) * 0.1
		"piano":
			la = -1.0 + sin(phase * 6.0) * 0.25
			ra = -1.0 + sin(phase * 6.0 + 2.2) * 0.25
			hx = 0.15
			ty = sin(phase * 2.0) * 0.08
			roll = sin(phase * 1.5) * 0.06
		"cook_recipe":
			la = -1.1 + sin(phase * 6.0) * 0.3
			ra = -1.3 + sin(phase * 6.0 + 1.6) * 0.3
			hx = 0.3
			hy = sin(phase * 1.1) * 0.2
		"play_toys":
			var pt := 0.5 + 0.5 * sin(phase * 1.8)
			lean = 0.3 * pt
			la = -0.9 - 0.4 * pt
			ra = -0.9 + sin(phase * 7.0) * 0.3
			hx = 0.2
			ty = sin(phase * 3.0) * 0.05
		"s_propose":
			ra = -1.0
			la = -1.3
			lean = 0.2
			hx = 0.2
		"s_woohoo", "s_tryforbaby":
			lean = 0.15 + sin(phase * 4.0) * 0.04
			la = -1.2
			ra = -1.2
		"s_baby_feed":
			ra = -1.3 + sin(phase * 3.0) * 0.2
			la = -1.1
			lean = 0.25
			hx = 0.2
		"s_baby_change":
			la = -0.9 + sin(phase * 5.0) * 0.25
			ra = -0.9 - sin(phase * 5.0) * 0.25
			lean = 0.4
			hx = 0.2
		"s_baby_play":
			la = -1.4 + sin(phase * 6.0) * 0.5
			ra = -1.4 - sin(phase * 6.0) * 0.5
			lean = 0.3
			ty = sin(phase * 3.0) * 0.08
		"s_baby_sleep":
			la = -1.1 + sin(phase * 1.2) * 0.1
			ra = -1.1 + sin(phase * 1.2) * 0.1
			lean = 0.3
			roll = sin(phase * 1.2) * 0.05
		"s_rant":
			la = -1.3 + sin(phase * 11.0) * 0.5
			ra = -1.3 - sin(phase * 11.0) * 0.5
			lean = 0.1
			hx = 0.1
			yaw = sin(phase * 5.0) * 0.15
		"s_inspire":
			la = -2.7 + sin(phase * 3.0) * 0.2
			ra = -2.7 - sin(phase * 3.0) * 0.2
			hx = -0.15
			lift = absf(sin(phase * 3.0)) * 0.05
		"s_confess":
			la = -1.0
			ra = -1.0
			hx = 0.3
			roll = sin(phase * 1.2) * 0.05
			hy = sin(phase * 0.9) * 0.2
		"s_cheer_up":
			ra = -0.9 + sin(phase * 3.0) * 0.35
			la = -0.2
			hx = 0.1
			lean = 0.1
		"s_hi":
			ra = -2.5 + sin(phase * 9.0) * 0.3
			la = -0.1
			hy = sin(phase * 2.0) * 0.15
		"s_joke":
			ra = -0.8 + sin(phase * 5.0) * 0.5
			lean = sin(phase * 8.0) * 0.03
		"s_compliment":
			ra = -1.2
			la = -0.2
			hx = 0.15
			hy = sin(phase * 1.5) * 0.2
		"s_hug", "r_hug":
			la = -1.5 - sin(phase * 1.2) * 0.1
			ra = -1.5 - sin(phase * 1.2) * 0.1
			lean = 0.2
		"s_flirt":
			ra = -1.9 + sin(phase * 3.0) * 0.15
			roll = sin(phase * 2.0) * 0.1
			hy = sin(phase * 1.5) * 0.3
			hx = 0.1
		"s_date":
			la = -0.9
			ra = -0.9
			hy = sin(phase * 1.2) * 0.2
			lean = 0.1
			roll = sin(phase * 1.5) * 0.06
		"s_kiss", "r_kiss":
			lean = 0.25
			hx = 0.15
			la = -1.3
			ra = -1.3
		"s_tease":
			ra = -1.4 + sin(phase * 7.0) * 0.35
			la = -0.2
			roll = sin(phase * 7.0) * 0.06
		"s_prank":
			la = 0.5
			ra = 0.5
			hx = 0.1
			yaw = sin(phase * 12.0) * 0.1
			lean = 0.1
		"s_insult":
			ra = -1.2 - 0.8 * maxf(0.0, sin(phase * 6.0))
			la = -1.2 - 0.8 * maxf(0.0, -sin(phase * 6.0))
			lean = 0.15
			hx = -0.1
		"r_hi":
			ra = -2.4 + sin(phase * 9.0) * 0.3
			la = -0.1
		"r_joke":
			la = -0.6
			ra = -0.6
			hx = -0.2
			lean = sin(phase * 14.0) * 0.04
			lift = absf(sin(phase * 7.0)) * 0.03
		"r_compliment":
			la = -1.7
			ra = -1.7
			hy = sin(phase * 1.5) * 0.2
			roll = sin(phase * 2.0) * 0.1
			hx = 0.2
		"r_flirt", "r_date":
			la = -0.6
			ra = -0.6
			roll = sin(phase * 2.0) * 0.08
			hx = 0.15
			hy = sin(phase * 1.5) * 0.25
		"r_tease":
			la = -0.3
			ra = -0.3
			yaw = sin(phase * 3.0) * 0.1
			hy = sin(phase * 5.0) * 0.3
		"r_prank":
			la = -1.3
			ra = -1.3
			hx = -0.2
			lift = absf(sin(phase * 10.0)) * 0.04
		"r_insult":
			hx = 0.5
			la = -0.4
			ra = -0.4
			lean = 0.12
	if p != "sit" and p != "sleep" and p != "bathe" and p != "swim":
		if not (cur.get("state", "") == "enter" or cur.get("state", "") == "exit" or cur.get("state", "") == "climb"):
			position.y = lift + (0.25 + sin(phase * 1.7) * 0.1 if is_ghost() else 0.0)
	if carry != "":
		la = -1.25
		ra = -1.25
		hx = 0.2
	_sync_props(akey, sdt)
	if model_root != null and ctx != null:
		ctx.world.push_level(lv)
		var tgt: float = float(ctx.world.base_h(Vector2i(floori(position.x), floori(position.z))))
		ctx.world.pop_level()
		model_root.position.y = lerpf(model_root.position.y, tgt, minf(1.0, sdt * 10.0))
	var k := minf(1.0, sdt * 12.0)
	var tg := {"la": la, "ra": ra, "lla": lla, "lra": lra, "hx": hx, "ty": ty, "lean": lean, "roll": roll, "yaw": yaw, "hy": hy}
	for key in tg:
		sm[key] = lerpf(float(sm.get(key, 0.0)), float(tg[key]), k)
	var la_s: float = sm["la"]
	var ra_s: float = sm["ra"]
	var ll_s: float = sm["lla"]
	var lr_s: float = sm["lra"]
	var a0 := deg_to_rad(72.0)
	var ebl: float = clampf(-la_s * 0.55, 0.0, 1.5) + 0.12
	var ebr: float = clampf(-ra_s * 0.55, 0.0, 1.5) + 0.12
	_bp("LeftArm", Basis(Vector3.RIGHT, la_s) * Basis(Vector3.BACK, -a0))
	_bp("RightArm", Basis(Vector3.RIGHT, ra_s) * Basis(Vector3.BACK, a0))
	_bp("LeftForeArm", Basis(Vector3.BACK, a0) * Basis(Vector3.RIGHT, -ebl) * Basis(Vector3.BACK, -a0))
	_bp("RightForeArm", Basis(Vector3.BACK, -a0) * Basis(Vector3.RIGHT, -ebr) * Basis(Vector3.BACK, a0))
	_bp("LeftUpLeg", Basis(Vector3.RIGHT, ll_s))
	_bp("RightUpLeg", Basis(Vector3.RIGHT, lr_s))
	var kl: float = -ll_s * (1.0 if p == "sit" else 0.45) if ll_s < 0.0 else ll_s * 0.7
	var kr: float = -lr_s * (1.0 if p == "sit" else 0.45) if lr_s < 0.0 else lr_s * 0.7
	_bp("LeftLeg", Basis(Vector3.RIGHT, kl))
	_bp("RightLeg", Basis(Vector3.RIGHT, kr))
	_bp("Spine", Basis(Vector3.UP, float(sm["yaw"]) + float(sm["ty"])) * Basis(Vector3.BACK, float(sm["roll"])) * Basis(Vector3.RIGHT, float(sm["lean"])))
	_bp("Neck", Basis(Vector3.UP, float(sm["hy"]) * 0.5) * Basis(Vector3.RIGHT, float(sm["hx"]) * 0.5))
	_bp("Head", Basis(Vector3.UP, float(sm["hy"]) * 0.5) * Basis(Vector3.RIGHT, float(sm["hx"]) * 0.5))
	if ring != null:
		ring.position.y = 0.04 - position.y + (model_root.position.y if model_root != null else 0.0)


# ============================================================ ПРЕДМЕТИ В РУКАХ І ЕФЕКТИ

const PROP_OF := {"guitar": "guitar", "read": "book", "research": "book", "write": "notebook", "cook": "pan", "cook_recipe": "pan", "eat_meal": "fork", "homework": "notebook", "fish": "rod",
	"snack": "plate", "dine": "plate", "lift": "barbell", "ball": "ball", "water": "can", "drums": "sticks", "train": "gloves",
	"work": "laptop", "game": "laptop", "coffee": "cup", "drink": "cup", "photo": "camera", "curl": "dumbbell", "plunge": "plunger", "dry": "towel", "fruit": "apple"}
const FX_OF := {"cook_recipe": "steam", "shower": "shower", "wash": "tap", "bath": "bath", "cook": "steam", "sleep": "zzz", "nap": "zzz",
	"dance": "notes", "freedance": "notes", "sing": "notes", "guitar": "notes", "drums": "notes", "water": "can_drops", "laundry": "soap", "coffee": "steam", "keys": "notes"}

var prop: Node3D = null
var prop_id := ""
var fx: Node3D = null
var fx_id := ""
var fx_t := 0.0


func _pr_m(mesh: Mesh, pos: Vector3, col: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	if col.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material_override = mat
	m.position = pos
	m.rotation = rot
	return m


func _pr_box(sz: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = sz
	return b


func _pr_cyl(r: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	return c


func _pr_sph(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	return m


func _make_prop(id: String) -> Node3D:
	var n := Node3D.new()
	match id:
		"dish":
			var dp := MeshInstance3D.new()
			var dcm := CylinderMesh.new()
			dcm.top_radius = 0.17
			dcm.bottom_radius = 0.14
			dcm.height = 0.02
			dp.mesh = dcm
			var dpm := StandardMaterial3D.new()
			dpm.albedo_color = Color("f4f4f0")
			dp.material_override = dpm
			n.add_child(dp)
			var dfm := Food.model(carry, 0.24)
			dfm.position.y = 0.01
			n.add_child(dfm)
			return n
		"fork":
			var ff := Food.model("utensil_fork", 0.22)
			ff.rotation.x = -0.9
			n.add_child(ff)
			return n
		"guitar":
			n.add_child(_pr_m(_pr_box(Vector3(0.4, 0.34, 0.09)), Vector3(-0.1, 0, 0), Color("b5683f")))
			n.add_child(_pr_m(_pr_cyl(0.07, 0.02), Vector3(-0.06, 0, 0.05), Color("2a1a10"), Vector3(PI / 2.0, 0, 0)))
			n.add_child(_pr_m(_pr_box(Vector3(0.62, 0.05, 0.04)), Vector3(0.4, 0.0, 0.0), Color("4a3020")))
			n.add_child(_pr_m(_pr_box(Vector3(0.12, 0.08, 0.04)), Vector3(0.76, 0.0, 0.0), Color("2a1a10")))
		"rod":
			if ResourceLoader.exists("res://assets/models/fishing_rod.glb"):
				var rres: Resource = load("res://assets/models/fishing_rod.glb")
				if rres is PackedScene:
					var rm := (rres as PackedScene).instantiate() as Node3D
					n.add_child(rm)
					var bb := AABB()
					var first := true
					for mn in rm.find_children("*", "MeshInstance3D", true, false):
						var mi := mn as MeshInstance3D
						if mi.mesh == null:
							continue
						var xf := Transform3D.IDENTITY
						var cn: Node = mi
						while cn != null and cn != n:
							if cn is Node3D:
								xf = (cn as Node3D).transform * xf
							cn = cn.get_parent()
						var ab: AABB = xf * mi.mesh.get_aabb()
						bb = ab if first else bb.merge(ab)
						first = false
					if not first and bb.size.y > 0.0001:
						var rk: float = 1.3 / bb.size.y
						rm.scale = Vector3.ONE * rk
						rm.position = Vector3(-(bb.position.x + bb.size.x * 0.5) * rk, -bb.position.y * rk, -(bb.position.z + bb.size.z * 0.5) * rk)
			if n.get_child_count() == 0:
				n.add_child(_pr_m(_pr_cyl(0.015, 1.4), Vector3(0, 0.7, 0), Color("6a4a2a")))
		"book":
			n.add_child(_pr_m(_pr_box(Vector3(0.14, 0.02, 0.2)), Vector3(-0.07, 0, 0), Color("e9e2cf"), Vector3(0, 0, 0.12)))
			n.add_child(_pr_m(_pr_box(Vector3(0.14, 0.02, 0.2)), Vector3(0.07, 0, 0), Color("e9e2cf"), Vector3(0, 0, -0.12)))
			n.add_child(_pr_m(_pr_box(Vector3(0.3, 0.015, 0.22)), Vector3(0, -0.015, 0), Color("6a3a2a")))
		"notebook":
			n.add_child(_pr_m(_pr_box(Vector3(0.24, 0.02, 0.3)), Vector3.ZERO, Color("f2efe4")))
			n.add_child(_pr_m(_pr_box(Vector3(0.015, 0.015, 0.16)), Vector3(0.1, 0.02, 0.05), Color("d6a84a"), Vector3(0, 0.3, 0)))
		"pan":
			if Food.has("frying_pan"):
				var pnm := Food.model("frying_pan", 0.42)
				pnm.rotation.y = PI / 2.0
				n.add_child(pnm)
				return n
			n.add_child(_pr_m(_pr_cyl(0.13, 0.04), Vector3.ZERO, Color("2b2b2e")))
			n.add_child(_pr_m(_pr_box(Vector3(0.28, 0.025, 0.04)), Vector3(0.0, 0.0, -0.2), Color("4a3020"), Vector3(0, PI / 2.0, 0)))
		"plate":
			n.add_child(_pr_m(_pr_cyl(0.12, 0.02), Vector3.ZERO, Color("f4f4f0")))
			var sn := Food.model(str(Data.SNACKS[randi() % Data.SNACKS.size()]), 0.2)
			sn.position.y = 0.01
			n.add_child(sn)
		"barbell":
			n.add_child(_pr_m(_pr_box(Vector3(1.3, 0.03, 0.03)), Vector3.ZERO, Color("a0a4a8")))
			for sx in [-1.0, 1.0]:
				n.add_child(_pr_m(_pr_cyl(0.16, 0.06), Vector3(0.55 * sx, 0, 0), Color("2b2b2e"), Vector3(0, 0, PI / 2.0)))
		"ball":
			n.add_child(_pr_m(_pr_sph(0.12), Vector3.ZERO, Color("e0742a")))
		"can":
			n.add_child(_pr_m(_pr_box(Vector3(0.2, 0.16, 0.14)), Vector3.ZERO, Color("4f8a9a")))
			n.add_child(_pr_m(_pr_cyl(0.015, 0.22), Vector3(0.18, 0.06, 0.0), Color("4f8a9a"), Vector3(0, 0, -0.9)))
		"sticks":
			for sx in [-1.0, 1.0]:
				n.add_child(_pr_m(_pr_box(Vector3(0.02, 0.02, 0.36)), Vector3(0.2 * sx, 0, 0), Color("c9a27a")))
		"gloves":
			for sx in [-1.0, 1.0]:
				n.add_child(_pr_m(_pr_sph(0.09), Vector3(0.2 * sx, 0, 0), Color("c0302a")))
		"laptop":
			n.add_child(_pr_m(_pr_box(Vector3(0.34, 0.02, 0.24)), Vector3.ZERO, Color("3a3a40")))
			n.add_child(_pr_m(_pr_box(Vector3(0.34, 0.22, 0.015)), Vector3(0, 0.12, -0.12), Color("4a78b8"), Vector3(-0.2, 0, 0)))
		"cup":
			n.add_child(_pr_m(_pr_cyl(0.04, 0.09), Vector3.ZERO, Color("f4f4f0")))
		"camera":
			n.add_child(_pr_m(_pr_box(Vector3(0.14, 0.09, 0.07)), Vector3.ZERO, Color("2b2b2e")))
			n.add_child(_pr_m(_pr_cyl(0.03, 0.05), Vector3(0, 0, 0.05), Color("1c1c20"), Vector3(PI / 2.0, 0, 0)))
		"dumbbell":
			n.add_child(_pr_m(_pr_box(Vector3(0.4, 0.02, 0.02)), Vector3.ZERO, Color("a0a4a8")))
			for sx in [-1.0, 1.0]:
				n.add_child(_pr_m(_pr_cyl(0.07, 0.05), Vector3(0.18 * sx, 0, 0), Color("2b2b2e"), Vector3(0, 0, PI / 2.0)))
		"plunger":
			n.add_child(_pr_m(_pr_cyl(0.012, 0.4), Vector3(0, 0.2, 0), Color("c9784a")))
			n.add_child(_pr_m(_pr_sph(0.07), Vector3.ZERO, Color("d02a20")))
		"towel":
			n.add_child(_pr_m(_pr_box(Vector3(0.3, 0.04, 0.2)), Vector3.ZERO, Color("6fb85a")))
		"apple":
			n.add_child(_pr_m(_pr_sph(0.04), Vector3.ZERO, Color("c0302a")))
	return n


func _pr_particles(n: int, life: float, mesh: Mesh, col: Color, dir: Vector3, vel: float, grav: Vector3, box: Vector3, pos: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = n
	p.lifetime = life
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	(mesh as PrimitiveMesh).material = mat
	p.mesh = mesh
	p.direction = dir
	p.spread = 6.0
	p.initial_velocity_min = vel
	p.initial_velocity_max = vel * 1.3
	p.gravity = grav
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = box
	p.position = pos
	p.emitting = true
	return p


func _make_fx(id: String) -> Node3D:
	var n := Node3D.new()
	n.top_level = true
	var wcol := Color(0.6, 0.82, 1.0, 0.8)
	match id:
		"shower":
			n.add_child(_pr_particles(60, 0.7, _pr_box(Vector3(0.01, 0.1, 0.01)), wcol, Vector3(0, -1, 0), 1.0, Vector3(0, -8, 0), Vector3(0.25, 0.02, 0.25), Vector3(0, 2.3, 0.1)))
		"tap":
			n.add_child(_pr_particles(16, 0.25, _pr_box(Vector3(0.015, 0.08, 0.015)), wcol, Vector3(0, -1, 0), 0.2, Vector3(0, -5, 0), Vector3(0.01, 0.01, 0.01), Vector3(0, 1.0, 0.42)))
		"can_drops":
			n.add_child(_pr_particles(16, 0.3, _pr_box(Vector3(0.015, 0.06, 0.015)), wcol, Vector3(0, -1, 0), 0.2, Vector3(0, -6, 0), Vector3(0.02, 0.01, 0.02), Vector3(0.4, 0.95, 0.55)))
		"bath":
			var disc := _pr_m(_pr_box(Vector3(0.7, 0.02, 1.5)), Vector3(0, 0.15, 0.45), Color(0.55, 0.8, 0.95, 0.6))
			disc.name = "water"
			n.add_child(disc)
			n.add_child(_pr_particles(18, 1.6, _pr_sph(0.04), Color(1, 1, 1, 0.8), Vector3(0, 1, 0), 0.15, Vector3.ZERO, Vector3(0.3, 0.01, 0.6), Vector3(0, 0.6, 0.45)))
		"steam":
			n.add_child(_pr_particles(12, 1.3, _pr_sph(0.05), Color(1, 1, 1, 0.45), Vector3(0, 1, 0), 0.4, Vector3(0, 0.1, 0), Vector3(0.1, 0.01, 0.1), Vector3(0, 1.05, 0.5)))
		"soap":
			n.add_child(_pr_particles(14, 1.5, _pr_sph(0.045), Color(1, 1, 1, 0.7), Vector3(0, 1, 0), 0.25, Vector3.ZERO, Vector3(0.2, 0.01, 0.1), Vector3(0, 0.9, 0.55)))
		"notes":
			n.add_child(_pr_particles(5, 1.6, _pr_sph(0.05), Color(1.0, 0.6, 0.8, 0.9), Vector3(0, 1, 0), 0.35, Vector3.ZERO, Vector3(0.3, 0.05, 0.3), Vector3(0, 2.0, 0)))
		"zzz":
			var l := Label3D.new()
			l.name = "zl"
			l.text = "Z z z"
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.font_size = 48
			l.pixel_size = 0.004
			l.modulate = Color("9fc8ff")
			l.no_depth_test = true
			l.position = Vector3(0, 0.9, 0)
			n.add_child(l)
	return n


var taken: Furn = null
var shaken: Furn = null


func _take_ok(fid: String) -> bool:
	return fid == "guitar" or fid in ["glass_1", "bottle_1", "camera_1", "gym_6", "gym_7", "plunger_1", "towel_1"] or fid == "gym_1" or fid == "gym_3" or fid == "gym_5" or fid.begins_with("books_") or fid.begins_with("kitem_")


func _restore_taken() -> void:
	if shaken != null and shaken.node != null and is_instance_valid(shaken.node):
		shaken.node.rotation.z = 0.0
	shaken = null
	if taken != null and taken.node != null and is_instance_valid(taken.node):
		taken.node.visible = true
	taken = null


func _exit_tree() -> void:
	_restore_taken()


func _aabb_rec(n: Node, xf: Transform3D, out: Array) -> void:
	var t := xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	if n is MeshInstance3D:
		out.append(t * (n as MeshInstance3D).get_aabb())
	for c in n.get_children():
		_aabb_rec(c, t, out)


func _make_taken(tk: Furn) -> Node3D:
	var root := Node3D.new()
	var inner: Node3D = tk.node.duplicate()
	inner.transform = Transform3D.IDENTITY
	inner.visible = true
	var parts: Array = []
	_aabb_rec(inner, Transform3D.IDENTITY, parts)
	var c := Vector3.ZERO
	var sz := Vector3(0.3, 0.3, 0.3)
	if not parts.is_empty():
		var bx: AABB = parts[0]
		for i in range(1, parts.size()):
			bx = bx.merge(parts[i])
		c = bx.get_center()
		sz = bx.size
	inner.position = -c
	var holder := Node3D.new()
	if sz.y > sz.x and sz.y > sz.z and sz.y > 0.6:
		holder.rotation.z = -PI / 2.0
	holder.add_child(inner)
	root.add_child(holder)
	return root


func _sync_props(akey: String, sdt: float) -> void:
	var want_p: String = str(PROP_OF.get(akey, ""))
	var want_f: String = str(FX_OF.get(akey, ""))
	var af: Furn = null
	if akey != "":
		af = cur.get("f")
	var tk: Furn = af if (af != null and af.node != null and want_p != "" and _take_ok(af.id)) else null
	if carry != "":
		want_p = "dish"
		tk = null
	var want_id := want_p if tk == null else want_p + ":" + tk.id
	if want_p == "dish":
		want_id = "dish:" + carry
	if want_id != prop_id:
		if prop != null:
			prop.queue_free()
			prop = null
		prop_id = want_id
		if want_p != "":
			prop = _make_taken(tk) if tk != null else _make_prop(want_p)
			add_child(prop)
	var sf: Furn = af if (akey == "laundry" and af != null and af.node != null) else null
	if sf != shaken:
		if shaken != null and shaken.node != null and is_instance_valid(shaken.node):
			shaken.node.rotation.z = 0.0
		shaken = sf
	if shaken != null:
		shaken.node.rotation.z = sin(phase * 35.0) * 0.012
	if tk != taken:
		_restore_taken()
		taken = tk
		if taken != null:
			taken.node.visible = false
	if want_f != fx_id:
		if fx != null:
			fx.queue_free()
			fx = null
		fx_id = want_f
		fx_t = 0.0
		if want_f != "":
			fx = _make_fx(want_f)
			add_child(fx)
	if prop != null:
		match want_p:
			"guitar":
				prop.position = Vector3(0.0, 1.0, 0.4)
				prop.rotation.z = 0.5 + sin(phase * 2.0) * 0.04
			"rod":
				var fcast := pow(maxf(0.0, sin(phase * 0.5)), 6.0)
				prop.position = Vector3(0.12, 0.95, 0.35)
				prop.rotation.x = 0.9 - 0.6 * fcast
				prop.rotation.z = -0.15 + sin(phase * 1.3) * 0.02
			"book":
				prop.position = Vector3(0, 1.12, 0.46)
				prop.rotation.x = -1.05
			"notebook":
				prop.position = Vector3(0, 0.98, 0.36)
				prop.rotation.x = -0.5
			"pan":
				prop.position = Vector3(0.12, 0.95 + sin(phase * 5.0) * 0.015, 0.45)
			"dish":
				prop.position = Vector3(0, 1.0, 0.42)
				prop.rotation = Vector3.ZERO
			"fork":
				var fb := maxf(0.0, sin(phase * 2.2))
				prop.position = Vector3(0.16, 0.9 + 0.35 * fb, 0.38)
			"plate":
				prop.position = Vector3(0, 1.0, 0.38)
				prop.rotation.x = 0.0
			"barbell":
				var lw := 0.5 + 0.5 * sin(phase * 2.2)
				prop.position = Vector3(0, 1.25 + 0.75 * lw, 0.15)
			"ball":
				prop.position = Vector3(0, 1.0 + 0.4 * absf(sin(phase * 4.0)), 0.4)
			"can":
				prop.position = Vector3(0.28, 0.95, 0.4)
				prop.rotation.z = -0.5 + sin(phase * 2.0) * 0.1
			"laptop":
				prop.position = Vector3(0, 0.85, 0.5)
			"cup", "apple":
				var sp2 := maxf(0.0, sin(phase * 1.3))
				prop.position = Vector3(0.12, 1.0 + 0.45 * sp2, 0.35 - 0.2 * sp2)
			"camera":
				prop.position = Vector3(0, 1.55, 0.28 + 0.03 * sin(phase * 0.8))
			"dumbbell":
				prop.position = Vector3(0, 0.95 + 0.4 * maxf(0.0, sin(phase * 2.4)), 0.35)
			"plunger":
				prop.position = Vector3(0, 0.55 + 0.25 * absf(sin(phase * 5.0)), 0.45)
			"towel":
				prop.position = Vector3(0, 1.62, 0.12)
			"sticks":
				prop.get_child(0).position = Vector3(-0.2, 1.1 - 0.2 * absf(sin(phase * 8.0)), 0.5)
				prop.get_child(1).position = Vector3(0.2, 1.1 - 0.2 * absf(cos(phase * 8.0)), 0.5)
			"gloves":
				prop.get_child(0).position = Vector3(-0.2, 1.25, 0.35 + 0.35 * maxf(0.0, -sin(phase * 6.0)))
				prop.get_child(1).position = Vector3(0.2, 1.25, 0.35 + 0.35 * maxf(0.0, sin(phase * 6.0)))
	if fx != null:
		fx_t += sdt
		fx.global_position = global_position if fx_id == "zzz" else global_position - Vector3(0, position.y, 0)
		fx.rotation.y = rotation.y
		if fx_id == "bath":
			var wm: Node3D = fx.get_node("water")
			wm.position.y = lerpf(0.15, 0.55, clampf(fx_t / 4.0, 0.0, 1.0))
		elif fx_id == "zzz":
			var zl: Label3D = fx.get_node("zl")
			zl.position.y = 0.9 + sin(phase * 1.5) * 0.08


func set_selected(on: bool) -> void:
	if ring != null:
		ring.visible = on


# ============================================================ ЗБЕРЕЖЕННЯ

func to_dict() -> Dictionary:
	return {"info": info, "needs": needs, "lvl": skill_lvl, "xp": skill_xp, "career": career, "rel": rel,
		"tile": [tile.x, tile.y], "lv": lv, "asp_done": aspiration_done, "buffs": buffs, "wishes": wishes, "preg": preg_min, "age": age_min}


func from_dict(d: Dictionary) -> void:
	for k in (d.get("needs", {}) as Dictionary):
		needs[k] = float(d["needs"][k])
	for k in (d.get("lvl", {}) as Dictionary):
		skill_lvl[k] = int(d["lvl"][k])
	for k in (d.get("xp", {}) as Dictionary):
		skill_xp[k] = float(d["xp"][k])
	var c: Dictionary = d.get("career", {})
	career = {"id": str(c.get("id", "")), "level": int(c.get("level", 0)), "perf": float(c.get("perf", 0.0)), "tasks": c.get("tasks", []), "task_day": int(c.get("task_day", -1))}
	rel = d.get("rel", {})
	aspiration_done = bool(d.get("asp_done", false))
	if int(d.get("lv", 0)) != lv:
		set_level(int(d.get("lv", 0)))
	buffs = d.get("buffs", [])
	preg_min = float(d.get("preg", 0.0))
	age_min = float(d.get("age", 0.0))
	wishes = d.get("wishes", [])
