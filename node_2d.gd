extends Node2D

# Сюда в Инспекторе на каждой карте перетащим сцену следующего уровня
@export_file("*.tscn") var next_level_scene = ""

var gold = 1000
var game_speed = 1.0

# Уровни эволюции стихий (растут при выборе карт!)
var fire_evo_level = 1
var ice_evo_level = 1
var poison_evo_level = 1
var lightning_evo_level = 1

# Общие бонусы стаи
var bonus_attack_speed = 1.0 # Множитель скорости (1.0 = 100%)
var bonus_gold_mult = 1.0    # Множитель награды золотом

# База всех 6 глобальных скиллов (подставьте ваши иконки в "img")
var skills_db = {
	"slow_all": {"name": "Рык дракона", "cd": 20.0, "img": preload("res://images/ice.svg")},
	"damage_all": {"name": "Гнев дракона", "cd": 25.0, "img": preload("res://images/flame.svg")},
	"fear_all": {"name": "Внушение (Страх)", "cd": 25.0, "img": preload("res://images/poison.svg")},
	"drop_gold": {"name": "Лик дракона", "cd": 30.0, "img": preload("res://images/gold.svg")},
	"stun_all": {"name": "Рев дракона", "cd": 25.0, "img": preload("res://images/lightning.svg")},
	"haste_dragons": {"name": "Мотивация", "cd": 20.0, "img": preload("res://images/speed.svg")}
}

var cd_1 = 0.0
var cd_2 = 0.0

func _ready():
	Engine.time_scale = 1.0

	# Загружаем постоянную прокачку из Алтаря!
	fire_evo_level = SaveData.fire_meta_lvl
	ice_evo_level = SaveData.ice_meta_lvl
	poison_evo_level = SaveData.poison_meta_lvl
	lightning_evo_level = SaveData.lightning_meta_lvl
	
	update_gold_text()
	update_gems_text() # Обновляем счетчик камней при старте игры
	# Вызовите эту функцию в _ready() вашей сцены node_2d.gd!
	setup_skills_ui()
func setup_skills_ui():
	var s1 = skills_db[SaveData.equipped_skill_1]
	var s2 = skills_db[SaveData.equipped_skill_2]
	$SkillsBar/SkillBtn1.icon = s1["img"]
	$SkillsBar/SkillBtn2.icon = s2["img"]
	$SkillsBar/SkillBtn1.text = "Готово"
	$SkillsBar/SkillBtn2.text = "Готово"
	
# Функция обновления текста кристаллов на экране
func update_gems_text():
	if has_node("GemsLabel"):
		$GemsLabel.text = "Рубины: %d \n Сапфиры: %d \n Изумруды: %d \n Янтарь: %d" % [
			SaveData.rubies, SaveData.sapphires, SaveData.emeralds, SaveData.amber
		]

	update_dragon_levels_ui()
		
func change_gold(amount):
	if amount > 0:
		amount = int(amount * bonus_gold_mult)
		
	gold += amount
	
	# Не даем золоту уйти в глубокий минус, останавливаем на нуле
	if gold < 0:
		gold = 0
		
	update_gold_text()
	
	# Если золото закончилось — показываем экран поражения и ставим игру на паузу!
	if gold == 0:
		$GameOverUI.visible = true
		get_tree().paused = true

# Срабатывает при нажатии на кнопку "Играть снова"
func _on_restart_button_pressed():
	# ВАЖНО: перед перезагрузкой обязательно снимаем игру с паузы и возвращаем обычную скорость!
	get_tree().paused = false
	Engine.time_scale = 1.0
	SoundFx.play("click")
	
	# Полностью перезапускаем текущий уровень с нуля
	get_tree().reload_current_scene()


func update_gold_text():
	$Label.text = "Золото: " + str(gold)

# База всех возможных карточек эволюции и благословений
var all_cards = [
	{"id": "evo_fire", "title": "ЭВОЛЮЦИЯ ОГНЯ\nОгненные драконы растут! Урон +15, пламя шире.", "img": preload("res://images/flame.svg")},
	{"id": "evo_ice", "title": "ЭВОЛЮЦИЯ ЛЬДА\nЛедяные драконы растут! Замедление 70% вместо 50%.", "img": preload("res://images/ice.svg")},
	{"id": "evo_poison", "title": "ЭВОЛЮЦИЯ ЯДА\nЯдовитые драконы растут! Яд бьет на 2 сек. дольше.", "img": preload("res://images/poison.svg")},
	{"id": "evo_lightning", "title": "ЭВОЛЮЦИЯ МОЛНИИ\nДраконы молний растут! Радиус прыжка +80 пикс.", "img": preload("res://images/lightning.svg")},
	{"id": "fury", "title": "ДРАКОНЬЯ ЯРОСТЬ\nВсе драконы атакуют на 20% быстрее.", "img": preload("res://images/speed.svg")},
	{"id": "greed", "title": "АЛЧНОСТЬ ДРАКОНА\n+25% золота за каждого убитого врага.", "img": preload("res://images/25%gold.svg")},
	{"id": "gold_chest", "title": "СУНДУК ЗОЛОТА\nМгновенно добавляет +200 золота в сокровищницу.", "img": preload("res://images/gold.svg")}
]

var current_offered_cards = [] # Три карты, которые выпали прямо сейчас

# Эту функцию будет вызывать тропинка в конце каждой волны!
func show_card_selection():
	var deck = all_cards.duplicate()
	deck.shuffle()
	current_offered_cards = [deck[0], deck[1], deck[2]]
	
	var buttons = [
		$CardUI/HBoxContainer/Card1,
		$CardUI/HBoxContainer/Card2,
		$CardUI/HBoxContainer/Card3
	]
	
	for i in range(3):
		var btn = buttons[i]
		var card_data = current_offered_cards[i]
		
		# Ищем VBoxContainer внутри кнопки
		var vbox = btn.get_child(0) if btn.get_child_count() > 0 else null
		if vbox != null:
			# Автоматически находим картинку (TextureRect) и текст (Label) по их типу, а не по имени!
			for child in vbox.get_children():
				if child is TextureRect:
					child.texture = card_data.get("img", null)
				elif child is Label:
					child.text = card_data["title"]
	
	$CardUI/HBoxContainer.visible = true
	get_tree().paused = true


func _on_card_1_pressed():
	SoundFx.play("click")
	apply_card(current_offered_cards[0])

func _on_card_2_pressed():
	SoundFx.play("click")
	apply_card(current_offered_cards[1])

func _on_card_3_pressed():
	SoundFx.play("click")
	apply_card(current_offered_cards[2])
	
# Применяем эффект выбранной карты и снимаем игру с паузы!
func apply_card(card):
	match card["id"]:
		"evo_fire":
			fire_evo_level += 1
			evolve_dragons_in_group("fire_dragons")
		"evo_ice":
			ice_evo_level += 1
			evolve_dragons_in_group("ice_dragons")
		"evo_poison":
			poison_evo_level += 1
			evolve_dragons_in_group("poison_dragons")
		"evo_lightning":
			lightning_evo_level += 1
			evolve_dragons_in_group("lightning_dragons")
		"fury":
			bonus_attack_speed *= 0.8 # Уменьшаем задержку выстрела на 20%
		"greed":
			bonus_gold_mult += 0.25
		"gold_chest":
			change_gold(200)
			
	# Прячем карты и возвращаем игру в бой!
	$CardUI/HBoxContainer.visible = false
	get_tree().paused = false
	update_dragon_levels_ui()
# Функция визуального роста драконов с ограничением максимального размера!
func evolve_dragons_in_group(group_name):
	for dragon in get_tree().get_nodes_in_group(group_name):
		# Проверяем, что текущий масштаб не превысил 1.1
		if dragon.scale.x < 1.1:
			dragon.scale = (dragon.scale * 1.01).clamp(Vector2(0.1, 0.1), Vector2(1.1, 1.1))
			if dragon.has_method("queue_redraw"):
				dragon.queue_redraw()

# Функция обновления боковой панели с текущими уровнями стихий в бою
func update_dragon_levels_ui():
	if has_node("DragonLevelsBox"):
		# Считаем только уровни, полученные в текущем бою (начинаются с 1 на каждой карте)
		var battle_fire_lvl = (fire_evo_level - SaveData.fire_meta_lvl) + 1
		var battle_ice_lvl = (ice_evo_level - SaveData.ice_meta_lvl) + 1
		var battle_poison_lvl = (poison_evo_level - SaveData.poison_meta_lvl) + 1
		var battle_lightning_lvl = (lightning_evo_level - SaveData.lightning_meta_lvl) + 1
		
		%FireLvlLabel.text = "Огонь: Ур. " + str(battle_fire_lvl)
		%IceLvlLabel.text = "Лед: Ур. " + str(battle_ice_lvl)
		%PoisonLvlLabel.text = "Яд: Ур. " + str(battle_poison_lvl)
		%LightningLvlLabel.text = "Молния: Ур. " + str(battle_lightning_lvl)

func _on_speed_button_pressed():
	# Узнаем номер текущей волны у тропинки Path2D
	var current_wave = 1
	if has_node("Path2D"):
		current_wave = $Path2D.wave_number
		
	if game_speed == 1.0:
		game_speed = 2.0
		$SpeedButton.text = "Скорость: x2"
	elif game_speed == 2.0:
		# Режим x4 разблокируется только начиная с 20-й волны!
		if current_wave >= 5:
			game_speed = 4.0
			$SpeedButton.text = "Скорость: x4"
		else:
			game_speed = 1.0
			$SpeedButton.text = "Скорость: x1"
	else:
		game_speed = 1.0
		$SpeedButton.text = "Скорость: x1"
		
	# Применяем выбранную скорость ко всей игре
	Engine.time_scale = game_speed

# Нажатие на кнопку "Пауза" в углу экрана
func _on_pause_button_pressed() -> void:
	$PauseUI.visible = true
	get_tree().paused = true
	SoundFx.play("click")

# Нажатие на кнопку "Продолжить" в окне паузы
func _on_resume_button_pressed() -> void:
	$PauseUI.visible = false
	get_tree().paused = false
	SoundFx.play("click")

# Нажатие на кнопку "Выйти в меню"
func _on_quit_to_menu_button_pressed() -> void:
	# Обязательно снимаем игру с паузы и сбрасываем скорость перед сменой сцены!
	get_tree().paused = false
	Engine.time_scale = 1.0
	SaveData.save_game() # На всякий случай фиксируем сохранение перед выходом
	get_tree().change_scene_to_file("res://main_menu.tscn")
	SoundFx.play("click")

func _process(delta):
	if cd_1 > 0:
		cd_1 -= delta
		$SkillsBar/SkillBtn1.disabled = true
		$SkillsBar/SkillBtn1.text = str(ceil(cd_1)) + "с"
	else:
		$SkillsBar/SkillBtn1.disabled = false
		$SkillsBar/SkillBtn1.text = ""
		
	if cd_2 > 0:
		cd_2 -= delta
		$SkillsBar/SkillBtn2.disabled = true
		$SkillsBar/SkillBtn2.text = str(ceil(cd_2)) + "с"
	else:
		$SkillsBar/SkillBtn2.disabled = false
		$SkillsBar/SkillBtn2.text = ""

func _on_skill_btn_1_pressed():
	if cd_1 <= 0:
		var skill_id = SaveData.equipped_skill_1
		activate_skill(skill_id)
		cd_1 = skills_db[skill_id]["cd"]
		SoundFx.play("click")

func _on_skill_btn_2_pressed():
	if cd_2 <= 0:
		var skill_id = SaveData.equipped_skill_2
		activate_skill(skill_id)
		cd_2 = skills_db[skill_id]["cd"]
		SoundFx.play("click")

# Активация любого из 6 выбранных скиллов!
func activate_skill(skill_id):
	var enemies = get_tree().get_nodes_in_group("enemies")
	
	match skill_id:
		"slow_all": # Массовое замедление на 5 сек
			for area in enemies:
				var vrag = area.get_parent()
				if vrag.has_method("apply_slow"):
					vrag.apply_slow(0.5, 5.0)
					
		"damage_all": # Наносит всем 15% от максимального здоровья
			for area in enemies:
				var vrag = area.get_parent()
				if vrag.has_method("take_damage"):
					vrag.take_damage(vrag.max_hp * 0.15)
					
		"fear_all": # Страх: сильное замедление на 1 сек и разворот к старту
			for area in enemies:
				var vrag = area.get_parent()
				if vrag.has_method("apply_fear"):
					vrag.apply_fear(1.0)
					
		"drop_gold": # Лик дракона: мобы роняют золото и снова бегут к куче
			for area in enemies:
				var vrag = area.get_parent()
				if vrag.has_method("drop_stolen_gold"):
					vrag.drop_stolen_gold()
					
		"stun_all": # Рев дракона: мобы встают на 3 сек
			for area in enemies:
				var vrag = area.get_parent()
				if vrag.has_method("apply_stun"):
					vrag.apply_stun(3.0)
					
		"haste_dragons": # Мотивация: драконы бьют быстрее на 20% в течение 3 сек
			for d in get_tree().get_nodes_in_group("all_dragons"):
				if d.has_node("Timer"):
					d.get_node("Timer").wait_time *= 0.8
			await get_tree().create_timer(3.0).timeout
			for d in get_tree().get_nodes_in_group("all_dragons"):
				if is_instance_valid(d) and d.has_node("Timer"):
					d.get_node("Timer").wait_time /= 0.8

# Вызывается тропинкой Path2D, когда пройдена последняя волна на карте!
func show_victory():
	if has_node("VictoryUI"):
		$VictoryUI.visible = true
		# Если следующей карты нет (финал игры) — прячем кнопку следующего уровня
		if has_node("VictoryUI/VBoxContainer/NextLevelButton"):
			$VictoryUI/VBoxContainer/NextLevelButton.visible = (next_level_scene != "")
	get_tree().paused = true

# Нажатие на кнопку "В главное меню" на экране победы
func _on_victory_menu_button_pressed():
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://main_menu.tscn")
	SoundFx.play("click")


func _on_next_level_button_pressed():
	# Обязательно снимаем игру с паузы и возвращаем обычную скорость перед сменой карты!
	get_tree().paused = false
	Engine.time_scale = 1.0
	SoundFx.play("click")
	
	if next_level_scene != "":
		get_tree().change_scene_to_file(next_level_scene)
	else:
		# Если следующая сцена не задана — возвращаем в Главное меню
		get_tree().change_scene_to_file("res://main_menu.tscn")

func _on_menu_button_pressed():
	# Обязательно снимаем игру с паузы и возвращаем скорость x1 перед выходом!
	get_tree().paused = false
	Engine.time_scale = 1.0
	SaveData.save_game() # Фиксируем собранные за бой кристаллы
	get_tree().change_scene_to_file("res://main_menu.tscn")
