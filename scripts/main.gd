extends Node

const Loading = preload("res://scripts/loading.gd")
const Updater = preload("res://scripts/updater.gd")
## Головне меню та перемикання між меню, створенням персонажа й грою.

const Data = preload("res://scripts/data.gd")
const Game = preload("res://scripts/game.gd")
const Icon = preload("res://scripts/icon.gd")
const Cas = preload("res://scripts/cas.gd")
const Town = preload("res://scripts/town.gd")
const SettingsScript = preload("res://scripts/settings.gd")
const SfxScript = preload("res://scripts/sfx.gd")

var settings: Node
var sfx: Node
var layer: CanvasLayer
var cur: Node
var game: Node3D
var pending_type := "house"
var adding_sim := false


func _ready() -> void:
	settings = SettingsScript.new()
	add_child(settings)
	settings.load_settings()
	sfx = SfxScript.new()
	add_child(sfx)
	settings.apply(get_viewport())
	if OS.get_cmdline_user_args().has("--smoke"):
		pending_type = "house"
		_start_game(true, {"name": "Тест", "gender": "f", "skin": 1, "hair": 2, "style": 1, "beard": 0, "head": 0, "shirt": 1, "pants": 1, "traits": ["active", "neat"], "asp": "chef"})
		return
	_show_menu()
	get_viewport().size_changed.connect(_on_vp)
	Updater.new().check(self)
	get_tree().create_timer(6.0).timeout.connect(func() -> void: DirAccess.remove_absolute("user://booting"))


func _on_vp() -> void:
	if menu_on and game == null and cur != null and not menu_busy:
		menu_busy = true
		_show_menu()
		menu_busy = false


func _sb(fill: Color, border := Color(1, 1, 1, 0.2), bw := 2, radius := 18) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(10)
	return s


func _clear() -> void:
	menu_on = false
	if cur != null:
		cur.queue_free()
		cur = null
	if game != null:
		game.queue_free()
		game = null
	if layer != null:
		layer.queue_free()
		layer = null


func _circle(parent: Node, c: Vector2, r: float, col: Color) -> void:
	var p := Polygon2D.new()
	var pts := PackedVector2Array()
	for k in 36:
		var an := float(k) * TAU / 36.0
		pts.append(c + Vector2(cos(an), sin(an)) * r)
	p.polygon = pts
	p.color = col
	parent.add_child(p)


func _hill(parent: Node, vs: Vector2, base_y: float, amp: float, ph: float, col: Color) -> void:
	var p := Polygon2D.new()
	var pts := PackedVector2Array()
	var n := 40
	for k in n + 1:
		var x := vs.x * float(k) / float(n)
		pts.append(Vector2(x, base_y + sin(x * 0.006 + ph) * amp))
	pts.append(Vector2(vs.x, vs.y))
	pts.append(Vector2(0, vs.y))
	p.polygon = pts
	p.color = col
	parent.add_child(p)


func _tiny_house(parent: Node, pos: Vector2, sc: float, wall: Color, roof: Color) -> void:
	var body := ColorRect.new()
	body.color = wall
	body.position = pos + Vector2(-26, -34) * sc
	body.size = Vector2(52, 34) * sc
	parent.add_child(body)
	var rp := Polygon2D.new()
	rp.polygon = PackedVector2Array([pos + Vector2(-34, -34) * sc, pos + Vector2(0, -64) * sc, pos + Vector2(34, -34) * sc])
	rp.color = roof
	parent.add_child(rp)
	var door := ColorRect.new()
	door.color = Color("8a5a36")
	door.position = pos + Vector2(-5, -20) * sc
	door.size = Vector2(10, 20) * sc
	parent.add_child(door)
	var win := ColorRect.new()
	win.color = Color("bfe9ff")
	win.position = pos + Vector2(10, -28) * sc
	win.size = Vector2(11, 11) * sc
	parent.add_child(win)


var menu_on := false
var menu_busy := false


func _show_menu() -> void:
	_clear()
	layer = CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.size = get_viewport().get_visible_rect().size
	cur = null
	var vs := root.size
	# небо
	var sky := ColorRect.new()
	sky.color = Color("7fd0ff")
	sky.size = vs
	root.add_child(sky)
	var haze := ColorRect.new()
	haze.color = Color("e4f8ff")
	haze.position = Vector2(0, vs.y * 0.45)
	haze.size = Vector2(vs.x, vs.y * 0.55)
	root.add_child(haze)
	var scene := Control.new()
	scene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(scene)
	_circle(scene, Vector2(vs.x * 0.82, vs.y * 0.2), 52.0, Color("ffe27a"))
	_circle(scene, Vector2(vs.x * 0.82, vs.y * 0.2), 38.0, Color("fff2b0"))
	for cl in [[0.12, 0.16, 1.0], [0.4, 0.1, 0.8], [0.66, 0.26, 0.9]]:
		var cc := Vector2(vs.x * float(cl[0]), vs.y * float(cl[1]))
		var s2 := float(cl[2])
		_circle(scene, cc, 26.0 * s2, Color(1, 1, 1, 0.92))
		_circle(scene, cc + Vector2(30, 6) * s2, 21.0 * s2, Color(1, 1, 1, 0.92))
		_circle(scene, cc + Vector2(-30, 8) * s2, 19.0 * s2, Color(1, 1, 1, 0.92))
	_hill(scene, vs, vs.y * 0.66, 18.0, 0.5, Color("8fd66a"))
	_tiny_house(scene, Vector2(vs.x * 0.12, vs.y * 0.7), 1.2, Color("fff1c9"), Color("e8643a"))
	_tiny_house(scene, Vector2(vs.x * 0.88, vs.y * 0.72), 1.4, Color("d9ecff"), Color("5a7ad8"))
	_hill(scene, vs, vs.y * 0.8, 14.0, 2.0, Color("5fbf4a"))
	_tiny_house(scene, Vector2(vs.x * 0.26, vs.y * 0.88), 1.0, Color("ffe0e8"), Color("9b6bff"))
	_tiny_house(scene, Vector2(vs.x * 0.76, vs.y * 0.9), 1.1, Color("fff1c9"), Color("2fbf71"))
	# заголовок і кнопки по центру
	var c := CenterContainer.new()
	root.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	c.add_child(v)
	var mark := CenterContainer.new()
	v.add_child(mark)
	mark.add_child(Icon.make("house", 64.0, Color("ff9f43"), Color.WHITE, true))
	var t := Label.new()
	t.text = "Тихе життя"
	t.add_theme_font_size_override("font_size", 64)
	t.add_theme_color_override("font_color", Color.WHITE)
	t.add_theme_color_override("font_outline_color", Color("1f6fd0"))
	t.add_theme_constant_override("outline_size", 14)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var sub := Label.new()
	sub.text = "Затишний симулятор життя"
	sub.add_theme_font_size_override("font_size", 22)
	sub.add_theme_color_override("font_color", Color("1f4a7a"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 6)
	v.add_child(gap)
	if Game.has_save():
		_mbtn(v, "Грати", _continue)
		_mbtn(v, "Нова гра", _new.bind("town"))
	else:
		_mbtn(v, "Грати", _new.bind("town"))
	_mbtn(v, "Налаштування", _menu_settings)
	_mbtn(v, "Про гру", _about)
	cur = root
	menu_on = true


func _about() -> void:
	var root: Control = cur
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _sb(Color("f7faff"), Color("4fb3ff"), 4, 24))
	var sth := Theme.new()
	sth.set_color("font_color", "Label", Color("27415f"))
	pc.theme = sth
	pc.set_anchors_preset(Control.PRESET_CENTER)
	pc.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pc.grow_vertical = Control.GROW_DIRECTION_BOTH
	root.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pc.add_child(v)
	var l := Label.new()
	l.text = "Тихе життя"
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", Color("ee6c12"))
	v.add_child(l)
	var d := Label.new()
	d.text = "Симулятор життя: створюй персонажів, будуй будинки, гуляй містом, дружи й роби кар'єру."
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(460, 0)
	v.add_child(d)
	_mbtn(v, "Закрити", _close_settings.bind(pc))


var mbtn_n := 0


func _mbtn(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(420, 60)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 26)
	b.pressed.connect(cb)
	var pal := ["3d9bff", "35c759", "ff9f43", "ff5fa2", "9b6bff"]
	mbtn_n += 1
	var base := Color(str(pal[mbtn_n % pal.size()]))
	for cn in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		b.add_theme_color_override(cn, Color.WHITE)
	for st in ["normal", "hover", "pressed", "disabled"]:
		var f := base
		if st == "hover":
			f = f.lightened(0.1)
		elif st == "pressed":
			f = f.lightened(0.25)
		elif st == "disabled":
			f = f.darkened(0.5)
		b.add_theme_stylebox_override(st, _sb(f, base.darkened(0.3), 3, 18))
	parent.add_child(b)
	return b


func _menu_settings() -> void:
	var root: Control = cur
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _sb(Color("f7faff"), Color("4fb3ff"), 4, 24))
	var sth := Theme.new()
	sth.set_color("font_color", "Label", Color("27415f"))
	for cn in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		sth.set_color(cn, "CheckButton", Color("27415f"))
	pc.theme = sth
	pc.set_anchors_preset(Control.PRESET_CENTER)
	pc.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pc.grow_vertical = Control.GROW_DIRECTION_BOTH
	root.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	pc.add_child(v)
	var l := Label.new()
	l.text = "Налаштування"
	l.add_theme_color_override("font_color", Color("ee6c12"))
	l.add_theme_font_size_override("font_size", 30)
	v.add_child(l)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(760, 400)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var vv := VBoxContainer.new()
	vv.add_theme_constant_override("separation", 10)
	vv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(vv)
	_cycle(vv, "Пресет графіки", ["Низьке", "Середнє", "Високе"], "quality")
	_slider(vv, "Гучність", 0.0, 1.0, settings.volume, "volume")
	_slider(vv, "Масштаб 3D", 0.5, 1.0, settings.render_scale, "render_scale")
	_slider(vv, "Дальність огляду", 40.0, 200.0, settings.draw_dist, "draw_dist", 10.0)
	_cycle(vv, "Тіні", ["Вимк", "Низькі", "Високі"], "shadows")
	_cycle(vv, "MSAA", ["Вимк", "2x", "4x"], "msaa")
	_slider(vv, "Швидкість повороту камери", 0.5, 2.0, settings.rot_speed, "rot_speed")
	_slider(vv, "Швидкість часу", 0.5, 3.0, settings.time_speed, "time_speed", 0.25)
	_slider(vv, "Швидкість потреб", 0.25, 2.0, settings.need_rate, "need_rate", 0.25)
	_check(vv, "Автономія персонажів", settings.autonomy, "autonomy")
	_check(vv, "Бульбашки бажань", settings.show_bubbles, "show_bubbles")
	_check(vv, "Дощ у погоді", settings.rain_on, "rain_on")
	_check(vv, "Показувати FPS", settings.show_fps, "show_fps")
	_check(vv, "Згладжування FXAA", settings.fxaa, "fxaa")
	_mbtn(v, "Закрити", _close_settings.bind(pc))


func _slider(parent: Node, text: String, mn: float, mx: float, cur_v: float, key: String, step := 0.05) -> void:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 12)
	parent.add_child(r)
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(300, 0)
	r.add_child(l)
	var s := HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = step
	s.value = cur_v
	s.custom_minimum_size = Vector2(320, 40)
	r.add_child(s)
	var vl := Label.new()
	vl.text = ("%d" % int(cur_v)) if mx >= 20.0 else ("%.2f" % cur_v)
	r.add_child(vl)
	s.value_changed.connect(_set_val.bind(key, vl))


func _set_val(v: float, key: String, vl: Label = null) -> void:
	settings.set(key, v)
	if vl != null:
		vl.text = ("%d" % int(v)) if v >= 20.0 else ("%.2f" % v)
	settings.save_settings()
	settings.apply(get_viewport())


func _check(parent: Node, text: String, cur_v: bool, key: String) -> void:
	var cb := CheckButton.new()
	cb.text = text
	cb.button_pressed = cur_v
	cb.toggled.connect(_set_flag.bind(key))
	parent.add_child(cb)


func _set_flag(v: bool, key: String) -> void:
	settings.set(key, v)
	settings.save_settings()
	settings.apply(get_viewport())


func _cycle(parent: Node, text: String, names: Array, key: String) -> void:
	var b := _mbtn(parent, "%s: %s" % [text, str(names[int(settings.get(key)) % names.size()])], _noop)
	b.pressed.connect(_do_cycle.bind(b, text, names, key))


func _noop() -> void:
	pass


func _do_cycle(b: Button, text: String, names: Array, key: String) -> void:
	var nv := (int(settings.get(key)) + 1) % names.size()
	if key == "quality":
		settings.apply_preset(nv)
	else:
		settings.set(key, nv)
	b.text = "%s: %s" % [text, str(names[nv])]
	settings.save_settings()
	settings.apply(get_viewport())


func _set_auto(v: bool) -> void:
	settings.autonomy = v
	settings.save_settings()


func _close_settings(pc: Node) -> void:
	pc.queue_free()


func _new(type: String) -> void:
	pending_type = type
	adding_sim = false
	_show_cas()


func _show_cas() -> void:
	_clear()
	layer = CanvasLayer.new()
	add_child(layer)
	var cas := Cas.new()
	layer.add_child(cas)
	cas.done.connect(_cas_done)
	cas.back.connect(_cas_back)
	cur = cas


func _cas_back() -> void:
	if adding_sim and game != null:
		return
	_show_menu()


func _cas_done(info: Dictionary) -> void:
	if adding_sim:
		var g := game
		_close_cas_overlay()
		g.add_sim_from_cas(info)
		return
	_start_game(true, info)


func _close_cas_overlay() -> void:
	if cur != null:
		cur.get_parent().queue_free()
		cur = null
	adding_sim = false


func _continue() -> void:
	_start_game(false, {})


func _start_game(new_game: bool, info: Dictionary) -> void:
	if OS.get_cmdline_user_args().has("--smoke"):
		_start_game_now(new_game, info)
		return
	_clear()
	await Loading.run(self, "Завантаження гри…", func() -> void: _start_game_now(new_game, info))


func _start_game_now(new_game: bool, info: Dictionary) -> void:
	_clear()
	game = Game.new()
	add_child(game)
	game.exit_to_menu.connect(_show_menu)
	game.new_sim_requested.connect(_on_new_sim)
	game.start(new_game, pending_type, info, sfx, settings)
	if OS.get_cmdline_user_args().has("--smoke"):
		var sm := Node.new()
		sm.set_script(preload("res://scripts/smoke.gd"))
		add_child(sm)
		sm.run(game)


func _on_new_sim() -> void:
	adding_sim = true
	var l := CanvasLayer.new()
	l.layer = 50
	add_child(l)
	var cas := Cas.new()
	l.add_child(cas)
	cas.done.connect(_cas_done)
	cas.back.connect(_cas_overlay_back)
	cur = cas


func _cas_overlay_back() -> void:
	_close_cas_overlay()
