extends Path2D

@export var available_enemies: Array[PackedScene] = []
@export var boss_scenes: Array[PackedScene] = []
@export var extra_path: Path2D # Сюда в Инспекторе перетащим Path2D2
@export var max_waves = 20 # Лимит волн для этой карты (20, 40, 60...)
@export var next_level_index = 2 # Какой уровень откроется после победы на этой карте
@export var base_unlocked_count = 1
@export var map_hp_bonus = 0.0 # Бонус HP для карты: 0.0 (1-я), 0.2 (2-я), 0.4 (3-я), 0.6 (4-я), 0.8 (5-я)

var wave_number = 1
var enemies_to_spawn = 0
var spawned_count = 0
var is_wave_active = false
var special_spawned_this_wave = false

func _ready():
	if has_node("Line2D") and curve != null:
		$Line2D.points = curve.get_baked_points()
	if extra_path != null and extra_path.has_node("Line2D") and extra_path.curve != null:
		extra_path.get_node("Line2D").points = extra_path.curve.get_baked_points()
	start_wave(1)

# Возвращает либо текущую дорожку, либо вторую (если она задана) с шансом 50/50
func get_random_path() -> Path2D:
	if extra_path != null and randf() < 0.5:
		return extra_path
	return self
	
func start_wave(number):
	wave_number = number
	spawned_count = 0
	special_spawned_this_wave = false
	
	if get_tree().current_scene.has_node("WaveLabel"):
		get_tree().current_scene.get_node("WaveLabel").text = "Волна: %d / %d" % [wave_number, max_waves]
	
	enemies_to_spawn = 5 + (wave_number - 1) * 3
	$Timer.wait_time = max(0.4, 1.8 - (wave_number - 1) * 0.1)
	
	is_wave_active = true
	$Timer.start()

func _on_timer_timeout():
	if not is_wave_active or available_enemies.size() == 0:
		return
		
	if spawned_count < enemies_to_spawn:
		# Каждые 5 волн открывается +1 новый тип врага сверх стартового пула (base_unlocked_count)
		var bonus_unlocked = int((wave_number - 1) / 5)
		var total_unlocked = base_unlocked_count + bonus_unlocked
		var max_index = clamp(total_unlocked - 1, 0, available_enemies.size() - 1)
		
		var unlocked_tier = int((wave_number - 1) / 5)
		
		var random_index = randi_range(0, max_index)
		var enemy_scene = available_enemies[random_index]
		
		if enemy_scene != null:
			var new_vrag = enemy_scene.instantiate()
			var hp_multiplier = (1.0 + (wave_number - 1) * 0.20) * (1.0 + map_hp_bonus)
			new_vrag.max_hp = new_vrag.max_hp * hp_multiplier
			var speed_multiplier = 1.0 + (wave_number - 1) * 0.05
			
			new_vrag.max_hp = new_vrag.max_hp * hp_multiplier
			new_vrag.speed = new_vrag.speed * speed_multiplier
			new_vrag.progress = 0
			get_random_path().add_child(new_vrag)
			
		spawned_count += 1
	else:
		# Каждые 10 волн: БОСС
		if wave_number % 10 == 0 and not special_spawned_this_wave and boss_scenes.size() > 0:
			special_spawned_this_wave = true
			var boss_order = int(wave_number / 10) - 1
			var boss_index = boss_order % boss_scenes.size()
			var chosen_boss_scene = boss_scenes[boss_index]
			
			if chosen_boss_scene != null:
				var boss = chosen_boss_scene.instantiate()
				var wave_hp_mult = (1.0 + (wave_number - 10) * 0.15) * (1.0 + map_hp_bonus)
				boss.max_hp = boss.max_hp * max(1.0 + map_hp_bonus, wave_hp_mult)

				boss.max_hp = boss.max_hp * max(1.0, wave_hp_mult)
				boss.progress = 0
				get_random_path().add_child(boss)
				return
			
		# Каждые 5 волн: ЭЛИТНЫЙ МОБ
		elif wave_number % 5 == 0 and not special_spawned_this_wave:
			special_spawned_this_wave = true
			var unlocked_tier = int((wave_number - 1) / 10)
			var max_index = min(unlocked_tier, available_enemies.size() - 1)
			var elite_scene = available_enemies[randi_range(0, max_index)]
			
			if elite_scene != null:
				var elite = elite_scene.instantiate()
				var wave_hp_mult = (1.0 + (wave_number - 1) * 0.20) * (1.0 + map_hp_bonus)
				elite.max_hp = (elite.max_hp * wave_hp_mult) * 2.0
				var wave_speed_mult = 1.0 + (wave_number - 1) * 0.05
				
				elite.max_hp = (elite.max_hp * wave_hp_mult) * 2.0
				elite.speed = elite.speed * wave_speed_mult
				elite.gold_reward *= 2
				elite.scale *= 1.35
				if elite.has_node("Sprite2D"):
					elite.get_node("Sprite2D").modulate = Color(1.0, 0.5, 0.3)
					
				elite.progress = 0
				get_random_path().add_child(elite)
				return
			
		$Timer.stop()
		is_wave_active = false
		
		while get_tree().get_nodes_in_group("enemies").size() > 0:
			await get_tree().create_timer(0.5).timeout
			
		# Награда 1 кристалл за волну
		var roll = randi_range(0, 3)
		match roll:
			0: SaveData.rubies += 1
			1: SaveData.sapphires += 1
			2: SaveData.emeralds += 1
			3: SaveData.amber += 1
		SaveData.save_game()
		get_tree().current_scene.update_gems_text()
		
		# ПРОВЕРКА ПОБЕДЫ НА КАРТЕ: если прошли последнюю волну!
		if wave_number >= max_waves:
			if SaveData.unlocked_levels < next_level_index:
				SaveData.unlocked_levels = next_level_index
				SaveData.save_game()
			# Показываем окно победы!
			if get_tree().current_scene.has_method("show_victory"):
				get_tree().current_scene.show_victory()
			return
		
		get_tree().current_scene.show_card_selection()
		await get_tree().create_timer(1.0).timeout
		start_wave(wave_number + 1)
