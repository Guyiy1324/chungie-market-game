extends Control

@export var display_time: float = 5.0
@export var text_show: String = "this is off centered?"

@onready var pop_up_scene = load("res://poop.tscn")
@onready var num_of_workers: float = 0

@onready var our_button: Button = $Button2
@onready var everyone_button: Button = $Button3
@onready var my_label: Label = $Label
@onready var our_label: Label = $Label2
@onready var efficiency = num_of_workers* 1.5
@onready var disease = (efficiency*2 - num_of_workers*0.5)

func _ready() -> void:
	trigger_event()


func _on_button_pressed() -> void:
	pass
	
func trigger_event() -> void:
	var new_pop_up = pop_up_scene.instantiate()
	new_pop_up.show_time = display_time
	add_child(new_pop_up)
	our_button.show()
	everyone_button.show()
	my_label.show()
	
	
	


func _on_button_2_pressed() -> void:
	my_label.hide()
	our_label.show()
	our_button.hide()
	everyone_button.hide()
	num_of_workers + 1 == num_of_workers
	


func _on_button_3_pressed() -> void:
	pass # Replace with function body.


func _on_event_loop_timer_timeout() -> void:
	trigger_event()
	
	
