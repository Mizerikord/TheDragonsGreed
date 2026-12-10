extends Area2D

var speed = 400 # Скорость полета снаряда
var direction = Vector2.ZERO # Направление полета

func _process(delta):
	# Снаряд летит прямо в заданном направлении
	position += direction * speed * delta

# Удаляем снаряд, если он вылетел за пределы экрана (чтобы не засорять память)
func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()


func _on_area_entered(area):
	if area.is_in_group("enemies"):
		# Находим главного врага (родителя зоны Area2D)
		var vrag = area.get_parent()
		
		# Проверяем, умеет ли он получать урон, и бьем на 35 единиц
		if vrag.has_method("take_damage"):
			vrag.take_damage(15)
		
		# Удаляем снаряд после попадания
		queue_free()
