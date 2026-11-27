extends Control
## Карта міста: вибір ділянки.

const Town = preload("res://scripts/town.gd")

signal chosen(lot_id: String)
signal back

var money := 0
var owned: Array = []
var cur_lot := ""
var start_mode := false
var info_lbl: Label
var act_btn: Button
var sel := ""
var cards: Dictionary = {}


func setup(m: int, own: Array, cur: String, start: bool) -> void:
	money = m
	owned = own
	cur_lot = cur
	start_mode = start


func _sb(fill: Color, radius := 14, border := Color(1, 1, 1, 0.25)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(8)
	return s


func _kind_color(k: String) -> Color:
	match k:
		"empty":
			return Color("c9b98a")
		"ready":
			return Color("8fb8d8")
		"park":
			return Color("7fbf6a")
		"shop":
			return Color("e8a24a")
		"gym":
			return Color("d86a6a")
		"cafe":
			return Color("b98ad8")
	return Color.GRAY


func _ready() -> void:
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	size = get_viewport_rect().size
	var bg := ColorRect.new()
	bg.color = Color("16313a")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var mg := MarginContainer.new()
	mg.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		mg.add_theme_constant_override("margin_" + side, 24)
	add_child(mg)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	mg.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	var t := Label.new()
	t.text = "Оберіть, де житимете" if start_mode else "Карта міста"
	t.add_theme_font_size_override("font_size", 40)
	t.add_theme_color_override("font_color", Color("ff9f43"))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	var ml := Label.new()
	ml.text = "§%d" % money
	ml.add_theme_font_size_override("font_size", 36)
	ml.add_theme_color_override("font_color", Color("9be39b"))
	top.add_child(ml)
	var cb := Button.new()
	cb.text = "Назад" if start_mode else "Закрити"
	cb.add_theme_font_size_override("font_size", 26)
	cb.custom_minimum_size = Vector2(160, 56)
	cb.focus_mode = Control.FOCUS_NONE
	cb.pressed.connect(func() -> void: emit_signal("back"))
	top.add_child(cb)
	var map := PanelContainer.new()
	map.add_theme_stylebox_override("panel", _sb(Color("2c3a40"), 18))
	map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(map)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	map.add_child(sc)
	var gc := GridContainer.new()
	gc.columns = 4
	gc.add_theme_constant_override("h_separation", 14)
	gc.add_theme_constant_override("v_separation", 14)
	gc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(gc)
	for l in Town.LOTS:
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 170)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 22)
		b.add_theme_color_override("font_color", Color("1b1b1b"))
		b.add_theme_color_override("font_hover_color", Color("1b1b1b"))
		b.add_theme_color_override("font_pressed_color", Color("1b1b1b"))
		b.text = _card_text(l)
		var col := _kind_color(str(l["kind"]))
		b.add_theme_stylebox_override("normal", _sb(col))
		b.add_theme_stylebox_override("hover", _sb(col.lightened(0.12)))
		b.add_theme_stylebox_override("pressed", _sb(col.lightened(0.25)))
		b.pressed.connect(_select.bind(str(l["id"])))
		gc.add_child(b)
		cards[str(l["id"])] = b
	var bot := HBoxContainer.new()
	bot.add_theme_constant_override("separation", 16)
	v.add_child(bot)
	info_lbl = Label.new()
	info_lbl.text = "Торкніться ділянки, щоб побачити подробиці."
	info_lbl.add_theme_font_size_override("font_size", 26)
	info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot.add_child(info_lbl)
	act_btn = Button.new()
	act_btn.text = "—"
	act_btn.disabled = true
	act_btn.focus_mode = Control.FOCUS_NONE
	act_btn.add_theme_font_size_override("font_size", 28)
	act_btn.custom_minimum_size = Vector2(420, 70)
	act_btn.pressed.connect(_on_act)
	bot.add_child(act_btn)


func _card_text(l: Dictionary) -> String:
	var id := str(l["id"])
	var k := str(l["kind"])
	var st := ""
	if id == cur_lot and not start_mode:
		st = "● Ви тут"
	elif Town.is_home(l):
		st = "Ваша ділянка" if owned.has(id) else "§%d" % int(l["price"])
	else:
		st = "Громадська · вхід вільний"
	return "%s\n%s\n%d×%d м\n%s" % [str(l["name"]), str(Town.KIND_NAMES[k]), int(l["w"]), int(l["h"]), st]


func _select(id: String) -> void:
	sel = id
	var l := Town.lot(id)
	info_lbl.text = "%s — %s" % [str(l["name"]), str(l["desc"])]
	var home := Town.is_home(l)
	act_btn.disabled = false
	if id == cur_lot and not start_mode:
		act_btn.text = "Ви вже тут"
		act_btn.disabled = true
	elif start_mode:
		if home:
			var pr := int(l["price"])
			act_btn.text = "Купити й оселитися (§%d)" % pr
			act_btn.disabled = money < pr
		else:
			act_btn.text = "Тут не можна жити"
			act_btn.disabled = true
	elif home and not owned.has(id):
		var pr2 := int(l["price"])
		act_btn.text = "Купити й переїхати (§%d)" % pr2
		act_btn.disabled = money < pr2
	elif home:
		act_btn.text = "Переїхати"
	else:
		act_btn.text = "Піти туди"


func _on_act() -> void:
	if sel != "":
		emit_signal("chosen", sel)
