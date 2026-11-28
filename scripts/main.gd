extends Node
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


func _sb(fill: Color, border := Color(1, 1, 1, 0.2), bw := 2, radius := 18) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(10)
	return s


func _clear() -> void:
	if cur != null:
		cur.queue_free()
		cur = null
	if game != null:
		game.queue_free()
		game = null
	if layer != null:
		layer.queue_free()
		layer = null


func _show_menu() -> void:
	_clear()
	layer = CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_TOP_LEFT)
	layer.add_child(root)
	root.size = get_viewport().get_visible_rect().size
	cur = null
	var vs := root.size
	var side_w := 300.0
	var bg := ColorRect.new()
	bg.color = Color("dff6ff")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	# ---- ліва частина: вкладки й «новини»
	var left := VBoxContainer.new()
	left.position = Vector2(14, 8)
	left.size = Vector2(vs.x - side_w - 28.0, vs.y - 16.0)
	left.add_theme_constant_override("separation", 10)
	root.add_child(left)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 22)
	left.add_child(tabs)
	for tb in ["МІЙ ДІМ", "НАБОРИ", "ДОПОВНЕННЯ"]:
		var tl := Label.new()
		tl.text = tb
		tl.add_theme_font_size_override("font_size", 22)
		tl.add_theme_color_override("font_color", Color("1f6fd0") if tb == "МІЙ ДІМ" else Color("5d8fc8"))
		tabs.add_child(tl)
	var r1 := HBoxContainer.new()
	r1.add_theme_constant_override("separation", 12)
	r1.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(r1)
	_news(r1, "house", Color("19c3f0"), "Тихе місто", "10 ділянок вздовж вулиці: будинки, парк, магазин, спортзал, кафе", false)
	_news(r1, "hammer", Color("2aa8ff"), "Будуй як у Sims", "Стіни, підлога, дах, двері, вікна, меблі. Тягни камеру двома пальцями", false)
	_news(left, "people", Color("41cdf5"), "Живі люди", "Спілкування, дружба, романтика, кар'єра, навички й мрії. Запрошуй гостей та влаштовуй вечірки", true)
	var more := Label.new()
	more.text = "Що ще цікавого"
	more.add_theme_font_size_override("font_size", 20)
	more.add_theme_color_override("font_color", Color("27415f"))
	left.add_child(more)
	var tips := HBoxContainer.new()
	tips.add_theme_constant_override("separation", 12)
	left.add_child(tips)
	for tp in [["bag", "Купуй меблі в магазині", "ff5fa2"], ["pin", "Гуляй по карті міста", "3d9bff"], ["briefcase", "Обери кар'єру", "ff9f43"]]:
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", _sb(Color.WHITE, Color("bfe3f5"), 2, 12))
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tips.add_child(pc)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		pc.add_child(hb)
		hb.add_child(Icon.make(str(tp[0]), 40.0, Color(str(tp[2]))))
		var tl2 := Label.new()
		tl2.text = str(tp[1])
		tl2.add_theme_font_size_override("font_size", 18)
		tl2.add_theme_color_override("font_color", Color("27415f"))
		tl2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(tl2)
	# ---- права панель
	var side := ColorRect.new()
	side.color = Color("2fb4ff")
	side.position = Vector2(vs.x - side_w, 0)
	side.size = Vector2(side_w, vs.y)
	root.add_child(side)
	var sv := VBoxContainer.new()
	sv.position = Vector2(vs.x - side_w + 24.0, 12.0)
	sv.size = Vector2(side_w - 48.0, vs.y - 24.0)
	sv.add_theme_constant_override("separation", 12)
	root.add_child(sv)
	var logo := HBoxContainer.new()
	logo.alignment = BoxContainer.ALIGNMENT_CENTER
	logo.add_theme_constant_override("separation", 6)
	sv.add_child(logo)
	logo.add_child(Icon.make("plumbob", 44.0, Color(0, 0, 0, 0), Color.WHITE, false))
	var lt := Label.new()
	lt.text = "Тихе життя"
	lt.add_theme_font_size_override("font_size", 34)
	lt.add_theme_color_override("font_color", Color.WHITE)
	lt.add_theme_color_override("font_outline_color", Color("1f6fd0"))
	lt.add_theme_constant_override("outline_size", 8)
	logo.add_child(lt)
	var pcen := CenterContainer.new()
	sv.add_child(pcen)
	var play := Button.new()
	play.custom_minimum_size = Vector2(132, 132)
	play.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "disabled"]:
		var ps := _sb(Color.WHITE if st != "pressed" else Color("e0f2ff"), Color("bfe3f5"), 4, 66)
		ps.shadow_color = Color(0, 0, 0, 0.3)
		ps.shadow_size = 8
		ps.shadow_offset = Vector2(0, 4)
		play.add_theme_stylebox_override(st, ps)
	play.pressed.connect(_continue if Game.has_save() else _new.bind("town"))
	pcen.add_child(play)
	var pic := Icon.make("play", 80.0, Color(0, 0, 0, 0), Color("2a8ff0"), false)
	pic.position = Vector2(26, 26)
	pic.size = Vector2(80, 80)
	play.add_child(pic)
	var pill_box := VBoxContainer.new()
	pill_box.add_theme_constant_override("separation", 10)
	sv.add_child(pill_box)
	_pill(pill_box, "Нова гра", _new.bind("town"), true)
	var cont := _pill(pill_box, "Продовжити гру", _continue, Game.has_save())
	cont.disabled = not Game.has_save()
	var spc := Control.new()
	spc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sv.add_child(spc)
	var ob := HBoxContainer.new()
	ob.alignment = BoxContainer.ALIGNMENT_CENTER
	ob.add_theme_constant_override("separation", 26)
	sv.add_child(ob)
	_round_btn(ob, "star", "Про гру", _about, Color("ffb84a"))
	_round_btn(ob, "dots", "Опції", _menu_settings, Color("9b6bff"))
	var ver := Label.new()
	ver.text = "Тихе життя · тестова версія"
	ver.add_theme_font_size_override("font_size", 13)
	ver.add_theme_color_override("font_color", Color("dff3ff"))
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sv.add_child(ver)
	cur = root


func _news(parent: Node, kind: String, col: Color, title: String, text: String, wide: bool) -> void:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _sb(col, col.darkened(0.15), 2, 10))
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if wide:
		pc.custom_minimum_size = Vector2(0, 110)
	parent.add_child(pc)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	pc.add_child(hb)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tv.add_theme_constant_override("separation", 6)
	hb.add_child(tv)
	var tl := Label.new()
	tl.text = title
	tl.add_theme_font_size_override("font_size", 26)
	tl.add_theme_color_override("font_color", Color.WHITE)
	tl.add_theme_color_override("font_outline_color", col.darkened(0.4))
	tl.add_theme_constant_override("outline_size", 5)
	tv.add_child(tl)
	var dl := Label.new()
	dl.text = text
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.custom_minimum_size = Vector2(190, 0)
	dl.add_theme_font_size_override("font_size", 17)
	dl.add_theme_color_override("font_color", Color.WHITE)
	tv.add_child(dl)
	var big := Icon.make(kind, 96.0 if not wide else 80.0, Color(1, 1, 1, 0.22), Color.WHITE, true)
	big.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(big)


func _pill(parent: Node, text: String, cb: Callable, on: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 46)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(cb)
	for cn in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(cn, Color("1f6fd0"))
	b.add_theme_color_override("font_disabled_color", Color("8fb3d6"))
	for st in ["normal", "hover", "pressed", "disabled"]:
		var f := Color.WHITE
		if st == "pressed":
			f = Color("c8e8ff")
		elif st == "disabled":
			f = Color("d4e6f3")
		var ps := _sb(f, Color("bfe3f5"), 2, 23)
		ps.shadow_color = Color(0, 0, 0, 0.25)
		ps.shadow_size = 4
		ps.shadow_offset = Vector2(0, 2)
		b.add_theme_stylebox_override(st, ps)
	parent.add_child(b)
	return b


func _round_btn(parent: Node, kind: String, text: String, cb: Callable, col: Color) -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	parent.add_child(v)
	var b := Button.new()
	b.custom_minimum_size = Vector2(54, 54)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, _sb(col if st != "pressed" else col.lightened(0.25), Color.WHITE, 3, 16))
	v.add_child(b)
	var ic := Icon.make(kind, 34.0, Color(0, 0, 0, 0), Color.WHITE, false)
	ic.position = Vector2(10, 10)
	ic.size = Vector2(34, 34)
	b.add_child(ic)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)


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
	b.custom_minimum_size = Vector2(620, 70)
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
	_slider(v, "Гучність", 0.0, 1.0, settings.volume, "volume")
	_slider(v, "Масштаб 3D", 0.5, 1.0, settings.render_scale, "render_scale")
	var cb := CheckButton.new()
	cb.text = "Автономія персонажів"
	cb.button_pressed = settings.autonomy
	cb.toggled.connect(_set_auto)
	v.add_child(cb)
	_mbtn(v, "Закрити", _close_settings.bind(pc))


func _slider(parent: Node, text: String, mn: float, mx: float, cur_v: float, key: String) -> void:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 12)
	parent.add_child(r)
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(240, 0)
	r.add_child(l)
	var s := HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = 0.05
	s.value = cur_v
	s.custom_minimum_size = Vector2(320, 40)
	s.value_changed.connect(_set_val.bind(key))
	r.add_child(s)


func _set_val(v: float, key: String) -> void:
	settings.set(key, v)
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
