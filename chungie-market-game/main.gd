extends Control

@export var display_time: float = 5.0
@export var text_show: String = "this is off centered?"

@onready var pop_up_scene = load("res://poop.tscn")

@onready var my_button: Button = $Button
@onready var our_button: Button = $Button2
@onready var everyone_button: Button = $Button3
@onready var my_label: Label = $Label
@onready var our_label: Label = $Label2
	


func _on_button_pressed() -> void:
	pass
	
	
	
	


func _on_button_2_pressed() -> void:
	my_label.hide()
	our_label.show()
	our_button.hide()
	everyone_button.hide()
	await get_tree().create_timer(5).timeout
	


func _on_button_3_pressed() -> void:
	pass # Replace with function body.


func _on_event_loop_timer_timeout() -> void:
	var new_pop_up = pop_up_scene.instantiate()
	new_pop_up.show_time = display_time
	add_child(new_pop_up)
	
	our_button.show() 
	everyone_button.show()
	my_label.show() 
	
	
