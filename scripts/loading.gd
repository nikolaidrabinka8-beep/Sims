extends CanvasLayer
## Екран завантаження: показується, поки виконується важка дія.

const TIPS := [
	"Порада: тримайте потреби вище 30%, щоб настрій не падав.",
	"Порада: у режимі будівництва можна змінювати висоту стін кімнат.",
	"Порада: цілодобова робота псує настрій — відпочивайте.",
	"Порада: у налаштуваннях можна змінити швидкість часу.",
	"Порада: страви з малим рівнем навички можуть підгоріти.",
	"Порада: на слабкому телефоні зменште «Масштаб 3D».",
]

var bar: ProgressBar
var lab: Label


static func run(host: Node, text: String, work: Callable) -> void:
	var tree := host.get_tree()
	var ld := new()
	ld.layer = 120
	host.add_child(ld)
	ld._build(text)
	ld.bar.value = 15.0
	await tree.process_frame
	await tree.process_frame
	ld.bar.value = 55.0
	work.call()
	ld.bar.value = 100.0
	await tree.process_frame
	await tree.process_frame
	if is_instance_valid(ld):
		ld.queue_free()


func _build(text: String) -> void:
	var bg := ColorRect.new()
	bg.color = Color("14202e")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.custom_minimum_size = Vector2(520, 0)
	box.position = Vector2(-260, -70)
	box.add_theme_constant_override("separation", 16)
	bg.add_child(box)
	var t := Label.new()
	t.text = "Тихе життя"
	t.add_theme_font_size_override("font_size", 40)
	t.add_theme_color_override("font_color", Color("ffe9a8"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	lab = Label.new()
	lab.text = text
	lab.add_theme_font_size_override("font_size", 26)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(lab)
	bar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 22)
	bar.show_percentage = false
	bar.value = 0.0
	box.add_child(bar)
	var tip := Label.new()
	tip.text = TIPS[randi() % TIPS.size()]
	tip.add_theme_font_size_override("font_size", 20)
	tip.add_theme_color_override("font_color", Color("9fb4c8"))
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(tip)
