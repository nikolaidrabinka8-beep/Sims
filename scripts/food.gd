extends RefCounted
## Моделі їжі (Kenney Food Kit): підгонка розміру й завантаження з кешем.

static var _cache := {}


static func has(id: String) -> bool:
	return ResourceLoader.exists("res://assets/models/food/%s.glb" % id)


## Модель їжі висотою/довжиною ~size метрів, низом на y=0, по центру.
static func model(id0: String, size: float) -> Node3D:
	var burnt := id0.begins_with("burnt_")
	var id := id0.trim_prefix("burnt_")
	var root := Node3D.new()
	var res: Resource = null
	if has(id):
		if _cache.has(id):
			res = _cache[id]
		else:
			res = load("res://assets/models/food/%s.glb" % id)
			_cache[id] = res
	if res is PackedScene:
		var m := (res as PackedScene).instantiate() as Node3D
		root.add_child(m)
		var acc: Array = [AABB(), 0]
		_aabb(m, Transform3D.IDENTITY, acc)
		if int(acc[1]) == 1:
			var bb: AABB = acc[0]
			var big := maxf(bb.size.x, maxf(bb.size.y, bb.size.z))
			if big > 0.00001:
				var k := size / big
				m.scale = Vector3.ONE * k
				m.position = Vector3(-(bb.position.x + bb.size.x * 0.5) * k, -bb.position.y * k, -(bb.position.z + bb.size.z * 0.5) * k)
		if burnt:
			var dm := StandardMaterial3D.new()
			dm.albedo_color = Color(0.1, 0.08, 0.07)
			for mn in m.find_children("*", "MeshInstance3D", true, false):
				(mn as MeshInstance3D).material_override = dm
		return root
	var mi := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = size * 0.4
	sp.height = size * 0.8
	mi.mesh = sp
	mi.position.y = size * 0.4
	root.add_child(mi)
	return root


static func _aabb(n: Node3D, xf: Transform3D, acc: Array) -> void:
	var t := xf * n.transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var ab: AABB = t * (n as MeshInstance3D).mesh.get_aabb()
		acc[0] = ab if int(acc[1]) == 0 else (acc[0] as AABB).merge(ab)
		acc[1] = 1
	for c in n.get_children():
		if c is Node3D:
			_aabb(c as Node3D, t, acc)
