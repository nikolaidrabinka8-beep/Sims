extends Control
## Інтерфейс карти міста: заголовок, картка ділянки, кнопки.

const Town = preload("res://scripts/town.gd")
const Data = preload("res://scripts/data.gd")

var game: Node
var sel := ""
var money_lbl: Label
var name_lbl: Label
var desc_lbl: Label
var price_lbl: Label
var go_btn: Button
var hint_lbl: Label
var card: PanelContainer
var npc_sel := ""
var inv_btn: Button
var ev_btn: Button
var event_lbl: Label


func _sb(fill: Color, radius := 16, border := Color(1, 1, 1, 0.2)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(12)
	return s


func _lp(border: Color) -> StyleBoxFlat:
	var s := _sb(Color("f7faff"), 18, border)
	s.set_border_width_all(3)
	s.shadow_color = Color(0, 0, 0, 0.28)
	s.shadow_size = 6
	return s


func _btn(parent: Node, text: String, cb: Callable, w: float, h: float, fs: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w * 0.8, h * 0.8)
	b.focus_mode = Control.FOCUS_NONE
	for cn in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		b.add_theme_color_override(cn, Color.WHITE)
	b.add_theme_font_size_override("font_size", int(float(fs) * 0.8))
	b.pressed.connect(cb)
	for st in ["normal", "hover", "pressed", "disabled"]:
		var c := Color("3d9bff")
		if st == "pressed":
			c = Color("78bbff")
		elif st == "disabled":
			c = Color("aab4c4")
		b.add_theme_stylebox_override(st, _sb(c, 14, Color("1f6fd0")))
	parent.add_child(b)
	return b


func _lbl(parent: Node, text: String, fs: int, col := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", int(float(fs) * 0.8))
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _ready() -> void:
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	size = get_viewport_rect().size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vs := size
	# верхня смуга
	var top := PanelContainer.new()
	top.add_theme_stylebox_override("panel", _lp(Color("4fb3ff")))
	top.position = Vector2(12, 8)
	top.size = Vector2(vs.x - 24.0, 10.0)
	add_child(top)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	top.add_child(hb)
	var t := _lbl(hb, "Карта міста «Тихе життя»", 26, Color("ee6c12"))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	event_lbl = _lbl(hb, "", 22, Color("c2410c"))
	money_lbl = _lbl(hb, "", 26, Color("1f9d4c"))
	_btn(hb, "Назад", _back, 140.0, 52.0, 24)
	# картка ділянки
	card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", _lp(Color("ff9f43")))
	card.size = Vector2(minf(vs.x - 24.0, 520.0), 10.0)
	card.position = Vector2(12, vs.y - 172.0)
	add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)
	name_lbl = _lbl(v, "", 30, Color("ee6c12"))
	desc_lbl = _lbl(v, "", 21, Color("27415f"))
	desc_lbl.clip_text = true
	desc_lbl.custom_minimum_size = Vector2(480, 0)
	price_lbl = _lbl(v, "", 24, Color("1f9d4c"))
	hint_lbl = _lbl(v, "", 20, Color("5d7390"))
	hint_lbl.clip_text = true
	hint_lbl.custom_minimum_size = Vector2(480, 0)
	go_btn = _btn(v, "", _go, 0.0, 64.0, 26)
	inv_btn = _btn(v, "Запросити в гості", _invite_npc, 0.0, 56.0, 22)
	inv_btn.visible = false
	ev_btn = _btn(v, "Покликати на свято", _invite_event, 0.0, 56.0, 22)
	ev_btn.visible = false
	select("")


func refresh_money() -> void:
	money_lbl.text = "§%d" % int(game.money)
	var ev: Dictionary = game.current_event()
	event_lbl.text = ("%s %s" % [str(ev["emoji"]), str(ev["name"])]) if not ev.is_empty() else ""


func show_npc(nm: String) -> void:
	sel = ""
	npc_sel = nm
	if game.town3d != null:
		game.town3d.select_lot("")
	refresh_money()
	var bio := ""
	for nb in Data.NEIGHBORS:
		if str(nb["name"]) == nm:
			bio = str(nb["bio"])
	var r: Dictionary = game.get_rel(game.sims[game.sel], nm)
	name_lbl.text = nm
	desc_lbl.text = bio
	price_lbl.text = ("Дружба %d, романтика %d" % [int(r["fr"]), int(r["ro"])]) if bool(r["known"]) else "Ви ще не знайомі"
	hint_lbl.text = "Привітайтесь, а потім запросіть у гості."
	go_btn.visible = true
	go_btn.text = "Привітатися"
	go_btn.disabled = false
	inv_btn.visible = true
	inv_btn.disabled = not bool(r["known"])
	var te: Dictionary = game.today_event()
	ev_btn.visible = true
	ev_btn.disabled = te.is_empty() or not bool(r["known"])
	ev_btn.text = ("Покликати на «%s»" % str(te["name"])) if not te.is_empty() else "Сьогодні свят немає"
	_fit_card()


func _greet_npc() -> void:
	game.greet_neighbor(npc_sel)
	show_npc(npc_sel)


func _invite_event() -> void:
	game.queue_event_invite(npc_sel)
	ev_btn.disabled = true


func _invite_npc() -> void:
	game.queue_invite(npc_sel)
	inv_btn.disabled = true


func select(id: String) -> void:
	sel = id
	npc_sel = ""
	inv_btn.visible = false
	ev_btn.visible = false
	refresh_money()
	if game.town3d != null:
		game.town3d.select_lot(id)
	if id == "":
		name_lbl.text = "Оберіть місце"
		desc_lbl.text = "Торкніться ділянки або дороги."
		price_lbl.text = ""
		hint_lbl.text = "Двома пальцями: масштаб і поворот."
		go_btn.visible = false
		_fit_card()
		return
	var l := Town.lot(id)
	name_lbl.text = str(l["name"])
	desc_lbl.text = "%s · %d×%d м" % [str(Town.KIND_NAMES.get(str(l["kind"]), "")), int(l["w"]), int(l["h"])]
	go_btn.visible = true
	var here: bool = id == game.cur_lot
	if Town.is_home(l):
		if game.owned.has(id):
			price_lbl.text = "Ваша ділянка"
			go_btn.text = "Іти й зайти додому"
			go_btn.disabled = false
		else:
			var pr := int(l["price"])
			price_lbl.text = "Ціна: §%d" % pr
			go_btn.text = "Купити й зайти (§%d)" % pr
			go_btn.disabled = int(game.money) < pr
			if go_btn.disabled:
				price_lbl.text += " — не вистачає коштів"
	else:
		price_lbl.text = "Вхід вільний"
		go_btn.text = "Іти й зайти"
		go_btn.disabled = false
	if here:
		hint_lbl.text = "Ви зараз тут. Можна повернутися на ділянку."
	else:
		hint_lbl.text = str(l["desc"])
	_fit_card()


func _fit_card() -> void:
	card.size = Vector2(minf(size.x - 24.0, 520.0), 10.0)
	card.position = Vector2(12.0, size.y - card.get_combined_minimum_size().y - 10.0)


func _go() -> void:
	if npc_sel != "":
		_greet_npc()
		return
	if sel == "":
		return
	game.map_walk_to(sel)
	go_btn.disabled = true
	hint_lbl.text = "Йдемо…"


func _back() -> void:
	game.close_map()
