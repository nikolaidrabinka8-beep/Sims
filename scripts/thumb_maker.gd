extends Node

const Catalog = preload("res://scripts/catalog.gd")

## Малює мініатюри меблів «на льоту» (для предметів без готової картинки) і кешує їх у user://thumbs.

static var cache: Dictionary = {}
var queue: Array = []
var busy := false


static func cached(id: String) -> Texture2D:
	if cache.has(id):
		return cache[id]
	var rp := "res://assets/thumbs/%s.png" % id
	if ResourceLoader.exists(rp):
		var t: Texture2D = load(rp)
		cache[id] = t
		return t
	var up := "user://thumbs/%s.png" % id
	if FileAccess.file_exists(up):
		var img := Image.load_from_file(up)
		if img != null and not img.is_empty():
			var t2 := ImageTexture.create_from_image(img)
			cache[id] = t2
			return t2
	return null


func request(id: String, tr: TextureRect) -> void:
	queue.append([id, tr])


func _process(_dt: float) -> void:
	if busy or queue.is_empty():
		return
	busy = true
	var job: Array = queue.pop_front()
	if not is_instance_valid(job[1]):
		busy = false
		return
	_render(str(job[0]), job[1])


func _render(id: String, tr) -> void:
	if cache.has(id):
		if is_instance_valid(tr):
			tr.texture = cache[id]
		busy = false
		return
	var vp := SubViewport.new()
	vp.size = Vector2i(192, 192)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(vp)
	var model: Node3D = Catalog.build(id, Color("c9b79c"))
	vp.add_child(model)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1, 1, 1)
	env.ambient_light_energy = 0.7
	we.environment = env
	vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 35, 0)
	sun.light_energy = 1.1
	vp.add_child(sun)
	var box := AABB()
	var first := true
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var a: AABB = mi.global_transform * mi.get_aabb()
		if first:
			box = a
			first = false
		else:
			box = box.merge(a)
	if first:
		box = AABB(Vector3(-0.5, 0, -0.5), Vector3(1, 1, 1))
	var c := box.get_center()
	var r := maxf(box.size.length() * 0.5, 0.2)
	var cam := Camera3D.new()
	cam.fov = 30.0
	vp.add_child(cam)
	var dir := Vector3(0.65, 0.5, 1.0).normalized()
	cam.position = c + dir * (r / tan(deg_to_rad(15.0)) * 1.08)
	cam.look_at(c, Vector3.UP)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	if img != null and not img.is_empty():
		var tex := ImageTexture.create_from_image(img)
		cache[id] = tex
		DirAccess.make_dir_recursive_absolute("user://thumbs")
		img.save_png("user://thumbs/%s.png" % id)
		if is_instance_valid(tr):
			tr.texture = tex
	vp.queue_free()
	busy = false
