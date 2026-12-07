extends Control

@onready var game_studio: Control = $PlayGame

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_play_pressed() -> void:
	game_studio.visible = true

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/settings.tscn")

func _on_credits_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/credits.tscn")

func _on_return_pressed() -> void:
	game_studio.visible = false

func _on_new_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_continue_pressed() -> void:
	pass # Replace with function body.
