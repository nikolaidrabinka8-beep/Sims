extends RefCounted
## Статичні дані гри: потреби, навички, риси, кар'єри, дії.

const NEEDS := ["energy", "hunger", "hygiene", "fun", "social", "comfort"]
const NEED_NAMES := {"energy": "Енергія", "hunger": "Голод", "hygiene": "Гігієна", "fun": "Дозвілля", "social": "Спілкування", "comfort": "Затишок"}
const NEED_COLORS := {"energy": "f2c14e", "hunger": "e8864a", "hygiene": "4aa8e8", "fun": "b46ae8", "social": "e86aa8", "comfort": "6ae8a0"}
# спад за годину гри
const DECAY := {"energy": 4.0, "hunger": 5.0, "hygiene": 3.0, "fun": 3.5, "social": 2.5}

const SKILLS := {"cooking": "Готування", "logic": "Логіка", "charisma": "Обаяння", "fitness": "Спорт", "creativity": "Творчість", "gardening": "Садівництво", "fishing": "Риболовля", "painting": "Малювання", "music": "Музика", "medicine": "Медицина"}
const SKILL_ICONS := {"cooking": "Г", "logic": "Л", "charisma": "О", "fitness": "С", "creativity": "Т", "gardening": "Д", "fishing": "Р", "painting": "М", "music": "Н"}
const DAYS := ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Нд"]

const TRAITS := {
	"active": {"name": "Активний", "desc": "Швидше росте спорт, менше втомлюється"},
	"social": {"name": "Товариський", "desc": "Легше заводить друзів, швидше нудьгує на самоті"},
	"creative": {"name": "Творчий", "desc": "Швидше росте творчість і дозвілля від творчості"},
	"smart": {"name": "Розумний", "desc": "Швидше росте логіка"},
	"neat": {"name": "Охайний", "desc": "Гігієна падає швидше, але душ дає більше"},
	"foodie": {"name": "Ласун", "desc": "Швидше голодніє, краще готує"},
	"cheerful": {"name": "Життєрадісний", "desc": "Настрій вищий на 6, рідше злиться"},
	"gloomy": {"name": "Похмурий", "desc": "Настрій нижчий на 5, але швидше росте творчість"},
	"hothead": {"name": "Запальний", "desc": "Часто злиться, але в гніві не втомлюється"},
	"romantic": {"name": "Романтик", "desc": "Романтичні дії вдаються частіше, легше закохується"},
	"lazy": {"name": "Лінивий", "desc": "Швидше втомлюється, повільніше вчиться"},
	"outdoorsy": {"name": "Любитель природи", "desc": "Любить дощ і сніг, легше переносить холод і спеку, швидше росте риболовля та садівництво"},
	"bookworm": {"name": "Книголюб", "desc": "Швидше росте логіка й творчість"},
	"loner": {"name": "Самітник", "desc": "Повільніше нудьгує на самоті, гірше заводить друзів"},
	"ambitious": {"name": "Амбітний", "desc": "Більше заробляє і швидше росте на роботі"},
	"kind": {"name": "Добрий", "desc": "Легше заводить друзів, його втіха діє сильніше"},
	"frugal": {"name": "Ощадливий", "desc": "Рахунки менші на чверть"},
	"brave": {"name": "Сміливий", "desc": "Не боїться страшного та грози"},
}

const EMO_BUFFS := ["Злий", "Натхненний", "Закоханий", "Наляканий", "Горе", "Зосереджений", "Грайливий", "Впевнений", "Сумний"]
const EMO_INFO := {
	"Злий": "Спорт росте швидше, але дружні дії вдаються гірше",
	"Натхненний": "Творчість, малювання та музика ростуть швидше на 50%",
	"Зосереджений": "Логіка, готування, медицина, садівництво й риболовля ростуть швидше на 40%",
	"Грайливий": "Соціальні дії вдаються частіше, веселощі приносять більше",
	"Впевнений": "Спорт і обаяння ростуть швидше, на роботі більше платять",
	"Сумний": "Усі навички ростуть повільніше. Допоможе розмова, творчість або сльози",
	"Закоханий": "Романтичні дії вдаються частіше",
	"Наляканий": "Не по собі; допоможе заспокоїтися або втіха",
	"Горе": "Важкий стан: потрібні друзі й час",
}
const ASPIRATIONS := {
	"chef": {"name": "Шеф-кухар", "desc": "Досягти 8 рівня готування", "skill": "cooking", "goal": 8},
	"athlete": {"name": "Чемпіон", "desc": "Досягти 8 рівня спорту", "skill": "fitness", "goal": 8},
	"genius": {"name": "Геній", "desc": "Досягти 8 рівня логіки", "skill": "logic", "goal": 8},
	"artist": {"name": "Митець", "desc": "Досягти 8 рівня творчості", "skill": "creativity", "goal": 8},
	"socialite": {"name": "Душа компанії", "desc": "Мати 4 друзів (дружба 60+)", "skill": "", "goal": 4},
	"gardener": {"name": "Садівник", "desc": "Досягти 8 рівня садівництва", "skill": "gardening", "goal": 8},
	"angler": {"name": "Рибалка", "desc": "Досягти 8 рівня риболовлі", "skill": "fishing", "goal": 8},
	"painter": {"name": "Художник", "desc": "Досягти 8 рівня малювання", "skill": "painting", "goal": 8},
	"musician": {"name": "Музикант", "desc": "Досягти 8 рівня музики", "skill": "music", "goal": 8},
	"tycoon": {"name": "Багатій", "desc": "Накопичити §20000", "skill": "", "goal": 20000},
}

const CAREERS := {
	"cooking": {"name": "Кулінарія", "skill": "cooking", "mode": "away", "start": 9, "hours": 8, "levels": [
		{"t": "Помічник кухаря", "pay": 90, "req": 0}, {"t": "Кухар", "pay": 140, "req": 2}, {"t": "Су-шеф", "pay": 220, "req": 4},
		{"t": "Шеф-кухар", "pay": 340, "req": 6}, {"t": "Ресторатор", "pay": 520, "req": 8}]},
	"fitness": {"name": "Спорт", "skill": "fitness", "mode": "away", "start": 8, "hours": 8, "levels": [
		{"t": "Адміністратор залу", "pay": 90, "req": 0}, {"t": "Тренер", "pay": 140, "req": 2}, {"t": "Старший тренер", "pay": 220, "req": 4},
		{"t": "Професійний атлет", "pay": 340, "req": 6}, {"t": "Чемпіон", "pay": 520, "req": 8}]},
	"logic": {"name": "Наука та IT", "skill": "logic", "mode": "home", "start": 9, "hours": 8, "levels": [
		{"t": "Лаборант", "pay": 100, "req": 0}, {"t": "Програміст", "pay": 160, "req": 2}, {"t": "Інженер", "pay": 240, "req": 4},
		{"t": "Науковець", "pay": 360, "req": 6}, {"t": "Директор інституту", "pay": 540, "req": 8}]},
	"charisma": {"name": "Бізнес", "skill": "charisma", "mode": "away", "start": 10, "hours": 8, "levels": [
		{"t": "Продавець", "pay": 85, "req": 0}, {"t": "Менеджер", "pay": 140, "req": 2}, {"t": "Ведучий", "pay": 220, "req": 4},
		{"t": "Директор", "pay": 340, "req": 6}, {"t": "Мер міста", "pay": 520, "req": 8}]},
	"medicine": {"name": "Медицина", "skill": "medicine", "mode": "hospital", "start": 8, "hours": 8, "levels": [
		{"t": "Санітар", "pay": 110, "req": 0}, {"t": "Медбрат", "pay": 170, "req": 2}, {"t": "Лікар", "pay": 260, "req": 4},
		{"t": "Хірург", "pay": 390, "req": 6}, {"t": "Головний лікар", "pay": 580, "req": 8}]},
	"creativity": {"name": "Мистецтво", "skill": "creativity", "mode": "home", "start": 10, "hours": 6, "levels": [
		{"t": "Вуличний музикант", "pay": 80, "req": 0}, {"t": "Художник", "pay": 130, "req": 2}, {"t": "Дизайнер", "pay": 210, "req": 4},
		{"t": "Режисер", "pay": 330, "req": 6}, {"t": "Зірка", "pay": 500, "req": 8}]},
}

## Діагнози для лікарні: sev>=2 — лікують у палаті; lvl — з якого рівня посади трапляються
const DIAGS := [
	{"id": "cold", "name": "Застуда", "complaint": "Кашель і температура", "treat": "Дати ліки", "min": 18.0, "pay": 45, "sev": 1, "lvl": 0},
	{"id": "sprain", "name": "Розтягнення", "complaint": "Болить щиколотка", "treat": "Накласти бандаж", "min": 22.0, "pay": 55, "sev": 1, "lvl": 0},
	{"id": "cut", "name": "Глибокий поріз", "complaint": "Кровить рука", "treat": "Обробити й зашити", "min": 28.0, "pay": 70, "sev": 1, "lvl": 1},
	{"id": "flu", "name": "Грип", "complaint": "Жар, ломить тіло", "treat": "Поставити крапельницю", "min": 40.0, "pay": 95, "sev": 2, "lvl": 1},
	{"id": "fracture", "name": "Перелом", "complaint": "Не можу ступити на ногу", "treat": "Накласти гіпс", "min": 50.0, "pay": 140, "sev": 2, "lvl": 2},
	{"id": "appendix", "name": "Апендицит", "complaint": "Різкий біль у животі", "treat": "Провести операцію", "min": 70.0, "pay": 260, "sev": 3, "lvl": 3},
]

const SKIN_TONES := [Color("f3d2b5"), Color("e8b88f"), Color("d29a6a"), Color("b97a4e"), Color("8a5a3a"), Color("5c3a26"), Color("fbe3d0"), Color("c68a5a")]
const HAIR_COLORS := [Color("1c1410"), Color("4a2c1a"), Color("7a4a26"), Color("c99a4a"), Color("e6d08a"), Color("a8341c"), Color("8a8a92"), Color("3a5fbf"), Color("e87aa8"), Color("8a4ac8"), Color("3aa05a"), Color("f2f2f2"), Color("d9631f")]
const SHIRT_COLORS := [Color("c8362f"), Color("2f6fc8"), Color("3aa05a"), Color("e0b030"), Color("8a4ac8"), Color("e8e8e8"), Color("2a2a30"), Color("e87a9a"), Color("30b8c0"), Color("e87a30"), Color("7a1f2f"), Color("1f5a4a"), Color("f2e6a0"), Color("6a6a74"), Color("ff5a9a")]
const SHOE_COLORS := [Color("26211f"), Color("f0f0f0"), Color("8a3a2a"), Color("2f5fc8"), Color("c8362f"), Color("e0b030"), Color("5a4a3a"), Color("e87a9a")]
const EYE_COLORS := [Color("15110f"), Color("4a2c1a"), Color("2f6fc8"), Color("3aa05a"), Color("6a7a8a"), Color("8a4ac8")]
const HEAD_ACCS := ["Немає", "Окуляри", "Сонцезахисні", "Шапка", "Циліндр", "Корона", "Навушники", "Святковий ковпак"]
const BODY_ACCS := ["Немає", "Шарф", "Рюкзак", "Краватка-метелик"]
## ключ, назва, діапазон -1..1
const BODY_SLIDERS := [["b_h", "Зріст"], ["b_w", "Вага"], ["b_bust", "Груди"], ["b_butt", "Сідниці"], ["b_belly", "Живіт"], ["b_sh", "Плечі"], ["b_head", "Голова"], ["b_leg", "Ноги"]]
const PANTS_COLORS := [Color("1f2a6a"), Color("2a2a30"), Color("5a4a3a"), Color("6a7a8a"), Color("2f5a3a"), Color("8a3a3a"), Color("d8d0c0"), Color("3a3a8a"), Color("a88a5a"), Color("7a9ac8"), Color("c8c8c8"), Color("7a2f6a")]

const NAMES_M := ["Олег", "Андрій", "Максим", "Тарас", "Дмитро", "Іван", "Назар", "Богдан", "Артем", "Влад"]
const NAMES_F := ["Олена", "Марія", "Софія", "Ірина", "Катерина", "Дарина", "Оксана", "Анна", "Вікторія", "Соломія"]

# Сусіди (NPC)
const NEIGHBORS := [
	{"name": "Пан Степан", "gender": "m", "skin": 1, "hair": 6, "style": 1, "beard": 1, "shirt": 3, "pants": 2, "head": 0, "bio": "Пенсіонер-садівник"},
	{"name": "Леся", "gender": "f", "skin": 0, "hair": 3, "style": 2, "beard": 0, "shirt": 7, "pants": 0, "head": 0, "bio": "Художниця"},
	{"name": "Орест", "gender": "m", "skin": 2, "hair": 1, "style": 1, "beard": 3, "shirt": 1, "pants": 1, "head": 0, "bio": "Програміст"},
	{"name": "Марта", "gender": "f", "skin": 3, "hair": 0, "style": 1, "beard": 0, "shirt": 2, "pants": 3, "head": 0, "bio": "Тренерка"},
	{"name": "Гліб", "gender": "m", "skin": 0, "hair": 5, "style": 1, "beard": 0, "shirt": 9, "pants": 4, "head": 1, "bio": "Кухар"},
	{"name": "Таїсія", "gender": "f", "skin": 4, "hair": 2, "style": 0, "beard": 0, "shirt": 4, "pants": 5, "head": 1, "bio": "Продавчиня"},
]

# Дії: id -> параметри. eff = зміна потреби за годину, sk = XP навички за годину
const ACTIONS := {
	"sleep": {"name": "Спати", "min": 600, "pose": "sleep", "eff": {"energy": 14.0, "comfort": 3.0}, "until": "energy"},
	"nap": {"name": "Подрімати", "min": 90, "pose": "sit", "eff": {"energy": 9.0, "comfort": 5.0}},
	"sit": {"name": "Відпочити", "min": 60, "pose": "sit", "eff": {"comfort": 10.0, "energy": 3.0, "fun": 2.0}},
	"tv": {"name": "Дивитися ТБ", "min": 90, "pose": "stand_watch", "eff": {"fun": 16.0, "comfort": 2.0}},
	"eat_meal": {"name": "Їсти за столом", "min": 22, "pose": "sit", "eff": {"hunger": 34.0, "comfort": 4.0, "fun": 3.0}},
	"cook": {"name": "Готувати й їсти", "min": 45, "pose": "cook", "eff": {"hunger": 56.0, "fun": 2.0}, "sk": {"cooking": 40.0}},
	"snack": {"name": "Перекусити", "min": 15, "pose": "eat", "eff": {"hunger": 70.0}},
	"dine": {"name": "Пообідати", "min": 30, "pose": "eat", "eff": {"hunger": 80.0, "comfort": 6.0}},
	"toilet": {"name": "Туалет", "min": 8, "pose": "sit", "eff": {"hygiene": 15.0, "comfort": 6.0}},
	"shower": {"name": "Прийняти душ", "min": 20, "pose": "wash", "eff": {"hygiene": 150.0, "fun": 3.0}},
	"bath": {"name": "Прийняти ванну", "min": 40, "pose": "bathe", "eff": {"hygiene": 120.0, "comfort": 12.0, "fun": 6.0}},
	"wash": {"name": "Вмитися", "min": 6, "pose": "wash", "eff": {"hygiene": 110.0}},
	"mirror": {"name": "Репетирувати промову", "min": 30, "pose": "talk", "eff": {"fun": 4.0}, "sk": {"charisma": 36.0}},
	"read": {"name": "Читати", "min": 60, "pose": "read", "eff": {"fun": 8.0, "comfort": 2.0}, "sk": {"logic": 30.0}},
	"research": {"name": "Досліджувати", "min": 60, "pose": "read", "eff": {"fun": 5.0}, "sk": {"logic": 42.0}},
	"write": {"name": "Писати оповідання", "min": 60, "pose": "read", "eff": {"fun": 7.0}, "sk": {"creativity": 36.0}},
	"homework": {"name": "Робити домашнє завдання", "min": 60, "pose": "read", "eff": {"fun": -3.0}, "sk": {"logic": 22.0}},
	"play_toys": {"name": "Гратися іграшками", "min": 40, "pose": "stand", "eff": {"fun": 18.0, "comfort": 2.0}, "sk": {"creativity": 10.0}},
	"swim": {"name": "Плавати", "min": 60, "pose": "swim", "eff": {"fun": 16.0, "energy": -8.0, "hygiene": 5.0}, "sk": {"fitness": 36.0}},
	"fish": {"name": "Ловити рибу", "min": 60, "pose": "stand", "eff": {"fun": 12.0, "comfort": 3.0}, "sk": {"fishing": 40.0}},
	"sow_tomato": {"name": "Посадити: Помідор", "min": 15, "pose": "garden", "eff": {"hygiene": -3.0, "fun": 2.0}, "sk": {"gardening": 12.0}},
	"sow_carrot": {"name": "Посадити: Морква", "min": 15, "pose": "garden", "eff": {"hygiene": -3.0, "fun": 2.0}, "sk": {"gardening": 12.0}},
	"sow_strawberry": {"name": "Посадити: Полуниця", "min": 15, "pose": "garden", "eff": {"hygiene": -3.0, "fun": 2.0}, "sk": {"gardening": 12.0}},
	"sow_pumpkin": {"name": "Посадити: Гарбуз", "min": 15, "pose": "garden", "eff": {"hygiene": -3.0, "fun": 2.0}, "sk": {"gardening": 12.0}},
	"sow_cabbage": {"name": "Посадити: Капуста", "min": 15, "pose": "garden", "eff": {"hygiene": -3.0, "fun": 2.0}, "sk": {"gardening": 12.0}},
	"water_bed": {"name": "Полити грядку", "min": 10, "pose": "garden", "eff": {"hygiene": -2.0, "comfort": 3.0}, "sk": {"gardening": 8.0}},
	"water_tree": {"name": "Полити дерево", "min": 12, "pose": "garden", "eff": {"hygiene": -2.0, "comfort": 3.0}, "sk": {"gardening": 8.0}},
	"prune_tree": {"name": "Обрізати й доглянути", "min": 20, "pose": "garden", "eff": {"hygiene": -3.0, "fun": 3.0}, "sk": {"gardening": 14.0}},
	"pick_orange": {"name": "Зібрати апельсини", "min": 15, "pose": "garden", "eff": {"hygiene": -2.0, "fun": 6.0}, "sk": {"gardening": 22.0}},
	"eat_orange": {"name": "З'їсти апельсин", "min": 8, "pose": "garden", "eff": {"hunger": 12.0, "fun": 4.0}},
	"replant_tree": {"name": "Посадити новий саджанець (§20)", "min": 15, "pose": "garden", "eff": {"hygiene": -3.0}, "sk": {"gardening": 6.0}},
	"harvest": {"name": "Зібрати врожай", "min": 20, "pose": "garden", "eff": {"hygiene": -4.0, "fun": 6.0}, "sk": {"gardening": 28.0}},
	"garden": {"name": "Прополоти й розпушити", "min": 45, "pose": "stand", "eff": {"fun": 5.0, "comfort": 4.0, "hygiene": -6.0}, "sk": {"gardening": 40.0}},
	"paint": {"name": "Малювати картину", "min": 60, "pose": "stand", "eff": {"fun": 15.0}, "sk": {"painting": 40.0, "creativity": 10.0}},
	"piano": {"name": "Грати на піаніно", "min": 60, "pose": "stand", "eff": {"fun": 15.0}, "sk": {"music": 42.0, "creativity": 10.0}},
	"cook_recipe": {"name": "Готувати за рецептом", "min": 50, "pose": "cook", "eff": {"hunger": 55.0, "fun": 2.0}, "sk": {"cooking": 44.0}},
	"puzzle": {"name": "Розв'язувати задачі", "min": 60, "pose": "read", "eff": {"fun": 4.0}, "sk": {"logic": 38.0}},
	"guitar": {"name": "Грати на гітарі", "min": 60, "pose": "play", "eff": {"fun": 14.0}, "sk": {"creativity": 30.0, "music": 36.0}},
	"drums": {"name": "Грати на барабанах", "min": 60, "pose": "play", "eff": {"fun": 16.0, "energy": -4.0}, "sk": {"creativity": 26.0, "music": 34.0, "fitness": 8.0}},
	"dance": {"name": "Танцювати", "min": 45, "pose": "dance", "eff": {"fun": 18.0, "energy": -6.0, "hygiene": -4.0}, "sk": {"fitness": 22.0, "charisma": 10.0}},
	"lift": {"name": "Піднімати штангу", "min": 45, "pose": "workout", "eff": {"energy": -12.0, "hygiene": -12.0, "fun": 3.0}, "sk": {"fitness": 50.0}},
	"train": {"name": "Тренуватися", "min": 45, "pose": "workout", "eff": {"energy": -11.0, "hygiene": -11.0, "fun": 3.0}, "sk": {"fitness": 46.0}},
	"ball": {"name": "Вправи з м'ячем", "min": 40, "pose": "workout", "eff": {"energy": -8.0, "hygiene": -6.0, "fun": 9.0}, "sk": {"fitness": 32.0}},
	"water": {"name": "Полити рослину", "min": 10, "pose": "stand", "eff": {"comfort": 8.0, "fun": 2.0}},
	"exam": {"name": "Оглядати пацієнта", "min": 25, "pose": "talk", "eff": {}, "sk": {"medicine": 30.0}},
	"treat": {"name": "Лікувати пацієнта", "min": 30, "pose": "stand", "eff": {}, "sk": {"medicine": 40.0}},
	"work": {"name": "Працювати за комп'ютером", "min": 60, "pose": "stand", "eff": {"fun": 2.0, "energy": -3.0}, "sk": {"logic": 34.0}},
	"game": {"name": "Грати в ігри", "min": 60, "pose": "stand", "eff": {"fun": 18.0, "energy": -4.0}},
	"coffee": {"name": "Випити чаю", "min": 15, "pose": "stand", "eff": {"hunger": 8.0, "comfort": 8.0, "fun": 4.0, "energy": 3.0}},
	"heat": {"name": "Розігріти їжу", "min": 6, "pose": "stand", "eff": {"hunger": 55.0}},
	"laundry": {"name": "Прати білизну", "min": 40, "pose": "stand", "eff": {"comfort": 6.0, "fun": 1.0}},
	"tidy": {"name": "Скласти речі", "min": 15, "pose": "stand", "eff": {"comfort": 8.0}},
	"fruit": {"name": "З'їсти фрукти", "min": 10, "pose": "stand", "eff": {"hunger": 35.0, "comfort": 3.0}},
	"drink": {"name": "Випити", "min": 5, "pose": "stand", "eff": {"hunger": 6.0, "comfort": 3.0, "fun": 3.0}},
	"photo": {"name": "Фотографувати", "min": 30, "pose": "stand", "eff": {"fun": 14.0}, "sk": {"creativity": 30.0}},
	"keys": {"name": "Грати на синтезаторі", "min": 60, "pose": "stand", "eff": {"fun": 15.0}, "sk": {"creativity": 26.0, "music": 34.0}},
	"curl": {"name": "Піднімати гантелі", "min": 40, "pose": "stand", "eff": {"energy": -10.0, "hygiene": -10.0, "fun": 3.0}, "sk": {"fitness": 40.0}},
	"plunge": {"name": "Прочистити сантехніку", "min": 8, "pose": "stand", "eff": {"comfort": 3.0, "fun": -2.0}},
	"dry": {"name": "Витертися рушником", "min": 5, "pose": "stand", "eff": {"hygiene": 12.0, "comfort": 5.0}},
	"art": {"name": "Роздивитися картину", "min": 15, "pose": "stand", "eff": {"fun": 6.0}, "sk": {"creativity": 12.0}},
	"scream": {"name": "Випустити пару", "min": 8, "pose": "stand", "free": "emo", "eff": {"fun": 8.0, "comfort": 4.0}, "clear": ["Злий"]},
	"cry": {"name": "Поплакати", "min": 10, "pose": "stand", "free": "emo", "eff": {"comfort": 12.0}, "clear": ["Сумний", "Наляканий"]},
	"calm": {"name": "Заспокоїтися", "min": 10, "pose": "stand", "free": "emo", "eff": {"comfort": 10.0}, "clear": ["Злий", "Наляканий"], "buff": ["Зосереджений", 3.0, 120.0]},
	"cheer_self": {"name": "Підбадьорити себе", "min": 6, "pose": "stand", "free": "emo", "eff": {"fun": 6.0}, "clear": ["Сумний"], "buff": ["Впевнений", 3.0, 150.0]},
	"stretch": {"name": "Потягнутися", "min": 5, "pose": "stand", "free": "rest", "eff": {"comfort": 14.0, "energy": 6.0}},
	"breathe": {"name": "Подихати свіжим повітрям", "min": 6, "pose": "stand", "free": "rest", "eff": {"comfort": 18.0, "fun": 6.0}},
	"meditate": {"name": "Медитувати", "min": 30, "pose": "stand", "free": "rest", "eff": {"comfort": 14.0, "fun": 3.0, "energy": 4.0}, "sk": {"logic": 10.0}, "buff": ["Зосереджений", 4.0, 180.0]},
	"yoga": {"name": "Займатися йогою", "min": 30, "pose": "stand", "free": "sport", "eff": {"comfort": 10.0, "fun": 4.0, "energy": -3.0}, "sk": {"fitness": 22.0}},
	"daydream": {"name": "Мріяти", "min": 20, "pose": "stand", "free": "rest", "eff": {"fun": 12.0, "comfort": 5.0}, "buff": ["Натхненний", 5.0, 180.0]},
	"stargaze": {"name": "Дивитися на небо", "min": 15, "pose": "stand", "free": "rest", "eff": {"fun": 10.0, "comfort": 8.0}},
	"think": {"name": "Розмірковувати", "min": 20, "pose": "stand", "free": "rest", "eff": {"fun": 3.0, "comfort": 3.0}, "sk": {"logic": 16.0}, "buff": ["Зосереджений", 4.0, 180.0]},
	"pushups": {"name": "Віджиматися", "min": 15, "pose": "workout", "free": "sport", "eff": {"energy": -7.0, "hygiene": -5.0, "fun": 2.0}, "sk": {"fitness": 34.0}, "buff": ["Впевнений", 4.0, 180.0]},
	"squats": {"name": "Присідати", "min": 12, "pose": "stand", "free": "sport", "eff": {"energy": -6.0, "hygiene": -4.0}, "sk": {"fitness": 26.0}, "buff": ["Впевнений", 4.0, 180.0]},
	"jog": {"name": "Бігати на місці", "min": 15, "pose": "stand", "free": "sport", "eff": {"energy": -6.0, "hygiene": -5.0, "fun": 3.0}, "sk": {"fitness": 26.0}, "buff": ["Впевнений", 4.0, 180.0]},
	"shadowbox": {"name": "Бій з тінню", "min": 20, "pose": "stand", "free": "sport", "eff": {"energy": -8.0, "hygiene": -6.0, "fun": 8.0}, "sk": {"fitness": 30.0}, "buff": ["Впевнений", 4.0, 180.0]},
	"jump": {"name": "Стрибати від радості", "min": 8, "pose": "stand", "free": "fun", "eff": {"fun": 16.0, "energy": -4.0}, "buff": ["Грайливий", 4.0, 180.0]},
	"laugh": {"name": "Весело сміятися", "min": 5, "pose": "stand", "free": "fun", "eff": {"fun": 14.0, "comfort": 4.0}, "buff": ["Грайливий", 4.0, 180.0]},
	"freedance": {"name": "Потанцювати для себе", "min": 20, "pose": "dance", "free": "fun", "eff": {"fun": 16.0, "energy": -5.0}, "sk": {"fitness": 10.0, "charisma": 6.0}, "buff": ["Грайливий", 4.0, 180.0]},
	"sing": {"name": "Співати", "min": 20, "pose": "stand", "free": "fun", "eff": {"fun": 12.0}, "sk": {"music": 24.0, "charisma": 8.0}, "buff": ["Натхненний", 5.0, 180.0]},
	"juggle": {"name": "Жонглювати", "min": 20, "pose": "stand", "free": "fun", "eff": {"fun": 12.0}, "sk": {"creativity": 22.0}, "buff": ["Натхненний", 5.0, 180.0]},
	"warm": {"name": "Погрітися біля вогнища", "min": 30, "pose": "stand", "eff": {"comfort": 14.0, "fun": 6.0, "energy": 2.0}},
	"roast": {"name": "Посмажити сосиски", "min": 25, "pose": "stand", "eff": {"hunger": 50.0, "fun": 8.0}, "sk": {"cooking": 14.0}},
	"outfit": {"name": "Змінити одяг", "min": 5, "pose": "stand", "eff": {"fun": 3.0}},
}

const SELF_CATS := [["rest", "Відпочинок"], ["sport", "Спорт"], ["fun", "Розваги"], ["emo", "Емоції"]]
const NEED_SOCIAL := {"social": 25.0}

# Соціальні дії: id -> параметри
const SOCIAL := {
	"hi": {"cat": 0, "name": "Привітатися", "min": 3, "fr": 3, "ro": 0, "soc": 8.0, "need_fr": -100, "need_ro": 0, "diff": 5},
	"chat": {"cat": 0, "name": "Поговорити", "min": 15, "fr": 6, "ro": 0, "soc": 25.0, "need_fr": -100, "need_ro": 0, "diff": 15},
	"joke": {"cat": 0, "name": "Пожартувати", "min": 8, "fr": 8, "ro": 0, "soc": 15.0, "need_fr": -100, "need_ro": 0, "diff": 30},
	"compliment": {"cat": 0, "name": "Зробити комплімент", "min": 5, "fr": 5, "ro": 2, "soc": 12.0, "need_fr": 0, "need_ro": 0, "diff": 25},
	"hug": {"cat": 0, "name": "Обійняти", "min": 4, "fr": 8, "ro": 2, "soc": 20.0, "need_fr": 25, "need_ro": 0, "diff": 35},
	"flirt": {"cat": 1, "name": "Фліртувати", "min": 8, "fr": 1, "ro": 7, "soc": 16.0, "need_fr": 10, "need_ro": 0, "diff": 45},
	"date": {"cat": 1, "name": "Запросити на побачення", "min": 20, "fr": 3, "ro": 14, "soc": 30.0, "need_fr": 20, "need_ro": 25, "diff": 55},
	"kiss": {"cat": 1, "name": "Поцілувати", "min": 4, "fr": 2, "ro": 12, "soc": 22.0, "need_fr": 25, "need_ro": 40, "diff": 65},
	"propose": {"cat": 1, "name": "Освідчитися (шлюб)", "min": 10, "fr": 5, "ro": 10, "soc": 30.0, "need_fr": 50, "need_ro": 70, "diff": 40, "gate": "single"},
	"woohoo": {"cat": 1, "name": "Усамітнитися", "min": 40, "fr": 2, "ro": 10, "soc": 35.0, "need_fr": 30, "need_ro": 60, "diff": 30, "preg": 8.0},
	"tryforbaby": {"cat": 1, "name": "Спробувати дитину", "min": 45, "fr": 2, "ro": 8, "soc": 35.0, "need_fr": 30, "need_ro": 40, "diff": 10, "gate": "married", "preg": 35.0},
	"baby_feed": {"cat": 3, "name": "Погодувати", "min": 10, "fr": 0, "ro": 0, "soc": 10.0, "need_fr": -100, "need_ro": 0, "diff": 0, "care": {"hunger": 55.0}},
	"baby_change": {"cat": 3, "name": "Поміняти підгузок", "min": 6, "fr": 0, "ro": 0, "soc": 5.0, "need_fr": -100, "need_ro": 0, "diff": 0, "care": {"hygiene": 70.0}},
	"baby_play": {"cat": 3, "name": "Пограти з немовлям", "min": 15, "fr": 0, "ro": 0, "soc": 20.0, "need_fr": -100, "need_ro": 0, "diff": 0, "care": {"fun": 45.0, "social": 30.0}},
	"baby_sleep": {"cat": 3, "name": "Вкласти спати", "min": 12, "fr": 0, "ro": 0, "soc": 8.0, "need_fr": -100, "need_ro": 0, "diff": 0, "care": {"energy": 60.0}},
	"rant": {"cat": 2, "name": "Вилити злість", "min": 8, "fr": -4, "ro": 0, "soc": 14.0, "need_fr": -100, "need_ro": 0, "diff": 0, "emo": "Злий"},
	"inspire": {"cat": 4, "name": "Поділитися натхненням", "min": 12, "fr": 5, "ro": 0, "soc": 18.0, "need_fr": -100, "need_ro": 0, "diff": 0, "emo": "Натхненний"},
	"confess": {"cat": 1, "name": "Зізнатися в коханні", "min": 12, "fr": 3, "ro": 12, "soc": 20.0, "need_fr": 20, "need_ro": 30, "diff": 10, "emo": "Закоханий"},
	"cheer_up": {"cat": 4, "name": "Підбадьорити", "min": 12, "fr": 5, "ro": 0, "soc": 15.0, "need_fr": -100, "need_ro": 0, "diff": 0, "oemo": "Пригнічений"},
	"tease": {"cat": 2, "name": "Підколоти", "min": 5, "fr": -6, "ro": 0, "soc": 8.0, "need_fr": -100, "need_ro": 0, "diff": 0},
	"prank": {"cat": 2, "name": "Розіграш", "min": 8, "fr": 7, "ro": 0, "soc": 14.0, "need_fr": 0, "need_ro": 0, "diff": 40},
	"highfive": {"cat": 0, "name": "Дати п'ять", "min": 2, "fr": 4, "ro": 0, "soc": 8.0, "need_fr": -100, "need_ro": 0, "diff": 5, "sn": {"fun": 4.0}},
	"handshake": {"cat": 0, "name": "Потиснути руку", "min": 2, "fr": 3, "ro": 0, "soc": 6.0, "need_fr": -100, "need_ro": 0, "diff": 0},
	"gossip": {"cat": 0, "name": "Пліткувати", "min": 12, "fr": 6, "ro": 0, "soc": 20.0, "need_fr": -100, "need_ro": 0, "diff": 20, "sn": {"fun": 6.0}, "on": {"fun": 6.0}},
	"story": {"cat": 0, "name": "Розповісти історію", "min": 15, "fr": 7, "ro": 0, "soc": 22.0, "need_fr": -100, "need_ro": 0, "diff": 25, "on": {"fun": 8.0}, "xp": {"charisma": 6.0}},
	"gift": {"cat": 0, "name": "Подарувати подарунок (§20)", "min": 6, "fr": 10, "ro": 1, "soc": 15.0, "need_fr": -100, "need_ro": 0, "diff": 0, "cost": 20, "force": "ok", "ob": ["Отримав(ла) подарунок", 8.0, 360.0]},
	"snack_share": {"cat": 0, "name": "Поділитися перекусом", "min": 8, "fr": 5, "ro": 0, "soc": 14.0, "need_fr": -100, "need_ro": 0, "diff": 0, "force": "ok", "sn": {"hunger": 18.0}, "on": {"hunger": 18.0}},
	"advice": {"cat": 0, "name": "Попросити поради", "min": 10, "fr": 5, "ro": 0, "soc": 15.0, "need_fr": 10, "need_ro": 0, "diff": 10, "xp": {"logic": 8.0}},
	"deep": {"cat": 4, "name": "Душевна розмова", "min": 25, "fr": 10, "ro": 0, "soc": 30.0, "need_fr": 30, "need_ro": 0, "diff": 30, "sn": {"comfort": 10.0}, "on": {"comfort": 10.0}},
	"secret": {"cat": 4, "name": "Поділитися секретом", "min": 12, "fr": 12, "ro": 0, "soc": 22.0, "need_fr": 45, "need_ro": 0, "diff": 25},
	"apologize": {"cat": 4, "name": "Вибачитися", "min": 8, "fr": 8, "ro": 0, "soc": 12.0, "need_fr": -100, "need_ro": 0, "diff": 20, "clear": "Незручна розмова"},
	"thank": {"cat": 4, "name": "Подякувати", "min": 4, "fr": 4, "ro": 0, "soc": 8.0, "need_fr": -100, "need_ro": 0, "diff": 0, "force": "ok"},
	"teach": {"cat": 4, "name": "Навчити навички", "min": 25, "fr": 6, "ro": 0, "soc": 18.0, "need_fr": 15, "need_ro": 0, "diff": 20, "oxp": {"logic": 14.0, "cooking": 10.0, "fitness": 10.0}, "xp": {"charisma": 8.0}},
	"debate": {"cat": 4, "name": "Посперечатися", "min": 15, "fr": -2, "ro": 0, "soc": 16.0, "need_fr": -100, "need_ro": 0, "diff": 0, "xp": {"logic": 14.0}, "force": "mixed"},
	"lend": {"cat": 4, "name": "Позичити грошей (§50)", "min": 6, "fr": -3, "ro": 0, "soc": 10.0, "need_fr": 40, "need_ro": 0, "diff": 20, "money": 50},
	"console": {"cat": 4, "name": "Втішити", "min": 12, "fr": 6, "ro": 0, "soc": 16.0, "need_fr": -100, "need_ro": 0, "diff": 0, "force": "ok", "ob": ["Втішений(а)", 6.0, 240.0], "clear_o": "Незручна розмова"},
	"dance_together": {"cat": 5, "name": "Потанцювати разом", "min": 15, "fr": 6, "ro": 2, "soc": 22.0, "need_fr": -100, "need_ro": 0, "diff": 15, "sn": {"fun": 12.0}, "on": {"fun": 12.0}, "xp": {"fitness": 8.0}},
	"play_game": {"cat": 5, "name": "Зіграти в гру", "min": 20, "fr": 5, "ro": 0, "soc": 18.0, "need_fr": -100, "need_ro": 0, "diff": 0, "force": "ok", "sn": {"fun": 14.0}, "on": {"fun": 14.0}},
	"arm_wrestle": {"cat": 5, "name": "Поборотися на руках", "min": 8, "fr": 4, "ro": 0, "soc": 12.0, "need_fr": -100, "need_ro": 0, "diff": 0, "force": "ok", "sn": {"fun": 8.0}, "on": {"fun": 8.0}, "xp": {"fitness": 10.0}},
	"tickle": {"cat": 5, "name": "Лоскотати", "min": 6, "fr": 3, "ro": 0, "soc": 10.0, "need_fr": 15, "need_ro": 0, "diff": 10, "sn": {"fun": 10.0}, "on": {"fun": 10.0}},
	"sing_together": {"cat": 5, "name": "Заспівати разом", "min": 15, "fr": 6, "ro": 0, "soc": 20.0, "need_fr": -100, "need_ro": 0, "diff": 10, "sn": {"fun": 10.0}, "on": {"fun": 10.0}, "xp": {"music": 12.0}},
	"workout_together": {"cat": 5, "name": "Потренуватися разом", "min": 25, "fr": 6, "ro": 0, "soc": 20.0, "need_fr": -100, "need_ro": 0, "diff": 0, "force": "ok", "sn": {"energy": -8.0, "hygiene": -6.0}, "on": {"energy": -8.0, "hygiene": -6.0}, "xp": {"fitness": 28.0}, "oxp": {"fitness": 28.0}},
	"scary_story": {"cat": 5, "name": "Розповісти страшну історію", "min": 12, "fr": 4, "ro": 0, "soc": 16.0, "need_fr": -100, "need_ro": 0, "diff": 15, "sn": {"fun": 8.0}, "ob": ["Наляканий", -3.0, 120.0]},
	"photo_together": {"cat": 5, "name": "Сфотографуватися разом", "min": 6, "fr": 5, "ro": 1, "soc": 12.0, "need_fr": -100, "need_ro": 0, "diff": 5, "force": "ok", "sn": {"fun": 8.0}, "on": {"fun": 8.0}},
	"hold_hands": {"cat": 1, "name": "Взяти за руку", "min": 5, "fr": 2, "ro": 6, "soc": 14.0, "need_fr": 15, "need_ro": 10, "diff": 25},
	"cuddle": {"cat": 1, "name": "Пригорнутися", "min": 10, "fr": 2, "ro": 8, "soc": 22.0, "need_fr": 20, "need_ro": 25, "diff": 30, "sn": {"comfort": 12.0}, "on": {"comfort": 12.0}},
	"massage": {"cat": 1, "name": "Зробити масаж", "min": 20, "fr": 3, "ro": 7, "soc": 24.0, "need_fr": 20, "need_ro": 20, "diff": 25, "on": {"comfort": 25.0, "energy": 6.0}},
	"serenade": {"cat": 1, "name": "Заспівати серенаду", "min": 12, "fr": 2, "ro": 9, "soc": 20.0, "need_fr": 15, "need_ro": 15, "diff": 35, "xp": {"music": 14.0}},
	"slow_dance": {"cat": 1, "name": "Повільний танець", "min": 15, "fr": 2, "ro": 10, "soc": 24.0, "need_fr": 25, "need_ro": 30, "diff": 30, "sn": {"fun": 8.0}, "on": {"fun": 8.0}},
	"breakup": {"cat": 1, "name": "Розірвати стосунки", "min": 10, "fr": -10, "ro": -40, "soc": 6.0, "need_fr": -100, "need_ro": 20, "diff": 0, "force": "ok", "sb": ["Розбите серце", -10.0, 600.0], "ob": ["Розбите серце", -10.0, 600.0]},
	"scare": {"cat": 2, "name": "Налякати", "min": 5, "fr": -4, "ro": 0, "soc": 8.0, "need_fr": -100, "need_ro": 0, "diff": 0, "force": "ok", "sn": {"fun": 8.0}, "ob": ["Наляканий", -4.0, 120.0]},
	"snub": {"cat": 2, "name": "Проігнорувати", "min": 4, "fr": -5, "ro": 0, "soc": 3.0, "need_fr": -100, "need_ro": 0, "diff": 0, "force": "never"},
	"splash": {"cat": 2, "name": "Бризнути водою", "min": 6, "fr": 2, "ro": 0, "soc": 10.0, "need_fr": -100, "need_ro": 0, "diff": 10, "sn": {"fun": 8.0}, "on": {"hygiene": -8.0}},
	"slap": {"cat": 2, "name": "Дати ляпас", "min": 3, "fr": -20, "ro": -10, "soc": 3.0, "need_fr": -100, "need_ro": 0, "diff": 0, "force": "never"},
	"fight": {"cat": 2, "name": "Побитися", "min": 12, "fr": -25, "ro": -15, "soc": 6.0, "need_fr": -100, "need_ro": 0, "diff": 0, "force": "never", "sn": {"energy": -10.0, "hygiene": -8.0}, "on": {"energy": -10.0, "hygiene": -8.0}, "xp": {"fitness": 12.0}},
	"challenge": {"cat": 2, "name": "Кинути виклик", "min": 6, "fr": 3, "ro": 0, "soc": 10.0, "need_fr": -100, "need_ro": 0, "diff": 10, "sn": {"fun": 6.0}, "xp": {"fitness": 6.0}},
	"mimic": {"cat": 2, "name": "Передражнювати", "min": 6, "fr": -3, "ro": 0, "soc": 10.0, "need_fr": -100, "need_ro": 0, "diff": 0, "force": "never", "sn": {"fun": 10.0}},
	"insult": {"cat": 2, "name": "Образити", "min": 3, "fr": -14, "ro": -4, "soc": 4.0, "need_fr": -100, "need_ro": 0, "diff": 0},
}
# Рецепти: від найкращого. Потрібні продукти з комори (veg — овочі, fish — риба) і рівень готування.
const RECIPES := [
	{"id": "orange_juice", "name": "Апельсиновий фреш", "veg": 0, "fish": 0, "orange": 2, "lvl": 0, "hunger": 14.0, "fun": 8.0, "buff": "Бадьорість цитрусу", "bv": 5.0, "model": "cocktail"},
	{"id": "orange_pie", "name": "Апельсиновий пиріг", "veg": 0, "fish": 0, "orange": 4, "lvl": 2, "hunger": 28.0, "fun": 14.0, "buff": "Солодкий цитрус", "bv": 7.0, "model": "pie"},
	{"id": "gourmet", "name": "Вишукана вечеря", "veg": 2, "fish": 2, "lvl": 5, "hunger": 45.0, "fun": 14.0, "buff": "Гурман", "bv": 12.0, "model": "turkey"},
	{"id": "sushi", "name": "Суші", "veg": 0, "fish": 1, "lvl": 4, "hunger": 30.0, "fun": 14.0, "buff": "Смачні суші", "bv": 8.0, "model": "sushi_salmon"},
	{"id": "cake", "name": "Торт", "veg": 0, "fish": 0, "lvl": 4, "hunger": 22.0, "fun": 20.0, "buff": "Солодке щастя", "bv": 8.0, "model": "cake"},
	{"id": "pie", "name": "Овочевий пиріг", "veg": 3, "fish": 0, "lvl": 3, "hunger": 30.0, "fun": 10.0, "buff": "Смачний пиріг", "bv": 8.0, "model": "pie"},
	{"id": "taco", "name": "Тако", "veg": 1, "fish": 0, "lvl": 3, "hunger": 30.0, "fun": 10.0, "buff": "", "bv": 0.0, "model": "taco"},
	{"id": "burger", "name": "Бургер", "veg": 1, "fish": 0, "lvl": 2, "hunger": 30.0, "fun": 10.0, "buff": "", "bv": 0.0, "model": "burger"},
	{"id": "pizza", "name": "Піца", "veg": 1, "fish": 0, "lvl": 2, "hunger": 32.0, "fun": 12.0, "buff": "", "bv": 0.0, "model": "pizza"},
	{"id": "fishsoup", "name": "Юшка", "veg": 1, "fish": 1, "lvl": 2, "hunger": 35.0, "fun": 8.0, "buff": "Смачна юшка", "bv": 8.0, "model": "bowl_soup"},
	{"id": "grillfish", "name": "Риба на грилі", "veg": 0, "fish": 1, "lvl": 1, "hunger": 28.0, "fun": 8.0, "buff": "Смачна риба", "bv": 6.0, "model": "fish"},
	{"id": "pancakes", "name": "Млинці", "veg": 0, "fish": 0, "lvl": 1, "hunger": 24.0, "fun": 8.0, "buff": "", "bv": 0.0, "model": "pancakes"},
	{"id": "salad", "name": "Салат", "veg": 2, "fish": 0, "lvl": 0, "hunger": 15.0, "fun": 6.0, "buff": "", "bv": 0.0, "model": "salad"},
	{"id": "sandwich", "name": "Бутерброд", "veg": 0, "fish": 0, "lvl": 0, "hunger": 16.0, "fun": 3.0, "buff": "", "bv": 0.0, "model": "sandwich"},
	{"id": "omelet", "name": "Омлет", "veg": 0, "fish": 0, "lvl": 0, "hunger": 18.0, "fun": 2.0, "buff": "", "bv": 0.0, "model": "egg_cooked"},
]
# Страви: модель з Food Kit і розмір у руках/на столі
const DISH_OF_RECIPE := {"gourmet": "turkey", "fishsoup": "bowl_soup", "grillfish": "fish", "pie": "pie", "salad": "salad"}
const SNACKS := ["apple", "sandwich", "cookie", "donut_sprinkles", "croissant", "banana"]
const FISH := ["Карась", "Окунь", "Короп", "Щука", "Сом"]
# Риби: r — рідкість (0..3), lv — потрібний рівень риболовлі, v — ціна, s — пори року (0 весна … 3 зима).
const FISH2 := [
	{"n": "Карась", "r": 0, "lv": 0, "v": 6, "s": [0, 1, 2, 3]},
	{"n": "Окунь", "r": 0, "lv": 0, "v": 8, "s": [0, 1, 2]},
	{"n": "Плітка", "r": 0, "lv": 1, "v": 7, "s": [0, 1, 2]},
	{"n": "Лящ", "r": 1, "lv": 2, "v": 12, "s": [0, 1]},
	{"n": "Короп", "r": 1, "lv": 2, "v": 14, "s": [1, 2]},
	{"n": "Щука", "r": 1, "lv": 3, "v": 20, "s": [2, 3]},
	{"n": "Форель", "r": 2, "lv": 4, "v": 26, "s": [0, 3]},
	{"n": "Сом", "r": 2, "lv": 5, "v": 34, "s": [1, 2]},
	{"n": "Осетр", "r": 3, "lv": 7, "v": 70, "s": [0, 1, 2, 3]},
	{"n": "Золота рибка", "r": 3, "lv": 3, "v": 150, "s": [0, 1, 2, 3]},
]
const RARITY := ["Звичайна", "Непогана", "Рідкісна", "Легендарна"]
# Культури: days — дні до врожаю, yield — кількість, seed — ціна насіння, best — найкращий сезон.
const CROPS := {
	"tomato": {"name": "Помідор", "days": 3.0, "yield": 4, "seed": 8, "best": 1, "color": "e0402f"},
	"carrot": {"name": "Морква", "days": 2.0, "yield": 5, "seed": 5, "best": 0, "color": "ee8a2a"},
	"strawberry": {"name": "Полуниця", "days": 3.0, "yield": 6, "seed": 12, "best": 0, "color": "d8344a"},
	"pumpkin": {"name": "Гарбуз", "days": 5.0, "yield": 2, "seed": 15, "best": 2, "color": "e89a2a"},
	"cabbage": {"name": "Капуста", "days": 3.0, "yield": 3, "seed": 8, "best": 2, "color": "7fcf6a"},
}
const VEG_PRICE := 6
const ORANGE_PRICE := 9
# Стадії апельсинового дерева: 0 саджанець, 1 молоде, 2 підліток, 3 доросле, 4 з плодами, 5 засохло.
const TREE_DAYS := 4.0


static func tree_new() -> Dictionary:
	return {"tree": true, "age": 0.0, "wet": 24.0, "dry": 0.0, "care": 0.0, "fruit": 0, "regrow": 0.0, "dead": false, "stg": 0}


static func tree_stage(c: Dictionary) -> int:
	if c.is_empty():
		return 0
	if bool(c.get("dead", false)):
		return 5
	var a: float = float(c.get("age", 0.0))
	if a >= TREE_DAYS:
		return 4 if int(c.get("fruit", 0)) > 0 else 3
	if a >= 2.5:
		return 2
	if a >= 1.0:
		return 1
	return 0

const STAGE_NAMES := {"baby": "Немовля", "child": "Дитина", "teen": "Підліток", "adult": "Дорослий"}
const STAGE_AT := {"baby": 2880.0, "child": 8640.0, "teen": 14400.0}  # вік (хв гри), коли закінчується етап
# Міські події. wd = день тижня (0=Пн), або every/off = за номером дня. h0..h1 — години, lot — ділянка події.
const EVENTS := [
	{"id": "newyear", "name": "Новий рік", "emoji": "🎄", "every": 28, "off": 27, "h0": 8, "h1": 22, "lot": "", "buff": "Новорічний настрій", "bv": 10.0, "gift": 300, "ann": "Сьогодні Новий рік! Місто прикрашене гірляндами"},
	{"id": "fair", "name": "Ярмарок", "emoji": "🛍️", "every": 14, "off": 6, "h0": 10, "h1": 18, "lot": "C2", "buff": "Ярмарковий настрій", "bv": 6.0, "fun": 25.0, "ann": "Сьогодні ярмарок біля магазину (10:00–18:00)"},
	{"id": "concert", "name": "Концерт у парку", "emoji": "🎵", "wd": 5, "h0": 18, "h1": 23, "lot": "C1", "buff": "Насолоджується музикою", "bv": 8.0, "fun": 40.0, "social": 20.0, "ann": "Сьогодні о 18:00 концерт у парку"},
]

const SOCIAL_CATS := ["Дружні", "Романтичні", "Пустощі", "", "Розмови й допомога", "Разом"]
const SOCIAL_MENU := [0, 4, 5, 1, 2]


static func furn_actions(id: String) -> Array:
	if id.begins_with("bed") or id == "crib":
		return ["sleep", "nap"] if id != "crib" else []
	if id.begins_with("sofa") or id.begins_with("armchair"):
		return ["sit", "nap"]
	if id.begins_with("chair") or id == "chair" or id == "office_chair" or id.begins_with("ochair"):
		return ["sit"]
	if id == "tv" or id.begins_with("tv_"):
		return ["tv"]
	if id in ["stove", "counter"] or id.begins_with("kcab") or id.begins_with("stove_p"):
		return ["cook", "cook_recipe", "snack"]
	if id == "kid_bed":
		return ["sleep", "nap"]
	if id in ["toybox", "blocks", "rocking_horse"]:
		return ["play_toys"]
	if id == "kid_desk":
		return ["homework", "puzzle"]
	if id == "pond":
		return ["fish"]
	if id == "pool":
		return ["swim"]
	if id == "bench":
		return ["sit"]
	if id == "orange_tree":
		return ["water_tree", "prune_tree", "pick_orange", "eat_orange", "replant_tree"]
	if id == "garden_bed":
		return ["sow_tomato", "sow_carrot", "sow_strawberry", "sow_pumpkin", "sow_cabbage", "water_bed", "garden", "harvest"]
	if id == "easel":
		return ["paint"]
	if id == "piano":
		return ["piano"]
	if id.begins_with("fridge"):
		return ["snack", "cook"]
	if id == "table" or id.begins_with("ktable") or id.begins_with("table_p"):
		return ["dine"]
	if id == "toilet" or id == "bath_4" or id.begins_with("toilet_p"):
		return ["toilet"]
	if id == "bath_7":
		return ["shower"]
	if id == "bathtub" or id.begins_with("bathtub_p") or id in ["bath_6"]:
		return ["bath"]
	if id == "sink" or id.begins_with("sink_p"):
		return ["wash"]
	if id == "bath_5":
		return ["mirror", "wash"]
	if id == "bookshelf" or id.begins_with("shelf") or id.begins_with("books") or id == "vitrine":
		return ["read"]
	if id == "desk_2":
		return ["work", "game", "homework"]
	if id == "desk":
		return ["write", "puzzle", "homework"]
	if id == "med_3" or id.begins_with("med_"):
		return ["research"]
	if id == "campfire_1":
		return ["warm", "roast"]
	if id == "log_1":
		return ["sit"]
	if id == "guitar":
		return ["guitar"]
	if id == "music_4":
		return ["drums"]
	if id == "music_1" or id == "music_2" or id == "music_3":
		return ["dance"]
	if id in ["gym_1", "gym_2"]:
		return ["lift"]
	if id == "gym_4":
		return ["train"]
	if id in ["gym_3", "gym_5"]:
		return ["ball"]
	if id.begins_with("plant") or id.begins_with("planter"):
		return ["water"]
	if id.begins_with("wardrobe") or id.begins_with("dresser") or id.begins_with("cabinet") or id.begins_with("jacket"):
		return ["outfit"]
	if id.begins_with("kitem") or id.begins_with("ketchup"):
		return ["snack"]
	if id.begins_with("ctable"):
		return ["coffee"]
	if id.begins_with("micro_"):
		return ["heat"]
	if id.begins_with("washer"):
		return ["laundry"]
	if id.begins_with("hamper"):
		return ["tidy"]
	if id.begins_with("fruit_"):
		return ["fruit"]
	if id.begins_with("glass_") or id.begins_with("bottle_"):
		return ["drink"]
	if id.begins_with("camera_"):
		return ["photo"]
	if id == "music_5":
		return ["dance"]
	if id == "music_6":
		return ["keys"]
	if id == "gym_6" or id == "gym_7":
		return ["curl"]
	if id == "gym_8":
		return ["train"]
	if id.begins_with("plunger"):
		return ["plunge"]
	if id.begins_with("towel"):
		return ["dry"]
	if id.begins_with("picture"):
		return ["art"]
	return []


static func comfort_value(id: String) -> float:
	if id.begins_with("sofa") or id.begins_with("armchair"):
		return 8.0
	if id.begins_with("bed") or id == "bed":
		return 6.0
	if id.begins_with("plant") or id.begins_with("planter"):
		return 4.0
	if id.begins_with("lamp") or id == "lamp" or id == "table_lamp":
		return 4.0
	if id == "tv" or id.begins_with("shelf") or id == "bookshelf" or id == "rug":
		return 3.0
	if id.begins_with("curtain") or id.begins_with("pillow"):
		return 3.0
	return 1.5


static func xp_needed(level: int) -> float:
	return 80.0 + 40.0 * float(level)


static func hour_str(minutes: float) -> String:
	var m: int = int(minutes) % 1440
	return "%02d:%02d" % [m / 60, m % 60]
