extends Node3D
## Персонаж: зовнішність, потреби, навички, дії та рух.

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
var cur: Dictionary = {}
var away := false
var away_left := 0.0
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
var wishes: Array = []
var enter_t := 1.0
var enter_from := Vector3.ZERO
var enter_to := Vector3.ZERO
var visit_left := 0.0
var aspiration_done := false
var shift_start := -1


func setup(i: Dictionary, npc: bool) -> void:
	info = i
	is_npc = npc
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
	var cols := {"skin": skin, "hair": hair, "shirt": shirt, "pants": pants, "shoes": Color("26211f"), "eyes": Color("15110f"), "white": Color("f0f0f0")}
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
	return clampf(sum / 6.0 - low + bf, 0.0, 100.0)


func emotion() -> String:
	var lows := {"hunger": "Голодний", "energy": "Виснажений", "hygiene": "Неохайний", "fun": "Нудьгує", "social": "Самотній", "comfort": "Незатишно"}
	var wn := "energy"
	var wv := 100.0
	for n in Data.NEEDS:
		if float(needs[n]) < wv:
			wv = float(needs[n])
			wn = n
	if wv < 22.0:
		return lows[wn]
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
	for n in Data.DECAY:
		var f := 1.0
		if n == "energy" and has_trait("active"):
			f = 0.8
		if n == "hunger" and has_trait("foodie"):
			f = 1.25
		if n == "hygiene" and has_trait("neat"):
			f = 1.3
		if n == "social" and has_trait("social"):
			f = 1.3
		needs[n] = clampf(float(needs[n]) - float(Data.DECAY[n]) * h * f * k, 0.0, 100.0)
	var target := 40.0
	if ctx != null:
		ctx.world.push_level(lv)
		target = float(ctx.world.comfort_at(tile))
		ctx.world.pop_level()
	var cv: float = needs["comfort"]
	needs["comfort"] = clampf(cv + clampf(target - cv, -6.0 * h, 6.0 * h), 0.0, 100.0)
	if is_npc:
		for n in Data.NEEDS:
			needs[n] = 70.0


func add_need(n: String, v: float) -> void:
	needs[n] = clampf(float(needs[n]) + v, 0.0, 100.0)


func add_xp(s: String, amt: float) -> void:
	var mult := mood_mult()
	if (s == "fitness" and has_trait("active")) or (s == "creativity" and has_trait("creative")) or (s == "logic" and has_trait("smart")) or (s == "cooking" and has_trait("foodie")):
		mult *= 1.3
	if str(info.get("asp", "")) != "" and Data.ASPIRATIONS.get(str(info["asp"]), {}).get("skill", "") == s:
		mult *= 1.15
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
		if ps == "sit" or ps == "sleep":
			var fd: Vector2i = ctx.world.front_dir(f.rot)
			var fv := Vector3(float(fd.x), 0, float(fd.y))
			var h: float = float(ctx.world_item_h(f.id))
			if ps == "sit":
				seat_y = -(1.0 - clampf(h * 0.55, 0.38, 0.52))
				enter_to = fc - fv * 0.08 + Vector3(0, seat_y, 0)
				yaw = atan2(fv.x, fv.z)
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
			la = -1.0
			ra = -1.0 + maxf(0.0, sin(phase * 0.8)) * 0.4
			hx = 0.35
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
	if p != "sit" and p != "sleep":
		if not (cur.get("state", "") == "enter" or cur.get("state", "") == "exit" or cur.get("state", "") == "climb"):
			position.y = lift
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


func set_selected(on: bool) -> void:
	if ring != null:
		ring.visible = on


# ============================================================ ЗБЕРЕЖЕННЯ

func to_dict() -> Dictionary:
	return {"info": info, "needs": needs, "lvl": skill_lvl, "xp": skill_xp, "career": career, "rel": rel,
		"tile": [tile.x, tile.y], "lv": lv, "asp_done": aspiration_done, "buffs": buffs, "wishes": wishes}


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
	wishes = d.get("wishes", [])
