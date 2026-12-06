extends Node
## Екран запуску з перевіркою оновлень: шукає новіший реліз, качає пакет із відображенням прогресу.

const Version = preload("res://scripts/version.gd")

var _http: HTTPRequest
var _url := ""
var _tag := 0
var _cl: CanvasLayer
var _status: Label
var _bar: ProgressBar
var _btns: HBoxContainer
var _phase := "check"
var _t := 0.0


func check(parent: Node) -> void:
	if DisplayServer.get_name() == "headless" or Version.BUILD <= 0:
		return
	parent.add_child(self)
	_build_ui()
	_http = HTTPRequest.new()
	_http.timeout = 8.0
	add_child(_http)
	_http.request_completed.connect(_done)
	if _http.request("https://api.github.com/repos/%s/releases/latest" % Version.REPO, ["User-Agent: tyche-zhyttia"]) != OK:
		_close()


func _build_ui() -> void:
	_cl = CanvasLayer.new()
	_cl.layer = 100
	add_child(_cl)
	var bg := ColorRect.new()
	bg.color = Color("2f86c4")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cl.add_child(bg)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.add_child(cc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 20)
	vb.custom_minimum_size = Vector2(640, 0)
	cc.add_child(vb)
	var title := Label.new()
	title.text = "Тихе життя"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Color.WHITE)
	vb.add_child(title)
	_status = Label.new()
	_status.text = "Перевірка оновлень…"
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD
	_status.add_theme_font_size_override("font_size", 28)
	_status.add_theme_color_override("font_color", Color.WHITE)
	vb.add_child(_status)
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(0, 22)
	_bar.show_percentage = false
	_bar.max_value = 1.0
	vb.add_child(_bar)
	_btns = HBoxContainer.new()
	_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	_btns.add_theme_constant_override("separation", 18)
	vb.add_child(_btns)


func _process(dt: float) -> void:
	_t += dt
	if _bar == null:
		return
	if _phase == "check":
		_bar.value = fmod(_t * 0.6, 1.0)
	elif _phase == "download" and _http != null:
		var total := _http.get_body_size()
		_bar.value = float(_http.get_downloaded_bytes()) / float(total) if total > 0 else fmod(_t * 0.6, 1.0)
		_status.text = "Завантаження оновлення (збірка %d)… %d%%" % [_tag, int(_bar.value * 100.0)] if total > 0 else "Завантаження оновлення (збірка %d)…" % _tag


func _close() -> void:
	queue_free()


func _buttons(ok_text: String, on_ok: Callable) -> void:
	_phase = "ask"
	_bar.value = 1.0
	for ttl in [[ok_text, on_ok], ["Пізніше", _close]]:
		var b := Button.new()
		b.text = str(ttl[0])
		b.custom_minimum_size = Vector2(240, 80)
		b.add_theme_font_size_override("font_size", 28)
		b.pressed.connect(ttl[1] as Callable)
		_btns.add_child(b)


func _done(_res: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	if code != 200:
		_close()
		return
	var d: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(d) != TYPE_DICTIONARY:
		_close()
		return
	var tag := str((d as Dictionary).get("tag_name", "")).trim_prefix("b")
	if not tag.is_valid_int() or int(tag) <= Version.BUILD:
		_close()
		return
	_tag = int(tag)
	var pck_url := ""
	for a in (d as Dictionary).get("assets", []):
		if str(a.get("name", "")).ends_with(".apk"):
			_url = str(a.get("browser_download_url", ""))
		elif str(a.get("name", "")) == "game.pck":
			pck_url = str(a.get("browser_download_url", ""))
	var needs_apk := str((d as Dictionary).get("body", "")).contains("apk")
	if pck_url != "" and not needs_apk:
		_phase = "download"
		_status.text = "Завантаження оновлення (збірка %d)…" % _tag
		_http.request_completed.disconnect(_done)
		_http.request_completed.connect(_pck_done)
		_http.timeout = 0.0
		_http.download_file = "user://update.tmp"
		if _http.request(pck_url, ["User-Agent: tyche-zhyttia"]) != OK:
			_close()
		return
	if _url == "":
		_close()
		return
	_status.text = "Доступна нова версія (збірка %d, у тебе %d).\nЗавантаж файл і встанови його поверх — збереження залишаться." % [_tag, Version.BUILD]
	_buttons("Оновити", func() -> void: OS.shell_open(_url))


func _pck_done(_res: int, code: int, _h: PackedStringArray, _body: PackedByteArray) -> void:
	if code != 200:
		DirAccess.remove_absolute("user://update.tmp")
		_close()
		return
	DirAccess.remove_absolute("user://update.pck")
	if DirAccess.rename_absolute("user://update.tmp", "user://update.pck") != OK:
		_close()
		return
	var f := FileAccess.open("user://update.build", FileAccess.WRITE)
	f.store_string(str(_tag))
	f.close()
	_status.text = "Оновлення (збірка %d) завантажено.\nЗакрий гру й відкрий знову — нова версія підхопиться сама." % _tag
	_buttons("Закрити гру", func() -> void: get_tree().quit())
