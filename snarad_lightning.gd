extends Area2D

var speed = 550.0
var direction = Vector2.ZERO
var jump_range = 160.0
var hit_enemies = []
var lifetime = 2.0

func _ready():
	rotation = direction.angle()
	$AudioStreamPlayer.pitch_scale = randf_range(0.9, 1.1)

func _process(delta):
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0:
		queue_free()

func _on_area_entered(area):
	if area.is_in_group("enemies"):
		var vrag = area.get_parent()
		
		if vrag in hit_enemies:
			return
			
		hit_enemies.append(vrag)
		var lvl = get_tree().current_scene.lightning_evo_level
		vrag.take_damage(30 + (lvl - 1) * 15)
		
		var next_target = find_next_enemy(vrag.global_position)
		
		if next_target != null:
			# РИСУЕМ ВСПЫШКУ МОЛНИИ от пораженного врага до следующей жертвы!
			draw_lightning_arc(vrag.global_position, next_target.global_position)
			
			direction = (next_target.global_position - global_position).normalized()
			rotation = direction.angle()
			lifetime = 1.0
		else:
			queue_free()

func find_next_enemy(from_pos):
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null
	var lvl = get_tree().current_scene.lightning_evo_level
	# Радиус прыжка увеличивается на +80 пикселей за каждый уровень эволюции!
	var min_dist = jump_range + (lvl - 1) * 80.0
	
	for area in enemies:
		var enemy = area.get_parent()
		if is_instance_valid(enemy) and not (enemy in hit_enemies):
			var dist = from_pos.distance_to(enemy.global_position)
			if dist <= min_dist:
				min_dist = dist
				nearest = enemy
				
	return nearest

# НОВАЯ ФУНКЦИЯ: Рисует зигзагообразную молнию между двумя точками
func draw_lightning_arc(start_pos, end_pos):
	var line = Line2D.new()
	line.width = 4.0 # Толщина разряда
	line.default_color = Color(0.5, 0.9, 1.0, 1.0) # Яркий электрически-голубой цвет
	line.z_index = 5 # Рисуем поверх врагов, чтобы разряд был четко виден
	
	# Добавляем начальную точку (первый враг)
	line.add_point(start_pos)
	
	# Делаем 2 случайных излома посередине, чтобы линия стала похожа на молнию!
	var mid_1 = start_pos.lerp(end_pos, 0.33) + Vector2(randf_range(-15, 15), randf_range(-15, 15))
	var mid_2 = start_pos.lerp(end_pos, 0.66) + Vector2(randf_range(-15, 15), randf_range(-15, 15))
	line.add_point(mid_1)
	line.add_point(mid_2)
	
	# Добавляем конечную точку (второй враг)
	line.add_point(end_pos)
	
	# Добавляем линию на главную сцену
	get_tree().current_scene.add_child(line)
	
	# Плавно делаем молнию прозрачной за 0.25 секунды и удаляем её
	var tween = get_tree().create_tween()
	tween.tween_property(line, "modulate:a", 0.0, 0.25)
	tween.tween_callback(line.queue_free)
