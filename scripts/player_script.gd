extends CharacterBody2D

@onready var animated_sprite_2d = $AnimatedSprite2D
@onready var waiting_timer: Timer = $waitingTimer
@onready var success_timer: Timer = $successTimer
@onready var wait_spr = $waiting
@onready var bite_spr = $bite
@onready var fish_spr = $fish_sprite
@onready var ice_chest = $IceChest

const tile_size: Vector2 = Vector2(16,16)
var sprite_node_pos_tween: Tween

var rng = RandomNumberGenerator.new()
var start_fishing = false
var wait_for_fish = false
var fish_bitten = false
var max_wait_time = 4
var ice_chest_open = false

func _ready() -> void:
	wait_spr.visible = false

func _physics_process(_delta):
	if start_fishing:
		_fishing_state()
	elif ice_chest_open:
		_ice_state()
	else:
		_move_state()
	

func _move_state():
	if !sprite_node_pos_tween or !sprite_node_pos_tween.is_running():
		if Input.is_action_pressed("ui_down"):
			$focus.position = Vector2(0,16)
			if!$down.is_colliding():
				_move(Vector2(0,1))
		elif Input.is_action_pressed("ui_up"):
			$focus.position = Vector2(0,-16)
			if !$up.is_colliding():
				_move(Vector2(0,-1))
		elif Input.is_action_pressed("ui_right"):
			$focus.position = Vector2(16,0)
			if !$right.is_colliding():
				_move(Vector2(1,0))
		elif Input.is_action_pressed("ui_left"):
			$focus.position = Vector2(-16,0)
			if !$left.is_colliding():
				_move(Vector2(-1,0))
		elif Input.is_action_just_pressed("ui_accept"):
			_start_fishing()
		elif Input.is_action_just_pressed("open"):
			_open_ice_chest()

func _fishing_state():
	if Input.is_action_just_pressed("ui_accept") && fish_bitten:
		_stop_fishing()
	
	if wait_for_fish:
		_wait_for_fish()
	
	if fish_bitten:
		_fish_bitten_animation()

func _ice_state():
	if Input.is_action_just_pressed("exit"):
		ice_chest.find_child("TabContainer").visible = false
		ice_chest.find_child("BoxAnimation").play("close")

func _move(dir: Vector2):
	global_position += dir * tile_size
	animated_sprite_2d.global_position -= dir * tile_size
	
	if sprite_node_pos_tween:
		sprite_node_pos_tween.kill()
	sprite_node_pos_tween = create_tween()
	sprite_node_pos_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	sprite_node_pos_tween.tween_property(animated_sprite_2d, "global_position", global_position, 0.185).set_trans(Tween.TRANS_SINE)

func _start_fishing():
	if not _get_tile_data() == "water":
		return
	
	start_fishing = true
	animated_sprite_2d.play("fishing_start")

func _stop_fishing():
	fish_bitten = false
	wait_for_fish = false
	bite_spr.visible = false
	animated_sprite_2d.visible = true
	wait_spr.visible = false
	animated_sprite_2d.play("fishing_end")

func _wait_for_fish():
	animated_sprite_2d.visible = false
	wait_spr.visible = true
	
	if waiting_timer.time_left == 0:
		waiting_timer.wait_time = rng.randf_range(0, max_wait_time)
		waiting_timer.start()

func _fish_bitten_animation():
	bite_spr.visible = true

func _get_tile_data():
	var tile_map = get_parent().find_child("TileMap")
	var search_pos = tile_map.local_to_map($focus.global_position)
	var data = tile_map.get_cell_tile_data(0,search_pos)
	
	if data:
		return data.get_custom_data("type")

func _on_animated_sprite_2d_animation_finished():
	if animated_sprite_2d.animation == "fishing_start":
		wait_for_fish = true
	elif animated_sprite_2d.animation == "fishing_end":
		start_fishing = false
		animated_sprite_2d.play("idle")
		_start_mini_game()

func _start_mini_game():
	get_tree().paused = true
	PhysicsServer2D.set_active(true)
	var game_ID = rng.randi_range(0,2)
	var fishingGame
	match game_ID:
		0: #Rock Paper Scissors
			fishingGame = preload("res://scenes/fishing_minigame.tscn").instantiate()
		1: #Stardew Fishing Game
			fishingGame = preload("res://scenes/stardew_minigame.tscn").instantiate()
		2: #Memory Game
			fishingGame = preload("res://scenes/memory_minigame.tscn").instantiate()
	get_tree().current_scene.add_child(fishingGame)
	fishingGame.find_child("Control").catch_result.connect(_on_catch_result)

func _open_ice_chest():
	ice_chest_open = true
	ice_chest.find_child("BoxAnimation").visible = true
	ice_chest.find_child("BoxAnimation").play("open")
	pass

func _on_catch_result(result):
	if result:
		ice_chest._add_fish()
		fish_spr.visible = true
		success_timer.wait_time = 2
		success_timer.start()

func _on_waiting_timer_timeout():
	waiting_timer.stop()
	wait_spr.visible = false
	fish_bitten = true
	wait_for_fish = false


func _on_success_timer_timeout():
	success_timer.stop()
	fish_spr.visible = false


func _on_Ice_chest_animation_animation_finished() -> void:
	if ice_chest.find_child("BoxAnimation").animation == "open":
		ice_chest.find_child("TabContainer").visible = true
	elif ice_chest.find_child("BoxAnimation").animation == "close":
		ice_chest.find_child("BoxAnimation").visible = false
		ice_chest_open = false
