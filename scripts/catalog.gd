extends RefCounted
## Каталог мебели и процедурные модели.

# id -> название, цена, габариты (ширина, глубина), высота
const ITEMS := {
	"nat_tree_1": {"name": "Дерево 1", "price": 60, "w": 1.00, "d": 1.00, "h": 4.00},
	"nat_tree_2": {"name": "Дерево 2", "price": 60, "w": 1.00, "d": 1.00, "h": 4.00},
	"nat_tree_3": {"name": "Дерево 3", "price": 60, "w": 1.00, "d": 1.00, "h": 4.00},
	"nat_tree_4": {"name": "Дерево 4", "price": 60, "w": 1.00, "d": 1.00, "h": 4.00},
	"nat_tree_5": {"name": "Дерево 5", "price": 60, "w": 1.00, "d": 1.00, "h": 4.00},
	"nat_pine_1": {"name": "Сосна 1", "price": 60, "w": 1.00, "d": 1.00, "h": 4.40},
	"nat_pine_2": {"name": "Сосна 2", "price": 60, "w": 1.00, "d": 1.00, "h": 4.40},
	"nat_pine_3": {"name": "Сосна 3", "price": 60, "w": 1.00, "d": 1.00, "h": 4.40},
	"nat_pine_4": {"name": "Сосна 4", "price": 60, "w": 1.00, "d": 1.00, "h": 4.40},
	"nat_pine_5": {"name": "Сосна 5", "price": 60, "w": 1.00, "d": 1.00, "h": 4.40},
	"nat_birch_1": {"name": "Береза 1", "price": 60, "w": 1.00, "d": 1.00, "h": 4.20},
	"nat_birch_2": {"name": "Береза 2", "price": 60, "w": 1.00, "d": 1.00, "h": 4.20},
	"nat_birch_3": {"name": "Береза 3", "price": 60, "w": 1.00, "d": 1.00, "h": 4.20},
	"nat_birch_4": {"name": "Береза 4", "price": 60, "w": 1.00, "d": 1.00, "h": 4.20},
	"nat_birch_5": {"name": "Береза 5", "price": 60, "w": 1.00, "d": 1.00, "h": 4.20},
	"nat_maple_1": {"name": "Клен 1", "price": 70, "w": 1.00, "d": 1.00, "h": 4.60},
	"nat_maple_2": {"name": "Клен 2", "price": 70, "w": 1.00, "d": 1.00, "h": 4.60},
	"nat_maple_3": {"name": "Клен 3", "price": 70, "w": 1.00, "d": 1.00, "h": 4.60},
	"nat_maple_4": {"name": "Клен 4", "price": 70, "w": 1.00, "d": 1.00, "h": 4.60},
	"nat_maple_5": {"name": "Клен 5", "price": 70, "w": 1.00, "d": 1.00, "h": 4.60},
	"nat_palm_1": {"name": "Пальма 1", "price": 80, "w": 1.00, "d": 1.00, "h": 4.50},
	"nat_palm_2": {"name": "Пальма 2", "price": 80, "w": 1.00, "d": 1.00, "h": 4.50},
	"nat_palm_3": {"name": "Пальма 3", "price": 80, "w": 1.00, "d": 1.00, "h": 4.50},
	"nat_palm_4": {"name": "Пальма 4", "price": 80, "w": 1.00, "d": 1.00, "h": 4.50},
	"nat_palm_5": {"name": "Пальма 5", "price": 80, "w": 1.00, "d": 1.00, "h": 4.50},
	"nat_dead_1": {"name": "Сухе дерево 1", "price": 30, "w": 1.00, "d": 1.00, "h": 3.00},
	"nat_dead_2": {"name": "Сухе дерево 2", "price": 30, "w": 1.00, "d": 1.00, "h": 3.00},
	"nat_dead_3": {"name": "Сухе дерево 3", "price": 30, "w": 1.00, "d": 1.00, "h": 3.00},
	"nat_dead_4": {"name": "Сухе дерево 4", "price": 30, "w": 1.00, "d": 1.00, "h": 3.00},
	"nat_dead_5": {"name": "Сухе дерево 5", "price": 30, "w": 1.00, "d": 1.00, "h": 3.00},
	"nat_dead_6": {"name": "Сухе дерево 6", "price": 30, "w": 1.00, "d": 1.00, "h": 3.40},
	"nat_dead_7": {"name": "Сухе дерево 7", "price": 30, "w": 1.00, "d": 1.00, "h": 3.40},
	"nat_dead_8": {"name": "Сухе дерево 8", "price": 30, "w": 1.00, "d": 1.00, "h": 3.40},
	"nat_dead_9": {"name": "Сухе дерево 9", "price": 30, "w": 1.00, "d": 1.00, "h": 3.40},
	"nat_dead_10": {"name": "Сухе дерево 10", "price": 30, "w": 1.00, "d": 1.00, "h": 3.40},
	"nat_bush_1": {"name": "Рослина", "price": 15, "w": 1.00, "d": 1.00, "h": 1.00},
	"nat_bush_2": {"name": "Кущ", "price": 15, "w": 1.00, "d": 1.00, "h": 1.00},
	"nat_bush_3": {"name": "Кущ з квітами", "price": 15, "w": 1.00, "d": 1.00, "h": 1.00},
	"nat_fbush_1": {"name": "Кущ-квітник 1", "price": 20, "w": 1.00, "d": 1.00, "h": 1.10},
	"nat_fbush_2": {"name": "Кущ-квітник 2", "price": 20, "w": 1.00, "d": 1.00, "h": 1.10},
	"nat_fbush_3": {"name": "Пелюстки", "price": 20, "w": 1.00, "d": 1.00, "h": 1.10},
	"nat_flower_1": {"name": "Квіти 1", "price": 8, "w": 0.50, "d": 0.50, "h": 0.40},
	"nat_flower_2": {"name": "Квіти 2", "price": 8, "w": 0.50, "d": 0.50, "h": 0.40},
	"nat_flower_3": {"name": "Квіти 3", "price": 8, "w": 0.50, "d": 0.50, "h": 0.40},
	"nat_flower_4": {"name": "Квіти 4", "price": 8, "w": 0.50, "d": 0.50, "h": 0.40},
	"nat_flower_5": {"name": "Квіти 5", "price": 8, "w": 0.50, "d": 0.50, "h": 0.40},
	"nat_flower_6": {"name": "Квіти 6", "price": 8, "w": 0.50, "d": 0.50, "h": 0.40},
	"nat_flower_7": {"name": "Квіти 7", "price": 8, "w": 0.50, "d": 0.50, "h": 0.40},
	"nat_grass_1": {"name": "Трава мала", "price": 5, "w": 0.50, "d": 0.50, "h": 0.40},
	"nat_grass_2": {"name": "Трава велика", "price": 5, "w": 0.50, "d": 0.50, "h": 0.40},
	"nat_rock_1": {"name": "Валун 1", "price": 12, "w": 1.00, "d": 1.00, "h": 0.80},
	"nat_rock_2": {"name": "Валун 2", "price": 12, "w": 1.00, "d": 1.00, "h": 0.80},
	"nat_rock_3": {"name": "Валун 3", "price": 12, "w": 1.00, "d": 1.00, "h": 0.80},
	"nat_rock_4": {"name": "Валун 4", "price": 12, "w": 1.00, "d": 1.00, "h": 0.80},
	"nat_rock_5": {"name": "Валун 5", "price": 12, "w": 1.00, "d": 1.00, "h": 0.80},
	"campfire_1": {"name": "Багаття", "price": 50, "w": 1.30, "d": 1.30, "h": 0.40},
	"log_1": {"name": "Колода", "price": 20, "w": 1.40, "d": 0.50, "h": 0.40},
	"plant_s1": {"name": "Сансев'єрія", "price": 25, "w": 0.50, "d": 0.50, "h": 0.90},
	"bed_4": {"name": "Ліжко 4", "price": 90, "w": 0.843, "d": 2.100, "h": 0.808},
	"chair_5": {"name": "Стілець 5", "price": 35, "w": 0.631, "d": 0.819, "h": 1.071},
	"armchair_5": {"name": "Крісло 5", "price": 70, "w": 0.833, "d": 0.660, "h": 1.072},
	"sofa_3": {"name": "Диван 3", "price": 130, "w": 2.765, "d": 0.887, "h": 0.938},
	"desk_2": {"name": "Комп'ютерний стіл", "price": 110, "w": 2.000, "d": 1.000, "h": 0.807},
	"ctable_1": {"name": "Журнальний столик", "price": 60, "w": 2.000, "d": 1.089, "h": 0.500},
	"dresser_2": {"name": "Комод 2", "price": 75, "w": 1.573, "d": 0.664, "h": 1.010},
	"wardrobe_2": {"name": "Шафа 2", "price": 100, "w": 1.808, "d": 0.523, "h": 2.350},
	"cabinet_5": {"name": "Шафа-пенал", "price": 60, "w": 0.510, "d": 0.523, "h": 2.350},
	"kcab_1": {"name": "Кухонна тумба", "price": 70, "w": 1.001, "d": 0.685, "h": 1.138},
	"fridge_2": {"name": "Холодильник 2", "price": 130, "w": 0.819, "d": 0.938, "h": 2.115},
	"micro_1": {"name": "Мікрохвильовка", "price": 45, "w": 0.500, "d": 0.378, "h": 0.300},
	"washer_1": {"name": "Пральна машина", "price": 120, "w": 0.600, "d": 0.639, "h": 0.850},
	"hamper_1": {"name": "Кошик для білизни", "price": 25, "w": 0.632, "d": 0.637, "h": 0.711},
	"towel_1": {"name": "Рушник", "price": 8, "w": 0.384, "d": 0.348, "h": 0.284},
	"jacket_1": {"name": "Куртка", "price": 20, "w": 0.614, "d": 0.273, "h": 0.848},
	"glass_1": {"name": "Келих", "price": 5, "w": 0.126, "d": 0.126, "h": 0.206},
	"bottle_1": {"name": "Пляшка води", "price": 3, "w": 0.142, "d": 0.142, "h": 0.382},
	"ketchup_1": {"name": "Кетчуп", "price": 3, "w": 0.159, "d": 0.159, "h": 0.359},
	"fruit_1": {"name": "Фруктова ваза", "price": 15, "w": 0.410, "d": 0.410, "h": 0.450},
	"plunger_1": {"name": "Вантуз", "price": 6, "w": 0.251, "d": 0.251, "h": 0.477},
	"plant3": {"name": "Квітка", "price": 18, "w": 0.480, "d": 0.554, "h": 0.431},
	"planter_4": {"name": "Горщик", "price": 12, "w": 0.384, "d": 0.384, "h": 0.265},
	"camera_1": {"name": "Фотоапарат", "price": 45, "w": 0.237, "d": 0.154, "h": 0.138},
	"tv_2": {"name": "Телевізор 2", "price": 150, "w": 1.400, "d": 0.057, "h": 0.800},
	"music_5": {"name": "Колонка", "price": 40, "w": 0.232, "d": 0.348, "h": 1.002},
	"music_6": {"name": "Синтезатор", "price": 120, "w": 1.069, "d": 0.369, "h": 0.794},
	"gym_6": {"name": "Гантеля 1", "price": 15, "w": 0.519, "d": 0.240, "h": 0.240},
	"gym_7": {"name": "Гантеля 2", "price": 15, "w": 0.426, "d": 0.240, "h": 0.240},
	"gym_8": {"name": "Диски для штанги", "price": 25, "w": 0.696, "d": 0.751, "h": 0.358},
	"floorlamp_1": {"name": "Торшер", "price": 35, "w": 0.592, "d": 0.592, "h": 1.788},
	"lamp_5": {"name": "Лампа 5", "price": 20, "w": 0.563, "d": 0.563, "h": 0.944},
	"picture_1": {"name": "Картина", "price": 40, "w": 1.140, "d": 0.098, "h": 1.446},
	"lantern_1": {"name": "Ліхтар дерев'яний", "price": 40, "w": 0.32, "d": 0.32, "h": 0.48},
	"lantern_2": {"name": "Ліхтар малий", "price": 35, "w": 0.62, "d": 0.62, "h": 0.71},
	"lantern_3": {"name": "Ліхтар темний", "price": 30, "w": 0.42, "d": 0.42, "h": 0.58},
	"lantern_4": {"name": "Ліхтар середній", "price": 55, "w": 0.76, "d": 0.68, "h": 0.87},
	"lantern_5": {"name": "Ліхтар високий", "price": 60, "w": 0.48, "d": 0.48, "h": 1.49},
	"lantern_6": {"name": "Паперовий ліхтар", "price": 70, "w": 1.02, "d": 0.72, "h": 2.27},
	"lantern_7": {"name": "Садовий ліхтар", "price": 65, "w": 0.6, "d": 0.6, "h": 2.05},
	"lantern_8": {"name": "Ліхтар на стійці", "price": 75, "w": 0.3, "d": 0.9, "h": 2.26},
	"lantern_9": {"name": "Ліхтар з кронштейном", "price": 70, "w": 0.3, "d": 0.9, "h": 2.23},
	"picture_2": {"name": "Пейзаж", "price": 30, "w": 1.0, "d": 0.06, "h": 0.7},
	"mirror_1": {"name": "Дзеркало", "price": 45, "w": 0.9, "d": 0.06, "h": 1.5},
	"mirror_2": {"name": "Високе дзеркало", "price": 70, "w": 0.7, "d": 0.06, "h": 1.9},
	"clock_1": {"name": "Годинник", "price": 25, "w": 0.5, "d": 0.06, "h": 0.5},
	"sconce_1": {"name": "Бра", "price": 28, "w": 0.3, "d": 0.2, "h": 0.4},
	"stairs": {"name": "Сходи", "price": 400, "w": 1.0, "d": 3.0, "h": 2.6},
	"bed": {"name": "Ліжко", "price": 120, "w": 1.845, "d": 2.253, "h": 1.022},
	"sofa": {"name": "Диван", "price": 140, "w": 1.854, "d": 0.872, "h": 0.761},
	"table": {"name": "Стіл", "price": 80, "w": 1.2, "d": 0.8, "h": 0.75},
	"chair": {"name": "Стілець", "price": 40, "w": 0.526, "d": 0.452, "h": 0.636},
	"wardrobe": {"name": "Шафа", "price": 110, "w": 1.09, "d": 0.497, "h": 1.927},
	"counter": {"name": "Кухонний блок", "price": 150, "w": 1.828, "d": 1.186, "h": 1.77},
	"toilet": {"name": "Унітаз", "price": 90, "w": 0.5, "d": 0.7, "h": 0.75},
	"bathtub": {"name": "Ванна", "price": 200, "w": 0.761, "d": 1.45, "h": 0.476},
	"tv": {"name": "ТВ-тумба", "price": 90, "w": 1.2, "d": 0.4, "h": 1.1},
	"plant": {"name": "Рослина", "price": 25, "w": 0.434, "d": 0.396, "h": 0.385},
	"fridge": {"name": "Холодильник", "price": 170, "w": 0.798, "d": 0.527, "h": 1.982},
	"stove": {"name": "Плита", "price": 130, "w": 0.7, "d": 0.7, "h": 0.9},
	"sink": {"name": "Раковина", "price": 100, "w": 1.03, "d": 0.491, "h": 1.186},
	"bookshelf": {"name": "Книжкова полиця", "price": 95, "w": 1.087, "d": 0.331, "h": 2.3},
	"desk": {"name": "Письмовий стіл", "price": 110, "w": 1.3, "d": 0.65, "h": 0.75},
	"armchair": {"name": "Крісло", "price": 85, "w": 0.966, "d": 0.714, "h": 0.751},
	"rug": {"name": "Килим", "price": 60, "w": 2.0, "d": 1.4, "h": 0.03},
	"lamp": {"name": "Торшер", "price": 45, "w": 0.404, "d": 0.625, "h": 1.994},
	"nightstand": {"name": "Тумбочка", "price": 50, "w": 0.399, "d": 0.344, "h": 0.608},
	"office_chair": {"name": "Офісне крісло", "price": 70, "w": 0.608, "d": 0.638, "h": 0.847},
	"dresser": {"name": "Комод", "price": 120, "w": 1.83, "d": 0.427, "h": 1.06},
	"table_lamp": {"name": "Настільна лампа", "price": 30, "w": 0.401, "d": 0.401, "h": 0.568},
	"crib": {"name": "Дитяче ліжечко", "price": 110, "w": 1.277, "d": 0.669, "h": 1.535},
	"plant2": {"name": "Кімнатна квітка", "price": 35, "w": 0.543, "d": 0.518, "h": 0.53},
	"vitrine": {"name": "Вітрина", "price": 150, "w": 1.065, "d": 0.435, "h": 1.98},
	"kid_bed": {"name": "Дитяче ліжко", "price": 90, "w": 1.0, "d": 1.9, "h": 0.8},
	"toybox": {"name": "Скриня з іграшками", "price": 45, "w": 0.9, "d": 0.5, "h": 0.5},
	"blocks": {"name": "Кубики", "price": 25, "w": 0.6, "d": 0.6, "h": 0.3},
	"teddy": {"name": "Плюшевий ведмедик", "price": 20, "w": 0.4, "d": 0.4, "h": 0.5},
	"kid_desk": {"name": "Дитячий стіл", "price": 60, "w": 1.0, "d": 0.6, "h": 0.55},
	"rocking_horse": {"name": "Конячка-гойдалка", "price": 70, "w": 0.5, "d": 1.0, "h": 0.8},
	"tree_s": {"name": "Дерево", "price": 40, "w": 1.0, "d": 1.0, "h": 3.2},
	"bush": {"name": "Кущ", "price": 15, "w": 0.9, "d": 0.9, "h": 0.8},
	"rock_s": {"name": "Камінь", "price": 10, "w": 0.9, "d": 0.8, "h": 0.6},
	"flowerbed": {"name": "Клумба", "price": 25, "w": 1.4, "d": 0.8, "h": 0.4},
	"bench": {"name": "Лавка", "price": 45, "w": 1.5, "d": 0.5, "h": 0.8},
	"pool": {"name": "Басейн", "price": 500, "w": 4.0, "d": 3.0, "h": 0.3},
	"pond": {"name": "Ставок", "price": 200, "w": 3.0, "d": 3.0, "h": 0.12},
	"orange_tree": {"name": "Апельсинове дерево", "price": 90, "w": 1.6, "d": 1.6, "h": 3.6},
	"garden_bed": {"name": "Грядка", "price": 60, "w": 1.6, "d": 0.9, "h": 0.4},
	"easel": {"name": "Мольберт", "price": 70, "w": 0.7, "d": 0.7, "h": 1.6},
	"piano": {"name": "Піаніно", "price": 260, "w": 1.3, "d": 1.0, "h": 1.2},
	"guitar": {"name": "Гітара", "price": 80, "w": 0.373, "d": 0.118, "h": 0.979},
	"armchair_1": {"name": "Крісло 1", "price": 25, "w": 0.911, "d": 0.701, "h": 0.755},
	"armchair_2": {"name": "Крісло 2", "price": 20, "w": 0.819, "d": 0.647, "h": 0.441},
	"armchair_3": {"name": "Крісло 3", "price": 25, "w": 0.739, "d": 0.623, "h": 0.726},
	"armchair_4": {"name": "Крісло 4", "price": 25, "w": 0.912, "d": 0.747, "h": 0.733},
	"bath_1": {"name": "Сантехніка 1", "price": 15, "w": 0.536, "d": 0.168, "h": 0.401},
	"bath_2": {"name": "Сантехніка 2", "price": 15, "w": 0.238, "d": 0.106, "h": 0.471},
	"bath_3": {"name": "Сантехніка 3", "price": 15, "w": 0.266, "d": 0.232, "h": 0.146},
	"bath_4": {"name": "Сантехніка 4", "price": 20, "w": 0.513, "d": 0.807, "h": 0.743},
	"bath_5": {"name": "Сантехніка 5", "price": 15, "w": 0.933, "d": 0.13, "h": 0.661},
	"bath_6": {"name": "Сантехніка 6", "price": 15, "w": 0.287, "d": 0.453, "h": 0.297},
	"bath_7": {"name": "Сантехніка 7", "price": 120, "w": 1.185, "d": 1.249, "h": 2.3},
	"bed_1": {"name": "Ліжко 1", "price": 300, "w": 2.994, "d": 1.537, "h": 2.3},
	"bed_2": {"name": "Ліжко 2", "price": 125, "w": 1.575, "d": 2.45, "h": 1.147},
	"bed_3": {"name": "Ліжко 3", "price": 40, "w": 0.93, "d": 1.962, "h": 0.54},
	"books_1": {"name": "Книги 1", "price": 15, "w": 0.236, "d": 0.153, "h": 0.096},
	"books_2": {"name": "Книги 2", "price": 15, "w": 0.546, "d": 0.153, "h": 0.239},
	"books_3": {"name": "Книги 3", "price": 15, "w": 0.541, "d": 0.162, "h": 0.205},
	"books_4": {"name": "Книги 4", "price": 15, "w": 0.737, "d": 0.165, "h": 0.257},
	"books_5": {"name": "Книги 5", "price": 15, "w": 0.764, "d": 0.189, "h": 0.225},
	"cabinet_1": {"name": "Шафка 1", "price": 110, "w": 4.973, "d": 0.427, "h": 1.789},
	"cabinet_2": {"name": "Шафка 2", "price": 20, "w": 0.799, "d": 0.462, "h": 0.82},
	"cabinet_3": {"name": "Шафка 3", "price": 20, "w": 0.591, "d": 0.305, "h": 0.649},
	"cabinet_4": {"name": "Шафка 4", "price": 20, "w": 1.522, "d": 0.417, "h": 0.434},
	"chair_1": {"name": "Стілець 1", "price": 20, "w": 0.595, "d": 0.704, "h": 0.665},
	"chair_2": {"name": "Стілець 2", "price": 20, "w": 0.481, "d": 0.494, "h": 0.945},
	"chair_3": {"name": "Стілець 3", "price": 25, "w": 0.645, "d": 0.654, "h": 0.745},
	"chair_4": {"name": "Стілець 4", "price": 20, "w": 0.546, "d": 0.5, "h": 0.79},
	"curtain_1": {"name": "Штори 1", "price": 20, "w": 1.892, "d": 0.041, "h": 2.051},
	"curtain_2": {"name": "Штори 2", "price": 20, "w": 1.974, "d": 0.031, "h": 1.908},
	"curtain_3": {"name": "Штори 3", "price": 20, "w": 1.614, "d": 0.041, "h": 1.809},
	"curtain_4": {"name": "Штори 4", "price": 15, "w": 2.096, "d": 0.046, "h": 0.494},
	"door_1": {"name": "Двері 1", "price": 20, "w": 0.918, "d": 0.088, "h": 1.993},
	"door_2": {"name": "Двері 2", "price": 20, "w": 0.922, "d": 0.16, "h": 1.951},
	"door_3": {"name": "Двері 3", "price": 20, "w": 0.94, "d": 0.163, "h": 1.988},
	"door_4": {"name": "Двері 4", "price": 25, "w": 1.543, "d": 0.104, "h": 1.978},
	"gym_1": {"name": "Спорт-інвентар 1", "price": 15, "w": 1.355, "d": 0.267, "h": 0.267},
	"gym_2": {"name": "Спорт-інвентар 2", "price": 15, "w": 0.655, "d": 0.655, "h": 0.097},
	"gym_3": {"name": "Спорт-інвентар 3", "price": 20, "w": 0.522, "d": 0.524, "h": 0.522},
	"gym_4": {"name": "Спорт-інвентар 4", "price": 35, "w": 0.671, "d": 1.436, "h": 0.908},
	"gym_5": {"name": "Спорт-інвентар 5", "price": 20, "w": 0.516, "d": 0.518, "h": 0.509},
	"med_1": {"name": "Мед. предмет 1", "price": 20, "w": 0.334, "d": 0.666, "h": 0.669},
	"med_2": {"name": "Мед. предмет 2", "price": 20, "w": 0.435, "d": 0.432, "h": 1.117},
	"med_3": {"name": "Мед. предмет 3", "price": 15, "w": 0.247, "d": 0.272, "h": 0.484},
	"med_4": {"name": "Мед. предмет 4", "price": 15, "w": 0.403, "d": 0.156, "h": 0.32},
	"med_5": {"name": "Мед. предмет 5", "price": 30, "w": 0.781, "d": 0.781, "h": 0.946},
	"med_6": {"name": "Мед. предмет 6", "price": 15, "w": 0.753, "d": 0.037, "h": 0.833},
	"lamp_1": {"name": "Лампа 1", "price": 15, "w": 0.1, "d": 0.125, "h": 0.264},
	"lamp_2": {"name": "Лампа 2", "price": 15, "w": 0.162, "d": 0.158, "h": 0.198},
	"lamp_3": {"name": "Лампа 3", "price": 15, "w": 0.151, "d": 0.158, "h": 0.331},
	"lamp_4": {"name": "Лампа 4", "price": 15, "w": 0.211, "d": 0.276, "h": 0.49},
	"music_1": {"name": "Музика 1", "price": 15, "w": 0.341, "d": 0.178, "h": 0.26},
	"music_2": {"name": "Музика 2", "price": 15, "w": 0.122, "d": 0.184, "h": 0.216},
	"music_3": {"name": "Музика 3", "price": 15, "w": 0.299, "d": 0.281, "h": 0.524},
	"music_4": {"name": "Музика 4", "price": 20, "w": 0.528, "d": 0.507, "h": 0.99},
	"ochair_1": {"name": "Офісне крісло 1", "price": 20, "w": 0.592, "d": 0.483, "h": 0.814},
	"planter_1": {"name": "Вазон 1", "price": 15, "w": 0.281, "d": 0.281, "h": 0.108},
	"planter_2": {"name": "Вазон 2", "price": 15, "w": 0.284, "d": 0.284, "h": 0.235},
	"planter_3": {"name": "Вазон 3", "price": 15, "w": 0.24, "d": 0.243, "h": 0.251},
	"prop_1": {"name": "Декор 1", "price": 15, "w": 0.336, "d": 0.44, "h": 0.272},
	"prop_2": {"name": "Декор 2", "price": 15, "w": 0.112, "d": 0.114, "h": 0.172},
	"prop_3": {"name": "Декор 3", "price": 15, "w": 0.296, "d": 0.054, "h": 0.141},
	"prop_4": {"name": "Декор 4", "price": 15, "w": 0.164, "d": 0.162, "h": 0.108},
	"prop_5": {"name": "Декор 5", "price": 15, "w": 0.111, "d": 0.114, "h": 0.155},
	"prop_6": {"name": "Декор 6", "price": 15, "w": 0.297, "d": 0.282, "h": 0.172},
	"prop_7": {"name": "Декор 7", "price": 15, "w": 0.075, "d": 0.258, "h": 0.353},
	"prop_8": {"name": "Декор 8", "price": 15, "w": 0.278, "d": 0.198, "h": 0.518},
	"prop_9": {"name": "Декор 9", "price": 15, "w": 0.096, "d": 0.096, "h": 0.191},
	"prop_10": {"name": "Декор 10", "price": 15, "w": 0.071, "d": 0.081, "h": 0.251},
	"prop_11": {"name": "Декор 11", "price": 15, "w": 0.093, "d": 0.095, "h": 0.208},
	"prop_12": {"name": "Декор 12", "price": 15, "w": 0.233, "d": 0.083, "h": 0.149},
	"prop_13": {"name": "Декор 13", "price": 15, "w": 0.136, "d": 0.136, "h": 0.226},
	"shelf_1": {"name": "Полиця 1", "price": 30, "w": 1.221, "d": 0.396, "h": 1.202},
	"shelf_2": {"name": "Полиця 2", "price": 25, "w": 1.367, "d": 0.365, "h": 0.896},
	"shelf_3": {"name": "Полиця 3", "price": 15, "w": 0.721, "d": 0.149, "h": 0.923},
	"shelf_4": {"name": "Полиця 4", "price": 15, "w": 0.415, "d": 0.207, "h": 0.434},
	"sofa_1": {"name": "Диван 1", "price": 40, "w": 1.856, "d": 0.903, "h": 0.65},
	"sofa_2": {"name": "Диван 2", "price": 30, "w": 1.42, "d": 0.708, "h": 0.527},
	"ktable_1": {"name": "Кухонний стіл 1", "price": 30, "w": 1.763, "d": 0.565, "h": 0.66},
	"kitem_1": {"name": "Кухонний предмет 1", "price": 15, "w": 0.34, "d": 0.272, "h": 0.538},
	"kitem_2": {"name": "Кухонний предмет 2", "price": 15, "w": 0.646, "d": 0.057, "h": 0.434},
	"kitem_3": {"name": "Кухонний предмет 3", "price": 15, "w": 0.168, "d": 0.331, "h": 0.193},
	"kitem_4": {"name": "Кухонний предмет 4", "price": 15, "w": 0.113, "d": 0.106, "h": 0.152},
	"kitem_5": {"name": "Кухонний предмет 5", "price": 15, "w": 0.092, "d": 0.087, "h": 0.105},
	"kitem_6": {"name": "Кухонний предмет 6", "price": 15, "w": 0.085, "d": 0.08, "h": 0.114},
	"kitem_7": {"name": "Кухонний предмет 7", "price": 15, "w": 0.113, "d": 0.106, "h": 0.152},
	"kitem_8": {"name": "Кухонний предмет 8", "price": 15, "w": 0.108, "d": 0.11, "h": 0.092},
	"kitem_9": {"name": "Кухонний предмет 9", "price": 15, "w": 0.06, "d": 0.06, "h": 0.138},
	"kitem_10": {"name": "Кухонний предмет 10", "price": 15, "w": 0.059, "d": 0.059, "h": 0.136},
	"kitem_11": {"name": "Кухонний предмет 11", "price": 15, "w": 0.114, "d": 0.114, "h": 0.155},
	"pillow_1": {"name": "Подушка 1", "price": 15, "w": 0.405, "d": 0.224, "h": 0.362},
	"pillow_2": {"name": "Подушка 2", "price": 15, "w": 0.392, "d": 0.237, "h": 0.31},
	"pillow_3": {"name": "Подушка 3", "price": 15, "w": 0.474, "d": 0.198, "h": 0.325},
	"pillow_4": {"name": "Подушка 4", "price": 15, "w": 0.468, "d": 0.221, "h": 0.244},
	"sink_p_bath": {"name": "Раковина (ванна)", "price": 60, "w": 0.695, "d": 0.408, "h": 0.723},
	"wall_p_tpholder": {"name": "Тримач паперу", "price": 8, "w": 0.150, "d": 0.087, "h": 0.172},
	"bathtub_p": {"name": "Ванна", "price": 160, "w": 0.804, "d": 1.950, "h": 0.630},
	"bed_p_king": {"name": "Ліжко King", "price": 260, "w": 1.532, "d": 1.976, "h": 0.607},
	"bed_p_single": {"name": "Ліжко одномісне", "price": 110, "w": 0.990, "d": 1.970, "h": 0.677},
	"bed_p_bunk": {"name": "Двоярусне ліжко", "price": 190, "w": 1.084, "d": 1.999, "h": 1.515},
	"plant_p_cactus": {"name": "Кактус", "price": 12, "w": 0.171, "d": 0.169, "h": 0.422},
	"lamp_p_ceil_1": {"name": "Стельовий світильник 1", "price": 40, "w": 0.180, "d": 0.179, "h": 0.506},
	"chair_p_1": {"name": "Стілець P1", "price": 35, "w": 0.381, "d": 0.413, "h": 0.884},
	"chair_p_2": {"name": "Стілець P2", "price": 35, "w": 0.381, "d": 0.413, "h": 0.884},
	"sofa_p_large": {"name": "Великий диван", "price": 220, "w": 2.738, "d": 0.996, "h": 1.053},
	"sofa_p_medium": {"name": "Диван середній", "price": 170, "w": 2.259, "d": 1.000, "h": 0.980},
	"sofa_p_medium2": {"name": "Диван середній 2", "price": 170, "w": 2.344, "d": 1.102, "h": 0.955},
	"sofa_p_small": {"name": "Диван малий", "price": 120, "w": 1.443, "d": 1.102, "h": 0.955},
	"sofa_p_small2": {"name": "Диван малий 2", "price": 120, "w": 1.057, "d": 0.996, "h": 0.635},
	"sofa_p_l": {"name": "Кутовий диван", "price": 280, "w": 2.807, "d": 2.163, "h": 1.131},
	"curtain_p_double": {"name": "Подвійні штори", "price": 30, "w": 1.734, "d": 0.238, "h": 2.172},
	"plant_p_dead": {"name": "Засохла рослина", "price": 5, "w": 0.259, "d": 0.259, "h": 0.778},
	"dresser_p_1": {"name": "Комод P1", "price": 70, "w": 1.397, "d": 0.559, "h": 0.676},
	"dresser_p_2": {"name": "Комод P2", "price": 80, "w": 1.397, "d": 0.559, "h": 1.035},
	"dresser_p_3": {"name": "Довгий комод", "price": 110, "w": 2.018, "d": 0.559, "h": 0.652},
	"dresser_p_4": {"name": "Комод P4", "price": 70, "w": 1.397, "d": 0.576, "h": 0.666},
	"dresser_p_5": {"name": "Комод P5", "price": 120, "w": 2.077, "d": 0.668, "h": 0.789},
	"fireplace_p": {"name": "Камін", "price": 240, "w": 1.625, "d": 0.579, "h": 1.281},
	"plant_p_1": {"name": "Рослина P1", "price": 15, "w": 0.125, "d": 0.125, "h": 0.192},
	"plant_p_2": {"name": "Рослина P2", "price": 20, "w": 0.256, "d": 0.264, "h": 0.212},
	"plant_p_3": {"name": "Рослина P3", "price": 25, "w": 0.169, "d": 0.169, "h": 0.464},
	"plant_p_4": {"name": "Велика рослина P4", "price": 40, "w": 0.583, "d": 0.610, "h": 0.441},
	"plant_p_5": {"name": "Велика рослина P5", "price": 40, "w": 0.520, "d": 0.525, "h": 0.479},
	"plant_p_6": {"name": "Рослина P6", "price": 30, "w": 0.385, "d": 0.347, "h": 0.359},
	"fridge_p": {"name": "Холодильник P", "price": 150, "w": 0.649, "d": 0.651, "h": 1.654},
	"sink_p_kitchen": {"name": "Кухонна раковина", "price": 90, "w": 0.505, "d": 0.560, "h": 0.962},
	"lamp_p_table": {"name": "Лампа", "price": 25, "w": 0.157, "d": 0.165, "h": 0.378},
	"lamp_p_ceil_2": {"name": "Стельовий світильник 2", "price": 30, "w": 0.132, "d": 0.139, "h": 0.239},
	"lamp_p_ceil_3": {"name": "Стельовий світильник 3", "price": 40, "w": 0.220, "d": 0.218, "h": 0.411},
	"lamp_p_ceil_4": {"name": "Стельовий світильник 4", "price": 50, "w": 0.388, "d": 0.388, "h": 0.648},
	"lamp_p_ceil_5": {"name": "Стельовий світильник 5", "price": 45, "w": 0.269, "d": 0.269, "h": 0.339},
	"lamp_p_ceil_6": {"name": "Люстра", "price": 90, "w": 0.407, "d": 0.407, "h": 0.259},
	"lamp_p_ceil_7": {"name": "Кубічний світильник", "price": 45, "w": 0.282, "d": 0.282, "h": 0.518},
	"lamp_p_ceil_8": {"name": "Кубічний світильник 2", "price": 45, "w": 0.277, "d": 0.320, "h": 0.461},
	"lamp_p_ceil_9": {"name": "Світильник-ікосаедр", "price": 60, "w": 0.251, "d": 0.240, "h": 0.440},
	"lamp_p_desk": {"name": "Настільна лампа P", "price": 25, "w": 0.126, "d": 0.227, "h": 0.287},
	"lamp_p_floor_1": {"name": "Торшер P1", "price": 45, "w": 0.200, "d": 0.210, "h": 0.447},
	"lamp_p_floor_2": {"name": "Торшер P2", "price": 55, "w": 0.140, "d": 0.148, "h": 0.802},
	"lamp_p_stand": {"name": "Високий торшер", "price": 70, "w": 0.387, "d": 0.407, "h": 1.497},
	"nightstand_p_1": {"name": "Тумбочка P1", "price": 45, "w": 0.476, "d": 0.476, "h": 0.473},
	"nightstand_p_2": {"name": "Тумбочка P2", "price": 45, "w": 0.476, "d": 0.476, "h": 0.412},
	"nightstand_p_3": {"name": "Тумбочка P3", "price": 45, "w": 0.476, "d": 0.476, "h": 0.414},
	"stove_p": {"name": "Плита з духовкою", "price": 130, "w": 0.586, "d": 0.535, "h": 0.796},
	"rug_p_round": {"name": "Круглий килим", "price": 30, "w": 1.246, "d": 1.266, "h": 0.008},
	"rug_p_1": {"name": "Килим P", "price": 35, "w": 1.066, "d": 1.547, "h": 0.018},
	"shelf_p_large": {"name": "Великий стелаж", "price": 140, "w": 1.690, "d": 0.378, "h": 2.219},
	"shelf_p_small_1": {"name": "Полиця P1", "price": 35, "w": 0.972, "d": 0.275, "h": 0.289},
	"shelf_p_small_2": {"name": "Полиця P2", "price": 30, "w": 0.520, "d": 0.275, "h": 0.195},
	"prop_p_plate": {"name": "Квадратна тарілка", "price": 4, "w": 0.176, "d": 0.176, "h": 0.013},
	"chair_p_stool": {"name": "Табурет", "price": 25, "w": 0.338, "d": 0.355, "h": 0.686},
	"lamp_p_table2": {"name": "Лампа на стіл", "price": 25, "w": 0.175, "d": 0.175, "h": 0.382},
	"table_p_large": {"name": "Великий стіл", "price": 150, "w": 1.857, "d": 0.970, "h": 0.561},
	"table_p_round_1": {"name": "Круглий стіл 1", "price": 80, "w": 0.970, "d": 0.970, "h": 0.604},
	"table_p_round_2": {"name": "Круглий стіл 2", "price": 80, "w": 0.970, "d": 0.970, "h": 0.574},
	"prop_p_tpstack": {"name": "Туалетний папір", "price": 5, "w": 0.167, "d": 0.175, "h": 0.187},
	"toilet_p": {"name": "Унітаз P", "price": 90, "w": 0.598, "d": 0.846, "h": 0.950},
	"wall_p_towelrack": {"name": "Рушникосушарка", "price": 25, "w": 0.592, "d": 0.081, "h": 0.327},
	"bin_p_1": {"name": "Урна 1", "price": 15, "w": 0.377, "d": 0.377, "h": 0.537},
	"bin_p_2": {"name": "Великий смітник", "price": 30, "w": 0.612, "d": 0.612, "h": 0.923},
	"bin_p_3": {"name": "Мала урна", "price": 10, "w": 0.252, "d": 0.153, "h": 0.356},
	"bin_p_4": {"name": "Мала урна 2", "price": 10, "w": 0.232, "d": 0.214, "h": 0.280},
	"bin_p_5": {"name": "Урна 5", "price": 20, "w": 0.609, "d": 0.796, "h": 1.106},
	"washer_p": {"name": "Пральна машина P", "price": 130, "w": 0.646, "d": 0.662, "h": 0.735},
	"column_p": {"name": "Колона", "price": 40, "w": 0.360, "d": 0.360, "h": 2.600},
}

const NATURE := {
	"nat_tree_1": ["trees", "NormalTree_1", "h", 4.0],
	"nat_tree_2": ["trees", "NormalTree_2", "h", 4.0],
	"nat_tree_3": ["trees", "NormalTree_3", "h", 4.0],
	"nat_tree_4": ["trees", "NormalTree_4", "h", 4.0],
	"nat_tree_5": ["trees", "NormalTree_5", "h", 4.0],
	"nat_pine_1": ["pine", "PineTree_1", "h", 4.4],
	"nat_pine_2": ["pine", "PineTree_2", "h", 4.4],
	"nat_pine_3": ["pine", "PineTree_3", "h", 4.4],
	"nat_pine_4": ["pine", "PineTree_4", "h", 4.4],
	"nat_pine_5": ["pine", "PineTree_5", "h", 4.4],
	"nat_birch_1": ["birch", "BirchTree_1", "h", 4.2],
	"nat_birch_2": ["birch", "BirchTree_2", "h", 4.2],
	"nat_birch_3": ["birch", "BirchTree_3", "h", 4.2],
	"nat_birch_4": ["birch", "BirchTree_4", "h", 4.2],
	"nat_birch_5": ["birch", "BirchTree_5", "h", 4.2],
	"nat_maple_1": ["maple", "MapleTree_1", "h", 4.6],
	"nat_maple_2": ["maple", "MapleTree_2", "h", 4.6],
	"nat_maple_3": ["maple", "MapleTree_3", "h", 4.6],
	"nat_maple_4": ["maple", "MapleTree_4", "h", 4.6],
	"nat_maple_5": ["maple", "MapleTree_5", "h", 4.6],
	"nat_palm_1": ["palm", "PalmTree_1", "h", 4.5],
	"nat_palm_2": ["palm", "PalmTree_2", "h", 4.5],
	"nat_palm_3": ["palm", "PalmTree_3", "h", 4.5],
	"nat_palm_4": ["palm", "PalmTree_4", "h", 4.5],
	"nat_palm_5": ["palm", "PalmTree_5", "h", 4.5],
	"nat_dead_1": ["dead_a", "DeadTree_1", "h", 3.0],
	"nat_dead_2": ["dead_a", "DeadTree_2", "h", 3.0],
	"nat_dead_3": ["dead_a", "DeadTree_3", "h", 3.0],
	"nat_dead_4": ["dead_a", "DeadTree_4", "h", 3.0],
	"nat_dead_5": ["dead_a", "DeadTree_5", "h", 3.0],
	"nat_dead_6": ["dead_b", "DeadTree_6", "h", 3.4],
	"nat_dead_7": ["dead_b", "DeadTree_7", "h", 3.4],
	"nat_dead_8": ["dead_b", "DeadTree_8", "h", 3.4],
	"nat_dead_9": ["dead_b", "DeadTree_9", "h", 3.4],
	"nat_dead_10": ["dead_b", "DeadTree_10", "h", 3.4],
	"nat_bush_1": ["bushes", "Plant_1", "h", 1.0],
	"nat_bush_2": ["bushes", "Bush", "h", 1.0],
	"nat_bush_3": ["bushes", "Bush_Flowers", "h", 1.0],
	"nat_fbush_1": ["fbushes", "Plant_2", "h", 1.1],
	"nat_fbush_2": ["fbushes", "Plant_Flowers", "h", 1.1],
	"nat_fbush_3": ["fbushes", "Petals_1", "h", 1.1],
	"nat_flower_1": ["flowers", "Flower_1", "h", 0.4],
	"nat_flower_2": ["flowers", "Flower_1_Clump", "h", 0.4],
	"nat_flower_3": ["flowers", "Flower_2", "h", 0.4],
	"nat_flower_4": ["flowers", "Flower_2_Clump", "h", 0.4],
	"nat_flower_5": ["flowers", "Flower_3_Clump", "h", 0.4],
	"nat_flower_6": ["flowers", "Flower_4_Clump", "h", 0.4],
	"nat_flower_7": ["flowers", "Flower_5_Clump", "h", 0.4],
	"nat_grass_1": ["grass", "Grass_Small", "h", 0.4],
	"nat_grass_2": ["grass", "Grass_Large_Extruded", "h", 0.4],
	"nat_rock_1": ["rocks", "Rock_1", "h", 0.8],
	"nat_rock_2": ["rocks", "Rock_2", "h", 0.8],
	"nat_rock_3": ["rocks", "Rock_3", "h", 0.8],
	"nat_rock_4": ["rocks", "Rock_4", "h", 0.8],
	"nat_rock_5": ["rocks", "Rock_5", "h", 0.8],
	"campfire_1": ["campfire", "campfire_burnt", "max", 1.3],
	"log_1": ["log", "log1", "maxx", 1.4],
	"plant_s1": ["sansevieria", "sansevieria_plant_medium_potted", "h", 0.9],
}

const SHOP_ORDER := ["nat_tree_1", "nat_tree_2", "nat_tree_3", "nat_tree_4", "nat_tree_5", "nat_pine_1", "nat_pine_2", "nat_pine_3", "nat_pine_4", "nat_pine_5", "nat_birch_1", "nat_birch_2", "nat_birch_3", "nat_birch_4", "nat_birch_5", "nat_maple_1", "nat_maple_2", "nat_maple_3", "nat_maple_4", "nat_maple_5", "nat_palm_1", "nat_palm_2", "nat_palm_3", "nat_palm_4", "nat_palm_5", "nat_dead_1", "nat_dead_2", "nat_dead_3", "nat_dead_4", "nat_dead_5", "nat_dead_6", "nat_dead_7", "nat_dead_8", "nat_dead_9", "nat_dead_10", "nat_bush_1", "nat_bush_2", "nat_bush_3", "nat_fbush_1", "nat_fbush_2", "nat_fbush_3", "nat_flower_1", "nat_flower_2", "nat_flower_3", "nat_flower_4", "nat_flower_5", "nat_flower_6", "nat_flower_7", "nat_grass_1", "nat_grass_2", "nat_rock_1", "nat_rock_2", "nat_rock_3", "nat_rock_4", "nat_rock_5", "campfire_1", "log_1", "plant_s1", "orange_tree", "stairs", "bed", "sofa", "table", "chair", "wardrobe", "counter", "toilet", "bathtub", "tv", "plant", "fridge", "stove", "sink", "bookshelf", "desk", "armchair", "rug", "lamp", "nightstand", "office_chair", "dresser", "table_lamp", "crib", "plant2", "vitrine", "guitar", "armchair_1", "armchair_2", "armchair_3", "armchair_4", "bath_1", "bath_2", "bath_3", "bath_4", "bath_5", "bath_6", "bath_7", "bed_1", "bed_2", "bed_3", "books_1", "books_2", "books_3", "books_4", "books_5", "cabinet_1", "cabinet_2", "cabinet_3", "cabinet_4", "chair_1", "chair_2", "chair_3", "chair_4", "curtain_1", "curtain_2", "curtain_3", "curtain_4", "door_1", "door_2", "door_3", "door_4", "gym_1", "gym_2", "gym_3", "gym_4", "gym_5", "med_1", "med_2", "med_3", "med_4", "med_5", "med_6", "lamp_1", "lamp_2", "lamp_3", "lamp_4", "music_1", "music_2", "music_3", "music_4", "ochair_1", "planter_1", "planter_2", "planter_3", "prop_1", "prop_2", "prop_3", "prop_4", "prop_5", "prop_6", "prop_7", "prop_8", "prop_9", "prop_10", "prop_11", "prop_12", "prop_13", "shelf_1", "shelf_2", "shelf_3", "shelf_4", "sofa_1", "sofa_2", "ktable_1", "kitem_1", "kitem_2", "kitem_3", "kitem_4", "kitem_5", "kitem_6", "kitem_7", "kitem_8", "kitem_9", "kitem_10", "kitem_11", "pillow_1", "pillow_2", "pillow_3", "pillow_4", "bed_4", "chair_5", "armchair_5", "sofa_3", "desk_2", "ctable_1", "dresser_2", "wardrobe_2", "cabinet_5", "kcab_1", "fridge_2", "micro_1", "washer_1", "hamper_1", "towel_1", "jacket_1", "glass_1", "bottle_1", "ketchup_1", "fruit_1", "plunger_1", "plant3", "planter_4", "camera_1", "tv_2", "music_5", "music_6", "gym_6", "gym_7", "gym_8", "floorlamp_1", "lamp_5", "picture_1", "lantern_1", "lantern_2", "lantern_3", "lantern_4", "lantern_5", "lantern_6", "lantern_7", "lantern_8", "lantern_9", "tree_s", "bush", "rock_s", "flowerbed", "bench", "pool", "pond", "garden_bed", "easel", "piano", "kid_bed", "toybox", "blocks", "teddy", "kid_desk", "rocking_horse", "sink_p_bath", "wall_p_tpholder", "bathtub_p", "bed_p_king", "bed_p_single", "bed_p_bunk", "plant_p_cactus", "lamp_p_ceil_1", "chair_p_1", "chair_p_2", "sofa_p_large", "sofa_p_medium", "sofa_p_medium2", "sofa_p_small", "sofa_p_small2", "sofa_p_l", "curtain_p_double", "plant_p_dead", "dresser_p_1", "dresser_p_2", "dresser_p_3", "dresser_p_4", "dresser_p_5", "fireplace_p", "plant_p_1", "plant_p_2", "plant_p_3", "plant_p_4", "plant_p_5", "plant_p_6", "fridge_p", "sink_p_kitchen", "lamp_p_table", "lamp_p_ceil_2", "lamp_p_ceil_3", "lamp_p_ceil_4", "lamp_p_ceil_5", "lamp_p_ceil_6", "lamp_p_ceil_7", "lamp_p_ceil_8", "lamp_p_ceil_9", "lamp_p_desk", "lamp_p_floor_1", "lamp_p_floor_2", "lamp_p_stand", "nightstand_p_1", "nightstand_p_2", "nightstand_p_3", "stove_p", "rug_p_round", "rug_p_1", "shelf_p_large", "shelf_p_small_1", "shelf_p_small_2", "prop_p_plate", "chair_p_stool", "lamp_p_table2", "table_p_large", "table_p_round_1", "table_p_round_2", "prop_p_tpstack", "toilet_p", "wall_p_towelrack", "bin_p_1", "bin_p_2", "bin_p_3", "bin_p_4", "bin_p_5", "washer_p", "column_p"]


const HP_MODE := {"sink_p_bath": "", "wall_p_tpholder": "wall", "bathtub_p": "", "bed_p_king": "", "bed_p_single": "", "bed_p_bunk": "", "plant_p_cactus": "", "lamp_p_ceil_1": "ceil", "chair_p_1": "", "chair_p_2": "", "sofa_p_large": "", "sofa_p_medium": "", "sofa_p_medium2": "", "sofa_p_small": "", "sofa_p_small2": "", "sofa_p_l": "", "curtain_p_double": "wall", "plant_p_dead": "", "dresser_p_1": "", "dresser_p_2": "", "dresser_p_3": "", "dresser_p_4": "", "dresser_p_5": "", "fireplace_p": "", "plant_p_1": "", "plant_p_2": "", "plant_p_3": "", "plant_p_4": "", "plant_p_5": "", "plant_p_6": "", "fridge_p": "", "sink_p_kitchen": "", "lamp_p_table": "", "lamp_p_ceil_2": "ceil", "lamp_p_ceil_3": "ceil", "lamp_p_ceil_4": "ceil", "lamp_p_ceil_5": "ceil", "lamp_p_ceil_6": "ceil", "lamp_p_ceil_7": "ceil", "lamp_p_ceil_8": "ceil", "lamp_p_ceil_9": "ceil", "lamp_p_desk": "", "lamp_p_floor_1": "", "lamp_p_floor_2": "", "lamp_p_stand": "", "nightstand_p_1": "", "nightstand_p_2": "", "nightstand_p_3": "", "stove_p": "", "rug_p_round": "", "rug_p_1": "", "shelf_p_large": "", "shelf_p_small_1": "", "shelf_p_small_2": "", "prop_p_plate": "", "chair_p_stool": "", "lamp_p_table2": "", "table_p_large": "", "table_p_round_1": "", "table_p_round_2": "", "prop_p_tpstack": "", "toilet_p": "", "wall_p_towelrack": "wall", "bin_p_1": "", "bin_p_2": "", "bin_p_3": "", "bin_p_4": "", "bin_p_5": "", "washer_p": "", "column_p": "column"}


const CATEGORIES := ["Усі", "Дивани й крісла", "Ліжка", "Столи", "Кухня", "Ванна", "Шафи й полиці", "Освітлення", "Рослини", "Хобі", "Двір", "Дитяча", "Декор", "Будинок", "Двері й штори"]


static func category(id: String) -> String:
	if id.begins_with("nat_tree") or id.begins_with("nat_pine") or id.begins_with("nat_birch") or id.begins_with("nat_maple") or id.begins_with("nat_palm") or id.begins_with("nat_dead"):
		return "Дерева"
	if id.begins_with("nat_"):
		return "Кущі й квіти" if not id.begins_with("nat_rock") else "Двір"
	if id in ["campfire_1", "log_1"]:
		return "Двір"
	if id == "stairs":
		return "Будинок"
	if is_wall_item(id):
		return "Настінний декор"
	if id.begins_with("door_"):
		return "Двері й штори"
	if id == "column_p":
		return "Будинок"
	if id.begins_with("table_p"):
		return "Столи"
	if id.begins_with("toilet_p") or id == "sink_p_bath":
		return "Ванна"
	if id == "sink_p_kitchen" or id.begins_with("stove_p"):
		return "Кухня"
	if id.begins_with("nightstand_p"):
		return "Шафи й полиці"
	if id.begins_with("lamp") or id == "table_lamp" or id.begins_with("floorlamp") or id.begins_with("lantern_"):
		return "Освітлення"
	if id in ["kid_bed", "toybox", "blocks", "teddy", "kid_desk", "rocking_horse", "crib"]:
		return "Дитяча"
	if id in ["tree_s", "bush", "rock_s", "flowerbed", "bench", "pool", "orange_tree"]:
		return "Двір"
	if id in ["pond", "garden_bed", "easel", "piano", "guitar"]:
		return "Хобі"
	if id.begins_with("plant"):
		return "Рослини"
	if id.begins_with("sofa") or id.begins_with("armchair") or id.begins_with("chair") or id.begins_with("ochair") or id == "office_chair":
		return "Дивани й крісла"
	if id.begins_with("bed") or id == "crib":
		return "Ліжка"
	if id == "table" or id == "desk" or id.begins_with("desk_") or id.begins_with("ctable"):
		return "Столи"
	if id in ["counter", "fridge", "stove"] or id.begins_with("kcab") or id.begins_with("kitem") or id.begins_with("ktable") or id.begins_with("fridge") or id.begins_with("micro_") or id.begins_with("fruit_") or id.begins_with("ketchup") or id.begins_with("bottle_") or id.begins_with("glass_"):
		return "Кухня"
	if id in ["toilet", "bathtub", "sink"] or id.begins_with("bath") or id.begins_with("washer") or id.begins_with("hamper") or id.begins_with("towel") or id.begins_with("plunger"):
		return "Ванна"
	if id in ["wardrobe", "bookshelf", "dresser", "vitrine", "nightstand"] or id.begins_with("wardrobe") or id.begins_with("dresser") or id.begins_with("jacket") or id.begins_with("cabinet") or id.begins_with("shelf") or id.begins_with("med_"):
		return "Шафи й полиці"
	return "Декор"


static func mount_kind(id: String) -> String:
	if id.begins_with("door_"):
		return "door"
	return ""


## Предмети, що вішаються на стіну (картини, штори).
static var _backz := {}


static func _aabb_of(n: Node3D, xf: Transform3D, acc: Array) -> void:
	var t := xf * n.transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var ab: AABB = t * (n as MeshInstance3D).mesh.get_aabb()
		acc[0] = ab if acc[1] == 0 else (acc[0] as AABB).merge(ab)
		acc[1] = 1
	for c in n.get_children():
		if c is Node3D:
			_aabb_of(c as Node3D, t, acc)


## Найдальша точка моделі назад (локальний -Z): щоб настінні речі лягали впритул до стіни.
static func back_z(id: String) -> float:
	if _backz.has(id):
		return float(_backz[id])
	var z := -float(info(id)["d"]) * 0.5
	var nd := build(id, default_tint(id))
	var acc: Array = [AABB(), 0]
	_aabb_of(nd, Transform3D.IDENTITY, acc)
	if int(acc[1]) == 1:
		z = (acc[0] as AABB).position.z
	nd.free()
	_backz[id] = z
	return z


static func is_ceiling(id: String) -> bool:
	return id.begins_with("lamp_p_ceil")


static func is_wall_item(id: String) -> bool:
	return id.begins_with("wall_p_") or id.begins_with("picture") or id.begins_with("curtain_") or id.begins_with("mirror") or id.begins_with("clock") or id.begins_with("sconce")


## Висота низу предмета над підлогою, коли він висить на стіні.
static func wall_y(id: String) -> float:
	if id == "curtain_4":
		return 1.9
	if id == "wall_p_tpholder":
		return 0.9
	if id == "wall_p_towelrack":
		return 1.0
	if id.begins_with("curtain_"):
		return 0.0
	if id == "mirror_2":
		return 0.4
	if id.begins_with("clock"):
		return 1.8
	if id.begins_with("sconce"):
		return 1.7
	if id.begins_with("mirror"):
		return 0.8
	return 1.0


static func info(id: String) -> Dictionary:
	return ITEMS[id]


static func default_tint(id: String) -> Color:
	match id:
		"bed":
			return Color("c9a27a")
		"sofa":
			return Color("5f8a9a")
		"table":
			return Color("b58a5a")
		"chair":
			return Color("c9a27a")
		"wardrobe":
			return Color("d8c8a8")
		"counter":
			return Color("e8e2d4")
		"toilet":
			return Color("f4f4f0")
		"bathtub":
			return Color("f4f4f0")
		"tv":
			return Color("6b4a32")
		"plant":
			return Color("4f8a4f")
		"kid_bed":
			return Color("f08ab0")
		"toybox":
			return Color("e0584a")
		"blocks":
			return Color("4ab0ff")
		"teddy":
			return Color("b5834f")
		"kid_desk":
			return Color("f0c75a")
		"rocking_horse":
			return Color("e8d4a8")
		"pond":
			return Color("4a9fd8")
		"orange_tree":
			return Color.WHITE
		"garden_bed":
			return Color("7a5230")
		"easel":
			return Color("b58a5a")
		"piano":
			return Color("26262c")
		"fridge":
			return Color("e8ecee")
		"stove":
			return Color("d8dcdf")
		"sink":
			return Color("f4f4f0")
		"bookshelf":
			return Color("a8774a")
		"desk":
			return Color("b58a5a")
		"armchair":
			return Color("b0654a")
		"rug":
			return Color("c76f5b")
		"lamp":
			return Color("f0d9a0")
		"nightstand":
			return Color("c9a27a")
	return Color.WHITE


static var _grain: ImageTexture = null


## Светлая текстура древесных волокон: умножается на цвет детали.
static func _grain_tex() -> ImageTexture:
	if _grain == null:
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				var v := 0.9 + 0.06 * sin(x * 0.5 + sin(y * 0.15) * 2.0) + rng.randf_range(-0.03, 0.03)
				img.set_pixel(x, y, Color(v, v, v))
		img.generate_mipmaps()
		_grain = ImageTexture.create_from_image(img)
	return _grain


static func _mat(c: Color, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if rough >= 0.7:
		m.albedo_texture = _grain_tex()
	return m


static func _box(parent: Node, size: Vector3, pos: Vector3, c: Color, rough := 0.8) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.material_override = _mat(c, rough)
	parent.add_child(mi)
	return mi


static func _cyl(parent: Node, r_top: float, r_bot: float, h: float, pos: Vector3, c: Color, rough := 0.8) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 14
	mi.mesh = cm
	mi.position = pos
	mi.material_override = _mat(c, rough)
	parent.add_child(mi)
	return mi


## Возвращает визуальную модель мебели. Перед фронтом (+Z) пользователь, начало координат у пола по центру.
static var _tpl: Node = null


static var _tpl2: Node = null


static func _furniture2_tpl() -> Node:
	if _tpl2 == null and ResourceLoader.exists("res://assets/models/furniture2.glb"):
		var res: Resource = load("res://assets/models/furniture2.glb")
		if res is PackedScene:
			_tpl2 = (res as PackedScene).instantiate()
	return _tpl2


static var _tpl3: Node = null

const LANTERN_NODES := {"lantern_1": "lantern_wooden", "lantern_2": "lantern_small", "lantern_3": "lantern_smal_dark", "lantern_4": "lantern_medium", "lantern_5": "lantern_tall", "lantern_6": "lantern_paper_wood", "lantern_7": "lamp", "lantern_8": "lamp.002", "lantern_9": "lamp.001"}


static func _lantern_node(id: String) -> Node3D:
	if _tpl3 == null and ResourceLoader.exists("res://assets/models/lanterns.glb"):
		var res: Resource = load("res://assets/models/lanterns.glb")
		if res is PackedScene:
			_tpl3 = (res as PackedScene).instantiate()
	if _tpl3 == null:
		return null
	var nm: String = str(LANTERN_NODES[id])
	var src: Node = _tpl3.find_child(nm, true, false)
	if src == null:
		src = _tpl3.find_child(nm.replace(".", "_"), true, false)
	if src == null:
		return null
	var d := src.duplicate() as Node3D
	d.position = Vector3.ZERO
	for n in d.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for si in mi.mesh.get_surface_count():
			var om: Material = mi.mesh.surface_get_material(si)
			var mn := om.resource_name if om != null else ""
			mi.set_surface_override_material(si, _lantern_mat(mn))
	return d


static func _lantern_mat(mn: String) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.roughness = 0.7
	if mn.begins_with("emissions"):
		m.albedo_color = Color("ffe9a8")
		m.emission_enabled = true
		m.emission = Color("ffc860")
		m.emission_energy_multiplier = 2.2
	elif mn.begins_with("translucent"):
		m.albedo_color = Color(1.0, 0.86, 0.5, 0.75)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.emission_enabled = true
		m.emission = Color("ffb84a")
		m.emission_energy_multiplier = 1.4
	elif mn.begins_with("stone"):
		m.albedo_color = Color("6b6a66") if mn.contains("dark") else (Color("b9b4aa") if mn.contains("detail") else Color("a8a49c"))
	elif mn.begins_with("metal"):
		m.albedo_color = Color("2a2a2e") if mn.contains("dark") else Color("55565c")
		m.metallic = 0.6
		m.roughness = 0.4
	elif mn.begins_with("wood"):
		if mn.contains("blue"):
			m.albedo_color = Color("3f6fa0")
		elif mn.contains("red"):
			m.albedo_color = Color("a8423a")
		elif mn.contains("grey"):
			m.albedo_color = Color("8a8a84")
		elif mn.contains("dark"):
			m.albedo_color = Color("5a3a22")
		else:
			m.albedo_color = Color("8a5a36")
	else:
		m.albedo_color = Color("c9b79c")
	return m


static func _furniture_tpl() -> Node:
	if _tpl == null and ResourceLoader.exists("res://assets/models/furniture.glb"):
		var res: Resource = load("res://assets/models/furniture.glb")
		if res is PackedScene:
			_tpl = (res as PackedScene).instantiate()
	return _tpl


static func _hp_node(id: String) -> Node3D:
	var path := "res://assets/models/hp/%s.glb" % id
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	if not (res is PackedScene):
		return null
	var mode := str(HP_MODE.get(id, ""))
	var inst := (res as PackedScene).instantiate() as Node3D
	var acc: Array = [AABB(), 0]
	_aabb_of(inst, Transform3D.IDENTITY, acc)
	var wrap := Node3D.new()
	var inner := Node3D.new()
	wrap.add_child(inner)
	inner.add_child(inst)
	if int(acc[1]) == 0:
		inner.scale = Vector3.ONE * 0.5
		return wrap
	var bb: AABB = acc[0]
	var cx := bb.position.x + bb.size.x * 0.5
	var cz := bb.position.z + bb.size.z * 0.5
	if mode == "column":
		var sx := 0.36 / maxf(bb.size.x, 0.0001)
		var sz := 0.36 / maxf(bb.size.z, 0.0001)
		var sy := 2.6 / maxf(bb.size.y, 0.0001)
		inner.scale = Vector3(sx, sy, sz)
		inst.position = Vector3(-cx, -bb.position.y, -cz)
		return wrap
	inner.scale = Vector3.ONE * 0.5
	if mode == "ceil":
		inst.position = Vector3(-cx, -(bb.position.y + bb.size.y), -cz)
		wrap.position.y = 2.6
		var holder := Node3D.new()
		holder.add_child(wrap)
		return holder
	inst.position = Vector3(-cx, -bb.position.y, -cz)
	return wrap


static func _nature_node(id: String) -> Node3D:
	var n0 := _glb_node(NATURE[id])
	if n0 != null and id == "campfire_1":
		_campfire_fx(n0)
	return n0


## Апельсинове дерево за стадією: 0..2 саджанець/молоде/підліток, 3 дорослe, 4 з плодами, 5 засохло.
static func orange_node(stage: int) -> Node3D:
	var n: Node3D = null
	if stage == 5:
		n = _nature_node("nat_dead_1")
	elif stage == 4:
		n = _glb_node(["orange_tree", "treeOrange", "h", 3.6])
	else:
		n = _glb_node(["round_tree", "treeGenericLower", "h", [1.1, 2.2, 3.0, 3.6][clampi(stage, 0, 3)]])
	if n == null:
		n = Node3D.new()
	return n


static func _glb_node(sp: Array) -> Node3D:
	var path := "res://assets/models/nature/%s.glb" % str(sp[0])
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	if not (res is PackedScene):
		return null
	var root := (res as PackedScene).instantiate() as Node3D
	var n := root.find_child(str(sp[1]), true, false) as Node3D
	if n == null:
		root.free()
		return null
	n.get_parent().remove_child(n)
	root.free()
	var wrap := Node3D.new()
	wrap.add_child(n)
	n.position = Vector3.ZERO
	var bb := _bbox_under(wrap, n)
	if str(sp[2]) == "maxx" and bb.size.z > bb.size.x:
		n.basis = Basis(Vector3.UP, PI / 2.0) * n.basis
		bb = _bbox_under(wrap, n)
	var dim: float = bb.size.y if str(sp[2]) == "h" else maxf(bb.size.x, maxf(bb.size.y, bb.size.z))
	if dim > 0.0001:
		var k: float = float(sp[3]) / dim
		n.scale = n.scale * k
		n.position = Vector3(-(bb.position.x + bb.size.x * 0.5) * k, -bb.position.y * k, -(bb.position.z + bb.size.z * 0.5) * k)
	return wrap


static func _bbox_under(wrap: Node3D, n: Node3D) -> AABB:
	var bb := AABB()
	var first := true
	var list: Array = [n]
	list.append_array(n.find_children("*", "MeshInstance3D", true, false))
	for mn in list:
		var mi := mn as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var xf := Transform3D.IDENTITY
		var cn: Node = mi
		while cn != null and cn != wrap:
			if cn is Node3D:
				xf = (cn as Node3D).transform * xf
			cn = cn.get_parent()
		var ab: AABB = xf * mi.mesh.get_aabb()
		bb = ab if first else bb.merge(ab)
		first = false
	return bb


static func _campfire_fx(wrap: Node3D) -> void:
	for fl in [[0.2, 0.55, Color("ff7a1a"), 0.0], [0.13, 0.4, Color("ffd34a"), 0.04]]:
		var m := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = float(fl[0])
		cm.height = float(fl[1])
		cm.radial_segments = 6
		m.mesh = cm
		var mt := StandardMaterial3D.new()
		mt.albedo_color = fl[2]
		mt.emission_enabled = true
		mt.emission = fl[2]
		mt.emission_energy_multiplier = 1.4
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.material_override = mt
		m.position = Vector3(0, 0.12 + float(fl[1]) * 0.5, float(fl[3]))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wrap.add_child(m)
	var l := OmniLight3D.new()
	l.light_color = Color("ff9a40")
	l.light_energy = 1.1
	l.omni_range = 4.5
	l.position = Vector3(0, 0.6, 0)
	l.shadow_enabled = false
	wrap.add_child(l)


static func build(id: String, tint: Color) -> Node3D:
	if NATURE.has(id):
		var nn := _nature_node(id)
		if nn != null:
			return nn
	if id == "orange_tree":
		return orange_node(0)
	if id == "stairs":
		return _stairs_node()
	if HP_MODE.has(id):
		var hn := _hp_node(id)
		if hn != null:
			return hn
	# Моделі з assets/models/furniture.glb (вузол = id предмета, у файлі передом -Z, тут розвертаються на 180°; початок на підлозі).
	if id == "piano" and ResourceLoader.exists("res://assets/models/piano/Piano.obj"):
		var pmesh: Resource = load("res://assets/models/piano/Piano.obj")
		if pmesh is Mesh:
			var pn := Node3D.new()
			var inner := Node3D.new()
			var pmi := MeshInstance3D.new()
			pmi.mesh = pmesh as Mesh
			var pab: AABB = (pmesh as Mesh).get_aabb()
			pmi.position = Vector3(-(pab.position.x + pab.size.x * 0.5), -pab.position.y, -(pab.position.z + pab.size.z * 0.5))
			inner.add_child(pmi)
			var pk: float = 1.3 / maxf(pab.size.x, 0.0001)
			inner.scale = Vector3.ONE * pk
			inner.rotation.y = PI
			pn.add_child(inner)
			return pn
	if id == "pond" and ResourceLoader.exists("res://assets/models/pond.glb"):
		var pres: Resource = load("res://assets/models/pond.glb")
		if pres is PackedScene:
			var pw := Node3D.new()
			var pm := (pres as PackedScene).instantiate() as Node3D
			pm.scale = Vector3.ONE * 1.4
			pm.position = Vector3(-0.08, 0.12, -0.01)
			pw.add_child(pm)
			var wt := MeshInstance3D.new()
			var wc := CylinderMesh.new()
			wc.top_radius = 1.1
			wc.bottom_radius = 1.1
			wc.height = 0.18
			wc.radial_segments = 24
			wt.mesh = wc
			wt.scale = Vector3(1.0, 1.0, 0.85)
			wt.position = Vector3(0.0, 0.09, -0.03)
			var wm2 := StandardMaterial3D.new()
			wm2.albedo_color = Color(0.3, 0.7, 0.95)
			wm2.roughness = 0.15
			wt.material_override = wm2
			wt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pw.add_child(wt)
			return pw
	if id == "easel" and ResourceLoader.exists("res://assets/models/easel.glb"):
		var eres: Resource = load("res://assets/models/easel.glb")
		if eres is PackedScene:
			var ew := Node3D.new()
			var em := (eres as PackedScene).instantiate() as Node3D
			em.rotation.y = PI / 2.0
			ew.add_child(em)
			# нормалізація: висота ~1.7 м, по центру, низ на підлозі
			var bb := AABB()
			var first := true
			for mn in em.find_children("*", "MeshInstance3D", true, false):
				var mi := mn as MeshInstance3D
				if mi.mesh == null:
					continue
				var xf := Transform3D.IDENTITY
				var cn: Node = mi
				while cn != null and cn != ew:
					if cn is Node3D:
						xf = (cn as Node3D).transform * xf
					cn = cn.get_parent()
				var ab: AABB = xf * mi.mesh.get_aabb()
				bb = ab if first else bb.merge(ab)
				first = false
			if not first and bb.size.y > 0.0001:
				var k: float = 1.7 / bb.size.y
				em.scale = Vector3.ONE * k
				em.position = Vector3(-(bb.position.x + bb.size.x * 0.5) * k, -bb.position.y * k, -(bb.position.z + bb.size.z * 0.5) * k)
			return ew
	if LANTERN_NODES.has(id):
		var ln := _lantern_node(id)
		if ln != null:
			var lw := Node3D.new()
			var lf := Node3D.new()
			lf.rotation.y = PI
			lf.add_child(ln)
			lw.add_child(lf)
			return lw
	var tpl := _furniture_tpl()
	if tpl != null and tpl.has_node(id):
		var wrap := Node3D.new()
		var flip := Node3D.new()
		flip.rotation.y = PI  # у furniture.glb перед дивиться в -Z, у грі перед = +Z
		flip.add_child(tpl.get_node(id).duplicate())
		wrap.add_child(flip)
		return wrap
	var tpl2 := _furniture2_tpl()
	if tpl2 != null and tpl2.has_node(id):
		var wrap2 := Node3D.new()
		var flip2 := Node3D.new()
		flip2.rotation.y = PI
		flip2.add_child(tpl2.get_node(id).duplicate())
		wrap2.add_child(flip2)
		return wrap2
	var n := Node3D.new()
	var dark := tint.darkened(0.35)
	match id:
		"picture_2":
			_box(n, Vector3(1.0, 0.7, 0.05), Vector3(0, 0.35, 0), Color("c9a27a"))
			_box(n, Vector3(0.88, 0.58, 0.02), Vector3(0, 0.35, 0.03), Color("7fc4e8"), 0.5)
			_box(n, Vector3(0.88, 0.22, 0.02), Vector3(0, 0.17, 0.035), Color("6fae58"), 0.5)
			_cyl(n, 0.07, 0.07, 0.02, Vector3(0.28, 0.5, 0.04), Color("ffd25a"), 0.5).rotation.x = PI / 2.0
		"mirror_1":
			_box(n, Vector3(0.9, 1.5, 0.05), Vector3(0, 0.75, 0), Color("d6a84a"), 0.4)
			_box(n, Vector3(0.78, 1.38, 0.02), Vector3(0, 0.75, 0.03), Color("cfeaf7"), 0.05)
		"mirror_2":
			_box(n, Vector3(0.7, 1.9, 0.05), Vector3(0, 0.95, 0), Color("6b4a2e"), 0.5)
			_box(n, Vector3(0.58, 1.78, 0.02), Vector3(0, 0.95, 0.03), Color("cfeaf7"), 0.05)
		"clock_1":
			_cyl(n, 0.25, 0.25, 0.05, Vector3(0, 0.25, 0), Color("6b4a2e"), 0.5).rotation.x = PI / 2.0
			_cyl(n, 0.21, 0.21, 0.02, Vector3(0, 0.25, 0.03), Color("f7f3ea"), 0.4).rotation.x = PI / 2.0
			_box(n, Vector3(0.02, 0.15, 0.01), Vector3(0, 0.31, 0.045), Color("23303f"), 0.4)
			_box(n, Vector3(0.11, 0.02, 0.01), Vector3(0.05, 0.25, 0.045), Color("23303f"), 0.4)
		"sconce_1":
			_box(n, Vector3(0.12, 0.2, 0.04), Vector3(0, 0.2, -0.08), Color("c9ced2"), 0.3)
			_box(n, Vector3(0.06, 0.06, 0.1), Vector3(0, 0.2, -0.02), Color("c9ced2"), 0.3)
			_cyl(n, 0.07, 0.13, 0.2, Vector3(0, 0.26, 0.04), Color("ffe9a8"), 0.9)
		"bed":
			_box(n, Vector3(2.0, 0.28, 1.4), Vector3(0, 0.2, 0), tint)
			_box(n, Vector3(0.1, 0.7, 1.4), Vector3(-0.95, 0.35, 0), dark)
			_box(n, Vector3(1.85, 0.2, 1.3), Vector3(0.05, 0.42, 0), Color("ece6d8"))
			_box(n, Vector3(0.45, 0.12, 0.9), Vector3(-0.65, 0.58, 0), Color("f7f3ea"))
			_box(n, Vector3(1.0, 0.06, 1.32), Vector3(0.4, 0.54, 0), tint.lightened(0.15))
		"sofa":
			_box(n, Vector3(2.0, 0.4, 0.9), Vector3(0, 0.25, 0), tint)
			_box(n, Vector3(2.0, 0.5, 0.2), Vector3(0, 0.6, -0.35), dark)
			_box(n, Vector3(0.2, 0.3, 0.9), Vector3(-0.9, 0.55, 0), dark)
			_box(n, Vector3(0.2, 0.3, 0.9), Vector3(0.9, 0.55, 0), dark)
			_box(n, Vector3(1.55, 0.12, 0.6), Vector3(0, 0.5, 0.08), tint.lightened(0.12))
		"table":
			_box(n, Vector3(1.2, 0.07, 0.8), Vector3(0, 0.71, 0), tint)
			for sx in [-1.0, 1.0]:
				for sz in [-1.0, 1.0]:
					_box(n, Vector3(0.07, 0.7, 0.07), Vector3(0.52 * sx, 0.35, 0.32 * sz), dark)
		"chair":
			_box(n, Vector3(0.5, 0.05, 0.5), Vector3(0, 0.45, 0), tint)
			for sx in [-1.0, 1.0]:
				for sz in [-1.0, 1.0]:
					_box(n, Vector3(0.05, 0.45, 0.05), Vector3(0.21 * sx, 0.225, 0.21 * sz), dark)
			_box(n, Vector3(0.5, 0.45, 0.05), Vector3(0, 0.7, -0.225), tint)
		"wardrobe":
			_box(n, Vector3(1.0, 2.0, 0.6), Vector3(0, 1.0, 0), tint)
			_box(n, Vector3(0.015, 1.8, 0.01), Vector3(0, 1.0, 0.305), dark)
			_box(n, Vector3(0.05, 0.12, 0.04), Vector3(-0.08, 1.0, 0.31), Color("d6a84a"), 0.3)
			_box(n, Vector3(0.05, 0.12, 0.04), Vector3(0.08, 1.0, 0.31), Color("d6a84a"), 0.3)
		"counter":
			_box(n, Vector3(1.8, 0.9, 0.7), Vector3(0, 0.45, 0), tint)
			_box(n, Vector3(1.84, 0.05, 0.74), Vector3(0, 0.925, 0), Color("6b6b6b"), 0.4)
			_box(n, Vector3(0.5, 0.02, 0.4), Vector3(-0.4, 0.955, 0), Color("c9ced2"), 0.2)
			for i in 3:
				_box(n, Vector3(0.5, 0.6, 0.01), Vector3(-0.6 + i * 0.6, 0.45, 0.355), tint.darkened(0.1))
		"toilet":
			_box(n, Vector3(0.38, 0.4, 0.5), Vector3(0, 0.2, 0.08), tint, 0.3)
			_box(n, Vector3(0.4, 0.4, 0.18), Vector3(0, 0.6, -0.25), tint, 0.3)
			_box(n, Vector3(0.36, 0.04, 0.46), Vector3(0, 0.42, 0.08), tint.darkened(0.05), 0.3)
		"bathtub":
			_box(n, Vector3(1.7, 0.6, 0.8), Vector3(0, 0.3, 0), tint, 0.3)
			_box(n, Vector3(1.5, 0.04, 0.6), Vector3(0, 0.6, 0), Color("9fd0e6"), 0.1)
			_box(n, Vector3(0.06, 0.2, 0.06), Vector3(-0.75, 0.7, 0), Color("c9ced2"), 0.2)
		"tv":
			_box(n, Vector3(1.2, 0.5, 0.4), Vector3(0, 0.25, 0), tint)
			_box(n, Vector3(1.0, 0.6, 0.05), Vector3(0, 0.85, 0.0), Color("1c1c20"), 0.2)
			_box(n, Vector3(0.9, 0.52, 0.01), Vector3(0, 0.85, 0.03), Color("2b3b52"), 0.1)
		"kid_bed":
			_box(n, Vector3(1.0, 0.3, 1.9), Vector3(0, 0.3, 0), tint)
			_box(n, Vector3(0.92, 0.14, 1.8), Vector3(0, 0.5, 0), Color("fdf7ee"))
			_box(n, Vector3(1.0, 0.7, 0.08), Vector3(0, 0.55, -0.93), tint.darkened(0.15))
			_box(n, Vector3(1.0, 0.45, 0.08), Vector3(0, 0.4, 0.93), tint.darkened(0.15))
			_box(n, Vector3(0.5, 0.1, 0.3), Vector3(0, 0.62, -0.65), Color("ffe08a"))
			for sx in [-0.46, 0.46]:
				for sz in [-0.9, 0.9]:
					_box(n, Vector3(0.08, 0.2, 0.08), Vector3(sx, 0.1, sz), Color("8a5a36"))
		"toybox":
			_box(n, Vector3(0.9, 0.45, 0.5), Vector3(0, 0.225, 0), tint)
			_box(n, Vector3(0.94, 0.06, 0.54), Vector3(0, 0.48, 0), Color("ffd84a"))
			_box(n, Vector3(0.2, 0.2, 0.2), Vector3(-0.2, 0.62, 0), Color("4ab0ff"))
			_box(n, Vector3(0.16, 0.16, 0.16), Vector3(0.15, 0.6, 0.05), Color("5fd37a"))
		"blocks":
			_box(n, Vector3(0.22, 0.22, 0.22), Vector3(-0.15, 0.11, 0), tint)
			_box(n, Vector3(0.22, 0.22, 0.22), Vector3(0.12, 0.11, 0.05), Color("ffd84a"))
			_box(n, Vector3(0.22, 0.22, 0.22), Vector3(0.0, 0.33, 0.02), Color("e0584a"))
			_box(n, Vector3(0.2, 0.2, 0.2), Vector3(0.0, 0.1, 0.28), Color("5fd37a"))
		"teddy":
			for pr in [[Vector3(0, 0.2, 0), 0.2], [Vector3(0, 0.46, 0), 0.14], [Vector3(-0.1, 0.58, 0), 0.05], [Vector3(0.1, 0.58, 0), 0.05]]:
				var tb := MeshInstance3D.new()
				var tsm := SphereMesh.new()
				tsm.radius = float(pr[1])
				tsm.height = float(pr[1]) * 2.0
				tb.mesh = tsm
				tb.position = pr[0]
				tb.material_override = _mat(tint)
				n.add_child(tb)
		"kid_desk":
			_box(n, Vector3(1.0, 0.05, 0.6), Vector3(0, 0.52, 0), tint)
			for sx in [-0.45, 0.45]:
				for sz in [-0.25, 0.25]:
					_box(n, Vector3(0.05, 0.5, 0.05), Vector3(sx, 0.25, sz), Color("8a5a36"))
			_box(n, Vector3(0.3, 0.02, 0.4), Vector3(-0.2, 0.56, 0), Color("5aa8d8"))
		"rocking_horse":
			_box(n, Vector3(0.3, 0.3, 0.7), Vector3(0, 0.45, 0), tint)
			_box(n, Vector3(0.22, 0.4, 0.22), Vector3(0, 0.7, 0.4), tint)
			_box(n, Vector3(0.2, 0.2, 0.3), Vector3(0, 0.88, 0.5), tint)
			_box(n, Vector3(0.1, 0.1, 0.25), Vector3(0, 0.55, -0.45), Color("8a5a36"))
			for sx in [-0.17, 0.17]:
				_box(n, Vector3(0.05, 0.06, 0.95), Vector3(sx, 0.08, 0), Color("8a5a36"))
				_box(n, Vector3(0.04, 0.3, 0.04), Vector3(sx, 0.25, 0.25), Color("8a5a36"))
				_box(n, Vector3(0.04, 0.3, 0.04), Vector3(sx, 0.25, -0.25), Color("8a5a36"))
		"tree_s":
			_cyl(n, 0.12, 0.2, 1.4, Vector3(0, 0.7, 0), Color("6a4a2a"))
			for k in 3:
				var cr := MeshInstance3D.new()
				var sp3 := SphereMesh.new()
				sp3.radius = 1.1 - 0.22 * float(k)
				sp3.height = sp3.radius * 2.0
				sp3.radial_segments = 10
				sp3.rings = 5
				cr.mesh = sp3
				cr.position = Vector3(0.12 * float(k % 2), 1.9 + 0.75 * float(k), 0)
				cr.material_override = _mat(Color("4f8a45") if k != 1 else Color("5fa152"))
				n.add_child(cr)
		"bush":
			for k in 3:
				var bs := MeshInstance3D.new()
				var sp4 := SphereMesh.new()
				sp4.radius = 0.36 - 0.04 * float(k)
				sp4.height = sp4.radius * 1.7
				sp4.radial_segments = 8
				sp4.rings = 4
				bs.mesh = sp4
				bs.position = Vector3(-0.25 + 0.25 * float(k), 0.28, 0.05 * float(k % 2))
				bs.material_override = _mat(Color("3f8a3d") if k % 2 == 0 else Color("52a04a"))
				n.add_child(bs)
		"rock_s":
			for k in 3:
				var rk := MeshInstance3D.new()
				var sp5 := SphereMesh.new()
				sp5.radius = 0.34 - 0.07 * float(k)
				sp5.height = sp5.radius * 1.4
				sp5.radial_segments = 6
				sp5.rings = 3
				rk.mesh = sp5
				rk.position = Vector3(-0.2 + 0.3 * float(k), 0.12, 0.1 * float(k))
				rk.material_override = _mat(Color("8d9096"))
				n.add_child(rk)
		"flowerbed":
			_box(n, Vector3(1.4, 0.2, 0.8), Vector3(0, 0.1, 0), Color("8a6a4a"))
			_box(n, Vector3(1.3, 0.06, 0.7), Vector3(0, 0.21, 0), Color("4a3220"))
			var fcols := [Color("e0584a"), Color("f2c94c"), Color("e07fb0"), Color("a66ee0")]
			for k in 8:
				var fl := MeshInstance3D.new()
				var sp6 := SphereMesh.new()
				sp6.radius = 0.09
				sp6.height = 0.18
				fl.mesh = sp6
				fl.position = Vector3(-0.55 + 0.157 * float(k), 0.36 + 0.04 * float(k % 3), -0.15 + 0.3 * float(k % 2))
				fl.material_override = _mat(fcols[k % 4])
				n.add_child(fl)
		"bench":
			_box(n, Vector3(1.5, 0.06, 0.45), Vector3(0, 0.45, 0), Color("a0703c"))
			_box(n, Vector3(1.5, 0.4, 0.05), Vector3(0, 0.75, -0.22), Color("a0703c"))
			for sx in [-0.65, 0.65]:
				_box(n, Vector3(0.06, 0.45, 0.4), Vector3(sx, 0.22, 0), Color("4a4a4f"))
		"pool":
			_box(n, Vector3(4.0, 0.3, 3.0), Vector3(0, 0.15, 0), Color("e8e4d8"))
			_box(n, Vector3(3.5, 0.06, 2.5), Vector3(0, 0.31, 0), Color("39b0e0"), 0.2)
			for k in 2:
				_cyl(n, 0.03, 0.03, 0.5, Vector3(-1.9, 0.55, -0.5 + 1.0 * float(k)), Color("c0c4c8"))
		"pond":
			_cyl(n, 1.25, 1.25, 0.1, Vector3(0, 0.05, 0), Color("9a9a92"))
			_cyl(n, 1.1, 1.1, 0.12, Vector3(0, 0.06, 0), Color("4a9fd8"), 0.1)
			for k in 5:
				_cyl(n, 0.02, 0.02, 0.5, Vector3(cos(float(k)) * 1.0, 0.3, sin(float(k)) * 1.0), Color("4f8a4f"))
		"garden_bed":
			_box(n, Vector3(1.6, 0.25, 0.9), Vector3(0, 0.125, 0), Color("7a5230"))
			_box(n, Vector3(1.5, 0.06, 0.8), Vector3(0, 0.26, 0), Color("4a3220"))
		"easel":
			for sx in [-0.25, 0.25]:
				_box(n, Vector3(0.05, 1.5, 0.05), Vector3(sx, 0.75, -0.1), Color("8a5a36"))
			_box(n, Vector3(0.05, 1.4, 0.05), Vector3(0, 0.7, 0.2), Color("8a5a36"))
			_box(n, Vector3(0.6, 0.7, 0.03), Vector3(0, 1.0, 0.05), Color("f4efe0"))
			_box(n, Vector3(0.4, 0.3, 0.035), Vector3(0.0, 1.05, 0.06), Color("5aa8d8"))
			_box(n, Vector3(0.2, 0.15, 0.04), Vector3(-0.1, 0.95, 0.07), Color("e8c14a"))
		"piano":
			_box(n, Vector3(1.5, 0.9, 0.55), Vector3(0, 0.45, -0.05), tint)
			_box(n, Vector3(1.5, 0.08, 0.7), Vector3(0, 0.94, 0.0), Color("1c1c20"))
			_box(n, Vector3(1.4, 0.06, 0.18), Vector3(0, 0.83, 0.3), Color("f4f4f0"))
			_box(n, Vector3(1.5, 0.35, 0.08), Vector3(0, 1.1, -0.28), tint)
		"plant":
			_cyl(n, 0.16, 0.12, 0.28, Vector3(0, 0.14, 0), Color("b5683f"))
			var leaves := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.28
			sm.height = 0.56
			leaves.mesh = sm
			leaves.position = Vector3(0, 0.6, 0)
			leaves.material_override = _mat(tint)
			n.add_child(leaves)
		"fridge":
			_box(n, Vector3(0.7, 1.8, 0.7), Vector3(0, 0.9, 0), tint, 0.4)
			_box(n, Vector3(0.66, 0.015, 0.01), Vector3(0, 1.2, 0.355), dark)
			_box(n, Vector3(0.04, 0.4, 0.04), Vector3(0.25, 1.5, 0.37), Color("9aa0a6"), 0.3)
			_box(n, Vector3(0.04, 0.3, 0.04), Vector3(0.25, 0.8, 0.37), Color("9aa0a6"), 0.3)
		"stove":
			_box(n, Vector3(0.7, 0.9, 0.7), Vector3(0, 0.45, 0), tint, 0.4)
			_box(n, Vector3(0.6, 0.4, 0.02), Vector3(0, 0.4, 0.355), Color("2b2b30"), 0.2)
			for sx in [-1.0, 1.0]:
				for sz in [-1.0, 1.0]:
					_cyl(n, 0.1, 0.1, 0.02, Vector3(0.17 * sx, 0.91, 0.17 * sz), Color("25252a"), 0.3)
		"sink":
			_box(n, Vector3(0.7, 0.85, 0.5), Vector3(0, 0.425, 0), tint, 0.5)
			_box(n, Vector3(0.5, 0.03, 0.34), Vector3(0, 0.87, 0), Color("c9ced2"), 0.2)
			_box(n, Vector3(0.04, 0.2, 0.04), Vector3(0, 0.98, -0.17), Color("9aa0a6"), 0.2)
		"bookshelf":
			_box(n, Vector3(1.0, 1.8, 0.35), Vector3(0, 0.9, 0), tint)
			for i in 4:
				_box(n, Vector3(0.92, 0.03, 0.34), Vector3(0, 0.3 + i * 0.4, 0.01), dark)
				for j in 5:
					var bc := Color.from_hsv(float(i * 5 + j) * 0.13, 0.45, 0.8)
					_box(n, Vector3(0.12, 0.28, 0.2), Vector3(-0.36 + j * 0.17, 0.46 + i * 0.4, 0.04), bc)
		"desk":
			_box(n, Vector3(1.3, 0.05, 0.65), Vector3(0, 0.73, 0), tint)
			_box(n, Vector3(0.4, 0.68, 0.6), Vector3(-0.42, 0.34, 0), dark)
			_box(n, Vector3(0.05, 0.7, 0.55), Vector3(0.6, 0.35, 0), dark)
		"armchair":
			_box(n, Vector3(0.8, 0.35, 0.8), Vector3(0, 0.22, 0), tint)
			_box(n, Vector3(0.8, 0.55, 0.18), Vector3(0, 0.6, -0.31), dark)
			_box(n, Vector3(0.14, 0.3, 0.8), Vector3(-0.33, 0.5, 0), dark)
			_box(n, Vector3(0.14, 0.3, 0.8), Vector3(0.33, 0.5, 0), dark)
		"rug":
			_box(n, Vector3(2.0, 0.03, 1.4), Vector3(0, 0.015, 0), tint, 1.0)
			_box(n, Vector3(1.7, 0.035, 1.1), Vector3(0, 0.017, 0), tint.lightened(0.25), 1.0)
		"lamp":
			_cyl(n, 0.14, 0.14, 0.03, Vector3(0, 0.015, 0), Color("3a3a3e"))
			_cyl(n, 0.02, 0.02, 1.3, Vector3(0, 0.65, 0), Color("3a3a3e"))
			var sh := _cyl(n, 0.12, 0.2, 0.3, Vector3(0, 1.45, 0), tint, 1.0)
			var em := StandardMaterial3D.new()
			em.albedo_color = tint
			em.emission_enabled = true
			em.emission = tint
			em.emission_energy_multiplier = 0.6
			sh.material_override = em
		"nightstand":
			_box(n, Vector3(0.45, 0.5, 0.4), Vector3(0, 0.25, 0), tint)
			_box(n, Vector3(0.38, 0.02, 0.01), Vector3(0, 0.3, 0.205), dark)
			_box(n, Vector3(0.06, 0.03, 0.03), Vector3(0, 0.36, 0.215), Color("d6a84a"), 0.3)
	return n


static func _stairs_node() -> Node3D:
	var n := Node3D.new()
	var steps := 13
	var rise := 2.6
	var run := 3.0
	var wood := Color("b58a5a")
	for i in steps:
		var h := rise * float(i + 1) / float(steps)
		var z0 := -run / 2.0 + run * float(i) / float(steps)
		_box(n, Vector3(0.95, h, run / float(steps) + 0.01), Vector3(0, h / 2.0, z0 + run / float(steps) / 2.0), wood if i % 2 == 0 else wood.darkened(0.12))
	return n
