extends Node
## Головне меню та перемикання між меню, створенням персонажа й грою.

const Data = preload("res://scripts/data.gd")
const Game = preload("res://scripts/game.gd")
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
	var bg := ColorRect.new()
	bg.color = Color("2f7fe0")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(c)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	c.add_child(v)
	var t := Label.new()
	t.text = "Тихе життя"
	t.add_theme_font_size_override("font_size", 72)
	t.add_theme_color_override("font_color", Color("ffd25a"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var sub := Label.new()
	sub.text = "Симулятор життя: створюй, будуй, живи"
	sub.add_theme_font_size_override("font_size", 24)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	_mbtn(v, "Нова гра", _new.bind("town"))
	var cont := _mbtn(v, "Продовжити", _continue)
	cont.disabled = not Game.has_save()
	_mbtn(v, "Налаштування", _menu_settings)
	cur = root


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
