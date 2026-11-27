extends Control
## Інтерфейс: панелі, меню, магазин-планшет, тости.

const Catalog = preload("res://scripts/catalog.gd")
const Data = preload("res://scripts/data.gd")
const Furn = preload("res://scripts/furn.gd")
const World = preload("res://scripts/world.gd")

var game: Node
var needs_bars: Dictionary = {}
var mood_label: Label
var wish_labels: Array = []
var time_label: Label
var money_label: Label
var speed_btns: Array = []
var port_box: HBoxContainer
var port_sig := ""
var status_label: Label
var build_bar: VBoxContainer
var build_panel: Control
var tools_row: HBoxContainer
var opts_row: HFlowContainer
var place_bar: HBoxContainer
var place_price: Label
var buy_bar: HBoxContainer
var mode_btns: Dictionary = {}
var walls_btn: Button
var level_btn: Button
var roof_btn: Button
var toast_box: VBoxContainer
var popup: PanelContainer
var popup_body: VBoxContainer
var modal: Control
var modal_footer: HBoxContainer
var fps_label: Label
var shop_cat := "Усі"
var shop_tab := 0
var social_cat := 0
var social_target: Node3D
var cost_label: Label
var cancel_btn: Button

const UI := 0.8
const TOOLS := [["hand", "Камера"], ["room", "Кімната"], ["wall", "Стіна"], ["floor", "Підлога"], ["door", "Двері"], ["window", "Вікно"], ["arch", "Арка"], ["paint", "Фарба"], ["erase", "Стерти"]]


# ============================================================ ХЕЛПЕРИ

func _sb(fill: Color, border := Color(0, 0, 0, 0), bw := 0, radius := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(10)
	return s


func _label(parent: Node, text: String, size := 22) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", maxi(int(float(size) * UI), 12))
	parent.add_child(l)
	return l


func _style_btn(b: Button, fill: Color, border: Color, bw: int, radius: int) -> void:
	b.add_theme_stylebox_override("normal", _sb(fill, border, bw, radius))
	b.add_theme_stylebox_override("hover", _sb(fill.lightened(0.1), border, bw, radius))
	b.add_theme_stylebox_override("pressed", _sb(fill.lightened(0.25), Color.WHITE, bw, radius))
	b.add_theme_stylebox_override("disabled", _sb(fill.darkened(0.45), border, bw, radius))


func _btn(parent: Node, text: String, cb: Callable, w := 0.0, h := 54.0, fs := 22) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w * UI, h * UI)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", maxi(int(float(fs) * UI), 12))
	b.pressed.connect(cb)
	_style_btn(b, Color("2f4a6a"), Color(1, 1, 1, 0.18), 2, 14)
	parent.add_child(b)
	return b


func _chip(parent: Node, text: String, cb: Callable, on: bool) -> Button:
	var b := _btn(parent, text, cb, 0.0, 44.0, 19)
	_style_btn(b, Color("ff9f43") if on else Color("303851"), Color("0c0f18"), 2, 20)
	var fc := Color("1b1b1b") if on else Color.WHITE
	b.add_theme_color_override("font_color", fc)
	b.add_theme_color_override("font_hover_color", fc)
	b.add_theme_color_override("font_pressed_color", fc)
	return b


func _swatch(parent: Node, c: Color, cb: Callable, on: bool, sz := 46.0) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(sz, sz)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	_style_btn(b, c, Color("ffffff") if on else Color(0, 0, 0, 0.5), 4 if on else 2, 10)
	parent.add_child(b)
	return b


func _panel(parent: Node, alpha := 0.78) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _sb(Color(0.12, 0.14, 0.18, alpha), Color(1, 1, 1, 0.12), 1, 18))
	parent.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pc.add_child(v)
	return v


func _s() -> Node:
	return game.cur_sim()


# ============================================================ ПОБУДОВА

func _fit() -> void:
	position = Vector2.ZERO
	size = get_viewport_rect().size


func build_ui() -> void:
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	_fit()
	get_viewport().size_changed.connect(_fit)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var th := Theme.new()
	th.default_font_size = 18
	th.set_color("font_color", "Button", Color("eef2f7"))
	th.set_color("font_disabled_color", "Button", Color(1, 1, 1, 0.45))
	theme = th
	# ---- верхній шар: ліва колонка + права група
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_FULL_RECT)
	top.offset_left = 12
	top.offset_top = 8
	top.offset_right = -12
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	var col := VBoxContainer.new()
	col.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	col.add_theme_constant_override("separation", 8)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(col)
	# портрети й потреби
	port_box = HBoxContainer.new()
	port_box.add_theme_constant_override("separation", 8)
	col.add_child(port_box)
	var np := _panel(col)
	mood_label = _label(np, "", 20)
	for n in Data.NEEDS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		np.add_child(row)
		var l := _label(row, str(Data.NEED_NAMES[n]), 16)
		l.custom_minimum_size = Vector2(104, 0)
		var pb := ProgressBar.new()
		pb.custom_minimum_size = Vector2(130, 16)
		pb.show_percentage = false
		pb.min_value = 0
		pb.max_value = 100
		pb.add_theme_stylebox_override("background", _sb(Color(0, 0, 0, 0.5), Color(0, 0, 0, 0), 0, 6))
		pb.add_theme_stylebox_override("fill", _sb(Color(str(Data.NEED_COLORS[n])), Color(0, 0, 0, 0), 0, 6))
		row.add_child(pb)
		needs_bars[n] = pb
	for wi in 2:
		var wl := _label(np, "", 16)
		wl.add_theme_color_override("font_color", Color("ffd27a"))
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		wl.custom_minimum_size = Vector2(250, 0)
		wish_labels.append(wl)
	var spc := Control.new()
	spc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spc)
	var rcol := VBoxContainer.new()
	rcol.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	rcol.add_theme_constant_override("separation", 6)
	rcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(rcol)
	var col_save := col
	col = rcol
	# час, гроші, швидкість
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", _sb(Color(0.12, 0.14, 0.18, 0.85), Color(1, 1, 1, 0.15), 1, 30))
	col.add_child(pill)
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 12)
	pill.add_child(ph)
	time_label = _label(ph, "", 24)
	money_label = _label(ph, "", 24)
	money_label.add_theme_color_override("font_color", Color("9be39b"))
	var sp := ["||", ">", ">>", ">>>"]
	for i in 4:
		var sb := _btn(ph, sp[i], _on_speed.bind(i), 50.0, 44.0, 20)
		speed_btns.append(sb)
	col = col_save
	var tr := HBoxContainer.new()
	tr.alignment = BoxContainer.ALIGNMENT_END
	tr.add_theme_constant_override("separation", 6)
	rcol.add_child(tr)
	level_btn = _btn(tr, "Поверх 1", _on_level, 0.0, 54.0, 18)
	roof_btn = _btn(tr, "Дах: двосхилий", _on_roof, 0.0, 54.0, 18)
	walls_btn = _btn(tr, "Стіни: повні", _on_walls, 0.0, 54.0, 18)
	_btn(tr, "Місто", _open_town, 110.0, 54.0, 22)
	_btn(tr, "Меню", _open_menu, 110.0, 54.0, 22)
	# ---- нижній шар
	var bc := VBoxContainer.new()
	bc.set_anchors_preset(Control.PRESET_FULL_RECT)
	bc.offset_bottom = -10
	bc.offset_left = 12
	bc.offset_right = -12
	bc.alignment = BoxContainer.ALIGNMENT_END
	bc.add_theme_constant_override("separation", 6)
	bc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bc)
	var sc := CenterContainer.new()
	sc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bc.add_child(sc)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 10)
	sc.add_child(srow)
	status_label = _label(srow, "", 22)
	status_label.add_theme_color_override("font_outline_color", Color.BLACK)
	status_label.add_theme_constant_override("outline_size", 8)
	cancel_btn = _btn(srow, "Скасувати", _on_cancel, 150.0, 44.0, 19)
	var bcc := CenterContainer.new()
	bcc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bc.add_child(bcc)
	var bpan := PanelContainer.new()
	bpan.add_theme_stylebox_override("panel", _sb(Color(0.1, 0.12, 0.16, 0.9), Color(1, 1, 1, 0.15), 1, 16))
	bcc.add_child(bpan)
	build_panel = bpan
	build_bar = VBoxContainer.new()
	build_bar.add_theme_constant_override("separation", 4)
	bpan.add_child(build_bar)
	opts_row = HFlowContainer.new()
	opts_row.add_theme_constant_override("h_separation", 8)
	build_bar.add_child(opts_row)
	cost_label = _label(build_bar, "", 18)
	cost_label.add_theme_color_override("font_outline_color", Color.BLACK)
	cost_label.add_theme_constant_override("outline_size", 6)
	cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tools_row = HBoxContainer.new()
	tools_row.add_theme_constant_override("separation", 6)
	build_bar.add_child(tools_row)
	build_panel.visible = false
	var buyc := CenterContainer.new()
	buyc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bc.add_child(buyc)
	buy_bar = HBoxContainer.new()
	buy_bar.add_theme_constant_override("separation", 10)
	buyc.add_child(buy_bar)
	_btn(buy_bar, "Каталог меблів", open_shop, 260.0, 60.0, 24)
	_label(buy_bar, "Торкніться меблів, щоб змінити", 18)
	buy_bar.visible = false
	var pc2 := CenterContainer.new()
	pc2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bc.add_child(pc2)
	place_bar = HBoxContainer.new()
	place_bar.add_theme_constant_override("separation", 12)
	pc2.add_child(place_bar)
	_btn(place_bar, "Повернути", _on_rotate, 170.0, 64.0, 24)
	var ok := _btn(place_bar, "Поставити", _on_place_ok, 200.0, 64.0, 24)
	_style_btn(ok, Color("2f8f4a"), Color(1, 1, 1, 0.3), 2, 14)
	place_price = _label(place_bar, "", 24)
	place_price.add_theme_color_override("font_outline_color", Color.BLACK)
	place_price.add_theme_constant_override("outline_size", 8)
	_btn(place_bar, "Готово", _on_place_cancel, 150.0, 64.0, 24)
	place_bar.visible = false
	var bl := HBoxContainer.new()
	bl.add_theme_constant_override("separation", 8)
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bc.add_child(bl)
	_btn(bl, "Особа", show_sim_info, 120.0, 56.0, 22)
	_btn(bl, "Робота", show_career, 120.0, 56.0, 22)
	_btn(bl, "Сусіди", show_neighbors, 120.0, 56.0, 22)
	var bsp := Control.new()
	bsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bsp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bl.add_child(bsp)
	for m in [["live", "Жити"], ["build", "Будувати"], ["buy", "Купити"]]:
		var mb := _btn(bl, str(m[1]), _on_mode.bind(str(m[0])), 130.0, 56.0, 22)
		mode_btns[m[0]] = mb
	# тости
	toast_box = VBoxContainer.new()
	toast_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	toast_box.offset_top = 150
	toast_box.add_theme_constant_override("separation", 6)
	toast_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toast_box)
	# спливаюче меню
	popup = PanelContainer.new()
	popup.add_theme_stylebox_override("panel", _sb(Color(0.12, 0.14, 0.18, 0.94), Color(1, 1, 1, 0.2), 2, 18))
	popup.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	popup.visible = false
	var pl := VBoxContainer.new()
	pl.set_anchors_preset(Control.PRESET_FULL_RECT)
	pl.offset_bottom = -80
	pl.alignment = BoxContainer.ALIGNMENT_END
	pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pl)
	pl.add_child(popup)
	var pm := MarginContainer.new()
	pm.add_theme_constant_override("margin_left", 8)
	pm.add_theme_constant_override("margin_right", 8)
	pm.add_theme_constant_override("margin_top", 6)
	pm.add_theme_constant_override("margin_bottom", 6)
	popup.add_child(pm)
	popup_body = VBoxContainer.new()
	popup_body.add_theme_constant_override("separation", 6)
	pm.add_child(popup_body)
	on_mode("live")
	on_tool()
	refresh()


# ============================================================ ОНОВЛЕННЯ

func refresh() -> void:
	if size != get_viewport_rect().size:
		_fit()
	var s: Node = _s()
	if s == null:
		return
	var sig := ""
	for i in game.sims.size():
		sig += str(game.sims[i].info["name"]) + str(i == game.sel) + ("a" if game.sims[i].away else "") + str(int(game.sims[i].mood() / 25.0))
	if sig != port_sig:
		port_sig = sig
		_rebuild_portraits()
	for n in Data.NEEDS:
		(needs_bars[n] as ProgressBar).value = float(s.needs[n])
	mood_label.text = "%s: %s" % [str(s.info["name"]), str(s.emotion())]
	for wi in wish_labels.size():
		(wish_labels[wi] as Label).text = ("★ " + str(s.wishes[wi]["text"])) if wi < s.wishes.size() else ""
	mood_label.add_theme_color_override("font_color", s.mood_color())
	var cm: float = game.clock_min()
	time_label.text = "%s %s  День %d  %s" % [Data.DAYS[game.weekday()], Data.hour_str(cm), game.day(), game.weather_name()]
	money_label.text = "§%d" % int(game.money)
	for i in speed_btns.size():
		_style_btn(speed_btns[i], Color("ff9f43") if i == game.speed_idx else Color("2f4a6a"), Color(1, 1, 1, 0.18), 2, 14)
		speed_btns[i].add_theme_color_override("font_color", Color("1b1b1b") if i == game.speed_idx else Color("eef2f7"))
	var st := ""
	if s.away:
		st = "%s на роботі" % str(s.info["name"])
	elif not s.cur.is_empty():
		var k: String = s.cur.get("kind", "")
		if k == "act":
			st = str(Data.ACTIONS[str(s.cur["id"])]["name"])
		elif k == "social":
			st = "Розмова: " + str(Data.SOCIAL[str(s.cur["id"])]["name"])
		elif k == "talk":
			st = "Розмова"
		elif k == "go":
			st = "Іде"
		elif k == "leave":
			st = "Йде з ділянки"
		if s.queue.size() > 0:
			st += "  (+%d в черзі)" % s.queue.size()
	status_label.text = st
	cancel_btn.visible = st != "" and not s.away
	if place_bar.visible and game.placing != "":
		var price := int(Catalog.info(str(game.placing))["price"])
		place_price.text = "§%d" % price if game.place_move == null else "переміщення"


func _rebuild_portraits() -> void:
	for c in port_box.get_children():
		c.queue_free()
	for i in game.sims.size():
		var s: Node = game.sims[i]
		var b := Button.new()
		b.custom_minimum_size = Vector2(62, 62)
		b.text = str(s.info["name"]).substr(0, 1)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 28)
		b.pressed.connect(_on_portrait.bind(i))
		var mc: Color = s.mood_color()
		_style_btn(b, mc.darkened(0.2), Color("ffffff") if i == game.sel else Color(0, 0, 0, 0.5), 5 if i == game.sel else 2, 40)
		port_box.add_child(b)
	if game.sims.size() < 4:
		var pb := _btn(port_box, "+", _add_sim_pressed, 62.0, 62.0, 30)
		_style_btn(pb, Color("2f8f4a"), Color(1, 1, 1, 0.3), 2, 40)


func _on_portrait(i: int) -> void:
	game.select_sim(i)


func _add_sim_pressed() -> void:
	game.request_new_sim()


func set_fps(v: int) -> void:
	if v < 0:
		if fps_label != null:
			fps_label.visible = false
		return
	if fps_label == null:
		fps_label = _label(self, "", 20)
		fps_label.position = Vector2(14, 690)
		fps_label.add_theme_color_override("font_color", Color("9be39b"))
		fps_label.add_theme_color_override("font_outline_color", Color.BLACK)
		fps_label.add_theme_constant_override("outline_size", 6)
	fps_label.visible = true
	fps_label.text = "FPS %d" % v


func toast(t: String) -> void:
	if toast_box == null:
		return
	while toast_box.get_child_count() >= 4:
		toast_box.get_child(0).queue_free()
		toast_box.remove_child(toast_box.get_child(0))
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _sb(Color(0.1, 0.12, 0.16, 0.88), Color(1, 1, 1, 0.2), 1, 16))
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	toast_box.add_child(pc)
	var l := _label(pc, t, 20)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := create_tween()
	tw.tween_interval(4.5)
	tw.tween_property(pc, "modulate:a", 0.0, 0.6)
	tw.tween_callback(pc.queue_free)


func mark_target(_t: Vector2i) -> void:
	pass


# ============================================================ РЕЖИМИ

func _on_speed(i: int) -> void:
	game.speed_idx = i
	refresh()


func _on_level() -> void:
	game.toggle_level()


func _on_roof() -> void:
	game.toggle_roof()


func on_level() -> void:
	level_btn.text = "Поверх %d" % (game.world.cur_lv + 1)
	roof_btn.text = "Дах: " + str(World.ROOF_NAMES[game.world.roof_style])


func _on_walls() -> void:
	game.world.walls_mode = (game.world.walls_mode + 1) % 3
	game.world.apply_walls_mode()
	walls_btn.text = ["Стіни: повні", "Стіни: напів", "Стіни: вниз"][game.world.walls_mode]


func _on_mode(m: String) -> void:
	game.set_mode(m)
	if m == "buy":
		open_shop()


func _on_cancel() -> void:
	game.cancel_current(_s())


func on_mode(m: String) -> void:
	for k in mode_btns:
		var on: bool = (k == m)
		_style_btn(mode_btns[k], Color("ff9f43") if on else Color("2f4a6a"), Color(1, 1, 1, 0.18), 2, 14)
		mode_btns[k].add_theme_color_override("font_color", Color("1b1b1b") if on else Color("eef2f7"))
	build_panel.visible = m == "build"
	buy_bar.visible = m == "buy"
	close_menus()
	if m == "build":
		on_tool()


func on_place(on: bool) -> void:
	place_bar.visible = on
	if on:
		build_panel.visible = false
		buy_bar.visible = false
	else:
		build_panel.visible = game.mode == "build"
		buy_bar.visible = game.mode == "buy"


func _on_rotate() -> void:
	game.rotate_place()


func _on_place_ok() -> void:
	game.confirm_place()


func _on_place_cancel() -> void:
	game.cancel_place()


func on_tool() -> void:
	for c in tools_row.get_children():
		c.queue_free()
	for t in TOOLS:
		var on: bool = str(t[0]) == game.tool
		var b := _btn(tools_row, str(t[1]), _pick_tool.bind(str(t[0])), 0.0, 52.0, 19)
		_style_btn(b, Color("ff9f43") if on else Color("2f4a6a"), Color(1, 1, 1, 0.18), 2, 14)
		b.add_theme_color_override("font_color", Color("1b1b1b") if on else Color("eef2f7"))
	var ub := _btn(tools_row, "Назад", _on_undo, 0.0, 52.0, 19)
	ub.disabled = game.undo_stack.is_empty()
	for c in opts_row.get_children():
		c.queue_free()
	var tool: String = game.tool
	if tool == "room" or tool == "floor":
		for k in World.FLOOR_TYPES:
			var fd: Dictionary = World.FLOOR_TYPES[k]
			_chip(opts_row, "%s §%d" % [str(fd["name"]), int(fd["price"])], _pick_floor.bind(str(k)), k == game.floor_sel)
	if tool == "room" or tool == "wall" or tool == "paint":
		for i in World.WALL_COLORS.size():
			_swatch(opts_row, World.WALL_COLORS[i], _pick_wall_col.bind(i), i == game.wall_col_sel, 40.0)
	var hints := {
		"hand": "Тягніть пальцем, щоб рухати камеру. Два пальці: масштаб, поворот і зсув",
		"room": "Проведіть пальцем по землі: кімната зі стінами й підлогою. Стіна §20/м",
		"wall": "Проведіть вздовж лінії сітки. §20 за метр",
		"floor": "Проведіть, щоб покрити підлогу",
		"door": "Торкніться стіни: двері §60",
		"window": "Торкніться стіни: вікно §80",
		"arch": "Торкніться стіни: арка §40",
		"paint": "Торкніться стіни: колір §5",
		"erase": "Проведіть, щоб стерти стіни, підлогу й меблі (повернеться частина грошей)",
	}
	cost_label.text = str(hints.get(tool, ""))


func _on_undo() -> void:
	game.undo()


func _pick_tool(t: String) -> void:
	game.set_tool(t)


func _pick_floor(k: String) -> void:
	game.floor_sel = k
	on_tool()


func _pick_wall_col(i: int) -> void:
	game.wall_col_sel = i
	on_tool()


# ============================================================ СПЛИВАЮЧІ МЕНЮ

func close_menus() -> void:
	popup.visible = false


func _popup_clear(title: String) -> void:
	for c in popup_body.get_children():
		c.queue_free()
		popup_body.remove_child(c)
	var l := _label(popup_body, title, 22)
	l.add_theme_color_override("font_color", Color("ff9f43"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.visible = true


func show_action_menu(f: Furn) -> void:
	var s: Node = _s()
	var acts: Array = Data.furn_actions(f.id)
	if acts.is_empty():
		toast("%s: тут нічого робити" % str(Catalog.info(f.id)["name"]))
		return
	_popup_clear(str(Catalog.info(f.id)["name"]))
	for a in acts:
		var ad: Dictionary = Data.ACTIONS[a]
		var b := _btn(popup_body, "%s  (%d хв)" % [str(ad["name"]), int(ad["min"])], _do_action.bind(str(a), f), 360.0, 50.0, 21)
		b.disabled = s == null or s.away
	_btn(popup_body, "Закрити", close_menus, 360.0, 44.0, 19)


func _do_action(aid: String, f: Furn) -> void:
	close_menus()
	game.command_action(_s(), aid, f)


func show_social_menu(target: Node3D) -> void:
	social_target = target
	_social_refresh()


func _social_refresh() -> void:
	var s: Node = _s()
	var t: Node3D = social_target
	if s == null or t == null or not is_instance_valid(t):
		close_menus()
		return
	if s == t:
		return
	var r: Dictionary = game.get_rel(s, str(t.info["name"]))
	_popup_clear("%s — дружба %d, романтика %d" % [str(t.info["name"]), int(r["fr"]), int(r["ro"])])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	popup_body.add_child(row)
	for i in 3:
		_chip(row, str(Data.SOCIAL_CATS[i]), _social_cat.bind(i), i == social_cat)
	for sid in Data.SOCIAL:
		var sd: Dictionary = Data.SOCIAL[sid]
		if int(sd["cat"]) != social_cat:
			continue
		var avail: bool = game.social_available(s, t, str(sid))
		var txt := str(sd["name"])
		if not avail:
			var need := ""
			if int(sd["need_fr"]) > -100 and int(r["fr"]) < int(sd["need_fr"]):
				need += " дружба %d+" % int(sd["need_fr"])
			if int(sd["need_ro"]) > 0 and int(r["ro"]) < int(sd["need_ro"]):
				need += " романтика %d+" % int(sd["need_ro"])
			txt += "  (потрібно:%s)" % need
		var b := _btn(popup_body, txt, _do_social.bind(str(sid)), 420.0, 48.0, 20)
		b.disabled = not avail or s.away
	_btn(popup_body, "Закрити", close_menus, 420.0, 42.0, 19)


func _social_cat(i: int) -> void:
	social_cat = i
	_social_refresh()


func _do_social(sid: String) -> void:
	close_menus()
	game.command_social(_s(), social_target, sid)


func show_furn_panel(f: Furn) -> void:
	_popup_clear(str(Catalog.info(f.id)["name"]))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	popup_body.add_child(row)
	_btn(row, "Перемістити", _furn_move.bind(f), 0.0, 50.0, 20)
	_btn(row, "Повернути", _furn_rot.bind(f), 0.0, 50.0, 20)
	var sv := _btn(row, "Продати +§%d" % game._sell_value(f), _furn_sell.bind(f), 0.0, 50.0, 20)
	_style_btn(sv, Color("8f3a3a"), Color(1, 1, 1, 0.2), 2, 14)
	var row2 := HFlowContainer.new()
	row2.add_theme_constant_override("h_separation", 6)
	popup_body.add_child(row2)
	_label(row2, "Колір:", 18)
	_swatch(row2, Color("e8e8e8"), _furn_color.bind(f, Color.WHITE), false, 36.0)
	for c in Data.SHIRT_COLORS:
		_swatch(row2, c, _furn_color.bind(f, c), false, 36.0)
	_btn(popup_body, "Закрити", close_menus, 0.0, 42.0, 19)


func _furn_move(f: Furn) -> void:
	game.start_place(f.id, f)


func _furn_rot(f: Furn) -> void:
	var nr := (f.rot + 1) % 4
	if game.world.can_place(f.id, f.x0, f.z0, nr, f):
		game.world.move_to(f, f.x0, f.z0, nr, f.slot)
		game.world.show_sel(f)
	else:
		toast("Немає місця для повороту")


func _furn_sell(f: Furn) -> void:
	game.sell_furn(f)


func _furn_color(f: Furn, c: Color) -> void:
	game.recolor_furn(f, c)


func mark_none() -> void:
	pass


# ============================================================ МОДАЛЬНІ ВІКНА

func _open_modal(title: String, tablet := false, show_close := true) -> VBoxContainer:
	_close_modal()
	close_menus()
	modal = Control.new()
	modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(modal)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	modal.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	modal.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	if tablet:
		panel.add_theme_stylebox_override("panel", _sb(Color("20263a"), Color("0c0f18"), 12, 34))
	else:
		panel.add_theme_stylebox_override("panel", _sb(Color("1c2230"), Color(1, 1, 1, 0.2), 2, 22))
	var mg := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		mg.add_theme_constant_override("margin_" + side, 22)
	panel.add_child(mg)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	mg.add_child(v)
	var t := _label(v, title, 32)
	t.add_theme_color_override("font_color", Color("ff9f43"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(1060, 410) if tablet else Vector2(840, 360)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	sc.add_child(body)
	modal_footer = HBoxContainer.new()
	modal_footer.alignment = BoxContainer.ALIGNMENT_CENTER
	modal_footer.add_theme_constant_override("separation", 12)
	v.add_child(modal_footer)
	if show_close:
		_btn(modal_footer, "Закрити", _close_modal, 180.0, 54.0)
	return body


func _close_modal() -> void:
	if modal != null and is_instance_valid(modal):
		modal.queue_free()
	modal = null


func _bar(parent: Node, v: float, mx: float, col: Color, w := 260.0) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.custom_minimum_size = Vector2(w, 20)
	pb.show_percentage = false
	pb.min_value = 0
	pb.max_value = mx
	pb.value = v
	pb.add_theme_stylebox_override("background", _sb(Color(0, 0, 0, 0.5), Color(0, 0, 0, 0), 0, 6))
	pb.add_theme_stylebox_override("fill", _sb(col, Color(0, 0, 0, 0), 0, 6))
	parent.add_child(pb)
	return pb


# ---------------------------------------------------------------- особа

func show_sim_info() -> void:
	var s: Node = _s()
	if s == null:
		return
	var body := _open_modal("%s" % str(s.info["name"]))
	var l := _label(body, "Настрій: %s (%d)" % [str(s.emotion()), int(s.mood())], 24)
	l.add_theme_color_override("font_color", s.mood_color())
	if not s.buffs.is_empty():
		var bl: Array = []
		for b in s.buffs:
			bl.append("%s (%+d)" % [str(b["t"]), int(b["v"])])
		_label(body, "Настрій: " + ", ".join(PackedStringArray(bl)), 19)
	var tr := "Риси: "
	var tl: Array = []
	for t in (s.info.get("traits", []) as Array):
		tl.append(str(Data.TRAITS[str(t)]["name"]))
	tr += ", ".join(PackedStringArray(tl)) if not tl.is_empty() else "—"
	_label(body, tr, 22)
	var asp: String = str(s.info.get("asp", ""))
	if asp != "":
		var ad: Dictionary = Data.ASPIRATIONS[asp]
		var p: Array = game.aspiration_progress(s)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		body.add_child(row)
		_label(row, "Мрія: %s — %s" % [str(ad["name"]), str(ad["desc"])], 20)
		_bar(body, float(mini(int(p[0]), int(p[1]))), float(p[1]), Color("ff9f43"), 500.0)
		if s.aspiration_done:
			_label(body, "Мрію здійснено!", 20).add_theme_color_override("font_color", Color("9be39b"))
	_label(body, "Навички", 26).add_theme_color_override("font_color", Color("ff9f43"))
	for k in Data.SKILLS:
		var row2 := HBoxContainer.new()
		row2.add_theme_constant_override("separation", 12)
		body.add_child(row2)
		var nl := _label(row2, "%s  рівень %d" % [str(Data.SKILLS[k]), s.level(str(k))], 22)
		nl.custom_minimum_size = Vector2(300, 0)
		var lv: int = s.level(str(k))
		_bar(row2, float(s.skill_xp[k]), Data.xp_needed(lv), Color("4aa8e8"), 360.0)
	_label(body, "Потреби", 26).add_theme_color_override("font_color", Color("ff9f43"))
	for n in Data.NEEDS:
		var row3 := HBoxContainer.new()
		row3.add_theme_constant_override("separation", 12)
		body.add_child(row3)
		var nl2 := _label(row3, str(Data.NEED_NAMES[n]), 20)
		nl2.custom_minimum_size = Vector2(300, 0)
		_bar(row3, float(s.needs[n]), 100.0, Color(str(Data.NEED_COLORS[n])), 360.0)


# ---------------------------------------------------------------- одяг

func show_outfit(s: Node) -> void:
	var body := _open_modal("Змінити вбрання — %s" % str(s.info["name"]))
	_label(body, "Сорочка", 22)
	var r1 := HFlowContainer.new()
	r1.add_theme_constant_override("h_separation", 8)
	body.add_child(r1)
	for i in Data.SHIRT_COLORS.size():
		_swatch(r1, Data.SHIRT_COLORS[i], _set_look.bind(s, "shirt", i), int(s.info["shirt"]) == i, 52.0)
	_label(body, "Штани", 22)
	var r2 := HFlowContainer.new()
	r2.add_theme_constant_override("h_separation", 8)
	body.add_child(r2)
	for i in Data.PANTS_COLORS.size():
		_swatch(r2, Data.PANTS_COLORS[i], _set_look.bind(s, "pants", i), int(s.info["pants"]) == i, 52.0)
	_label(body, "Колір волосся", 22)
	var r3 := HFlowContainer.new()
	r3.add_theme_constant_override("h_separation", 8)
	body.add_child(r3)
	for i in Data.HAIR_COLORS.size():
		_swatch(r3, Data.HAIR_COLORS[i], _set_look.bind(s, "hair", i), int(s.info["hair"]) == i, 52.0)


func _set_look(s: Node, key: String, i: int) -> void:
	s.info[key] = i
	s.apply_look()
	show_outfit(s)


# ---------------------------------------------------------------- робота

func show_career() -> void:
	var s: Node = _s()
	if s == null:
		return
	var body := _open_modal("Кар'єра — %s" % str(s.info["name"]))
	var cid: String = str(s.career["id"])
	if cid == "":
		_label(body, "Оберіть кар'єру. Робота триває 8 годин, платня й підвищення залежать від навички.", 20)
		for k in Data.CAREERS:
			var cd: Dictionary = Data.CAREERS[k]
			var first: Dictionary = (cd["levels"] as Array)[0]
			var b := _btn(body, "%s — %s (§%d за зміну)" % [str(cd["name"]), str(first["t"]), int(first["pay"])], _pick_career.bind(str(k)), 760.0, 56.0, 21)
			b.disabled = s.away
		return
	var cd2: Dictionary = Data.CAREERS[cid]
	var lv: int = int(s.career["level"])
	var levels: Array = cd2["levels"]
	var cur: Dictionary = levels[lv]
	_label(body, "%s — %s (рівень %d з %d)" % [str(cd2["name"]), str(cur["t"]), lv + 1, levels.size()], 24)
	_label(body, "Платня: §%d за зміну" % int(cur["pay"]), 22)
	_label(body, "Успішність у роботі", 20)
	_bar(body, float(s.career["perf"]), 100.0, Color("ff9f43"), 500.0)
	if lv < levels.size() - 1:
		var nx: Dictionary = levels[lv + 1]
		_label(body, "Наступна посада: %s — потрібен %d рівень навички «%s» (у вас %d)" % [str(nx["t"]), int(nx["req"]), str(Data.SKILLS[str(cd2["skill"])]), s.level(str(cd2["skill"]))], 19)
	_label(body, "Завдання на сьогодні", 26).add_theme_color_override("font_color", Color("ff9f43"))
	for t in (s.career["tasks"] as Array):
		var done: bool = int(t["prog"]) >= int(t["need"])
		var tl := _label(body, "%s  %d/%d" % [str(t["text"]), mini(int(t["prog"]), int(t["need"])), int(t["need"])], 21)
		if done:
			tl.add_theme_color_override("font_color", Color("9be39b"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	var wb := _btn(row, "Йти на роботу", _go_work, 260.0, 58.0, 23)
	wb.disabled = s.away or game.weekday() >= 5 or int(s.career.get("last_day", -1)) == game.day()
	_style_btn(wb, Color("2f8f4a"), Color(1, 1, 1, 0.3), 2, 14)
	_btn(row, "Змінити кар'єру", _quit_career, 260.0, 58.0, 21)
	var note := "Вихідний — роботи немає" if game.weekday() >= 5 else ("Сьогодні ви вже працювали" if int(s.career.get("last_day", -1)) == game.day() else "Робочий день: Пн–Пт")
	_label(body, note, 18)


func _pick_career(k: String) -> void:
	game.choose_career(_s(), k)
	show_career()


func _go_work() -> void:
	_close_modal()
	game.go_work(_s())


func _quit_career() -> void:
	var s: Node = _s()
	s.career = {"id": "", "level": 0, "perf": 0.0, "tasks": [], "task_day": -1}
	show_career()


# ---------------------------------------------------------------- сусіди

func show_neighbors() -> void:
	var s: Node = _s()
	if s == null:
		return
	var body := _open_modal("Сусіди та стосунки")
	for nb in Data.NEIGHBORS:
		var name: String = str(nb["name"])
		var r: Dictionary = game.get_rel(s, name)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		body.add_child(row)
		var nl := _label(row, "%s — %s" % [name, str(nb["bio"])], 21)
		nl.custom_minimum_size = Vector2(360, 0)
		var known: bool = bool(r["known"])
		_label(row, ("дружба %d, романтика %d" % [int(r["fr"]), int(r["ro"])]) if known else "не знайомі", 19).custom_minimum_size = Vector2(250, 0)
		var inv := _btn(row, "Запросити", _invite.bind(name), 150.0, 46.0, 19)
		inv.disabled = false
		var vis := _btn(row, "В гості", _visit.bind(name), 120.0, 46.0, 19)
		vis.disabled = s.away or not known
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 12)
	body.add_child(prow)
	var pb := _btn(prow, "Влаштувати вечірку (§150)", _party, 420.0, 52.0, 20)
	pb.disabled = int(game.money) < 150
	_label(prow, "Гості підвищують настрій і спілкування", 18)
	if game.sims.size() > 1:
		_label(body, "Родина", 26).add_theme_color_override("font_color", Color("ff9f43"))
		for o in game.sims:
			if o == s:
				continue
			var r2: Dictionary = game.get_rel(s, str(o.info["name"]))
			_label(body, "%s — дружба %d, романтика %d" % [str(o.info["name"]), int(r2["fr"]), int(r2["ro"])], 20)


func _visit(name: String) -> void:
	_close_modal()
	game.visit_neighbor(_s(), name)


func _party() -> void:
	_close_modal()
	game.throw_party()


func _invite(name: String) -> void:
	_close_modal()
	game.invite_neighbor(name, false)


# ---------------------------------------------------------------- меню

func _open_town() -> void:
	_close_modal()
	close_menus()
	game.open_map()


func on_lot_changed() -> void:
	var pub: bool = game.world.public_lot
	for k in ["build", "buy"]:
		if mode_btns.has(k):
			(mode_btns[k] as Button).visible = not pub
	on_level()


func _open_menu() -> void:
	var body := _open_modal("Меню")
	_btn(body, "Продовжити", _close_modal, 500.0, 60.0, 24)
	_btn(body, "Карта міста", _open_town, 500.0, 60.0, 24)
	var nb := _btn(body, "Новий персонаж (до 4)", _menu_new_sim, 500.0, 60.0, 24)
	nb.disabled = game.sims.size() >= 4
	_btn(body, "Налаштування", show_settings, 500.0, 60.0, 24)
	_btn(body, "Зберегти й вийти в меню", _menu_exit, 500.0, 60.0, 24)


func _menu_new_sim() -> void:
	_close_modal()
	game.request_new_sim()


func _menu_exit() -> void:
	_close_modal()
	game.leave_to_menu()


# ---------------------------------------------------------------- налаштування

func show_settings(back: Callable = Callable()) -> void:
	var st: Node = game.settings
	var body := _open_modal("Налаштування")
	_choice(body, "Пресет", ["Низьке", "Середнє", "Високе"], [0, 1, 2], st.quality, "preset")
	_slider(body, "Масштаб 3D (менше = швидше)", 0.5, 1.0, 0.05, st.render_scale, "render_scale")
	_slider(body, "Дальність огляду, м", 40.0, 200.0, 10.0, st.draw_dist, "draw_dist")
	_choice(body, "Тіні", ["Вимк", "Низькі", "Високі"], [0, 1, 2], st.shadows, "shadows")
	_choice(body, "Згладжування MSAA", ["Вимк", "2x", "4x"], [0, 1, 2], st.msaa, "msaa")
	_choice(body, "Ліміт FPS", ["30", "45", "60", "90"], [30, 45, 60, 90], st.fps_limit, "fps_limit")
	_slider(body, "Гучність", 0.0, 1.0, 0.05, st.volume, "volume")
	_slider(body, "Швидкість повороту камери", 0.5, 2.0, 0.1, st.rot_speed, "rot_speed")
	_check(body, "Згладжування FXAA (дешеве)", st.fxaa, "fxaa")
	_check(body, "Автономія персонажів", st.autonomy, "autonomy")
	_check(body, "Показувати FPS", st.show_fps, "show_fps")


func _choice(parent: Node, text: String, names: Array, values: Array, cur: Variant, key: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var l := _label(row, text, 22)
	l.custom_minimum_size = Vector2(320, 0)
	for i in names.size():
		_chip(row, str(names[i]), _on_choice.bind(key, values[i]), values[i] == cur)


func _on_choice(key: String, v: Variant) -> void:
	var st: Node = game.settings
	if key == "preset":
		st.apply_preset(int(v))
	else:
		st.set(key, v)
	_settings_changed()
	show_settings()


func _slider(parent: Node, text: String, mn: float, mx: float, step: float, cur: float, key: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)
	var l := _label(row, text, 22)
	l.custom_minimum_size = Vector2(320, 0)
	var sl := HSlider.new()
	sl.min_value = mn
	sl.max_value = mx
	sl.step = step
	sl.value = cur
	sl.custom_minimum_size = Vector2(300, 40)
	row.add_child(sl)
	var vl := _label(row, ("%d" % int(cur)) if mx >= 20.0 else ("%.2f" % cur), 20)
	sl.value_changed.connect(_on_slider.bind(vl, key))


func _on_slider(v: float, vl: Label, key: String) -> void:
	game.settings.set(key, v)
	vl.text = ("%d" % int(v)) if v >= 20.0 else ("%.2f" % v)
	_settings_changed()


func _check(parent: Node, text: String, cur: bool, key: String) -> void:
	var cb := CheckButton.new()
	cb.text = text
	cb.button_pressed = cur
	cb.focus_mode = Control.FOCUS_NONE
	cb.add_theme_font_size_override("font_size", 22)
	cb.toggled.connect(_on_check.bind(key))
	parent.add_child(cb)


func _on_check(v: bool, key: String) -> void:
	game.settings.set(key, v)
	_settings_changed()


func _settings_changed() -> void:
	game.settings.save_settings()
	game.apply_settings()


# ---------------------------------------------------------------- магазин (планшет)

func open_shop() -> void:
	var body := _open_modal("Планшет · Каталог", true)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	var money := _label(row, "Гроші: §%d" % int(game.money), 26)
	money.add_theme_color_override("font_color", Color("9be39b"))
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	body.add_child(flow)
	for cat in Catalog.CATEGORIES:
		if cat == "Двері й штори":
			continue
		_chip(flow, cat, _set_cat.bind(cat), cat == shop_cat)
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	body.add_child(grid)
	for id in Catalog.SHOP_ORDER:
		if Catalog.mount_kind(id) != "":
			continue
		if shop_cat == "Усі" or Catalog.category(id) == shop_cat:
			_shop_card(grid, id)


func _set_cat(cat: String) -> void:
	shop_cat = cat
	open_shop()


func _shop_card(parent: Node, id: String) -> void:
	var inf: Dictionary = Catalog.info(id)
	var b := Button.new()
	b.custom_minimum_size = Vector2(190, 210)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(_buy.bind(id))
	b.disabled = int(game.money) < int(inf["price"])
	_style_btn(b, Color("2b3249"), Color("0c0f18"), 2, 20)
	parent.add_child(b)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 8
	v.offset_right = -8
	v.offset_top = 8
	v.offset_bottom = -8
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 2)
	b.add_child(v)
	var path := "res://assets/thumbs/%s.png" % id
	if ResourceLoader.exists(path):
		var tr := TextureRect.new()
		tr.texture = load(path)
		tr.custom_minimum_size = Vector2(0, 120)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tr)
	else:
		var ph := _label(v, str(inf["name"]).substr(0, 1), 64)
		ph.custom_minimum_size = Vector2(0, 120)
		ph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ph.modulate = Color(1, 1, 1, 0.5)
		ph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nm := _label(v, str(inf["name"]), 19)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.clip_text = true
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pr := _label(v, "§%d" % int(inf["price"]), 24)
	pr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pr.add_theme_color_override("font_color", Color("9be39b"))
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _buy(id: String) -> void:
	_close_modal()
	game.start_place(id)
