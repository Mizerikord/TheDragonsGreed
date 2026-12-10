extends Area2D

var speed = 400.0
var direction = Vector2.ZERO

func _ready():
	rotation = direction.angle()

func _process(delta):
	position += direction * speed * delta

func _on_area_entered(area):
	if area.is_in_group("enemies"):
		var vrag = area.get_parent()
		var lvl = get_tree().current_scene.poison_evo_level
		
		vrag.take_damage(10)
		if vrag.has_method("apply_poison"):
			# Базово 4 тика по 15 урона + 2 тика и +5 урона за каждый уровень!
			vrag.apply_poison(15.0 + (lvl - 1) * 5.0, 4 + (lvl - 1) * 2)
		queue_free()
