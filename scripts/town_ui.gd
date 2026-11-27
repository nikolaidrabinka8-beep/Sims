extends Control
## Інтерфейс карти міста: заголовок, картка ділянки, кнопки.

const Town = preload("res://scripts/town.gd")

var game: Node
var sel := ""
var money_lbl: Label
var name_lbl: Label
var desc_lbl: Label
var price_lbl: Label
var go_btn: Button
var hint_lbl: Label
var card: PanelContainer


func _sb(fill: Color, radius := 16, border := Color(1, 1, 1, 0.2)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(12)
	return s


func _btn(parent: Node, text: String, cb: Callable, w: float, h: float, fs: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(w, h)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", fs)
	b.pressed.connect(cb)
	for st in ["normal", "hover", "pressed", "disabled"]:
		var c := Color("2f4a6a")
		if st == "pressed":
			c = Color("4a6a94")
		elif st == "disabled":
			c = Color("23303f")
		b.add_theme_stylebox_override(st, _sb(c, 14, Color(1, 1, 1, 0.2)))
	parent.add_child(b)
	return b


func _lbl(parent: Node, text: String, fs: int, col := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	top.add_theme_stylebox_override("panel", _sb(Color(0.1, 0.13, 0.18, 0.86), 16))
	top.position = Vector2(16, 14)
	top.size = Vector2(vs.x - 32.0, 70.0)
	add_child(top)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	top.add_child(hb)
	var t := _lbl(hb, "Карта міста «Тихе життя»", 26, Color("ffe9a8"))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	money_lbl = _lbl(hb, "", 26, Color("9fe39a"))
	_btn(hb, "Назад", _back, 140.0, 52.0, 24)
	# картка ділянки
	card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", _sb(Color(0.1, 0.13, 0.18, 0.92), 18))
	card.position = Vector2(16, vs.y - 290.0)
	card.size = Vector2(vs.x - 32.0, 274.0)
	add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)
	name_lbl = _lbl(v, "", 30, Color("ffe9a8"))
	desc_lbl = _lbl(v, "", 21, Color("dfe6f0"))
	price_lbl = _lbl(v, "", 24, Color("9fe39a"))
	hint_lbl = _lbl(v, "", 20, Color("9aa6b8"))
	go_btn = _btn(v, "", _go, 0.0, 64.0, 26)
	select("")


func refresh_money() -> void:
	money_lbl.text = "§%d" % int(game.money)


func select(id: String) -> void:
	sel = id
	refresh_money()
	if game.town3d != null:
		game.town3d.select_lot(id)
	if id == "":
		name_lbl.text = "Оберіть місце"
		desc_lbl.text = "Торкніться ділянки, щоб побачити інформацію, або дороги — щоб піти туди."
		price_lbl.text = ""
		hint_lbl.text = "Крути й масштабуй карту двома пальцями."
		go_btn.visible = false
		return
	var l := Town.lot(id)
	name_lbl.text = str(l["name"])
	desc_lbl.text = "%s · %d×%d м. %s" % [str(Town.KIND_NAMES.get(str(l["kind"]), "")), int(l["w"]), int(l["h"]), str(l["desc"])]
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
		hint_lbl.text = ""


func _go() -> void:
	if sel == "":
		return
	game.map_walk_to(sel)
	go_btn.disabled = true
	hint_lbl.text = "Йдемо…"


func _back() -> void:
	game.close_map()
