extends Node2D

var total_fish = 0
@onready var fish_number_label = $TabContainer/ChestFish/Container/Label
@onready var chest_menu = $TabContainer

func _add_fish():
	total_fish = total_fish + 1
	fish_number_label.text = str(total_fish)
