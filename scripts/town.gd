extends RefCounted
## Місто: перелік ділянок (порожні, готові, громадські).

const START_MONEY := 25000

const KIND_NAMES := {"empty": "Порожня ділянка", "ready": "Готовий дім", "park": "Парк", "shop": "Магазин", "gym": "Спортзал", "cafe": "Кафе", "hospital": "Лікарня"}

# w, h — розмір ділянки в клітинках (1 клітинка = 1 м)
const LOTS := [
	{"id": "H1", "name": "Затишний куточок", "kind": "empty", "w": 20, "h": 16, "price": 3000, "desc": "Маленька порожня ділянка. Дешево, але місця мало."},
	{"id": "H2", "name": "Лугова, 4", "kind": "empty", "w": 32, "h": 26, "price": 5000, "desc": "Середня порожня ділянка. Будуй що хочеш."},
	{"id": "H3", "name": "Велика левада", "kind": "empty", "w": 40, "h": 32, "price": 8000, "desc": "Величезна порожня ділянка для великого будинку."},
	{"id": "R1", "name": "Будинок «Берізка»", "kind": "ready", "w": 32, "h": 26, "price": 12000, "built": "cozy", "spawn": [15, 13], "desc": "Готовий будинок із кімнатами, меблями й кухнею."},
	{"id": "R2", "name": "Студія в центрі", "kind": "ready", "w": 20, "h": 16, "price": 7000, "built": "studio", "spawn": [10, 8], "desc": "Компактна студія: все під рукою."},
	{"id": "R3", "name": "Родинна садиба", "kind": "ready", "w": 40, "h": 32, "price": 19000, "built": "family", "spawn": [19, 16], "desc": "Просторий будинок із садом на великій ділянці."},
	{"id": "C1", "name": "Центральний парк", "kind": "park", "w": 44, "h": 34, "price": 0, "spawn": [22, 31], "desc": "Лавки, пікнік, спортмайданчик. Безкоштовно."},
	{"id": "C2", "name": "Супермаркет «Світанок»", "kind": "shop", "w": 32, "h": 26, "price": 0, "spawn": [16, 23], "desc": "Їжа й одяг. Усе за гроші."},
	{"id": "C3", "name": "Спортзал «Сила»", "kind": "gym", "w": 30, "h": 24, "price": 0, "spawn": [15, 21], "desc": "Тренажери, гантелі, душ. Заняття платні."},
	{"id": "C5", "name": "Лікарня «Здоров'я»", "kind": "hospital", "w": 40, "h": 30, "price": 0, "spawn": [20, 27], "desc": "Приймальня, кабінети й палата. Тут працюють медики."},
	{"id": "C4", "name": "Кафе «Кавусик»", "kind": "cafe", "w": 26, "h": 20, "price": 0, "spawn": [13, 17], "desc": "Кава, обіди й затишні куточки."},
]

# ціни дій на громадських ділянках
const PRICES := {
	"shop": {"snack": 6, "cook": 12, "outfit": 25, "drink": 4, "fruit": 5, "heat": 4},
	"cafe": {"dine": 18, "snack": 8, "coffee": 6, "drink": 4, "fruit": 5},
	"gym": {"lift": 10, "train": 10, "ball": 8, "curl": 8, "dance": 6},
}


static func lot(id: String) -> Dictionary:
	for l in LOTS:
		if str(l["id"]) == id:
			return l
	return LOTS[3]


static func is_home(l: Dictionary) -> bool:
	return str(l["kind"]) == "empty" or str(l["kind"]) == "ready"


# ---------------------------------------------------------------- карта міста (3D)
const ROAD_X0 := -6.0
const ROAD_X1 := 256.0
const NORTH := ["H1", "H2", "H3", "R1", "R2"]
const SOUTH := ["R3", "C1", "C2", "C3", "C4", "C5"]
const WALK := Rect2(-3.0, -5.4, 256.0, 10.8)


## Розташування ділянок вздовж головної вулиці (z = 0): північний і південний ряди.
## Повертає id -> {rect: Rect2 (x, z, w, h у метрах), south: bool, door: Vector3}
static func layout() -> Dictionary:
	var out := {}
	for row in 2:
		var ids: Array = NORTH if row == 0 else SOUTH
		var x := 6.0
		for id in ids:
			var l := lot(str(id))
			var w := float(l["w"])
			var h := float(l["h"])
			var cx := x + w * 0.5
			var r: Rect2
			var door: Vector3
			if row == 0:
				r = Rect2(Vector2(x, -6.0 - h), Vector2(w, h))
				door = Vector3(cx, 0.0, -4.6)
			else:
				r = Rect2(Vector2(x, 6.0), Vector2(w, h))
				door = Vector3(cx, 0.0, 4.6)
			out[str(id)] = {"rect": r, "south": row == 1, "door": door}
			x += w + 6.0
	return out
