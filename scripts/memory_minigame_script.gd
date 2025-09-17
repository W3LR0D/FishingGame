extends Control

signal catch_result(result)

@onready var ready_label = $Label
@onready var pattern_color = $PatternColor
@onready var blue_label = $BlueLabel
@onready var green_label = $GreenLabel
@onready var red_label = $RedLabel
@onready var purple_label = $PurpleLabel
@onready var pattern_timer = $PatternTimer
@onready var ans_squares = [$AnsOne, $AnsTwo, $AnsThree, $AnsFour, $AnsFive]

var input_ready = false
var pattern_queue = []
var rand_generator = RandomNumberGenerator.new()
var display_time = 1
var pattern_ID

func _ready():
	pattern_timer.wait_time = display_time
	pattern_timer.start()
	pass

func _physics_process(_delta):
	if input_ready:
		_check_input()
	pass

func _check_input():
	if Input.is_action_just_pressed("one"):
		if pattern_ID == 1:
			ans_squares[4 - pattern_queue.size()].modulate = Color(0,1,0)
			_next_answer()
		else:
			ans_squares[4 - pattern_queue.size()].modulate = Color(1,0,0)
			_lose()
	elif Input.is_action_just_pressed("two"):
		if pattern_ID == 2:
			ans_squares[4 - pattern_queue.size()].modulate = Color(0,1,0)
			_next_answer()
		else:
			ans_squares[4 - pattern_queue.size()].modulate = Color(1,0,0)
			_lose()
	elif Input.is_action_just_pressed("three"):
		if pattern_ID == 3:
			ans_squares[4 - pattern_queue.size()].modulate = Color(0,1,0)
			_next_answer()
		else:
			ans_squares[4 - pattern_queue.size()].modulate = Color(1,0,0)
			_lose()
	elif Input.is_action_just_pressed("four"):
		if pattern_ID == 4:
			ans_squares[4 - pattern_queue.size()].modulate = Color(0,1,0)
			_next_answer()
		else:
			ans_squares[4 - pattern_queue.size()].modulate = Color(1,0,0)
			_lose()
	pass

func _next_answer():
	if pattern_queue.size() == 0:
		_win()
	pattern_ID = pattern_queue.pop_front()
	ans_squares[4 - pattern_queue.size()].visible = true

func _next_color():
	pattern_ID = rand_generator.randi_range(1,4)
	pattern_queue.append(pattern_ID)
	match pattern_ID:
		1: #Blue
			ready_label.text = str(pattern_queue.size())
			pattern_color.modulate = Color(0,0,1)
		2: #Green
			ready_label.text = str(pattern_queue.size())
			pattern_color.modulate = Color(0,1,0)
		3: #Red
			ready_label.text = str(pattern_queue.size())
			pattern_color.modulate = Color(1,0,0)
		4: #Purple
			ready_label.text = str(pattern_queue.size())
			pattern_color.modulate = Color(1,0,1)
	pattern_timer.wait_time = display_time
	pattern_timer.start()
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


func _on_pattern_timer_timeout() -> void:
	if pattern_queue.size() < 5:
		pattern_color.visible = true
		_next_color()
	else:
		pattern_timer.stop()
		pattern_color.visible = false
		ready_label.text = 'GO!'
		input_ready = true
		_next_answer()
	pass # Replace with function body.
