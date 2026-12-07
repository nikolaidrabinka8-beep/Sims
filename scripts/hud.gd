extends Control
## Інтерфейс: панелі, меню, магазин-планшет, тости.

const Catalog = preload("res://scripts/catalog.gd")
const Data = preload("res://scripts/data.gd")
const Furn = preload("res://scripts/furn.gd")
const World = preload("res://scripts/world.gd")
const Icon = preload("res://scripts/icon.gd")
const ThumbMaker = preload("res://scripts/thumb_maker.gd")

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
var bottom_layer: VBoxContainer
var btn_cols: Dictionary = {}
const MODE_COL := {"live": "35c759", "build": "ff9f43", "buy": "ff5fa2"}
const MODE_ICON := {"live": "house", "build": "hammer", "buy": "bag"}
const TOOL_COL := {"hand": "5a8cff", "room": "ff7a3d", "wall": "c9824a", "floor": "2fbf71", "roof": "d9573a", "plat": "8a6fd0", "wallh": "4f9ac9", "door": "a0623a", "window": "3fb8ff", "arch": "9b6bff", "column": "d8b878", "paint": "ff5fa2", "erase": "ff4d4d", "undo": "6b7280"}
var bubble_layer: Control
var bubbles: Array = []
var bubble_sig := ""
var pie_layer: Control
var act_panel: PanelContainer
var act_bar: ProgressBar
var shift_label: Label
var pat_panel: PanelContainer
var pat_box: VBoxContainer
var pat_sig := ""
var shift_bar: ProgressBar
var live_left: Control
var live_right: Control
var time_box: Control
var wish_boxes: Array = []
var need_fills: Dictionary = {}
var act_total := 1.0
var act_key := ""
var tools_row: HBoxContainer
var opts_row: HFlowContainer
var place_bar: HBoxContainer
var grid_btn: Button
var place_price: Label
var buy_bar: HBoxContainer
var mode_btns: Dictionary = {}
var walls_btn: Button
var level_btn: Button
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
const TOOLS := [["hand", "Камера"], ["room", "Кімната"], ["wall", "Стіна"], ["floor", "Підлога"], ["roof", "Дах"], ["plat", "Підвищ."], ["wallh", "Висота"], ["door", "Двері"], ["window", "Вікно"], ["arch", "Арка"], ["column", "Колона"], ["paint", "Фарба"], ["erase", "Стерти"]]


# ============================================================ ХЕЛПЕРИ

func _sb(fill: Color, border := Color(0, 0, 0, 0), bw := 0, radius := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(10)
	return s


func _light_panel(radius := 18, border := Color("4fb3ff"), bw := 3) -> StyleBoxFlat:
	var s := _sb(Color("f7faff"), border, bw, radius)
	s.shadow_color = Color(0, 0, 0, 0.28)
	s.shadow_size = 6
	s.shadow_offset = Vector2(0, 3)
	return s


func _label(parent: Node, text: String, size := 22) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", maxi(int(float(size) * UI), 12))
	parent.add_child(l)
	return l


func _style_btn(b: Button, fill: Color, border: Color, bw: int, radius: int) -> void:
	var n := _sb(fill, border, bw, radius)
	n.shadow_color = Color(0, 0, 0, 0.25)
	n.shadow_size = 3
	n.shadow_offset = Vector2(0, 2)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", _sb(fill.lightened(0.1), border, bw, radius))
	b.add_theme_stylebox_override("pressed", _sb(fill.lightened(0.25), Color.WHITE, bw, radius))
	b.add_theme_stylebox_override("disabled", _sb(fill.lerp(Color("aab4c4"), 0.65), border, bw, radius))


func _btn(parent: Node, text: String, cb: Callable, w := 0.0, h := 54.0, fs := 22) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w * UI, h * UI)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", maxi(int(float(fs) * UI), 12))
	b.pressed.connect(cb)
	_style_btn(b, Color("3d9bff"), Color("1f6fd0"), 3, 16)
	parent.add_child(b)
	return b


func _btn_icon(parent: Node, kind: String, text: String, cb: Callable, w: float, h2: float, fs: int, col: Color) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(w * UI, h2 * UI)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	_style_btn(b, col, col.darkened(0.3), 3, 16)
	parent.add_child(b)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 5)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	var ic := Icon.make(kind, 24.0, Color(1, 1, 1, 0.0), Color.WHITE, false)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(ic)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", maxi(int(float(fs) * UI), 12))
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", col.darkened(0.45))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(l)
	btn_cols[b] = col
	return b


func _chip(parent: Node, text: String, cb: Callable, on: bool) -> Button:
	var b := _btn(parent, text, cb, 0.0, 44.0, 19)
	_style_btn(b, Color("ff9f43") if on else Color("e3eeff"), Color("d9782a") if on else Color("9bb8e8"), 3, 20)
	var fc := Color("ffffff") if on else Color("27415f")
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
	pc.add_theme_stylebox_override("panel", _light_panel(18))
	parent.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pc.add_child(v)
	return v


func _s() -> Node:
	return game.cur_sim()


# ============================================================ ПОБУДОВА

func _wish_icon(w: Dictionary) -> String:
	var k := str(w.get("kind", ""))
	if k == "social":
		return "social"
	if k == "act" and Data.ACTIONS.has(str(w.get("id", ""))):
		var eff: Dictionary = Data.ACTIONS[str(w["id"])].get("eff", {})
		for n in eff:
			if Data.NEEDS.has(str(n)):
				return str(n)
	return "star"


func _rebuild_bubbles(s: Node) -> void:
	for b in bubbles:
		(b as Control).queue_free()
	bubbles.clear()
	if s == null:
		return
	var kinds: Array = []
	for w in s.wishes:
		kinds.append([_wish_icon(w), true])
		if kinds.size() >= 2:
			break
	for n in Data.NEEDS:
		if float(s.needs[n]) < 30.0 and kinds.size() < 4:
			kinds.append([str(n), false])
	for kd in kinds:
		var pc := Panel.new()
		pc.custom_minimum_size = Vector2(36, 36)
		pc.size = Vector2(36, 36)
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var wish_b: bool = bool(kd[1])
		pc.add_theme_stylebox_override("panel", _sb(Color(1, 1, 1, 0.96), Color("ffb84a") if wish_b else Color("e8643a"), 3, 18))
		var col := Color("ffb84a") if wish_b else Color(str(Data.NEED_COLORS.get(str(kd[0]), "e8643a")))
		var ic := Icon.make(str(kd[0]), 24.0, col)
		ic.position = Vector2(6, 6)
		ic.size = Vector2(24, 24)
		pc.add_child(ic)
		bubble_layer.add_child(pc)
		bubbles.append(pc)


func _process(_dt: float) -> void:
	if bubbles.is_empty() or game == null or game.cam == null:
		return
	var s: Node = _s()
	var show: bool = s != null and not s.away and game.mode == "live" and not game.map_mode and visible and game.settings.show_bubbles
	for i in bubbles.size():
		var b: Control = bubbles[i]
		b.visible = show
		if not show:
			continue
		var wp: Vector3 = (s as Node3D).global_position + Vector3(0, 2.5, 0)
		if game.cam.is_position_behind(wp):
			b.visible = false
			continue
		var sp: Vector2 = game.cam.unproject_position(wp)
		b.position = Vector2(sp.x - float(bubbles.size()) * 20.0 + float(i) * 40.0 + 2.0, sp.y - 20.0 - float(i % 2) * 14.0)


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
	th.set_color("font_color", "Button", Color.WHITE)
	th.set_color("font_hover_color", "Button", Color.WHITE)
	th.set_color("font_pressed_color", "Button", Color.WHITE)
	th.set_color("font_disabled_color", "Button", Color(1, 1, 1, 0.7))
	th.set_color("font_color", "Label", Color("27415f"))
	for tn in ["CheckButton", "CheckBox"]:
		for cn in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			th.set_color(cn, tn, Color("27415f"))
		th.set_color("font_disabled_color", tn, Color("8a929c"))
	th.set_stylebox("background", "ProgressBar", _sb(Color("dbe5f2"), Color("b5c4da"), 2, 8))
	th.set_stylebox("fill", "ProgressBar", _sb(Color("4cc65a"), Color(0, 0, 0, 0), 0, 8))
	theme = th
	# ---- верхній шар: праворуч режими, зверху по центру — поточна дія
	var tr_root := VBoxContainer.new()
	tr_root.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr_root.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tr_root.offset_top = 8
	tr_root.offset_right = -10
	tr_root.add_theme_constant_override("separation", 6)
	tr_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tr_root)
	var mrow := HBoxContainer.new()
	mrow.alignment = BoxContainer.ALIGNMENT_END
	mrow.add_theme_constant_override("separation", 6)
	tr_root.add_child(mrow)
	for m in [["live", "Жити"], ["build", "Будувати"], ["buy", "Купити"]]:
		var mb := _btn_icon(mrow, str(MODE_ICON[m[0]]), str(m[1]), _on_mode.bind(str(m[0])), 124.0, 50.0, 20, Color(str(MODE_COL[m[0]])))
		mode_btns[m[0]] = mb
	_btn_icon(mrow, "pin", "Місто", _open_town, 104.0, 50.0, 20, Color("3d9bff"))
	_btn_icon(mrow, "menu", "Меню", _open_menu, 100.0, 50.0, 20, Color("9b6bff"))
	var tr := HBoxContainer.new()
	tr.alignment = BoxContainer.ALIGNMENT_END
	tr.add_theme_constant_override("separation", 6)
	tr_root.add_child(tr)
	level_btn = _btn(tr, "Поверх 1", _on_level, 0.0, 44.0, 17)
	walls_btn = _btn(tr, "Стіни: повні", _on_walls, 0.0, 44.0, 17)
	# поточна дія (зверху по центру)
	var act_c := CenterContainer.new()
	act_c.set_anchors_preset(Control.PRESET_TOP_WIDE)
	act_c.offset_top = 8
	act_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(act_c)
	act_panel = PanelContainer.new()
	act_panel.add_theme_stylebox_override("panel", _sb(Color(0.97, 0.98, 0.99, 0.96), Color(0.7, 0.75, 0.8, 1), 2, 14))
	act_c.add_child(act_panel)
	var av := VBoxContainer.new()
	av.add_theme_constant_override("separation", 3)
	act_panel.add_child(av)
	var arow := HBoxContainer.new()
	arow.add_theme_constant_override("separation", 10)
	av.add_child(arow)
	status_label = _label(arow, "", 22)
	status_label.add_theme_color_override("font_color", Color("23405f"))
	status_label.custom_minimum_size = Vector2(240, 0)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cancel_btn = _btn(arow, "X", _on_cancel, 44.0, 36.0, 18)
	act_bar = ProgressBar.new()
	act_bar.custom_minimum_size = Vector2(0, 10)
	act_bar.show_percentage = false
	act_bar.max_value = 1.0
	act_bar.add_theme_stylebox_override("background", _sb(Color(0.8, 0.84, 0.88), Color(0, 0, 0, 0), 0, 5))
	act_bar.add_theme_stylebox_override("fill", _sb(Color("5ac85a"), Color(0, 0, 0, 0), 0, 5))
	av.add_child(act_bar)
	shift_label = _label(av, "", 20)
	shift_label.add_theme_color_override("font_color", Color("7a4a10"))
	shift_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shift_bar = ProgressBar.new()
	shift_bar.custom_minimum_size = Vector2(0, 10)
	shift_bar.show_percentage = false
	shift_bar.max_value = 1.0
	shift_bar.add_theme_stylebox_override("background", _sb(Color(0.8, 0.84, 0.88), Color(0, 0, 0, 0), 0, 5))
	shift_bar.add_theme_stylebox_override("fill", _sb(Color("ff9f43"), Color(0, 0, 0, 0), 0, 5))
	av.add_child(shift_bar)
	act_panel.visible = false
	pat_panel = PanelContainer.new()
	pat_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	pat_panel.offset_left = 10
	pat_panel.offset_top = 112
	pat_panel.add_theme_stylebox_override("panel", _sb(Color(0.97, 0.98, 0.99, 0.94), Color(0.7, 0.75, 0.8, 1), 2, 14))
	add_child(pat_panel)
	pat_box = VBoxContainer.new()
	pat_box.add_theme_constant_override("separation", 6)
	pat_panel.add_child(pat_box)
	pat_panel.visible = false
	bubble_layer = Control.new()
	bubble_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	bubble_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bubble_layer)
	# ---- ліво-низ: бажання, портрети, гроші (як у Sims 4)
	live_left = VBoxContainer.new()
	live_left.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	live_left.grow_vertical = Control.GROW_DIRECTION_BEGIN
	live_left.offset_left = 10
	live_left.offset_bottom = -8
	live_left.add_theme_constant_override("separation", 4)
	live_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(live_left)
	for wi in 2:
		var wp := PanelContainer.new()
		wp.add_theme_stylebox_override("panel", _sb(Color(0.97, 0.98, 0.99, 0.95), Color(0.7, 0.75, 0.8, 1), 2, 18))
		wp.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		wp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		live_left.add_child(wp)
		var wl := _label(wp, "", 15)
		wl.add_theme_color_override("font_color", Color("6b4a10"))
		wl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wish_labels.append(wl)
		wish_boxes.append(wp)
	mood_label = _label(live_left, "", 18)
	mood_label.add_theme_color_override("font_color", Color.WHITE)
	mood_label.add_theme_color_override("font_outline_color", Color("1b2f4a"))
	mood_label.add_theme_constant_override("outline_size", 6)
	port_box = HBoxContainer.new()
	port_box.add_theme_constant_override("separation", 6)
	port_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	live_left.add_child(port_box)
	var mpan := PanelContainer.new()
	mpan.add_theme_stylebox_override("panel", _sb(Color("2fbf71"), Color("1c8f55"), 3, 14))
	mpan.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	live_left.add_child(mpan)
	money_label = _label(mpan, "", 24)
	money_label.add_theme_color_override("font_color", Color.WHITE)
	# ---- право-низ: потреби (2 колонки), під ними — меню особи
	live_right = VBoxContainer.new()
	live_right.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	live_right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	live_right.grow_vertical = Control.GROW_DIRECTION_BEGIN
	live_right.offset_right = -10
	live_right.offset_bottom = -8
	live_right.add_theme_constant_override("separation", 4)
	live_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(live_right)
	var np := PanelContainer.new()
	np.add_theme_stylebox_override("panel", _sb(Color(0.96, 0.97, 0.98, 0.95), Color(0.72, 0.76, 0.82, 1), 2, 14))
	live_right.add_child(np)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 4)
	np.add_child(grid)
	for n in Data.NEEDS:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 1)
		grid.add_child(cell)
		var nl := _label(cell, str(Data.NEED_NAMES[n]), 15)
		nl.add_theme_color_override("font_color", Color("2a3340"))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		cell.add_child(row)
		row.add_child(Icon.make(str(n), 26.0, Color(str(Data.NEED_COLORS[n]))))
		var pb := ProgressBar.new()
		pb.custom_minimum_size = Vector2(88, 14)
		pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pb.show_percentage = false
		pb.min_value = 0
		pb.max_value = 100
		pb.add_theme_stylebox_override("background", _sb(Color(0.78, 0.82, 0.86), Color(0, 0, 0, 0), 0, 7))
		var fsb := _sb(Color("5ac85a"), Color(0, 0, 0, 0), 0, 7)
		pb.add_theme_stylebox_override("fill", fsb)
		row.add_child(pb)
		needs_bars[n] = pb
		need_fills[n] = fsb
	var bl := HBoxContainer.new()
	bl.alignment = BoxContainer.ALIGNMENT_END
	bl.add_theme_constant_override("separation", 6)
	live_right.add_child(bl)
	_btn_icon(bl, "person", "Особа", show_sim_info, 104.0, 46.0, 18, Color("ff5fa2"))
	_btn_icon(bl, "briefcase", "Робота", show_career, 108.0, 46.0, 18, Color("ff9f43"))
	_btn_icon(bl, "people", "Сусіди", show_neighbors, 108.0, 46.0, 18, Color("17b8a6"))
	# ---- низ по центру: дата, час, швидкість
	var tc := CenterContainer.new()
	tc.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	tc.grow_vertical = Control.GROW_DIRECTION_BEGIN
	tc.offset_bottom = -6
	tc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tc)
	time_box = VBoxContainer.new()
	time_box.add_theme_constant_override("separation", 2)
	time_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tc.add_child(time_box)
	time_label = _label(time_box, "", 18)
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.add_theme_color_override("font_color", Color.WHITE)
	time_label.add_theme_color_override("font_outline_color", Color("1b2f4a"))
	time_label.add_theme_constant_override("outline_size", 6)
	var ppill := PanelContainer.new()
	ppill.add_theme_stylebox_override("panel", _sb(Color(0.96, 0.97, 0.98, 0.95), Color(0.72, 0.76, 0.82, 1), 2, 22))
	ppill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	time_box.add_child(ppill)
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 6)
	ppill.add_child(ph)
	var sp := ["||", ">", ">>", ">>>"]
	for i in 4:
		var sb := _btn(ph, sp[i], _on_speed.bind(i), 46.0, 38.0, 18)
		speed_btns.append(sb)
	# ---- нижній шар
	var bc := VBoxContainer.new()
	bottom_layer = bc
	bc.set_anchors_preset(Control.PRESET_FULL_RECT)
	bc.offset_bottom = -10
	bc.offset_left = 12
	bc.offset_right = -12
	bc.alignment = BoxContainer.ALIGNMENT_END
	bc.add_theme_constant_override("separation", 6)
	bc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bc)
	var bcc := CenterContainer.new()
	bcc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bc.add_child(bcc)
	var bpan := PanelContainer.new()
	bpan.add_theme_stylebox_override("panel", _light_panel(18, Color("ff9f43"), 3))
	bcc.add_child(bpan)
	build_panel = bpan
	build_bar = VBoxContainer.new()
	build_bar.add_theme_constant_override("separation", 4)
	bpan.add_child(build_bar)
	opts_row = HFlowContainer.new()
	opts_row.add_theme_constant_override("h_separation", 8)
	build_bar.add_child(opts_row)
	cost_label = _label(build_bar, "", 18)
	cost_label.add_theme_color_override("font_color", Color("27415f"))
	cost_label.add_theme_constant_override("outline_size", 0)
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
	grid_btn = _btn(place_bar, "Сітка: вкл", _on_grid, 190.0, 64.0, 24)
	var ok := _btn(place_bar, "Поставити", _on_place_ok, 200.0, 64.0, 24)
	_style_btn(ok, Color("2f8f4a"), Color(1, 1, 1, 0.3), 2, 14)
	place_price = _label(place_bar, "", 24)
	place_price.add_theme_color_override("font_color", Color.WHITE)
	place_price.add_theme_color_override("font_outline_color", Color("1b2f4a"))
	place_price.add_theme_constant_override("outline_size", 8)
	_btn(place_bar, "Готово", _on_place_cancel, 150.0, 64.0, 24)
	place_bar.visible = false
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
	popup.add_theme_stylebox_override("panel", _light_panel(18))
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
	var bsig := ""
	for w in s.wishes:
		bsig += str(w.get("text", "")).substr(0, 6)
	for n in Data.NEEDS:
		bsig += "1" if float(s.needs[n]) < 30.0 else "0"
	bsig += str(game.sel)
	if bsig != bubble_sig:
		bubble_sig = bsig
		_rebuild_bubbles(s)
	var sig := ""
	for i in game.sims.size():
		sig += str(game.sims[i].info["name"]) + str(i == game.sel) + ("a" if game.sims[i].away else "") + str(int(game.sims[i].mood() / 25.0))
	if sig != port_sig:
		port_sig = sig
		_rebuild_portraits()
	for n in Data.NEEDS:
		var nv := float(s.needs[n])
		(needs_bars[n] as ProgressBar).value = nv
		(need_fills[n] as StyleBoxFlat).bg_color = Color("5ac85a") if nv > 55.0 else (Color("e8c24a") if nv > 28.0 else Color("e8643a"))
	mood_label.text = "%s: %s" % [str(s.info["name"]), str(s.emotion())]
	for wi in wish_labels.size():
		var has_w: bool = wi < s.wishes.size()
		(wish_labels[wi] as Label).text = str(s.wishes[wi]["text"]) if has_w else ""
		(wish_boxes[wi] as Control).visible = has_w
	mood_label.add_theme_color_override("font_color", s.mood_color())
	var cm: float = game.clock_min()
	time_label.text = "%s %s · день %d\n%s %s · %s %s" % [Data.DAYS[game.weekday()], Data.hour_str(cm), game.day(), game.SEASON_ICONS[game.season()], game.season_name(), game.weather_name(), game.temp_text()]
	money_label.text = "§ %d" % int(game.money)
	for i in speed_btns.size():
		_style_btn(speed_btns[i], Color("5ac85a") if i == game.speed_idx else Color("dfe5ec"), Color(0.6, 0.65, 0.72, 1), 2, 14)
		speed_btns[i].add_theme_color_override("font_color", Color("ffffff") if i == game.speed_idx else Color("33404f"))
	var st := ""
	var sh_txt := ""
	var sh_val := -1.0
	if s.away:
		var left_h: float = s.away_left / 60.0
		var until: String = Data.hour_str(fmod(game.clock_min() + s.away_left, 1440.0))
		if s.away_kind == "work":
			var cd: Dictionary = Data.CAREERS.get(str(s.career["id"]), {})
			var lvt: String = str(((cd.get("levels", [{"t": ""}]) as Array)[int(s.career["level"])] as Dictionary)["t"]) if cd.has("levels") else ""
			sh_txt = "💼 %s на роботі (%s) · до %s" % [str(s.info["name"]), lvt, until]
		elif s.away_kind == "school":
			sh_txt = "🎒 %s у школі · до %s" % [str(s.info["name"]), until]
		else:
			sh_txt = "🏠 %s у гостях · до %s" % [str(s.info["name"]), until]
		sh_val = clampf(1.0 - s.away_left / maxf(s.away_total, 1.0), 0.0, 1.0)
		if left_h < 0.0:
			sh_val = 1.0
	elif s.career.has("hshift"):
		var hf: Dictionary = s.career["hshift"]
		sh_txt = "🏥 Зміна в лікарні: вилікувано %d · пацієнтів %d · ще %s" % [int(hf["served"]), game.patients().size(), Data.hour_str(float(hf["left"]))]
		sh_val = clampf(1.0 - float(hf["left"]) / maxf(float(hf["total"]), 1.0), 0.0, 1.0)
	elif s.career.has("shift"):
		var sf: Dictionary = s.career["shift"]
		sh_txt = "💼 Зміна: завдання %d/%d · ще %s" % [mini(int(sf["prog"]), int(sf["goal"])), int(sf["goal"]), Data.hour_str(float(sf["left"]))]
		sh_val = clampf(float(sf["prog"]) / maxf(float(sf["goal"]), 1.0), 0.0, 1.0)
	elif str(s.career["id"]) != "" and s.stage() == "adult" and game.weekday() < 5 and int(s.career.get("last_day", -1)) != game.day() and cm < float(game.career_start(s)) * 60.0:
		sh_txt = "🕘 Робота о %02d:00 (%s)" % [game.career_start(s), "вдома" if game.career_mode(s) == "home" else "виїзна"]
		sh_val = 0.0
	if not s.cur.is_empty() and not s.away:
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
	shift_label.visible = sh_txt != ""
	shift_bar.visible = sh_txt != "" and sh_val > 0.0
	shift_label.text = sh_txt
	shift_bar.value = maxf(sh_val, 0.0)
	status_label.visible = st != ""
	_update_patients()
	act_panel.visible = (st != "" or sh_txt != "") and game.mode == "live" and not game.map_mode
	if s.cur.has("left"):
		var lf := float(s.cur["left"])
		var ak := st.split("  (")[0]
		if ak != act_key or lf > act_total:
			act_key = ak
			act_total = maxf(lf, 1.0)
		act_bar.visible = true
		act_bar.value = clampf(1.0 - lf / act_total, 0.0, 1.0)
	else:
		act_bar.visible = false
	if place_bar.visible and game.placing != "":
		var price := int(Catalog.info(str(game.placing))["price"])
		place_price.text = "§%d" % price if game.place_move == null else "переміщення"


func _update_patients() -> void:
	var med: Node = game.hosp_medic() if game.mode == "live" and not game.map_mode else null
	pat_panel.visible = med != null
	if med == null:
		pat_sig = ""
		return
	var ps: Array = game.patients()
	var sig := str(ps.size())
	for p in ps:
		sig += "%s%s%d" % [str(p.info["name"]), str(p.patient["state"]), int(float(p.patient["patience"]) / 25.0)]
	if sig == pat_sig:
		return
	pat_sig = sig
	for c in pat_box.get_children():
		c.queue_free()
	_label(pat_box, "🏥 Пацієнти", 22).add_theme_color_override("font_color", Color("c0392b"))
	if ps.is_empty():
		_label(pat_box, "Поки нікого. Чекайте на виклик", 18)
	for p in ps:
		var dg: Dictionary = Data.DIAGS[int(p.patient["diag"])]
		var ttl := "%s — %s" % [str(p.info["name"]), str(dg["name"]) if bool(p.patient["known"]) else str(dg["complaint"])]
		_label(pat_box, ttl, 18)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		pat_box.add_child(row)
		var pb := _bar(row, float(p.patient["patience"]), 260.0, Color("e8643a"), 120.0)
		pb.custom_minimum_size = Vector2(120, 14)
		var b := _btn(row, game.hosp_btn(p), game.hosp_step.bind(p), 230.0, 46.0, 18)
		_style_btn(b, Color("2f8f4a"), Color(1, 1, 1, 0.3), 2, 12)


func _rebuild_portraits() -> void:
	for c in port_box.get_children():
		c.queue_free()
	for i in game.sims.size():
		var s: Node = game.sims[i]
		var b := Button.new()
		b.custom_minimum_size = Vector2(54, 54)
		b.text = str(s.info["name"]).substr(0, 1)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 28)
		b.pressed.connect(_on_portrait.bind(i))
		var mc: Color = s.mood_color()
		_style_btn(b, mc.darkened(0.2), Color("ffffff") if i == game.sel else Color(0, 0, 0, 0.5), 5 if i == game.sel else 2, 40)
		port_box.add_child(b)
	if game.sims.size() < 4:
		var pb := _btn(port_box, "+", _add_sim_pressed, 54.0, 54.0, 30)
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
		fps_label.add_theme_color_override("font_color", Color("1f9d4c"))
		fps_label.add_theme_color_override("font_outline_color", Color("1b2f4a"))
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
	pc.add_theme_stylebox_override("panel", _light_panel(16, Color("ffb84a"), 3))
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	toast_box.add_child(pc)
	var l := _label(pc, t, 20)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := pc.create_tween()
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


func on_level() -> void:
	level_btn.text = "Поверх %d" % (game.world.cur_lv + 1)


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
		var bc: Color = btn_cols.get(mode_btns[k], Color("3d9bff"))
		var fillc: Color = bc if on else bc.lerp(Color("c9d3e3"), 0.5)
		_style_btn(mode_btns[k], fillc, Color.WHITE if on else bc.darkened(0.15), 4 if on else 2, 16)
	build_panel.visible = m == "build"
	bottom_layer.offset_bottom = -76 if m == "build" else -10
	buy_bar.visible = m == "buy"
	live_left.visible = m == "live"
	live_right.visible = m == "live"
	if m != "live":
		act_panel.visible = false
	close_menus()
	if m == "build":
		on_tool()


func _on_grid() -> void:
	game.toggle_grid()


func on_place(on: bool) -> void:
	place_bar.visible = on
	if grid_btn != null:
		grid_btn.text = "Сітка: вкл" if game.grid_snap else "Сітка: викл"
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
		_tool_btn(tools_row, str(t[0]), str(t[1]), str(t[0]) == game.tool, _pick_tool.bind(str(t[0])), false)
	_tool_btn(tools_row, "undo", "Назад", false, _on_undo, game.undo_stack.is_empty())
	for c in opts_row.get_children():
		c.queue_free()
	var tool: String = game.tool
	if tool == "room" or tool == "floor":
		for k in World.FLOOR_TYPES:
			var fd: Dictionary = World.FLOOR_TYPES[k]
			_card(opts_row, str(fd["name"]), "§%d" % int(fd["price"]), fd["color"], _pick_floor.bind(str(k)), k == game.floor_sel)
	if tool == "roof":
		for i in 4:
			_card(opts_row, str(World.ROOF_NAMES[i]), "§%d/м²" % game.COST_ROOF, Color("d9573a"), _pick_roof.bind(i), i == game.world.roof_style)
		_card(opts_row, "Висота −", "×%.1f" % game.world.roof_hm, Color("c9824a"), _roof_adj.bind("hm", -0.2), false)
		_card(opts_row, "Висота +", "×%.1f" % game.world.roof_hm, Color("c9824a"), _roof_adj.bind("hm", 0.2), false)
		_card(opts_row, "Звис −", "%.2f м" % game.world.roof_ov, Color("c9824a"), _roof_adj.bind("ov", -0.2), false)
		_card(opts_row, "Звис +", "%.2f м" % game.world.roof_ov, Color("c9824a"), _roof_adj.bind("ov", 0.2), false)
	if tool == "wallh":
		var wn := ["Низькі", "Середні", "Високі"]
		for i in 3:
			_card(opts_row, str(wn[i]), "%.1f м" % float(game.WALL_HEIGHTS[i]), Color("4f9ac9"), _wallh_sel.bind(i), game.wallh_sel == i)
	if tool == "door":
		for i in World.DOOR_FILES.size():
			_card(opts_row, "Двері %d" % (i + 1), "§%d" % game.COST_DOOR, Color("a0623a"), _pick_style.bind("door", i + 1), game.door_style == i + 1)
	if tool == "door":
		for st2 in [9, 10]:
			_card(opts_row, "Подвійні %d" % (st2 - 8), "§%d" % (game.COST_DOOR * 2), Color("a0623a"), _pick_style.bind("door", st2), game.door_style == st2)
	if tool == "window":
		var wnm := ["Мале", "Велике", "Кругле"]
		for i in World.WIN_STYLES.size():
			_card(opts_row, "Вікно: " + str(wnm[i]), "§%d" % game.COST_WINDOW, Color("3fb8ff"), _pick_style.bind("window", i + 1), game.window_style == i + 1)
	if tool == "plat":
		_card(opts_row, "Підняти", "§10/м²", Color("8a6fd0"), _plat_dir.bind(1), game.plat_dir > 0)
		_card(opts_row, "Опустити", "§10/м²", Color("8a6fd0"), _plat_dir.bind(-1), game.plat_dir < 0)
	if tool == "room" or tool == "wall" or tool == "paint":
		for i in World.WALL_COLORS.size():
			_card(opts_row, "", "", World.WALL_COLORS[i], _pick_wall_col.bind(i), i == game.wall_col_sel)
	var hints := {
		"hand": "Тягніть пальцем, щоб рухати камеру. Два пальці: масштаб, поворот і зсув",
		"room": "Проведіть пальцем по землі: кімната зі стінами й підлогою. Стіна §20/м",
		"wall": "Проведіть вздовж лінії сітки. §20 за метр",
		"floor": "Проведіть, щоб покрити підлогу",
		"roof": "Оберіть стиль, висоту й звис і проведіть по будинку: дах §15/м². Дах видно в режимі «Стіни: повні»",
		"plat": "Проведіть по підлозі: піднімає (до 3 сходинок по 0,2 м) або опускає. Для подіумів і фундаменту",
		"wallh": "Оберіть висоту й проведіть по кімнаті: стіни навколо змінюють висоту. Високі — лише на верхньому поверсі",
		"door": "Двері окремий об'єкт: торкніться стіни в потрібному місці (крок 0.25 м). Сім відчиняє їх сама",
		"window": "Вікно ставиться в будь-яке місце стіни, крок 0.25 м",
		"arch": "Торкніться стіни: арка §40",
		"column": "Торкніться точки сітки: колона §40. Проведіть лінію — колони через кожні 2 м (для веранди: підлога + колони + дах)",
		"paint": "Торкніться стіни: колір §5",
		"erase": "Проведіть, щоб стерти стіни, підлогу й меблі (повернеться частина грошей)",
	}
	cost_label.text = str(hints.get(tool, ""))


func _tool_btn(parent: Node, kind: String, text: String, on: bool, cb: Callable, disabled: bool) -> void:
	var b := Button.new()
	b.custom_minimum_size = Vector2(62, 54)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	b.disabled = disabled
	var tc := Color(str(TOOL_COL.get(kind, "3d9bff")))
	_style_btn(b, Color("ffe6bf") if on else Color("eef4ff"), Color("ff9f43") if on else Color("b5c9ea"), 3, 12)
	parent.add_child(b)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(cc)
	cc.add_child(Icon.make(kind, 28.0, tc, Color.WHITE, true))
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", Color("27415f"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.clip_text = true
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	if disabled:
		b.modulate = Color(1, 1, 1, 0.5)


func _card(parent: Node, text: String, price: String, col: Color, cb: Callable, on: bool) -> void:
	var b := Button.new()
	b.custom_minimum_size = Vector2(62 if text != "" else 38, 52 if text != "" else 38)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	_style_btn(b, col, Color("ffffff") if on else Color(0, 0, 0, 0.55), 4 if on else 2, 10)
	parent.add_child(b)
	if text != "":
		var l := Label.new()
		l.text = text + "\n" + price
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		l.add_theme_font_size_override("font_size", 12)
		l.add_theme_color_override("font_color", Color.WHITE)
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 5)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)


func _on_undo() -> void:
	game.undo()


func _pick_tool(t: String) -> void:
	game.set_tool(t)


func _pick_style(kind: String, i: int) -> void:
	if kind == "door":
		game.door_style = i
	else:
		game.window_style = i
	on_tool()


func _wallh_sel(i: int) -> void:
	game.wallh_sel = i
	on_tool()


func _plat_dir(d: int) -> void:
	game.plat_dir = d
	on_tool()


func _roof_adj(what: String, d: float) -> void:
	if what == "hm":
		game.world.roof_hm = clampf(game.world.roof_hm + d, 0.4, 2.0)
	else:
		game.world.roof_ov = clampf(game.world.roof_ov + d, 0.05, 1.45)
	on_tool()


func _pick_roof(i: int) -> void:
	game.world.roof_style = i
	on_tool()


func _pick_floor(k: String) -> void:
	game.floor_sel = k
	on_tool()


func _pick_wall_col(i: int) -> void:
	game.wall_col_sel = i
	on_tool()


# ============================================================ СПЛИВАЮЧІ МЕНЮ

func close_menus() -> void:
	popup.visible = false
	close_pie()


func close_menus_popup_only() -> void:
	popup.visible = false


func close_pie() -> void:
	if pie_layer != null and is_instance_valid(pie_layer):
		pie_layer.queue_free()
	pie_layer = null


func _pie_back_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
		close_pie()
	elif ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed:
		close_pie()


func _pill(text: String, cb: Callable, enabled: bool, accent := false) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 16)
	b.custom_minimum_size = Vector2(0, 32)
	var fill := Color(0.97, 0.98, 0.99, 0.97)
	if accent:
		fill = Color("dfe9f5")
	for st in ["normal", "hover", "pressed", "disabled"]:
		var c := fill
		if st == "pressed":
			c = Color("bfe3b4")
		elif st == "disabled":
			c = Color(0.82, 0.84, 0.87, 0.9)
		var sbx := _sb(c, Color(0.62, 0.68, 0.76, 1), 2, 16)
		sbx.set_content_margin_all(5)
		sbx.content_margin_left = 14
		sbx.content_margin_right = 14
		b.add_theme_stylebox_override(st, sbx)
	b.add_theme_color_override("font_color", Color("23405f"))
	b.add_theme_color_override("font_disabled_color", Color("8a929c"))
	b.add_theme_color_override("font_pressed_color", Color("23405f"))
	b.add_theme_color_override("font_hover_color", Color("23405f"))
	b.disabled = not enabled
	b.pressed.connect(cb)
	return b


## Меню-«бульбашки» навколо точки у світі, як коло взаємодій у Sims 4.
## items: [[текст, Callable, активна(bool)], ...]
func _pie(title: String, items: Array, wpos: Vector3) -> void:
	close_pie()
	close_menus_popup_only()
	pie_layer = Control.new()
	pie_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(pie_layer)
	var back := ColorRect.new()
	back.color = Color(0, 0, 0, 0.14)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_STOP
	back.gui_input.connect(_pie_back_input)
	pie_layer.add_child(back)
	var sp: Vector2 = game.cam.unproject_position(wpos)
	var vs := size
	var step := 38.0
	var rows := int(ceil(float(items.size()) / 2.0))
	var cy := clampf(sp.y - 20.0, 60.0 + float(rows) * step * 0.5, vs.y - 70.0 - float(rows) * step * 0.5)
	var top_y := cy - float(rows) * step * 0.5
	var tt := _pill(title, close_pie, true, true)
	tt.disabled = false
	pie_layer.add_child(tt)
	tt.position = Vector2(clampf(sp.x - float(title.length()) * 4.5 - 14.0, 8.0, vs.x - 200.0), maxf(top_y - 42.0, 6.0))
	for i in items.size():
		var it: Array = items[i]
		var col := i % 2
		var row := i / 2
		var b := _pill(str(it[0]), it[1], bool(it[2]))
		pie_layer.add_child(b)
		var w := float(str(it[0]).length()) * 9.0 + 34.0
		var yy := top_y + float(row) * step
		var xx := sp.x + 34.0 + float(row % 2) * 14.0 if col == 0 else sp.x - 34.0 - w - float(row % 2) * 14.0
		b.position = Vector2(clampf(xx, 6.0, vs.x - w - 6.0), yy)


func _popup_clear(title: String) -> void:
	for c in popup_body.get_children():
		c.queue_free()
		popup_body.remove_child(c)
	var l := _label(popup_body, title, 22)
	l.add_theme_color_override("font_color", Color("ee6c12"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.visible = true


func show_action_menu(f: Furn) -> void:
	var s: Node = _s()
	var acts: Array = Data.furn_actions(f.id)
	if acts.is_empty():
		toast("%s: тут нічого робити" % str(Catalog.info(f.id)["name"]))
		return
	var items: Array = []
	for a in acts:
		if not game.action_ok(f, str(a)):
			continue
		var ad: Dictionary = Data.ACTIONS[a]
		var an := "%s (%d хв)" % [str(ad["name"]), int(ad["min"])]
		if str(a).begins_with("sow_"):
			an = "%s (§%d)" % [str(ad["name"]), int(Data.CROPS[str(a).substr(4)]["seed"])]
		items.append([an, _do_action.bind(str(a), f), not (s == null or s.away)])
	if f.id == "garden_bed":
		items.append(["Стан: %s" % game.crop_status(f), _noop, true])
	if f.id == "orange_tree":
		items.append(["Стан: %s" % game.tree_status(f), _noop, true])
	var wp := Vector3(float(f.x0) + 0.5, 1.0 + f.y, float(f.z0) + 0.5)
	if f.node != null and is_instance_valid(f.node):
		wp = f.node.global_position + Vector3(0, 0.9, 0)
	_pie(str(Catalog.info(f.id)["name"]), items, wp)


func _noop() -> void:
	pass


func _sell(kind: String) -> void:
	game.sell_goods(kind)
	close_menus()
	show_sim_info()


func _do_action(aid: String, f: Furn) -> void:
	close_menus()
	game.command_action(_s(), aid, f)


func show_social_menu(target: Node3D) -> void:
	social_target = target
	social_cat = -1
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
	var items: Array = []
	if str(t.stage()) == "baby":
		social_cat = 3
	if social_cat < 0:
		for ci in Data.SOCIAL_MENU:
			var cn: int = int(ci)
			items.append([str(Data.SOCIAL_CATS[cn]), _social_cat.bind(cn), cn != 1 or str(t.stage()) == "adult"])
	else:
		for sid in Data.SOCIAL:
			var sd: Dictionary = Data.SOCIAL[sid]
			if int(sd["cat"]) != social_cat:
				continue
			var avail: bool = game.social_available(s, t, str(sid))
			var txt := str(sd["name"])
			if not avail:
				if int(sd["need_fr"]) > -100 and int(r["fr"]) < int(sd["need_fr"]):
					txt += " (дружба %d+)" % int(sd["need_fr"])
				elif int(sd["need_ro"]) > 0 and int(r["ro"]) < int(sd["need_ro"]):
					txt += " (романтика %d+)" % int(sd["need_ro"])
			items.append([txt, _do_social.bind(str(sid)), avail and not s.away])
		if social_cat != 3:
			items.append(["< Назад", _social_cat.bind(-1), true])
	_pie("%s · дружба %d, романтика %d" % [str(t.info["name"]), int(r["fr"]), int(r["ro"])], items, t.global_position + Vector3(0, 1.0, 0))


## Меню особистих дій: тап по своєму активному персонажу.
var self_cat := ""


func show_self_menu() -> void:
	self_cat = ""
	_self_refresh()


func _self_refresh() -> void:
	var s: Node = _s()
	if s == null:
		return
	var items: Array = []
	var ok: bool = not s.away and not s.is_ghost() and str(s.stage()) != "baby"
	if self_cat == "":
		for c in Data.SELF_CATS:
			items.append([str(c[1]), _self_cat.bind(str(c[0])), ok])
		items.append(["Особа", _self_info, true])
	else:
		for aid in Data.ACTIONS:
			var ad: Dictionary = Data.ACTIONS[aid]
			if str(ad.get("free", "")) != self_cat:
				continue
			items.append(["%s (%d хв)" % [str(ad["name"]), int(ad["min"])], _do_self.bind(str(aid)), ok])
		items.append(["< Назад", _self_cat.bind(""), true])
	_pie(str(s.info["name"]), items, s.global_position + Vector3(0, 1.0, 0))


func _self_info() -> void:
	close_menus()
	show_sim_info()


func _self_cat(c: String) -> void:
	self_cat = c
	_self_refresh()


func _do_self(aid: String) -> void:
	close_menus()
	game.command_self(_s(), aid)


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
	dim.color = Color(0.1, 0.2, 0.35, 0.5)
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
		panel.add_theme_stylebox_override("panel", _light_panel(30, Color("4fb3ff"), 5))
	else:
		panel.add_theme_stylebox_override("panel", _light_panel(26, Color("4fb3ff"), 5))
	var mg := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		mg.add_theme_constant_override("margin_" + side, 22)
	panel.add_child(mg)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	mg.add_child(v)
	var t := _label(v, title, 32)
	t.add_theme_color_override("font_color", Color("ee6c12"))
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
	pb.add_theme_stylebox_override("background", _sb(Color("dbe5f2"), Color("b5c4da"), 2, 8))
	pb.add_theme_stylebox_override("fill", _sb(col, Color(0, 0, 0, 0), 0, 8))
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
	if Data.EMO_INFO.has(str(s.emotion())):
		_label(body, str(Data.EMO_INFO[str(s.emotion())]), 18)
	if not s.buffs.is_empty():
		var bl: Array = []
		for b in s.buffs:
			bl.append("%s (%+d)" % [str(b["t"]), int(b["v"])])
		_label(body, "Настрій: " + ", ".join(PackedStringArray(bl)), 19)
	var stg: String = str(s.stage())
	if stg != "adult":
		var left := float(Data.STAGE_AT[stg]) - float(s.age_min)
		_label(body, "Етап: %s (до наступного ≈ %.1f дн.) · успішність у школі: %d" % [str(Data.STAGE_NAMES[stg]), left / 1440.0, int(s.info.get("grade", 50.0))] if stg != "baby" else "Етап: Немовля (до наступного ≈ %.1f дн.)" % (left / 1440.0), 20)
	if str(s.info.get("spouse", "")) != "":
		_label(body, "💍 У шлюбі з: %s" % str(s.info["spouse"]), 20)
	if s.is_ghost():
		_label(body, "👻 Привид", 22)
		_btn(modal_footer, "Відпустити привида", game.release_ghost.bind(s), 260.0, 54.0, 20)
	_label(body, game.pantry_text(), 20)
	_label(body, game.collection_text(), 18)
	if int(game.pantry.get("fish", 0)) > 0:
		_btn(modal_footer, "Продати рибу (§%d)" % int(round(float(game.pantry.get("fish_val", 0.0)))), _sell.bind("fish"), 260.0, 54.0, 20)
	if int(game.pantry.get("orange", 0)) > 0:
		_btn(modal_footer, "Продати апельсини (§%d)" % (int(game.pantry.get("orange", 0)) * Data.ORANGE_PRICE), _sell.bind("orange"), 260.0, 54.0, 20)
	if int(game.pantry.get("veg", 0)) > 0:
		_btn(modal_footer, "Продати овочі (§%d)" % (int(game.pantry.get("veg", 0)) * Data.VEG_PRICE), _sell.bind("veg"), 260.0, 54.0, 20)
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
			_label(body, "Мрію здійснено!", 20).add_theme_color_override("font_color", Color("1f9d4c"))
	_label(body, "Навички", 26).add_theme_color_override("font_color", Color("ee6c12"))
	for k in Data.SKILLS:
		var row2 := HBoxContainer.new()
		row2.add_theme_constant_override("separation", 12)
		body.add_child(row2)
		var nl := _label(row2, "%s  рівень %d" % [str(Data.SKILLS[k]), s.level(str(k))], 22)
		nl.custom_minimum_size = Vector2(300, 0)
		var lv: int = s.level(str(k))
		_bar(row2, float(s.skill_xp[k]), Data.xp_needed(lv), Color("4aa8e8"), 360.0)
	_label(body, "Потреби", 26).add_theme_color_override("font_color", Color("ee6c12"))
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
	_label(body, "Взуття", 22)
	var r4 := HFlowContainer.new()
	r4.add_theme_constant_override("h_separation", 8)
	body.add_child(r4)
	for i in Data.SHOE_COLORS.size():
		_swatch(r4, Data.SHOE_COLORS[i], _set_look.bind(s, "shoes", i), int(s.info.get("shoes", 0)) == i, 52.0)
	_label(body, "Аксесуар на голову", 22)
	var r5 := HFlowContainer.new()
	r5.add_theme_constant_override("h_separation", 8)
	body.add_child(r5)
	for i in Data.HEAD_ACCS.size():
		_btn(r5, str(Data.HEAD_ACCS[i]), _set_look.bind(s, "acc_h", i), 0.0, 48.0, 18)
	_label(body, "Аксесуар на тіло", 22)
	var r6 := HFlowContainer.new()
	r6.add_theme_constant_override("h_separation", 8)
	body.add_child(r6)
	for i in Data.BODY_ACCS.size():
		_btn(r6, str(Data.BODY_ACCS[i]), _set_look.bind(s, "acc_b", i), 0.0, 48.0, 18)
	_label(body, "Фігура", 22)
	for bd in Data.BODY_SLIDERS:
		var key := str(bd[0])
		var hb := HBoxContainer.new()
		body.add_child(hb)
		var l := Label.new()
		l.text = str(bd[1])
		l.custom_minimum_size = Vector2(120, 0)
		l.add_theme_font_size_override("font_size", 20)
		hb.add_child(l)
		var sl := HSlider.new()
		sl.min_value = -1.0
		sl.max_value = 1.0
		sl.step = 0.05
		sl.value = float(s.info.get(key, 0.0))
		sl.custom_minimum_size = Vector2(300, 44)
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.focus_mode = Control.FOCUS_NONE
		sl.value_changed.connect(func(v: float) -> void:
			s.info[key] = v
			s.apply_look())
		hb.add_child(sl)


func show_recipes(s: Node, f: Furn) -> void:
	var body := _open_modal("Що готувати? — %s" % str(s.info["name"]))
	_label(body, "%s · навичка готування: %d" % [game.pantry_text(), s.level("cooking")], 20)
	_label(body, "Якщо навичка нижча за рівень страви, вона може підгоріти.", 18)
	for r in Data.RECIPES:
		var need: Array = []
		if int(r["veg"]) > 0:
			need.append("овочі ×%d" % int(r["veg"]))
		if int(r["fish"]) > 0:
			need.append("риба ×%d" % int(r["fish"]))
		if int(r.get("orange", 0)) > 0:
			need.append("апельсини ×%d" % int(r["orange"]))
		var chance := int(round(game.recipe_chance(s, r) * 100.0))
		var has: bool = game.recipe_has(r)
		var txt := "%s  (рівень %d, %s, успіх %d%%)" % [str(r["name"]), int(r["lvl"]), ", ".join(need) if not need.is_empty() else "без продуктів", chance]
		var b := _btn(body, txt, game.cook_order.bind(s, f, str(r["id"])), 0.0, 56.0, 20)
		b.disabled = not has
		if has and chance < 50:
			_style_btn(b, Color("c9824a"), Color(1, 1, 1, 0.3), 2, 12)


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
	var home_m: bool = str(cd2.get("mode", "away")) == "home"
	var hosp_m: bool = str(cd2.get("mode", "away")) == "hospital"
	_label(body, "Графік: Пн–Пт, %02d:00–%02d:00 · %s" % [int(cd2.get("start", 9)), int(cd2.get("start", 9)) + int(cd2.get("hours", 8)), ("робота вдома: треба виконати %d занять «%s» за зміну" % [3 + lv, str(Data.SKILLS[str(cd2["skill"])])]) if home_m else ("робота в лікарні «Здоров\'я»: приймайте, оглядайте й лікуйте пацієнтів" if hosp_m else "виїзна: сім їде на весь день")], 19)
	_label(body, "Успішність у роботі", 20)
	_bar(body, float(s.career["perf"]), 100.0, Color("ff9f43"), 500.0)
	if lv < levels.size() - 1:
		var nx: Dictionary = levels[lv + 1]
		_label(body, "Наступна посада: %s — потрібен %d рівень навички «%s» (у вас %d)" % [str(nx["t"]), int(nx["req"]), str(Data.SKILLS[str(cd2["skill"])]), s.level(str(cd2["skill"]))], 19)
	_label(body, "Завдання на сьогодні", 26).add_theme_color_override("font_color", Color("ee6c12"))
	for t in (s.career["tasks"] as Array):
		var done: bool = int(t["prog"]) >= int(t["need"])
		var tl := _label(body, "%s  %d/%d" % [str(t["text"]), mini(int(t["prog"]), int(t["need"])), int(t["need"])], 21)
		if done:
			tl.add_theme_color_override("font_color", Color("1f9d4c"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	var wb := _btn(row, "Почати зміну" if home_m else ("У лікарню" if hosp_m else "Йти на роботу"), _go_work, 260.0, 58.0, 23)
	wb.disabled = s.away or s.career.has("shift") or s.career.has("hshift") or game.weekday() >= 5 or int(s.career.get("last_day", -1)) == game.day()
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
		_label(row, ("дружба %d, романтика %d%s" % [int(r["fr"]), int(r["ro"]), " 💍" if bool(r.get("married", false)) else ""]) if known else "не знайомі", 19).custom_minimum_size = Vector2(250, 0)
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
		_label(body, "Родина", 26).add_theme_color_override("font_color", Color("ee6c12"))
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
	game.open_map_loading()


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
	var fb := _btn(body, "Фінанси й рахунки" + (" ⚠" if not game.bill.is_empty() else ""), show_finance, 500.0, 60.0, 24)
	fb.disabled = false
	_btn(body, "Налаштування", show_settings, 500.0, 60.0, 24)
	_btn(body, "Зберегти й вийти в меню", _menu_exit, 500.0, 60.0, 24)


func show_finance() -> void:
	var body := _open_modal("Фінанси й рахунки")
	_label(body, "Баланс: §%d" % game.money, 26)
	if game.bill.is_empty():
		_label(body, "Поточних рахунків немає", 20)
	else:
		var b: Dictionary = game.bill
		var late: bool = bool(b.get("late", false))
		_label(body, "Рахунок: §%d · сплатити до дня %d%s" % [int(b["total"]), int(b["due"]), " · ПРОСТРОЧЕНО" if late else ""], 22).add_theme_color_override("font_color", Color("e8574a") if late else Color("ee6c12"))
		for it in (b["items"] as Array):
			_label(body, "  %s: §%d" % [str(it[0]), int(it[1])], 18)
		var pb := _btn(modal_footer, "Сплатити §%d" % int(b["total"]), _pay_bill_ui, 260.0, 54.0, 22)
		pb.disabled = game.money < int(b["total"])
	if game.power_off:
		_label(body, "💡 Електрику відключено за борги", 20).add_theme_color_override("font_color", Color("e8574a"))
	_label(body, "Наступний рахунок (орієнтовно) — день %d:" % (((game.day() - 1) / game.BILL_EVERY + 1) * game.BILL_EVERY + 1), 20)
	var tot := 0
	for it in game.bill_preview():
		tot += int(it[1])
		_label(body, "  %s: §%d" % [str(it[0]), int(it[1])], 18)
	_label(body, "  Разом ≈ §%d · вартість майна §%d" % [tot, game.property_value()], 18)
	_btn(modal_footer, "Автоплатіж: %s" % ("увімк." if game.auto_pay else "вимк."), _toggle_autopay, 260.0, 54.0, 20)
	if not game.bill_hist.is_empty():
		_label(body, "Історія:", 20)
		for hrow in game.bill_hist:
			_label(body, "  день %d: §%d%s" % [int(hrow[0]), int(hrow[1]), " (з пенею)" if bool(hrow[2]) else ""], 17)


func _pay_bill_ui() -> void:
	game.pay_bill()
	show_finance()


func _toggle_autopay() -> void:
	game.auto_pay = not game.auto_pay
	show_finance()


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
	_label(body, "Гра", 26)
	_slider(body, "Швидкість часу", 0.5, 3.0, 0.25, st.time_speed, "time_speed")
	_slider(body, "Швидкість потреб (голод, сон…)", 0.25, 2.0, 0.25, st.need_rate, "need_rate")
	_check(body, "Автономія персонажів", st.autonomy, "autonomy")
	_check(body, "Бульбашки бажань над персонажем", st.show_bubbles, "show_bubbles")
	_check(body, "Дощ у погоді", st.rain_on, "rain_on")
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

var shop_query := ""
var shop_sort := 0
var shop_grid: GridContainer
var thumbs: Node


func open_shop() -> void:
	if thumbs == null:
		thumbs = ThumbMaker.new()
		add_child(thumbs)
	thumbs.queue.clear()
	var body := _open_modal("Планшет · Каталог", true)
	(body.get_parent() as ScrollContainer).vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	var money := _label(row, "Гроші: §%d" % int(game.money), 26)
	money.add_theme_color_override("font_color", Color("1f9d4c"))
	var se := LineEdit.new()
	se.placeholder_text = "Пошук…"
	se.text = shop_query
	se.custom_minimum_size = Vector2(300, 48)
	se.clear_button_enabled = true
	se.add_theme_font_size_override("font_size", 22)
	se.add_theme_color_override("font_color", Color("27415f"))
	se.add_theme_stylebox_override("normal", _sb(Color.WHITE, Color("4fb3ff"), 3, 14))
	se.add_theme_stylebox_override("focus", _sb(Color.WHITE, Color("ff9f43"), 3, 14))
	se.text_changed.connect(_shop_search)
	row.add_child(se)
	var sb := _btn(row, ["Сортування: за списком", "Сортування: ціна ↑", "Сортування: ціна ↓", "Сортування: назва"][shop_sort], _shop_sort_next, 300.0, 48.0, 19)
	_style_btn(sb, Color("4fb3ff"), Color(1, 1, 1, 0.3), 2, 14)
	var main := HBoxContainer.new()
	main.add_theme_constant_override("separation", 14)
	body.add_child(main)
	var side_sc := ScrollContainer.new()
	side_sc.custom_minimum_size = Vector2(226, 330)
	side_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main.add_child(side_sc)
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(210, 0)
	side.add_theme_constant_override("separation", 6)
	side_sc.add_child(side)
	var grid_sc := ScrollContainer.new()
	grid_sc.custom_minimum_size = Vector2(800, 330)
	grid_sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main.add_child(grid_sc)
	for cat in Catalog.CATEGORIES:
		if cat == "Двері й штори":
			continue
		var cb := _btn(side, cat, _set_cat.bind(cat), 210.0, 44.0, 19)
		var on: bool = cat == shop_cat
		_style_btn(cb, Color("ff9f43") if on else Color("8fb8e8"), Color(1, 1, 1, 0.35), 2, 14)
	shop_grid = GridContainer.new()
	shop_grid.columns = 4
	shop_grid.add_theme_constant_override("h_separation", 10)
	shop_grid.add_theme_constant_override("v_separation", 10)
	grid_sc.add_child(shop_grid)
	_shop_fill()


func _shop_ids() -> Array:
	var out: Array = []
	var q := shop_query.strip_edges().to_lower()
	for id in Catalog.SHOP_ORDER:
		if Catalog.mount_kind(id) != "":
			continue
		if shop_cat != "Усі" and Catalog.category(id) != shop_cat:
			continue
		if q != "":
			var nm := str(Catalog.info(id)["name"]).to_lower()
			if not (nm.contains(q) or Catalog.category(id).to_lower().contains(q)):
				continue
		out.append(id)
	if shop_sort == 1:
		out.sort_custom(func(a, b): return int(Catalog.info(a)["price"]) < int(Catalog.info(b)["price"]))
	elif shop_sort == 2:
		out.sort_custom(func(a, b): return int(Catalog.info(a)["price"]) > int(Catalog.info(b)["price"]))
	elif shop_sort == 3:
		out.sort_custom(func(a, b): return str(Catalog.info(a)["name"]) < str(Catalog.info(b)["name"]))
	return out


func _shop_fill() -> void:
	if shop_grid == null or not is_instance_valid(shop_grid):
		return
	thumbs.queue.clear()
	for c in shop_grid.get_children():
		c.queue_free()
	var ids := _shop_ids()
	if ids.is_empty():
		_label(shop_grid, "Нічого не знайдено", 22)
		return
	for id in ids:
		_shop_card(shop_grid, id)


func _shop_search(txt: String) -> void:
	shop_query = txt
	_shop_fill()


func _shop_sort_next() -> void:
	shop_sort = (shop_sort + 1) % 4
	open_shop()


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
	_style_btn(b, Color("ffffff"), Color("4fb3ff"), 3, 20)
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
	var ctex: Texture2D = ThumbMaker.cached(id)
	if ctex != null or id != "stairs":
		var tr := TextureRect.new()
		tr.texture = ctex
		if ctex == null:
			thumbs.request(id, tr)
		tr.custom_minimum_size = Vector2(0, 120)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tr)
	elif Catalog.is_wall_item(id):
		var wk := "star"
		if id.begins_with("mirror"):
			wk = "mirror"
		elif id.begins_with("clock"):
			wk = "clock"
		elif id.begins_with("sconce"):
			wk = "sconce"
		elif id.begins_with("picture"):
			wk = "picture"
		elif id.begins_with("curtain"):
			wk = "curtain"
		var wc := CenterContainer.new()
		wc.custom_minimum_size = Vector2(0, 120)
		wc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wc.add_child(Icon.make(wk, 84.0, Color("4fb3ff"), Color.WHITE, true))
		v.add_child(wc)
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
	pr.add_theme_color_override("font_color", Color("1f9d4c"))
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _buy(id: String) -> void:
	_close_modal()
	game.start_place(id)
