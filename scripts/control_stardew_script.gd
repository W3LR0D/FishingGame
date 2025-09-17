extends Control

signal catch_result(result)

var rand_generator = RandomNumberGenerator.new()
var min_fish_move_time = 0.05
var max_fish_move_time = 1.75
var fish_direction = 1
var fish_move_speed = 1.25
var capture_area_move_speed = 1.8
var fish_in_capture = false
var signal_emitted = false
@onready var fish_timer = $Timer
@onready var fish = $Fish
@onready var capture_area = $CaptureArea
@onready var progress_bar = $FishingProgress

func _ready():
	fish_timer.wait_time = rand_generator.randf_range(min_fish_move_time, max_fish_move_time)
	fish_timer.start()

func _physics_process(_delta):
	#move capture area
	if Input.is_action_pressed("interact"):
		capture_area.position += Vector2(0, capture_area_move_speed * -1)
	else:
		capture_area.position += Vector2(0, capture_area_move_speed)
	if capture_area.position.y > 260:
		capture_area.position = Vector2(64, 260)
	elif capture_area.position.y < 60:
		capture_area.position = Vector2(64, 60)
	#move fish
	fish.position += Vector2(0, fish_move_speed * fish_direction)
	if fish.position.y > 277:
		fish.position = Vector2(64, 277)
	elif fish.position.y < 43:
		fish.position = Vector2(64, 43)
	#update progress bar
	if fish_in_capture:
		progress_bar.value += 1
	else:
		progress_bar.value -= 1
	#check win/loss
	if progress_bar.value == progress_bar.max_value && !signal_emitted:
		fish_move_speed = 0
		capture_area_move_speed = 0
		_win()
		signal_emitted = true
	elif progress_bar.value == progress_bar.min_value && !signal_emitted:
		fish_move_speed = 0
		capture_area_move_speed = 0
		_lose()
		signal_emitted = true
	pass

func _win():
	catch_result.emit(true)
	_game_end()
	pass

func _lose():
	catch_result.emit(false)
	_game_end()
	pass

func _game_end() -> void:
	var tween = get_tree().create_tween()
	
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_interval(0.75)
	tween.tween_property(self, "global_position", global_position + Vector2(0, 700), 0.5)
	
	await tween.finished
	
	get_tree().paused = false
	queue_free()


func _on_timer_timeout() -> void:
	fish_direction = fish_direction * -1
	fish_timer.wait_time = rand_generator.randf_range(min_fish_move_time, max_fish_move_time)
	fish_timer.start()


func _on_capture_area_area_entered(_area: Area2D) -> void:
	fish_in_capture = true


func _on_capture_area_area_exited(_area: Area2D) -> void:
	fish_in_capture = false
