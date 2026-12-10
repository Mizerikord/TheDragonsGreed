extends Node

var sample_rate = 22050.0 # Частота дискретизации (хватает для эффектов)

# Проигрывает любой сгенерированный звук по имени
func play(sound_name: String, volume_db: float = -10.0):
	var player = AudioStreamPlayer.new()
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = sample_rate
	stream.buffer_length = 0.5
	
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	player.play()
	
	var playback = player.get_stream_playback()
	_fill_buffer(playback, sound_name)
	
	# Удаляем плеер после проигрывания звука
	await get_tree().create_timer(0.6).timeout
	if is_instance_valid(player):
		player.queue_free()

# Синтез звуковых волн по математическим формулам
func _fill_buffer(playback: AudioStreamGeneratorPlayback, type: String):
	var frames = playback.get_frames_available()
	var phase = 0.0
	
	for i in range(frames):
		var t = float(i) / sample_rate # Время в секундах
		var sample = 0.0
		
		match type:
			"coin": # Звонкий двойной писк монеты
				if t < 0.25:
					var freq = 987.77 if t < 0.08 else 1318.51 # Ноты B5 -> E6
					phase = fmod(phase + freq / sample_rate, 1.0)
					sample = sin(phase * TAU) * exp(-t * 12.0)
					
			"fire": # Низкий рокочущий шум пламени
				if t < 0.35:
					sample = randf_range(-1.0, 1.0) * exp(-t * 8.0)
					
			"ice": # Высокий хрустальный звон сосульки
				if t < 0.15:
					var freq = 1800.0 - t * 4000.0
					phase = fmod(phase + freq / sample_rate, 1.0)
					sample = (1.0 if phase < 0.5 else -1.0) * exp(-t * 20.0) * 0.5
					
			"lightning": # Резкий треск разряда
				if t < 0.2:
					var freq = 400.0 + randf_range(-200.0, 600.0)
					phase = fmod(phase + freq / sample_rate, 1.0)
					sample = (2.0 * phase - 1.0) * exp(-t * 15.0)
					
			"click": # Короткий щелчок кнопки
				if t < 0.04:
					phase = fmod(phase + 600.0 / sample_rate, 1.0)
					sample = sin(phase * TAU) * exp(-t * 60.0)
					
		playback.push_frame(Vector2(sample, sample))
