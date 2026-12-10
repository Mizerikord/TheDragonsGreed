extends PathFollow2D

@export var speed = 100.0
@export var max_hp = 100.0
@export var gold_reward = 25
@export var is_boss = false

@export var bestiary_id = "" # Уникальный ID для бестиария (например, "enemy_gnom", "boss_ogre")

var current_speed = 100.0
var hp = 100.0
var has_gold = false
var last_x = 0.0
var is_feared = false

# 1. Страх (Внушение дракона): сильное замедление на 1 сек и разворот к старту
func apply_fear(duration):
	is_feared = true
	current_speed = speed * 0.4 # Сильное замедление (бегут назад со скоростью 40%)
	if not has_gold:
		$Sprite2D.modulate = Color(0.8, 0.3, 1.0) # Фиолетовый оттенок страха
	await get_tree().create_timer(duration).timeout
	if is_instance_valid(self):
		is_feared = false
		current_speed = speed
		if not has_gold:
			$Sprite2D.modulate = Color(1, 1, 1)

# 2. Оглушение (Рев дракона): мобы встают на 3 секунды
func apply_stun(duration):
	current_speed = 0.0
	if not has_gold:
		$Sprite2D.modulate = Color(1.0, 1.0, 0.3) # Желтый оттенок оглушения
	$SlowTimer.wait_time = duration
	$SlowTimer.start()

# 3. Внушение (Лик дракона): роняют украденное золото и снова бегут к куче
func drop_stolen_gold():
	if has_gold:
		has_gold = false
		$Sprite2D.modulate = Color(1, 1, 1)
		# Возвращаем украденные 50 монет обратно в сокровищницу!
		get_tree().current_scene.change_gold(50)

# Новые переменные для яда
var poison_damage = 0.0
var poison_ticks = 0

func _ready():
	hp = max_hp
	$ProgressBar.max_value = max_hp
	$ProgressBar.value = hp
	last_x = global_position.x

	# Отмечаем в бестиарии, что игрок впервые встретил этого врага или босса!
	SaveData.unlock_enemy_in_bestiary(bestiary_id)


func take_damage(damage):
	hp -= damage
	$ProgressBar.value = hp
	if hp <= 0:
		get_tree().current_scene.change_gold(gold_reward)
		if has_gold:
			get_tree().current_scene.change_gold(50)
			
		# Если это Босс — гарантированно даем 3 случайных камня!
		if is_boss:
			for i in range(3):
				give_random_gem(1)
		# Иначе обычный 15% шанс выпадения 1 камня
		elif randf() <= 0.15:
			give_random_gem(1)
		queue_free()

# Вспомогательная функция начисления случайного самоцвета в глобальный сейф
func give_random_gem(amount):
	var roll = randi_range(0, 3)
	match roll:
		0: SaveData.rubies += amount
		1: SaveData.sapphires += amount
		2: SaveData.emeralds += amount
		3: SaveData.amber += amount
		
	SaveData.save_game() # Сразу сохраняем в файл!
	
	# Обновляем цифры на экране главной сцены
	if get_tree().current_scene.has_method("update_gems_text"):
		get_tree().current_scene.update_gems_text()

func apply_slow(slow_percent, duration):
	current_speed = speed * (1.0 - slow_percent)
	if not has_gold:
		$Sprite2D.modulate = Color(0.4, 0.8, 1.0)
	$SlowTimer.wait_time = duration
	$SlowTimer.start()

func _on_slow_timer_timeout():
	current_speed = speed
	if not has_gold:
		$Sprite2D.modulate = Color(1, 1, 1)

# НОВАЯ ФУНКЦИЯ: Наложение яда
func apply_poison(dmg_per_sec, ticks):
	poison_damage = dmg_per_sec
	poison_ticks = ticks
	if not has_gold:
		$Sprite2D.modulate = Color(0.4, 1.0, 0.4) # Красим врага в ядовито-зеленый
	if $PoisonTimer.is_stopped():
		$PoisonTimer.start()

# Срабатывает каждую 1 секунду, пока действует яд
func _on_poison_timer_timeout():
	if poison_ticks > 0:
		take_damage(poison_damage)
		poison_ticks -= 1
	else:
		$PoisonTimer.stop()
		if not has_gold:
			$Sprite2D.modulate = Color(1, 1, 1) # Возвращаем обычный цвет

func _process(delta):
	var active_speed = current_speed * (0.7 if has_gold else 1.0)
	# Если враг в страхе — он разворачивается и бежит к старту (progress уменьшается)
	if is_feared:
		progress -= active_speed * delta
		if progress_ratio <= 0.01:
			progress_ratio = 0.01
	if not has_gold:
		progress += active_speed * delta
		if progress_ratio >= 0.99:
			has_gold = true
			$Sprite2D.modulate = Color(1, 0.8, 0)
			get_tree().current_scene.change_gold(-50)
	else:
		progress -= active_speed * delta
		if progress_ratio <= 0.01:
			queue_free()
			
	if global_position.x < last_x:
		$Sprite2D.flip_h = true
	elif global_position.x > last_x:
		$Sprite2D.flip_h = false
	last_x = global_position.x
