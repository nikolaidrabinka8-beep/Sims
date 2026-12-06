extends Node
## Завантажувач: підхоплює оновлення гри (user://update.pck), якщо воно новіше за встановлений APK.

const Version = preload("res://scripts/version.gd")
const PCK := "user://update.pck"
const BUILD_FILE := "user://update.build"
const FLAG := "user://booting"


func _ready() -> void:
	if FileAccess.file_exists(PCK):
		var nb := 0
		if FileAccess.file_exists(BUILD_FILE):
			nb = int(FileAccess.get_file_as_string(BUILD_FILE).strip_edges())
		if FileAccess.file_exists(FLAG) or nb <= Version.BUILD:
			# попередній запуск з оновленням не дійшов до меню, або APK новіший за пакет — відкат
			DirAccess.remove_absolute(PCK)
			DirAccess.remove_absolute(BUILD_FILE)
			DirAccess.remove_absolute(FLAG)
		else:
			var f := FileAccess.open(FLAG, FileAccess.WRITE)
			if f != null:
				f.store_8(1)
				f.close()
			if not ProjectSettings.load_resource_pack(PCK):
				DirAccess.remove_absolute(PCK)
				DirAccess.remove_absolute(FLAG)
	get_tree().change_scene_to_file.call_deferred("res://main.tscn")
