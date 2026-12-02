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


const TABS := [
	{"id": "look", "name": "Вигляд", "ab": "В", "cats": [["gender", "Стать"], ["skin", "Шкіра"], ["hair", "Волосся"], ["beard", "Борода"], ["eyes", "Очі"]]},
	{"id": "cloth", "name": "Одяг", "ab": "О", "cats": [["shirt", "Сорочка"], ["pants", "Штани"], ["shoes", "Взуття"], ["head", "Убір"], ["acc", "Додатки"]]},
	{"id": "pers", "name": "Особистість", "ab": "Л", "cats": [["traits", "Риси"], ["asp", "Мрія"]]},
]
var tab_i := 0
var root: Control
var cat := "gender"
var wheel: Control
var tab_box: Control
var panel_title: Label
var drag_dir := 0.0
var svc_ref: SubViewportContainer


const CAT_ICON := {"gender": "stat", "skin": "shkira", "hair": "volossya", "eyes": "ochi", "shirt": "shirt", "pants": "shtany", "shoes": "vzuttya", "head": "ubir", "acc": "dodatky", "traits": "holova", "asp": "mriya"}
const TAB_ICON := {"look": "stat", "cloth": "shirt", "pers": "mriya"}
const BODY_ICON := {"b_h": "zrist", "b_w": "vaha", "b_bust": "hrudy", "b_butt": "sidnyci", "b_belly": "zhyvit", "b_sh": "plechi", "b_head": "holova", "b_leg": "nohy"}


func _icon(nm: String) -> Texture2D:
	var p := "res://assets/icons/cas/%s.png" % nm
	if ResourceLoader.exists(p):
		return load(p) as Texture2D
	return null


## кругла кнопка з іконкою (або текстом, якщо іконки немає)
func _icon_btn(nm: String, text: String, d: float, on: bool) -> Button:
	var tex := _icon(nm)
	var b := _round("" if tex != null else text, d, Color("ff9f43") if on else Color("f4f9ff"), Color.WHITE, 15)
	if tex != null:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.position = Vector2(d * 0.12, d * 0.12)
		tr.size = Vector2(d * 0.76, d * 0.76)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(tr)
	return b


func _round(text: String, d: float, fill: Color, border: Color, fs := 16) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(d, d)
	b.size = Vector2(d, d)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", fs)
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, _sb(fill if st != "pressed" else fill.lightened(0.2), border, 4, int(d / 2.0)))
	var fc := Color("27415f") if fill.v > 0.7 else Color.WHITE
	b.add_theme_color_override("font_color", fc)
	b.add_theme_color_override("font_hover_color", fc)
	b.add_theme_color_override("font_pressed_color", fc)
	return b


func _build() -> void:
	var bg := TextureRect.new()
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color("bfe6ff"), Color("5fb7e8"), Color("2f86c4")])
	gr.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	gt.width = 8
	gt.height = 256
	bg.texture = gt
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	root = Control.new()
	root.position.x = maxf(size.x - 1280.0, 0.0) * 0.5
	add_child(root)
	var th := Theme.new()
	th.default_font_size = 22
	th.set_color("font_color", "Label", Color("1d3555"))
	theme = th
	# 3D-перегляд по центру на круглій платформі
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.position = Vector2(330, 30)
	svc.size = Vector2(460, 600)
	svc.mouse_filter = Control.MOUSE_FILTER_STOP
	svc.gui_input.connect(_on_view_input)
	root.add_child(svc)
	svc_ref = svc
	vp = SubViewport.new()
	vp.size = Vector2i(460, 600)
	vp.own_world_3d = true
	vp.transparent_bg = true
	svc.add_child(vp)
	var cam := Camera3D.new()
	cam.fov = 38
	vp.add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.05, 3.7), Vector3(0, 0.9, 0))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 30, 0)
	vp.add_child(sun)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.75, 0.78, 0.85)
	e.ambient_light_energy = 0.9
	env.environment = e
	vp.add_child(env)
	pivot = Node3D.new()
	vp.add_child(pivot)
	pivot.rotation.y = 0.25
	for pd in [[1.05, 0.04, Color("5fb0ff"), -0.045], [0.9, 0.05, Color("eaf3ff"), -0.03]]:
		var floor_mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = float(pd[0])
		cm.bottom_radius = float(pd[0])
		cm.height = float(pd[1])
		cm.radial_segments = 40
		floor_mi.mesh = cm
		floor_mi.position.y = float(pd[3])
		var fm := StandardMaterial3D.new()
		fm.albedo_color = pd[2]
		floor_mi.material_override = fm
		vp.add_child(floor_mi)
	# стрілки обертання
	var la := _round("<", 56, Color("f4f9ff"), Color("ffffff"), 26)
	la.position = Vector2(400, 610)
	la.button_down.connect(func() -> void: drag_dir = -1.0)
	la.button_up.connect(func() -> void: drag_dir = 0.0)
	root.add_child(la)
	var ra := _round(">", 56, Color("f4f9ff"), Color("ffffff"), 26)
	ra.position = Vector2(724, 610)
	ra.button_down.connect(func() -> void: drag_dir = 1.0)
	ra.button_up.connect(func() -> void: drag_dir = 0.0)
	root.add_child(ra)
	# вкладки зверху ліворуч
	tab_box = Control.new()
	root.add_child(tab_box)
	panel_title = Label.new()
	panel_title.position = Vector2(20, 90)
	panel_title.add_theme_font_size_override("font_size", 26)
	panel_title.add_theme_color_override("font_color", Color.WHITE)
	panel_title.add_theme_color_override("font_outline_color", Color("1d5f94"))
	panel_title.add_theme_constant_override("outline_size", 8)
	root.add_child(panel_title)
	# вертикальні повзунки фігури зліва
	var bc := Control.new()
	bc.position = Vector2(16, 150)
	root.add_child(bc)
	var bt := Label.new()
	bt.text = "Фігура"
	bt.position = Vector2(0, -6)
	bt.add_theme_font_size_override("font_size", 20)
	bt.add_theme_color_override("font_color", Color.WHITE)
	bc.add_child(bt)
	var bi := 0
	for bd in Data.BODY_SLIDERS:
		_body_vslider(bc, str(bd[0]), str(bd[1]), Vector2(float(bi % 4) * 76.0, 30.0 + float(bi / 4) * 230.0))
		bi += 1
	var rbb := _round("Скинути", 64, Color("f4f9ff"), Color("ffffff"), 13)
	rbb.position = Vector2(16 + 4.0 * 76.0 - 68.0, 150 + 30.0 + 230.0 + 190.0)
	rbb.pressed.connect(_reset_body)
	root.add_child(rbb)
	var rbd2 := _icon_btn("dice2", "Випадк.", 64, false)
	rbd2.position = rbb.position - Vector2(76, 0)
	rbd2.pressed.connect(_random_body)
	root.add_child(rbd2)
	# колесо категорій
	wheel = Control.new()
	root.add_child(wheel)
	# права панель
	var pnl := PanelContainer.new()
	pnl.position = Vector2(900, 30)
	pnl.size = Vector2(364, 600)
	pnl.add_theme_stylebox_override("panel", _sb(Color(1, 1, 1, 0.88), Color("ffffff"), 3, 22))
	root.add_child(pnl)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pnl.add_child(sc)
	panel_body = VBoxContainer.new()
	panel_body.custom_minimum_size = Vector2(330, 0)
	panel_body.add_theme_constant_override("separation", 8)
	sc.add_child(panel_body)
	# нижня панель: ім'я і підтвердження
	var nb := HBoxContainer.new()
	nb.position = Vector2(20, 650)
	nb.add_theme_constant_override("separation", 8)
	root.add_child(nb)
	name_edit = LineEdit.new()
	name_edit.custom_minimum_size = Vector2(300, 52)
	name_edit.max_length = 14
	name_edit.text_changed.connect(_on_name)
	nb.add_child(name_edit)
	var rn := _icon_btn("random", "Випадкове", 56, false)
	rn.pressed.connect(_random_name)
	nb.add_child(rn)
	var okb := _round("OK", 66, Color("4cc46a"), Color("ffffff"), 22)
	okb.position = Vector2(1130, 636)
	okb.pressed.connect(_on_ok)
	root.add_child(okb)
	var xb := _round("X", 66, Color("e86a5a"), Color("ffffff"), 22)
	xb.position = Vector2(1204, 636)
	xb.pressed.connect(_on_back)
	root.add_child(xb)


func _body_vslider(par: Control, key: String, title: String, pos: Vector2) -> void:
	var sl := VSlider.new()
	sl.min_value = -1.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = float(info.get(key, 0.0))
	sl.custom_minimum_size = Vector2(44, 124)
	sl.size = Vector2(44, 124)
	sl.position = pos + Vector2(12, 56)
	sl.focus_mode = Control.FOCUS_NONE
	sl.set_meta("key", key)
	sl.value_changed.connect(func(v: float) -> void:
		info[key] = v
		if sim != null and is_instance_valid(sim):
			sim.apply_look())
	par.add_child(sl)
	var l := Label.new()
	l.text = title
	var ico := _icon(str(BODY_ICON.get(key, "")))
	if ico != null:
		var tr := TextureRect.new()
		tr.texture = ico
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.position = pos + Vector2(10, 4)
		tr.size = Vector2(48, 48)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		par.add_child(tr)
	l.position = pos + Vector2(0, 182)
	l.custom_minimum_size = Vector2(68, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", Color.WHITE)
	par.add_child(l)


func _on_view_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		pivot.rotation.y += (ev as InputEventMouseMotion).relative.x * 0.012
	elif ev is InputEventScreenDrag:
		pivot.rotation.y += (ev as InputEventScreenDrag).relative.x * 0.012


func _cats() -> Array:
	var out: Array = []
	for ct in TABS[tab_i]["cats"]:
		if str(ct[0]) == "beard" and str(info["gender"]) != "m":
			continue
		out.append(ct)
	return out


func _build_wheel() -> void:
	for ch in tab_box.get_children():
		ch.queue_free()
	for ch in wheel.get_children():
		ch.queue_free()
	for i in TABS.size():
		var tb := _icon_btn(str(TAB_ICON.get(str(TABS[i]["id"]), "")), str(TABS[i]["ab"]), 62, i == tab_i)
		tb.position = Vector2(20.0 + float(i) * 70.0, 20)
		tb.pressed.connect(_set_tab.bind(i))
		tab_box.add_child(tb)
	panel_title.text = str(TABS[tab_i]["name"])
	var cs := _cats()
	var n := cs.size()
	var ctr := Vector2(560.0, 330.0)
	for i in n:
		var a := deg_to_rad(lerpf(-46.0, 46.0, float(i) / float(maxi(n - 1, 1))) if n > 1 else 0.0)
		var p := ctr + Vector2(cos(a), sin(a)) * 290.0
		var on: bool = str(cs[i][0]) == cat
		var b := _icon_btn(str(CAT_ICON.get(str(cs[i][0]), "")), str(cs[i][1]), 84, on)
		b.position = p - Vector2(42, 48)
		b.pressed.connect(_set_cat.bind(str(cs[i][0])))
		wheel.add_child(b)
		var cl := Label.new()
		cl.text = str(cs[i][1])
		cl.position = p + Vector2(-42, 38)
		cl.custom_minimum_size = Vector2(84, 0)
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cl.add_theme_font_size_override("font_size", 16)
		cl.add_theme_color_override("font_color", Color.WHITE)
		cl.add_theme_color_override("font_outline_color", Color("1d5f94"))
		cl.add_theme_constant_override("outline_size", 6)
		wheel.add_child(cl)


func _set_tab(i: int) -> void:
	tab_i = i
	cat = str((TABS[i]["cats"] as Array)[0][0])
	_fill()


func _set_cat(c: String) -> void:
	cat = c
	_fill()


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
	if pivot != null and drag_dir != 0.0:
		pivot.rotation.y += dt * 2.2 * drag_dir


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
	for ch in panel_body.get_children():
		ch.queue_free()
		panel_body.remove_child(ch)
	var ok := false
	for ct in _cats():
		if str(ct[0]) == cat:
			ok = true
	if not ok:
		cat = str(_cats()[0][0])
	_build_wheel()
	name_edit.text = str(info["name"])
	var g := str(info["gender"])
	match cat:
		"gender":
			_lbl("Стать")
			var r0 := _row()
			_chip(r0, "Чоловік", _set_gender.bind("m"), g == "m")
			_chip(r0, "Жінка", _set_gender.bind("f"), g == "f")
			var nl := _lbl("Ім'я вводиться внизу екрана.", Color("4a6a94"), 18)
			nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		"skin":
			_lbl("Тон шкіри")
			var r1 := _row()
			for i in Data.SKIN_TONES.size():
				_swatch(r1, Data.SKIN_TONES[i], _setv.bind("skin", i), int(info["skin"]) == i)
		"hair":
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
		"beard":
			_lbl("Борода")
			var r4 := _row()
			var bn := ["Немає", "Борідка", "Повна", "Вуса"]
			for i in 4:
				_chip(r4, bn[i], _setv.bind("beard", i), int(info["beard"]) == i)
		"eyes":
			_lbl("Колір очей")
			var rey := _row()
			for i in Data.EYE_COLORS.size():
				_swatch(rey, Data.EYE_COLORS[i], _setv.bind("eyes", i), int(info.get("eyes", 0)) == i)
		"shirt":
			_lbl("Сорочка")
			var r6 := _row()
			for i in Data.SHIRT_COLORS.size():
				_swatch(r6, Data.SHIRT_COLORS[i], _setv.bind("shirt", i), int(info["shirt"]) == i)
		"pants":
			_lbl("Штани")
			var r7 := _row()
			for i in Data.PANTS_COLORS.size():
				_swatch(r7, Data.PANTS_COLORS[i], _setv.bind("pants", i), int(info["pants"]) == i)
		"shoes":
			_lbl("Взуття")
			var rsh := _row()
			for i in Data.SHOE_COLORS.size():
				_swatch(rsh, Data.SHOE_COLORS[i], _setv.bind("shoes", i), int(info.get("shoes", 0)) == i)
		"head":
			_lbl("Головний убір")
			var r5 := _row()
			_chip(r5, "Немає", _setv.bind("head", 0), int(info["head"]) == 0)
			_chip(r5, "Кепка" if g == "m" else "Капелюх", _setv.bind("head", 1), int(info["head"]) == 1)
		"acc":
			_lbl("На голову")
			var rh := _row()
			for i in Data.HEAD_ACCS.size():
				_chip(rh, str(Data.HEAD_ACCS[i]), _setv.bind("acc_h", i), int(info.get("acc_h", 0)) == i)
			_lbl("На тіло")
			var rbd := _row()
			for i in Data.BODY_ACCS.size():
				_chip(rbd, str(Data.BODY_ACCS[i]), _setv.bind("acc_b", i), int(info.get("acc_b", 0)) == i)
		"traits":
			_lbl("Риси (оберіть 2)")
			var r8 := _row()
			var tr: Array = info["traits"]
			for k in Data.TRAITS:
				_chip(r8, str(Data.TRAITS[k]["name"]), _toggle_trait.bind(str(k)), tr.has(str(k)))
			var dl := _lbl("", Color("4a6a94"), 18)
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dl.custom_minimum_size = Vector2(320, 0)
			var parts: Array = []
			for k in tr:
				parts.append("%s: %s" % [str(Data.TRAITS[str(k)]["name"]), str(Data.TRAITS[str(k)]["desc"])])
			dl.text = "\n".join(PackedStringArray(parts))
		"asp":
			_lbl("Життєва мрія")
			var r9 := _row()
			for k in Data.ASPIRATIONS:
				_chip(r9, str(Data.ASPIRATIONS[k]["name"]), _setv.bind("asp", str(k)), str(info["asp"]) == str(k))
			var ad := _lbl("Мета: " + str(Data.ASPIRATIONS[str(info["asp"])]["desc"]), Color("4a6a94"), 19)
			ad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ad.custom_minimum_size = Vector2(320, 0)


func _random_body() -> void:
	for bd in Data.BODY_SLIDERS:
		info[str(bd[0])] = snappedf(rng.randf_range(-0.7, 0.7), 0.05)
	for sl in find_children("*", "VSlider", true, false):
		(sl as VSlider).set_value_no_signal(float(info.get(str((sl as VSlider).get_meta("key")), 0.0)))
	if sim != null and is_instance_valid(sim):
		sim.apply_look()


func _reset_body() -> void:
	for bd in Data.BODY_SLIDERS:
		info[str(bd[0])] = 0.0
	for sl in find_children("*", "VSlider", true, false):
		(sl as VSlider).set_value_no_signal(0.0)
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
