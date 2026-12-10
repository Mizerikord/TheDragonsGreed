extends Sprite2D

# Настройки для каждого дракона, которые задаются индивидуально в Инспекторе
@export var snarad_scene: PackedScene
@export var attack_range = 300.0 # Дальность атаки в пикселях
@export var fire_rate = 1.0      # Скорострельность (пауза между выстрелами в секундах)

func _ready():
	var main = get_tree().current_scene
	
	# 1. Применяем бонус скорости атаки ("Драконья ярость")
	$Timer.wait_time = fire_rate * main.bonus_attack_speed
	$Timer.start()
	
	# 2. Если эта стихия уже эволюционировала ранее — сразу увеличиваем нового дракона!
	var evo_lvl = 1
	if is_in_group("fire_dragons"): evo_lvl = main.fire_evo_level
	elif is_in_group("ice_dragons"): evo_lvl = main.ice_evo_level
	elif is_in_group("poison_dragons"): evo_lvl = main.poison_evo_level
	elif is_in_group("lightning_dragons"): evo_lvl = main.lightning_evo_level
	
	# Увеличиваем размер за каждый полученный уровень эволюции

func _on_timer_timeout():
	var enemies = get_tree().get_nodes_in_group("enemies")
	
	var best_target = null
	var min_thief_progress = 2.0  # Для поиска вора ближе к старту (старт = 0.0)
	var max_runner_progress = -1.0 # Для поиска нападающего ближе к золоту (золото = 1.0)
	var thief_found = false
	
	# Перебираем всех врагов в радиусе атаки
	for area in enemies:
		var vrag = area.get_parent()
		# Пропускаем узел, если это не враг (например, Path2D)
		if vrag == null or not ("has_gold" in vrag):
			continue
			
		if global_position.distance_to(vrag.global_position) <= attack_range:
			
			# Приоритет 1: Враг уже украл золото и бежит назад к выходу
			if vrag.has_gold == true:
				thief_found = true
				if vrag.progress_ratio < min_thief_progress:
					min_thief_progress = vrag.progress_ratio
					best_target = vrag
			
			# Приоритет 2: Обычный враг, бегущий к сокровищнице
			elif not thief_found:
				if vrag.progress_ratio > max_runner_progress:
					max_runner_progress = vrag.progress_ratio
					best_target = vrag

	
	# Если цель найдена и снаряд привязан в Инспекторе — стреляем!
	if best_target != null and snarad_scene != null:
		if has_node("AnimatedSprite2D"):
			$AnimatedSprite2D.flip_h = best_target.global_position.x < global_position.x
		else:
			flip_h = best_target.global_position.x < global_position.x
		
		var bullet = snarad_scene.instantiate()
		bullet.direction = (best_target.global_position - global_position).normalized()
		
		# Если это конус огня (у него есть свойство target_distance) — передаем точную дистанцию до врага!
		if "target_distance" in bullet:
			bullet.target_distance = attack_range
		
		get_tree().current_scene.add_child(bullet)
		bullet.global_position = global_position


var show_range = false # Показывать ли сейчас круг радиуса

# Встроенная функция Godot для рисования векторных фигур
func _draw():
	if show_range:
		# Делим радиус на глобальный масштаб, чтобы круг показывал реальные пиксели карты!
		var real_radius = attack_range / global_scale.x
		
		draw_circle(Vector2.ZERO, real_radius, Color(0.3, 0.8, 1.0, 0.15))
		draw_arc(Vector2.ZERO, real_radius, 0, TAU, 64, Color(0.3, 0.8, 1.0, 0.7), 2.0)


# Функция для включения/выключения подсветки
func set_range_visible(is_vis):
	show_range = is_vis
	queue_redraw() # Команда движку: "Перерисуй этот узел прямо сейчас!"
