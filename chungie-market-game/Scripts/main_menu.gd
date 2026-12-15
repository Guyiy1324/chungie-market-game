extends Control

@onready var game_studio: Control = $PlayGame
@onready var error: Control = $PlayGame/error


func _ready() -> void:
	error.visible = false
	error.modulate.a = 0.0


func _process(_delta: float) -> void:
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
	ThisSucks.savedBasementStats = []
	get_tree().change_scene_to_file("res://Scenes/basement.tscn")


func _on_continue_pressed() -> void:
	if ThisSucks.savedBasementStats != []:
		get_tree().change_scene_to_file("res://Scenes/basement.tscn")
	else:
		# Show the error Control node
		error.visible = true
		error.modulate.a = 1.0
		var tween := create_tween()
		tween.tween_interval(0.5)
		tween.tween_property(error, "modulate:a", 0.0, 1.0)
		tween.tween_callback(error.hide)

	pass # Torres u got dat

func _on_tutorial_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/kindatutorialthing.tscn")


func _on_texture_rect_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_on_new_pressed()


func _on_texture_rect_2_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_on_continue_pressed()
