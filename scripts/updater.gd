extends Node
## Перевірка нової версії: питає GitHub про останній реліз; якщо збірка новіша — пропонує оновитись.

const Version = preload("res://scripts/version.gd")

var _http: HTTPRequest
var _url := ""
var _tag := 0


func check(parent: Node) -> void:
	if DisplayServer.get_name() == "headless" or Version.BUILD <= 0:
		return
	parent.add_child(self)
	_http = HTTPRequest.new()
	_http.timeout = 8.0
	add_child(_http)
	_http.request_completed.connect(_done)
	if _http.request("https://api.github.com/repos/%s/releases/latest" % Version.REPO, ["User-Agent: tyche-zhyttia"]) != OK:
		queue_free()


func _done(_res: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	if code != 200:
		queue_free()
		return
	var d: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(d) != TYPE_DICTIONARY:
		queue_free()
		return
	var tag := str((d as Dictionary).get("tag_name", "")).trim_prefix("b")
	if not tag.is_valid_int() or int(tag) <= Version.BUILD:
		queue_free()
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
		_http.request_completed.disconnect(_done)
		_http.request_completed.connect(_pck_done)
		_http.timeout = 0.0
		_http.download_file = "user://update.tmp"
		if _http.request(pck_url, ["User-Agent: tyche-zhyttia"]) != OK:
			queue_free()
		return
	if _url == "":
		queue_free()
		return
	_show(_tag)


func _pck_done(_res: int, code: int, _h: PackedStringArray, _body: PackedByteArray) -> void:
	if code != 200:
		DirAccess.remove_absolute("user://update.tmp")
		queue_free()
		return
	DirAccess.remove_absolute("user://update.pck")
	if DirAccess.rename_absolute("user://update.tmp", "user://update.pck") != OK:
		queue_free()
		return
	var f := FileAccess.open("user://update.build", FileAccess.WRITE)
	f.store_string(str(_tag))
	f.close()
	_show_ota(_tag)


func _show_ota(nb: int) -> void:
	_dialog("Оновлення гри (збірка %d) завантажено.\nЗакрий гру й відкрий знову — нова версія підхопиться сама, переустановлювати нічого не треба." % nb, "Закрити гру", func() -> void: get_tree().quit())


func _show(nb: int) -> void:
	_dialog("Доступна нова версія гри (збірка %d, у тебе %d).\nНатисни «Оновити», завантаж файл і встанови його поверх — збереження залишаться." % [nb, Version.BUILD], "Оновити", func() -> void: OS.shell_open(_url))


func _dialog(text: String, ok_text: String, on_ok: Callable) -> void:
	var cl := CanvasLayer.new()
	cl.layer = 100
	add_child(cl)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cl.add_child(dim)
	var pc := PanelContainer.new()
	pc.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	pc.custom_minimum_size = Vector2(560, 0)
	pc.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pc.grow_vertical = Control.GROW_DIRECTION_BOTH
	dim.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 18)
	pc.add_child(vb)
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.add_theme_font_size_override("font_size", 26)
	vb.add_child(l)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 18)
	vb.add_child(hb)
	var ok := Button.new()
	ok.text = ok_text
	ok.custom_minimum_size = Vector2(240, 80)
	ok.add_theme_font_size_override("font_size", 28)
	ok.pressed.connect(on_ok)
	hb.add_child(ok)
	var no := Button.new()
	no.text = "Пізніше"
	no.custom_minimum_size = Vector2(240, 80)
	no.add_theme_font_size_override("font_size", 28)
	no.pressed.connect(queue_free)
	hb.add_child(no)
