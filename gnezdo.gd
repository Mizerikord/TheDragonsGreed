extends Area2D

@export var dragon_fire_scene: PackedScene
@export var dragon_ice_scene: PackedScene
@export var dragon_poison_scene: PackedScene
@export var dragon_lightning_scene: PackedScene

var is_occupied = false
var current_dragon = null

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# Сначала закрываем меню у ВСЕХ гнезд на карте
		for g in get_tree().get_nodes_in_group("gnezda"):
			if g.has_node("HBoxContainer"):
				g.get_node("HBoxContainer").visible = false
				
		if not is_occupied:
			# Если гнездо пустое — выключаем подсветку у всех драконов и открываем меню постройки
			hide_all_ranges()
			$HBoxContainer.visible = true
		else:
			# Если гнездо занято драконом — переключаем подсветку его радиуса!
			if current_dragon != null:
				var was_visible = current_dragon.show_range
				hide_all_ranges() # Прячем круги у всех остальных драконов
				current_dragon.set_range_visible(not was_visible)

# Вспомогательная функция: выключает круги у всех драконов на поле
func hide_all_ranges():
	for d in get_tree().get_nodes_in_group("all_dragons"):
		if d.has_method("set_range_visible"):
			d.set_range_visible(false)


func _on_btn_fire_pressed():
	try_build_dragon(dragon_fire_scene, 100)

func _on_btn_ice_pressed():
	try_build_dragon(dragon_ice_scene, 150)

func _on_btn_poison_pressed():
	try_build_dragon(dragon_poison_scene, 150)

func _on_btn_lightning_pressed():
	try_build_dragon(dragon_lightning_scene, 200)

func try_build_dragon(scene_to_build, cost):
	if scene_to_build == null:
		print("Сцена этого дракона еще не перетащена в Инспектор!")
		return
		
	var main_scene = get_tree().current_scene
	if main_scene.gold >= cost:
		main_scene.change_gold(-cost)
		is_occupied = true
		$Sprite2D.visible = false
		$HBoxContainer.visible = false
		
		var new_dragon = scene_to_build.instantiate()
		new_dragon.add_to_group("all_dragons")
		current_dragon = new_dragon
		add_child(new_dragon)
	else:
		# Если золота не хватает — просто закрываем меню выбора драконов
		$HBoxContainer.visible = false
		
		var new_dragon = scene_to_build.instantiate()
		new_dragon.add_to_group("all_dragons")
		current_dragon = new_dragon
		add_child(new_dragon)
