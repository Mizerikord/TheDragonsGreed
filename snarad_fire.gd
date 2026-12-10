extends Area2D

var direction = Vector2.ZERO
var target_distance = 300.0 # Максимальная дальность дракона
var flight_time = 0.85      # Время полета до края радиуса (в секундах)
var speed = 0.0
var elapsed_time = 0.0
var hit_enemies = []

var start_scale = Vector2(0.25, 0.25) # Узкая стена при вылете из пасти
var end_scale = Vector2(1.0, 1.8)     # Широкая стена в конце пути

func _ready():
	rotation = direction.angle()
	var lvl = get_tree().current_scene.fire_evo_level
	
	# Считаем скорость строго по формуле: максимальная дальность / время полета
	speed = target_distance / flight_time
	
	# С каждым уровнем эволюции стена становится еще шире!
	end_scale = Vector2(1.0 + (lvl - 1) * 0.15, 1.8 + (lvl - 1) * 0.35)
	scale = start_scale
	$AudioStreamPlayer.pitch_scale = randf_range(0.9, 1.1)

func _process(delta):
	# Двигаем стену вперед с рассчитанной скоростью
	position += direction * speed * delta
	elapsed_time += delta
	
	# Вычисляем прогресс полета от 0.0 (у пасти) до 1.0 (на границе радиуса)
	var progress = clamp(elapsed_time / flight_time, 0.0, 1.0)
	
	# Плавно расширяем стену по мере полета
	scale = start_scale.lerp(end_scale, progress)
	
	# На последних 25% пути плавно делаем стену прозрачной
	if progress > 0.75:
		modulate.a = 1.0 - ((progress - 0.75) / 0.25)
		
	# Когда время полета вышло (стена достигла края радиуса) — удаляем её
	if elapsed_time >= flight_time:
		queue_free()

func _on_area_entered(area):
	if area.is_in_group("enemies"):
		var vrag = area.get_parent()
		# Каждый враг получает урон от этой стены один раз при столкновении
		if not (vrag in hit_enemies):
			hit_enemies.append(vrag)
			var lvl = get_tree().current_scene.fire_evo_level
			var total_damage = 25 + (lvl - 1) * 15
			vrag.take_damage(total_damage)
