extends Control

# Укажите точное имя файла вашей основной игровой сцены (например, "res://node_2d.tscn")
@export var game_scene_path = "res://node_2d.tscn"

# База всех 6 скиллов для отображения в меню (укажите ваши пути к иконкам)
var menu_skills_db = {
	"slow_all": {"name": "Рык\n(Замедл.)", "img": preload("res://images/ice.svg")},
	"damage_all": {"name": "Гнев\n(15% Урона)", "img": preload("res://images/flame.svg")},
	"fear_all": {"name": "Внушение\n(Страх)", "img": preload("res://images/poison.svg")},
	"drop_gold": {"name": "Лик\n(Золото)", "img": preload("res://images/gold.svg")},
	"stun_all": {"name": "Рев\n(Стан 3с)", "img": preload("res://images/lightning.svg")},
	"haste_dragons": {"name": "Мотивация\n(+20% Скор.)", "img": preload("res://images/speed.svg")}
}

func _ready():
	update_ui()

# Обновляем текст всех кнопок и счетчик камней на экране
func update_ui():
	$VBoxContainer/GemsBar/RubyCount.text = str(SaveData.rubies)
	$VBoxContainer/GemsBar/SapphireCount.text = str(SaveData.sapphires)
	$VBoxContainer/GemsBar/EmeraldCount.text = str(SaveData.emeralds)
	$VBoxContainer/GemsBar/AmberCount.text = str(SaveData.amber)
	$VBoxContainer/LevelsBox/BtnLevel2.disabled = SaveData.unlocked_levels < 2
	$VBoxContainer/LevelsBox/BtnLevel3.disabled = SaveData.unlocked_levels < 3
	$VBoxContainer/LevelsBox/BtnLevel4.disabled = SaveData.unlocked_levels < 4
	$VBoxContainer/LevelsBox/BtnLevel5.disabled = SaveData.unlocked_levels < 5
	
		# Обновляем 2 ячейки выбранных перед боем скиллов
	var s1 = menu_skills_db[SaveData.equipped_skill_1]
	var s2 = menu_skills_db[SaveData.equipped_skill_2]
	$VBoxContainer/EquippedBox/Slot1Btn.icon = s1["img"]
	$VBoxContainer/EquippedBox/Slot1Btn.text = s1["name"]
	$VBoxContainer/EquippedBox/Slot2Btn.icon = s2["img"]
	$VBoxContainer/EquippedBox/Slot2Btn.text = s2["name"]
	
	# Заполняем 6 кнопок выбора скиллов
	$VBoxContainer/AllSkillsBox/BtnSkillSlow.icon = menu_skills_db["slow_all"]["img"]
	$VBoxContainer/AllSkillsBox/BtnSkillSlow.text = menu_skills_db["slow_all"]["name"]
	
	$VBoxContainer/AllSkillsBox/BtnSkillDamage.icon = menu_skills_db["damage_all"]["img"]
	$VBoxContainer/AllSkillsBox/BtnSkillDamage.text = menu_skills_db["damage_all"]["name"]
	
	$VBoxContainer/AllSkillsBox/BtnSkillFear.icon = menu_skills_db["fear_all"]["img"]
	$VBoxContainer/AllSkillsBox/BtnSkillFear.text = menu_skills_db["fear_all"]["name"]
	
	$VBoxContainer/AllSkillsBox/BtnSkillGold.icon = menu_skills_db["drop_gold"]["img"]
	$VBoxContainer/AllSkillsBox/BtnSkillGold.text = menu_skills_db["drop_gold"]["name"]
	
	$VBoxContainer/AllSkillsBox/BtnSkillStun.icon = menu_skills_db["stun_all"]["img"]
	$VBoxContainer/AllSkillsBox/BtnSkillStun.text = menu_skills_db["stun_all"]["name"]
	
	$VBoxContainer/AllSkillsBox/BtnSkillHaste.icon = menu_skills_db["haste_dragons"]["img"]
	$VBoxContainer/AllSkillsBox/BtnSkillHaste.text = menu_skills_db["haste_dragons"]["name"]

	
	# Стоимость улучшения растет с каждым уровнем (Уровень * 3 камня)
	var fire_cost = SaveData.fire_meta_lvl * 3
	var ice_cost = SaveData.ice_meta_lvl * 3
	var poison_cost = SaveData.poison_meta_lvl * 3
	var lightning_cost = SaveData.lightning_meta_lvl * 3
	
	# Вычисляем текущий бонус для каждой стихии (на 1-м уровне бонус +0)
	var fire_bonus = (SaveData.fire_meta_lvl - 1) * 15
	var ice_bonus = (SaveData.ice_meta_lvl - 1) * 10
	var poison_bonus = (SaveData.poison_meta_lvl - 1) * 5
	var lightning_bonus = (SaveData.lightning_meta_lvl - 1) * 15
	
	$VBoxContainer/GridContainer/BtnFireUp.text = "Огонь (Ур. %d | +%d урон)\nУлучшить: %d" % [SaveData.fire_meta_lvl, fire_bonus, fire_cost]
	$VBoxContainer/GridContainer/BtnIceUp.text = "Лед (Ур. %d | +%d урон)\nУлучшить: %d" % [SaveData.ice_meta_lvl, ice_bonus, ice_cost]
	$VBoxContainer/GridContainer/BtnPoisonUp.text = "Яд (Ур. %d | +%d урон/тик)\nУлучшить: %d" % [SaveData.poison_meta_lvl, poison_bonus, poison_cost]
	$VBoxContainer/GridContainer/BtnLightningUp.text = "Молния (Ур. %d | +%d урон)\nУлучшить: %d" % [SaveData.lightning_meta_lvl, lightning_bonus, lightning_cost]
	$VBoxContainer/GridContainer/BtnFireUp.icon = preload("res://images/gems/rubun.png")
	$VBoxContainer/GridContainer/BtnIceUp.icon = preload("res://images/gems/sapfir.png")
	$VBoxContainer/GridContainer/BtnPoisonUp.icon = preload("res://images/gems/izumrud.png")
	$VBoxContainer/GridContainer/BtnLightningUp.icon = preload("res://images/gems/yantar.png")

# Прокачка Огня за Рубины
func _on_btn_fire_up_pressed():
	var cost = SaveData.fire_meta_lvl * 3
	if SaveData.rubies >= cost:
		SaveData.rubies -= cost
		SaveData.fire_meta_lvl += 1
		SaveData.save_game()
		update_ui()

# Прокачка Льда за Сапфиры
func _on_btn_ice_up_pressed():
	var cost = SaveData.ice_meta_lvl * 3
	if SaveData.sapphires >= cost:
		SaveData.sapphires -= cost
		SaveData.ice_meta_lvl += 1
		SaveData.save_game()
		update_ui()

# Прокачка Яда за Изумруды
func _on_btn_poison_up_pressed():
	var cost = SaveData.poison_meta_lvl * 3
	if SaveData.emeralds >= cost:
		SaveData.emeralds -= cost
		SaveData.poison_meta_lvl += 1
		SaveData.save_game()
		update_ui()

# Прокачка Молнии за Янтарь
func _on_btn_lightning_up_pressed():
	var cost = SaveData.lightning_meta_lvl * 3
	if SaveData.amber >= cost:
		SaveData.amber -= cost
		SaveData.lightning_meta_lvl += 1
		SaveData.save_game()
		update_ui()

# Переход из меню в бой!
func _on_play_button_pressed():
	get_tree().change_scene_to_file(game_scene_path)

# Умный выбор: ставит новый скилл в 1-й слот, а старый сдвигает во 2-й (без дублей!)
func select_skill(skill_id):
	if SaveData.equipped_skill_1 == skill_id:
		return # Уже стоит в первом слоте
	if SaveData.equipped_skill_2 == skill_id:
		# Если нажали на тот, что во 2-м слоте — просто меняем слоты местами
		SaveData.equipped_skill_2 = SaveData.equipped_skill_1
		SaveData.equipped_skill_1 = skill_id
	else:
		# Сдвигаем 1-й слот во 2-й, а новый ставим в 1-й
		SaveData.equipped_skill_2 = SaveData.equipped_skill_1
		SaveData.equipped_skill_1 = skill_id
		
	SaveData.save_game()
	update_ui()

func _on_btn_skill_slow_pressed(): select_skill("slow_all")
func _on_btn_skill_damage_pressed(): select_skill("damage_all")
func _on_btn_skill_fear_pressed(): select_skill("fear_all")
func _on_btn_skill_gold_pressed(): select_skill("drop_gold")
func _on_btn_skill_stun_pressed(): select_skill("stun_all")
func _on_btn_skill_haste_pressed(): select_skill("haste_dragons")


func _on_bestiary_button_pressed():
	get_tree().change_scene_to_file("res://bestiary.tscn")


func _on_btn_level_1_pressed():
	get_tree().change_scene_to_file("res://node_2d.tscn") # Убедитесь, что 1-я карта называется так!

func _on_btn_level_2_pressed():
	get_tree().change_scene_to_file("res://level_2.tscn")

func _on_btn_level_3_pressed():
	get_tree().change_scene_to_file("res://level_3.tscn")

func _on_btn_level_4_pressed():
	get_tree().change_scene_to_file("res://level_4.tscn")

func _on_btn_level_5_pressed():
	get_tree().change_scene_to_file("res://level_5.tscn")

const SUPPORT_URL = "https://pay." + "cloudtips.ru" + "/p/8ddd6111"

func _on_support_button_pressed():
	# Открывает ссылку в стандартном браузере на ПК и на Android
	OS.shell_open(SUPPORT_URL)
	
	# (Опционально) Единоразовый бонус благодарности (+5 каждого самоцвета)
	if not SaveData.claimed_bestiary.has("support_thanks"):
		SaveData.claimed_bestiary["support_thanks"] = "Благодарность"
		SaveData.rubies += 50
		SaveData.sapphires += 50
		SaveData.emeralds += 50
		SaveData.amber += 50
		SaveData.save_game()
		update_ui()
