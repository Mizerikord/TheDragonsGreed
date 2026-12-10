extends Sprite2D

@export var snarad_scene: PackedScene

var attack_range = 350 # Радиус атаки дракона

func _on_timer_timeout():
	var enemies = get_tree().get_nodes_in_group("enemies")
	
	var best_target = null
	var min_thief_progress = 2.0  # Для поиска вора ближе к старту (ищем минимальный прогресс, старт = 0.0)
	var max_runner_progress = -1.0 # Для поиска бегуна ближе к золоту (ищем максимальный прогресс, золото = 1.0)
	var thief_found = false        # Флаг: нашли ли мы хотя бы одного вора в радиусе
	
	# Перебираем всех врагов на сцене
	for area in enemies:
		var vrag = area.get_parent() # Получаем узел PathFollow2D врага
		
		# Проверяем, находится ли враг в зоне поражения (меньше 300 пикселей)
		if global_position.distance_to(vrag.global_position) <= attack_range:
			
			# ПРИОРИТЕТ 1: Враг уже украл золото и бежит назад
			if vrag.has_gold == true:
				thief_found = true
				# Ищем того, кто ближе всего к выходу (меньший progress_ratio)
				if vrag.progress_ratio < min_thief_progress:
					min_thief_progress = vrag.progress_ratio
					best_target = vrag
			
			# ПРИОРИТЕТ 2: Обычный враг (рассматриваем, только если воры в радиусе еще не найдены)
			elif not thief_found:
				# Ищем того, кто ближе всего к сокровищнице (больший progress_ratio)
				if vrag.progress_ratio > max_runner_progress:
					max_runner_progress = vrag.progress_ratio
					best_target = vrag
	
	# Если подходящая цель найдена — стреляем!
	if best_target != null:
		flip_h = best_target.global_position.x < global_position.x
		if has_node("AnimatedSprite2D"):
			$AnimatedSprite2D.flip_h = best_target.global_position.x > global_position.x
		else:
			flip_h = best_target.global_position.x < global_position.x
		
		var bullet = snarad_scene.instantiate()
		# Сначала добавляем снаряд напрямую на главную сцену, а не в гнездо!
		get_tree().current_scene.add_child(bullet)
		
		# Теперь ставим его ровно в координаты дракона и задаем направление
		bullet.global_position = global_position
		bullet.direction = (best_target.global_position - global_position).normalized()
