extends Control

@export var outro_distance: float = 1080.0
@export var outro_time: float = 0.35
@onready var loading_text: Label = $loading
@onready var done_text: Label = $done
@onready var press_to_continue: Label = $PressToContinue
@onready var presented_text: Label = $Presented
@onready var game_studio: Control = $logo
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var logo_move : Area2D = $"Move the logo here"


var loading_finished: bool = false
var outro_started: bool = false
var normal_logo_scale: Vector2
var logo_final_position: Vector2

func _ready() -> void:
	normal_logo_scale = game_studio.scale
	logo_final_position = logo_move.position
	visible = true
	var correct_scale: float = min(normal_logo_scale.x, normal_logo_scale.y)
	normal_logo_scale = Vector2(correct_scale, correct_scale)
	game_studio.scale = Vector2.ZERO
	game_studio.pivot_offset = game_studio.size / 2.0
	loading_text.visible = false
	done_text.visible = false
	press_to_continue.visible = false
	progress_bar.visible = false
	press_to_continue.modulate.a = 0.0
	progress_bar.value = 0.0
	await start_opening()

func start_opening() -> void:
	presented_text.visible = true
	var logo_tween: Tween = create_tween()
	
	logo_tween.tween_property(game_studio, "scale", normal_logo_scale, 0.55).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(1.5).timeout
	
	var fade_tween: Tween = create_tween()
	
	fade_tween.set_parallel(true)
	fade_tween.tween_property($Presented,"modulate:a", 0, 0.5)
	fade_tween.tween_property($logo/PanelContainer/GameStudio/Label, "modulate:a", 0, 0.5)
	
	pivot_offset = size / 2.0
	var logo_move_tween: Tween = create_tween()

	logo_move_tween.set_parallel(true)
	logo_move_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	logo_move_tween.tween_property(game_studio, "position", Vector2(logo_final_position), 1.0)
	logo_move_tween.tween_property(game_studio, "scale", Vector2(0.35, 0.35), 1.0)
	logo_move_tween.tween_property(game_studio, "modulate:a", 0.5, 1.0)
	await logo_move_tween.finished

	loading_text.visible = true
	progress_bar.visible = true
	await load_progress()
	loading_finished = true
	loading_text.visible = false
	done_text.visible = true
	await get_tree().create_timer(0.5).timeout
	done_text.visible = false
	progress_bar.visible = false
	press_to_continue.visible = true
	fade_in_continue_label()
	pulse_continue_label()

func load_progress() -> void:
	for percentage in range(101):
		progress_bar.value = percentage
		var wait_time: float
		if randf() < 0.08:
			wait_time = randf_range(0.3, 0.1)
		elif randf() < 0.18:
			wait_time = randf_range(0.001, 0.008)
		else:
			wait_time = randf_range(0.008, 0.035)
		await get_tree().create_timer(wait_time).timeout

func fade_in_continue_label() -> void:
	var fade_tween: Tween = create_tween()
	fade_tween.tween_property(press_to_continue, "modulate:a", 1.0, 0.5)

func pulse_continue_label() -> void:
	var pulse_tween: Tween = create_tween()
	pulse_tween.set_loops()
	pulse_tween.tween_property(
		press_to_continue,
		"modulate:a",
		0.3,
		0.5
	)
	pulse_tween.tween_property(
		press_to_continue,
		"modulate:a",
		1.0,
		0.5
	)
func clicked() -> void:
	print("Clicked!")
	if not loading_finished:
		return
	if outro_started:
		return
	outro_started = true
	await play_outro()

func _unhandled_input(event: InputEvent) -> void:
	if not loading_finished:
		return
	if outro_started:
		return
	if event is InputEventKey or event.is_action_pressed("ui_click"):
		if event.pressed and not event.echo:
			outro_started = true
			await play_outro()

func play_outro() -> void:
	var outro_tween: Tween = create_tween()
	outro_tween.set_parallel(true)
	for child in get_children():
		if child is Control:
			var new_position: Vector2 = child.position
			new_position.y -= outro_distance
			outro_tween.tween_property(child, "position", new_position, outro_time)
			outro_tween.set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT_IN)
	await outro_tween.finished
	visible = false
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")


func _on_timer_timeout() -> void:
	pass


func _on_button_pressed() -> void:
	if not loading_finished:
		return
	if outro_started:
		return
	outro_started = true
	await play_outro()
