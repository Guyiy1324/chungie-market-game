extends Control

@export var display_time: float = 5.0
@export var text_show: String = "this is off centered?"

@onready var pop_up_scene = load("res://poop.tscn")

@onready var my_button: Button = $Button

	
	


func _on_button_pressed() -> void:
	var new_pop_up = pop_up_scene.instantiate()
	new_pop_up.show_time = display_time
	add_child(new_pop_up)
	my_button.hide() 
