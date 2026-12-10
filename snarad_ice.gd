extends Area2D

var speed = 450.0
var direction = Vector2.ZERO

func _ready():
	# Разворачиваем ледяную стрелу носом по направлению полета
	rotation = direction.angle()
	$AudioStreamPlayer.pitch_scale = randf_range(0.9, 1.1)

func _process(delta):
	position += direction * speed * delta

func _on_area_entered(area):
	if area.is_in_group("enemies"):
		var vrag = area.get_parent()
		var lvl = get_tree().current_scene.ice_evo_level
		
		vrag.take_damage(15 + (lvl - 1) * 10)
		if vrag.has_method("apply_slow"):
			# Базовое замедление 50% (0.5) + 15% за уровень (но не больше 85%)
			var slow_power = min(0.85, 0.5 + (lvl - 1) * 0.15)
			vrag.apply_slow(slow_power, 3.0 + (lvl - 1) * 0.5)
		queue_free()
