extends Control

# База всех записей бестиария!
# gem_type может быть: "ruby", "sapphire", "emerald", "amber" или "random"

var entries = [
	# --- ДРАКОНЫ И СКИЛЛЫ (открыты со старта, requires_discovery не нужен) ---
	{
		"id": "dragon_fire",
		"title": "Огненный дракон",
		"desc": "Выпускает расширяющуюся стену пламени.",
		"img": preload("res://images/flame.svg"),
		"gem_type": "ruby"
	},
	{
		"id": "dragon_ice",
		"title": "Ледяной дракон",
		"desc": "Выпускает ледяной снаряд, замедляющий врага.",
		"img": preload("res://images/ice.svg"),
		"gem_type": "sapphire"
	},
	{
		"id": "dragon_poison",
		"title": "Ядовитый дракон",
		"desc": "Выпускает облако яда, накладывающий дот-урон.",
		"img": preload("res://images/poison.svg"),
		"gem_type": "amber"
	},
	{
		"id": "dragon_lightning",
		"title": "Дракон молний",
		"desc": "Бьет переходящим от врага к врагу разрядом молнии.",
		"img": preload("res://images/lightning.svg"),
		"gem_type": "emerald"
	},
	# ... остальные ваши драконы и скиллы ...

	# --- МОБЫ И БОССЫ (открываются только после встречи на карте!) ---
	{
		"id": "enemy_zombie",
		"title": "Зомби-грабитель",
		"desc": "Базовый похититель золота. Опасен в больших толпах.",
		"img": preload("res://images/enemies/enemies_icon/zombie_sprite_icon.png"), # Подставьте спрайт зомби
		"gem_type": "random",
		"requires_discovery": true
	},
	{
		"id": "enemy_knight",
		"title": "Рыцарь",
		"desc": "Рыцари тоже любят золото.",
		"img": preload("res://images/enemies/enemies_icon/knight_sprite_icon.png"), # Подставьте спрайт зомби
		"gem_type": "random",
		"requires_discovery": true
	},
	{
		"id": "enemy_knight_щт_рщкыу",
		"title": "Конный рыцарь",
		"desc": "Быстрый конный рыцарь, может увести увесистую кучку золота.",
		"img": preload("res://images/enemies/enemies_icon/knight_on_horse_sprite_icon.png"), # Подставьте спрайт зомби
		"gem_type": "random",
		"requires_discovery": true
	},
	{
		"id": "enemy_gnom",
		"title": "Бронированный гном",
		"desc": "Тяжелый танк с огромным запасом здоровья. Уязвим к яду.",
		"img": preload("res://images/enemies/enemies_icon/gnom_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "enemy_goblin",
		"title": "Гоблин",
		"desc": "Вор, как есть.",
		"img": preload("res://images/enemies/enemies_icon/goblin_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "enemy_golem",
		"title": "Голем",
		"desc": "Ходячий камень, такого просто так не победить.",
		"img": preload("res://images/enemies/enemies_icon/golem_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "enemy_wizard",
		"title": "Маг",
		"desc": "Нужно же на чтото покупать реагенты для заклинаний.",
		"img": preload("res://images/enemies/enemies_icon/wizard_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "enemy_bat",
		"title": "Летучая мышь",
		"desc": "Начинающий вампиренок, тащит золото дракуле.",
		"img": preload("res://images/enemies/enemies_icon/fly_bat_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "enemy_wolf",
		"title": "Волк",
		"desc": "Серый <ихвильнихт> скорее всего, под каблуком у красной шапочки.",
		"img": preload("res://images/enemies/enemies_icon/wolf_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "enemy_ankilo",
		"title": "Анкилозавр",
		"desc": "Крепкий панцирь, гомает хвостом камни. Только, зачем ему золото?",
		"img": preload("res://images/enemies/enemies_icon/ankilo_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "enemy_bes",
		"title": "Бес",
		"desc": "Послан владыкой демонов пополнить казну",
		"img": preload("res://images/enemies/enemies_icon/bes_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "boss_goblin",
		"title": "БОСС: Король гоблинов",
		"desc": "Король гоблинов, довольно быстрый и любит сокровища.",
		"img": preload("res://images/enemies/enemies_icon/boss_goblin_king_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "boss_gnom",
		"title": "БОСС: Король гномов",
		"desc": "Очень крепкий и сильный гном, прокачался за долгие годы раскопок.",
		"img": preload("res://images/enemies/enemies_icon/gnom_king_icon.png"), # Подставьте спрайт босса
		"gem_type": "random",
		"requires_discovery": true
	},
	{
		"id": "boss_lava-golem",
		"title": "БОСС: Лавовый голем",
		"desc": "Огненный булыжник из самых глубоких недр вулкана.",
		"img": preload("res://images/enemies/enemies_icon/boss_lava-golem_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "boss_wizard",
		"title": "БОСС: Колдун года",
		"desc": "Много читал, много знает. Даже собственная башня есть.",
		"img": preload("res://images/enemies/enemies_icon/boss_wizard_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "boss_bat",
		"title": "БОСС: Вампир",
		"desc": "Если нужно чтото сделать, делай сам, вот и полетел сам за сокровищами.",
		"img": preload("res://images/enemies/enemies_icon/boss_flybat_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "boss_wolf",
		"title": "БОСС: Вервульф",
		"desc": "Огромная черная собака. Кусает не за бочек а целиком",
		"img": preload("res://images/enemies/enemies_icon/boss_wolf_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "boss_tirano",
		"title": "БОСС: Тираннозавр",
		"desc": "Во истину гроза хищников, но от метеорита его это не спасло.",
		"img": preload("res://images/enemies/enemies_icon/boss_tirano_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
	{
		"id": "boss_demon",
		"title": "БОСС: Демон",
		"desc": "Тот самый, что по ночат выглядывает из под кровати или из шкафа. Само зло.",
		"img": preload("res://images/enemies/enemies_icon/demon_icon.png"), # Подставьте спрайт гнома
		"gem_type": "emerald",
		"requires_discovery": true
	},
]

func build_cards():
	for child in $ScrollContainer/CardsGrid.get_children():
		child.queue_free()
		
	for item in entries:
		# Проверяем, нужно ли сначала встретить этого врага в бою
		var needs_discovery = item.get("requires_discovery", false)
		var is_discovered = not needs_discovery or (item["id"] in SaveData.discovered_enemies)
		var is_claimed = SaveData.claimed_bestiary.has(item["id"])
		
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(350, 140)
		btn.expand_icon = true
		btn.add_theme_constant_override("icon_max_width", 55)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		
		if not is_discovered:
			# Карточка еще не встреченного моба или босса!
			btn.disabled = true
			btn.modulate = Color(0.45, 0.45, 0.45)
			btn.text = "🔒 НЕИЗВЕСТНЫЙ ПРОТИВНИК\n\nВстретьте этого врага или босса в бою, чтобы открыть запись и получить кристалл!"
		else:
			btn.icon = item["img"]
			var reward_text = ""
			if is_claimed:
				var received_gem = SaveData.claimed_bestiary[item["id"]]
				reward_text = "✅ Награда получена (+1 %s)" % received_gem
			else:
				reward_text = "🎁 Нажмите, чтобы забрать кристалл!"
				
			btn.text = "%s\n%s\n\n%s" % [item["title"], item["desc"], reward_text]
			
			if is_claimed:
				btn.modulate = Color(0.75, 0.75, 0.75)
				
			btn.pressed.connect(_on_card_clicked.bind(item))
			
		$ScrollContainer/CardsGrid.add_child(btn)



func _on_card_clicked(item):
	if SaveData.claimed_bestiary.has(item["id"]):
		return
		
	var g_type = item["gem_type"]
	if g_type == "random":
		var types = ["ruby", "sapphire", "emerald", "amber"]
		g_type = types.pick_random()
		
	var gem_name = ""
	match g_type:
		"ruby":
			SaveData.rubies += 1
			gem_name = "Рубин"
		"sapphire":
			SaveData.sapphires += 1
			gem_name = "Сапфир"
		"emerald":
			SaveData.emeralds += 1
			gem_name = "Изумруд"
		"amber":
			SaveData.amber += 1
			gem_name = "Янтарь"
			
	# Запоминаем в словарь ID карточки и точное название выпавшего камня!
	SaveData.claimed_bestiary[item["id"]] = gem_name
	
	SaveData.save_game()
	build_cards()

func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://main_menu.tscn")
	
func _ready():
	build_cards()
