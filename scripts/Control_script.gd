extends Control

signal catch_result(result)

var rand_generator = RandomNumberGenerator.new()
var user_ans
@onready var cpu_ans = $CPU
@onready var response_timer = $Timer
@onready var cover = $Sprite2D
var rand
var result = false

func _ready():
	_pick_cpu_ans()

func _pick_cpu_ans():
	rand = rand_generator.randi_range(0,2)
	if rand == 0:
		cpu_ans.text = "ROCK"
		#rock
	elif rand == 1:
		cpu_ans.text = "PAPER"
		#paper
	else:
		cpu_ans.text = "SCISSORS"
		#scissors

func _physics_process(_delta):
	if Input.is_action_just_pressed("one"):
		cover.visible = false
		response_timer.wait_time = 1.5
		response_timer.start()
		user_ans = "ROCK"
		pass
	elif Input.is_action_just_pressed("two"):
		cover.visible = false
		response_timer.wait_time = 1.5
		response_timer.start()
		user_ans = "PAPER"
		pass
	elif Input.is_action_just_pressed("three"):
		cover.visible = false
		response_timer.wait_time = 1.5
		response_timer.start()
		user_ans = "SCISSORS"
		pass

func _compare():
	if cpu_ans.text == user_ans:
		cover.visible = true
		_ready()
		user_ans = null
	elif user_ans == "ROCK":
		if cpu_ans.text == "PAPER":
			_lose()
			pass
		elif cpu_ans.text == "SCISSORS":
			_win()
			pass
	elif user_ans == "PAPER":
		if cpu_ans.text == "SCISSORS":
			_lose()
			pass
		elif cpu_ans.text == "ROCK":
			_win()
			pass
	elif user_ans == "SCISSORS":
		if cpu_ans.text == "ROCK":
			_lose()
			pass
		elif cpu_ans.text == "PAPER":
			_win()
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
	tween.tween_property(self, "global_position", global_position + Vector2(0, 700), 0.5)
	
	await tween.finished
	
	get_tree().paused = false
	queue_free()

func _on_timer_timeout():
	_compare()
	pass # Replace with function body.
