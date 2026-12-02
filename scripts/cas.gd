extends Control
## Створення персонажа: вигляд, ім'я, риси, мрія.

const Data = preload("res://scripts/data.gd")
const Sim = preload("res://scripts/sim.gd")

signal done(info: Dictionary)
signal back

var info: Dictionary = {}
var sim: Sim
var vp: SubViewport
var pivot: Node3D
var panel_body: VBoxContainer
var name_edit: LineEdit
var spin := 0.0
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	size = get_viewport().get_visible_rect().size
	_randomize_info("f" if rng.randf() < 0.5 else "m")
	_build()
	_rebuild_sim()
	_fill()


func _randomize_info(g: String) -> void:
	var names: Array = Data.NAMES_M if g == "m" else Data.NAMES_F
	info = {
		"name": str(names[rng.randi() % names.size()]), "gender": g,
		"skin": rng.randi() % Data.SKIN_TONES.size(), "hair": rng.randi() % Data.HAIR_COLORS.size(),
		"style": 1, "beard": 0, "head": 0,
		"shirt": rng.randi() % Data.SHIRT_COLORS.size(), "pants": rng.randi() % Data.PANTS_COLORS.size(),
		"traits": [], "asp": "chef",
	}


func _sb(fill: Color, border := Color(0, 0, 0, 0), bw := 0, radius := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(8)
	return s


func _style(b: Button, on: bool) -> void:
	var fill := Color("ff9f43") if on else Color("e3eeff")
	b.add_theme_stylebox_override("normal", _sb(fill, Color("d9782a") if on else Color("9bb8e8"), 3, 18))
	b.add_theme_stylebox_override("hover", _sb(fill.lightened(0.1), Color("d9782a") if on else Color("9bb8e8"), 3, 18))
	b.add_theme_stylebox_override("pressed", _sb(fill.lightened(0.2), Color.WHITE, 2, 18))
	var fc := Color.WHITE if on else Color("27415f")
	b.add_theme_color_override("font_color", fc)
	b.add_theme_color_override("font_hover_color", fc)
	b.add_theme_color_override("font_pressed_color", fc)


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color("9fd6ff")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var th := Theme.new()
	th.default_font_size = 22
	th.set_color("font_color", "Label", Color("27415f"))
	theme = th
	# 3D-перегляд ліворуч
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.position = Vector2(20, 20)
	svc.size = Vector2(420, 680)
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(svc)
	vp = SubViewport.new()
	vp.size = Vector2i(420, 680)
	vp.own_world_3d = true
	vp.transparent_bg = true
	svc.add_child(vp)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.0, 3.6)
	cam.fov = 38
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.0, 3.6), Vector3(0, 0.88, 0))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	vp.add_child(sun)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.7, 0.7, 0.8)
	e.ambient_light_energy = 0.9
	env.environment = e
	vp.add_child(env)
	pivot = Node3D.new()
	vp.add_child(pivot)
	var floor_mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.9
	cm.bottom_radius = 0.9
	cm.height = 0.05
	floor_mi.mesh = cm
	floor_mi.position.y = -0.03
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color("2f3a58")
	floor_mi.material_override = fm
	pivot.add_child(floor_mi)
	# права панель
	var sc := ScrollContainer.new()
	sc.position = Vector2(460, 16)
	sc.size = Vector2(800, 600)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
	panel_body = VBoxContainer.new()
	panel_body.custom_minimum_size = Vector2(780, 0)
	panel_body.add_theme_constant_override("separation", 8)
	sc.add_child(panel_body)
	var bot := HBoxContainer.new()
	bot.position = Vector2(460, 630)
	bot.add_theme_constant_override("separation", 14)
	add_child(bot)
	var bb := Button.new()
	bb.text = "Назад"
	bb.custom_minimum_size = Vector2(200, 64)
	bb.focus_mode = Control.FOCUS_NONE
	bb.pressed.connect(_on_back)
	_style(bb, false)
	bot.add_child(bb)
	var ok := Button.new()
	ok.text = "Створити"
	ok.custom_minimum_size = Vector2(300, 64)
	ok.focus_mode = Control.FOCUS_NONE
	ok.pressed.connect(_on_ok)
	_style(ok, true)
	bot.add_child(ok)


func _rebuild_sim() -> void:
	if sim != null:
		sim.queue_free()
	sim = Sim.new()
	sim.set_process(false)
	pivot.add_child(sim)
	sim.setup(info, true)
	sim.nameplate.visible = false


func _process(dt: float) -> void:
	if sim != null and is_instance_valid(sim):
		sim._animate(dt)
	if pivot != null:
		pivot.rotation.y += dt * 0.5 * (1.0 if spin == 0.0 else 0.0)


func _lbl(text: String, color := Color("ee6c12"), fs := 24) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", color)
	panel_body.add_child(l)
	return l


func _row() -> HFlowContainer:
	var r := HFlowContainer.new()
	r.add_theme_constant_override("h_separation", 8)
	r.add_theme_constant_override("v_separation", 8)
	panel_body.add_child(r)
	return r


func _chip(parent: Node, text: String, cb: Callable, on: bool) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 48)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(cb)
	_style(b, on)
	parent.add_child(b)


func _swatch(parent: Node, c: Color, cb: Callable, on: bool) -> void:
	var b := Button.new()
	b.custom_minimum_size = Vector2(50, 50)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	var bc := Color.WHITE if on else Color(0, 0, 0, 0.5)
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, _sb(c, bc, 4 if on else 2, 12))
	parent.add_child(b)


func _fill() -> void:
	for c in panel_body.get_children():
		c.queue_free()
		panel_body.remove_child(c)
	_lbl("Ім'я")
	var nr := HBoxContainer.new()
	nr.add_theme_constant_override("separation", 8)
	panel_body.add_child(nr)
	name_edit = LineEdit.new()
	name_edit.text = str(info["name"])
	name_edit.max_length = 14
	name_edit.custom_minimum_size = Vector2(320, 52)
	name_edit.text_changed.connect(_on_name)
	nr.add_child(name_edit)
	_chip(nr, "Випадкове", _random_name, false)
	var g := str(info["gender"])
	_lbl("Стать")
	var r0 := _row()
	_chip(r0, "Чоловік", _set_gender.bind("m"), g == "m")
	_chip(r0, "Жінка", _set_gender.bind("f"), g == "f")
	_lbl("Тон шкіри")
	var r1 := _row()
	for i in Data.SKIN_TONES.size():
		_swatch(r1, Data.SKIN_TONES[i], _setv.bind("skin", i), int(info["skin"]) == i)
	_lbl("Тіло")
	for bd in Data.BODY_SLIDERS:
		_body_slider(str(bd[0]), str(bd[1]))
	var rb := _row()
	_chip(rb, "Скинути тіло", _reset_body, false)
	_lbl("Зачіска")
	var r2 := _row()
	if g == "m":
		_chip(r2, "Лисий", _setv.bind("style", 0), int(info["style"]) == 0)
		_chip(r2, "Волосся", _setv.bind("style", 1), int(info["style"]) == 1)
	else:
		_chip(r2, "Без", _setv.bind("style", 0), int(info["style"]) == 0)
		_chip(r2, "Каре", _setv.bind("style", 1), int(info["style"]) == 1)
		_chip(r2, "Коротка", _setv.bind("style", 2), int(info["style"]) == 2)
		_chip(r2, "Хвіст", _setv.bind("style", 3), int(info["style"]) == 3)
	_lbl("Колір волосся")
	var r3 := _row()
	for i in Data.HAIR_COLORS.size():
		_swatch(r3, Data.HAIR_COLORS[i], _setv.bind("hair", i), int(info["hair"]) == i)
	if g == "m":
		_lbl("Борода")
		var r4 := _row()
		var bn := ["Немає", "Борідка", "Повна", "Вуса"]
		for i in 4:
			_chip(r4, bn[i], _setv.bind("beard", i), int(info["beard"]) == i)
	_lbl("Головний убір")
	var r5 := _row()
	_chip(r5, "Немає", _setv.bind("head", 0), int(info["head"]) == 0)
	_chip(r5, "Кепка" if g == "m" else "Капелюх", _setv.bind("head", 1), int(info["head"]) == 1)
	_lbl("Аксесуар на голову")
	var rh := _row()
	for i in Data.HEAD_ACCS.size():
		_chip(rh, str(Data.HEAD_ACCS[i]), _setv.bind("acc_h", i), int(info.get("acc_h", 0)) == i)
	_lbl("Аксесуар на тіло")
	var rbd := _row()
	for i in Data.BODY_ACCS.size():
		_chip(rbd, str(Data.BODY_ACCS[i]), _setv.bind("acc_b", i), int(info.get("acc_b", 0)) == i)
	_lbl("Колір очей")
	var rey := _row()
	for i in Data.EYE_COLORS.size():
		_swatch(rey, Data.EYE_COLORS[i], _setv.bind("eyes", i), int(info.get("eyes", 0)) == i)
	_lbl("Взуття")
	var rsh := _row()
	for i in Data.SHOE_COLORS.size():
		_swatch(rsh, Data.SHOE_COLORS[i], _setv.bind("shoes", i), int(info.get("shoes", 0)) == i)
	_lbl("Сорочка")
	var r6 := _row()
	for i in Data.SHIRT_COLORS.size():
		_swatch(r6, Data.SHIRT_COLORS[i], _setv.bind("shirt", i), int(info["shirt"]) == i)
	_lbl("Штани")
	var r7 := _row()
	for i in Data.PANTS_COLORS.size():
		_swatch(r7, Data.PANTS_COLORS[i], _setv.bind("pants", i), int(info["pants"]) == i)
	_lbl("Риси характеру (оберіть 2)")
	var r8 := _row()
	var tr: Array = info["traits"]
	for k in Data.TRAITS:
		_chip(r8, str(Data.TRAITS[k]["name"]), _toggle_trait.bind(str(k)), tr.has(str(k)))
	var dl := _lbl("", Color("4a6a94"), 18)
	if not tr.is_empty():
		var parts: Array = []
		for k in tr:
			parts.append("%s: %s" % [str(Data.TRAITS[str(k)]["name"]), str(Data.TRAITS[str(k)]["desc"])])
		dl.text = "\n".join(PackedStringArray(parts))
	_lbl("Життєва мрія")
	var r9 := _row()
	for k in Data.ASPIRATIONS:
		_chip(r9, str(Data.ASPIRATIONS[k]["name"]), _setv.bind("asp", str(k)), str(info["asp"]) == str(k))
	var ad := _lbl("Мета: " + str(Data.ASPIRATIONS[str(info["asp"])]["desc"]), Color("4a6a94"), 19)
	ad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ad.custom_minimum_size = Vector2(760, 0)


func _body_slider(key: String, title: String) -> void:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	panel_body.add_child(hb)
	var l := Label.new()
	l.text = title
	l.custom_minimum_size = Vector2(130, 0)
	l.add_theme_font_size_override("font_size", 22)
	hb.add_child(l)
	var sl := HSlider.new()
	sl.min_value = -1.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = float(info.get(key, 0.0))
	sl.custom_minimum_size = Vector2(380, 44)
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.focus_mode = Control.FOCUS_NONE
	sl.value_changed.connect(func(v: float) -> void:
		info[key] = v
		if sim != null and is_instance_valid(sim):
			sim.apply_look())
	hb.add_child(sl)


func _reset_body() -> void:
	for bd in Data.BODY_SLIDERS:
		info[str(bd[0])] = 0.0
	_rebuild_sim()
	_fill()


func _setv(key: String, v: Variant) -> void:
	info[key] = v
	_rebuild_sim()
	_fill()


func _set_gender(g: String) -> void:
	if g == str(info["gender"]):
		return
	var keep: Dictionary = info.duplicate()
	_randomize_info(g)
	for k in ["skin", "hair", "shirt", "pants", "traits", "asp"]:
		info[k] = keep[k]
	for k in ["eyes", "shoes", "b_h", "b_w", "b_bust", "b_butt", "b_belly", "b_sh", "b_head", "b_leg"]:
		if keep.has(k):
			info[k] = keep[k]
	_rebuild_sim()
	_fill()


func _on_name(t: String) -> void:
	info["name"] = t


func _random_name() -> void:
	var names: Array = Data.NAMES_M if str(info["gender"]) == "m" else Data.NAMES_F
	info["name"] = str(names[rng.randi() % names.size()])
	name_edit.text = str(info["name"])


func _toggle_trait(k: String) -> void:
	var tr: Array = info["traits"]
	if tr.has(k):
		tr.erase(k)
	elif tr.size() < 2:
		tr.append(k)
	else:
		tr.pop_front()
		tr.append(k)
	_fill()


func _on_ok() -> void:
	var n := str(info["name"]).strip_edges()
	if n == "":
		n = "Без імені"
	info["name"] = n
	if (info["traits"] as Array).size() < 2:
		var tr: Array = info["traits"]
		for k in Data.TRAITS:
			if tr.size() >= 2:
				break
			if not tr.has(str(k)):
				tr.append(str(k))
	done.emit(info)


func _on_back() -> void:
	back.emit()
