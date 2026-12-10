extends Node

const SAVE_PATH = "user://dragon_greed_save.cfg" # Файл сохранения в памяти ПК или смартфона

# Драгоценные камни игрока (сохраняются навсегда!)
var rubies = 0      # Огонь
var sapphires = 0   # Лед
var emeralds = 0    # Яд
var amber = 0       # Молния

# Уровни постоянной мета-прокачки драконов в Алтаре (начинаются с 1)
var fire_meta_lvl = 1
var ice_meta_lvl = 1
var poison_meta_lvl = 1
var lightning_meta_lvl = 1

# Выбранные 2 активных скилла перед боем (по умолчанию ставим первые два)
var equipped_skill_1 = "slow_all"
var equipped_skill_2 = "damage_all"

# Словарь изученных записей: { "id_карточки": "Рубин" }
var claimed_bestiary: Dictionary = {}
# Список ID врагов и боссов, которых игрок уже встретил на карте
var discovered_enemies: Array = []

var unlocked_levels = 1 # По умолчанию открыта только 1-я карта

func _ready():
	# Как только игра запускается — сразу загружаем сохраненный прогресс
	load_game()

# Сохранение всех камней и уровней в файл
func save_game():
	var config = ConfigFile.new()
	
	config.set_value("Gems", "rubies", rubies)
	config.set_value("Gems", "sapphires", sapphires)
	config.set_value("Gems", "emeralds", emeralds)
	config.set_value("Gems", "amber", amber)
	
	config.set_value("Upgrades", "fire_meta_lvl", fire_meta_lvl)
	config.set_value("Upgrades", "ice_meta_lvl", ice_meta_lvl)
	config.set_value("Upgrades", "poison_meta_lvl", poison_meta_lvl)
	config.set_value("Upgrades", "lightning_meta_lvl", lightning_meta_lvl)
	
	# Сохраняем выбранные перед боем скиллы!
	config.set_value("Skills", "skill_1", equipped_skill_1)
	config.set_value("Skills", "skill_2", equipped_skill_2)
	
	config.set_value("Bestiary", "claimed", claimed_bestiary)
	
	config.set_value("Progress", "unlocked_levels", unlocked_levels)
	
	config.set_value("Bestiary", "discovered", discovered_enemies)
	
	config.save(SAVE_PATH)

# Загрузка данных при входе в игру
func load_game():
	var config = ConfigFile.new()
	var err = config.load(SAVE_PATH)
	
	# Если файл сохранения уже существует (игрок заходит не в первый раз) — читаем цифры
	if err == OK:
		rubies = config.get_value("Gems", "rubies", 0)
		sapphires = config.get_value("Gems", "sapphires", 0)
		emeralds = config.get_value("Gems", "emeralds", 0)
		amber = config.get_value("Gems", "amber", 0)
		
		fire_meta_lvl = config.get_value("Upgrades", "fire_meta_lvl", 1)
		ice_meta_lvl = config.get_value("Upgrades", "ice_meta_lvl", 1)
		poison_meta_lvl = config.get_value("Upgrades", "poison_meta_lvl", 1)
		lightning_meta_lvl = config.get_value("Upgrades", "lightning_meta_lvl", 1)
		
		# Загружаем выбранные скиллы (если игрок еще не выбирал — ставим стандартные)
		equipped_skill_1 = config.get_value("Skills", "skill_1", "slow_all")
		equipped_skill_2 = config.get_value("Skills", "skill_2", "damage_all")
		
		unlocked_levels = config.get_value("Progress", "unlocked_levels", 1)
		
		claimed_bestiary = config.get_value("Bestiary", "claimed", {})
		
		discovered_enemies = config.get_value("Bestiary", "discovered", [])
		
# Вызывается при появлении врага или босса на тропинке
func unlock_enemy_in_bestiary(enemy_id: String):
	if enemy_id == "":
		return
	if not (enemy_id in discovered_enemies):
		discovered_enemies.append(enemy_id)
		save_game()
