extends Node

var game_running: bool = false
var game_over: bool = false
var scroll: float = 0.0
var score: int = 0
const SCROLL_SPEED: float = 4.0
const PIPE_DELAY: float = 100.0
const GODOT_ICON_HEIGHT: float = 128.0
const PIPE_MARGIN: float = GODOT_ICON_HEIGHT * 3.0 + 50.0
var screen_size: Vector2
var ground_height: int
var pipes: Array[Node] = []
const design_tier = 1
const tile_tier = "1"
var background = preload("res://Assets/minigame_2/background_" + tile_tier + ".jpg")
var ground = preload("res://Assets/minigame_2/ground_" + tile_tier + ".png")
var pipe = preload("res://Assets/minigame_2/pipe_" + tile_tier + ".svg")
var bird = preload("res://Assets/minigame_2/bird_" + tile_tier + ".png")
@onready var character = $minigame_2_character
@onready var backgroun = $Background
@export var pipe_scene: PackedScene

func _ready() -> void:
	var bg = backgroun
	bg.texture = load("res://Assets/minigame_2/background_" + tile_tier + ".jpg")
	screen_size = get_window().size
	ground_height = $minigame_2_ground.get_node("Sprite2D").texture.get_height()
	new_game()

func new_game() -> void:
	game_running = false
	game_over = false
	scroll = 0.0
	score = 0
	$minigame_2_gameover.hide()
	character.reset()
	for pipe in pipes:
		if is_instance_valid(pipe):
			pipe.queue_free()
	pipes.clear()
	generate_pipes()

func _input(event: InputEvent) -> void:
	if game_over:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			handle_flap()
	elif event is InputEventKey:
		if event.pressed and not event.echo:
			if event.keycode == KEY_SPACE or event.keycode == KEY_UP:
				handle_flap()

func handle_flap() -> void:
	if not game_running:
		start_game()
	elif character.flying:
		character.flap()
		check_top()

func start_game() -> void:
	game_running = true
	game_over = false
	score = 0
	character.flying = true
	character.falling = false
	character.flap()
	$Timer.start()

func end_game() -> void:
	if game_over:
		return
	game_over = true
	game_running = false
	character.flying = false
	character.falling = true

func _process(delta: float) -> void:
	if not game_running:
		return
	scroll += SCROLL_SPEED
	if scroll >= screen_size.x:
		scroll = 0.0
	$minigame_2_ground.position.x = -scroll
	for pipe in pipes:
		if is_instance_valid(pipe):
			pipe.position.x -= SCROLL_SPEED

func _on_timer_timeout() -> void:
	generate_pipes()

func generate_pipes() -> void:
	var pipe = pipe_scene.instantiate()
	add_child(pipe)
	pipe.position.x = screen_size.x + PIPE_DELAY
	var minimum_y: float = PIPE_MARGIN / 2 + 50
	var maximum_y: float = screen_size.y - ground_height - PIPE_MARGIN
	pipe.position.y = randf_range(minimum_y, maximum_y)
	pipe.hit.connect(playerhit)
	pipe.scored.connect(scored)
	pipes.append(pipe)
	
func scored():
	score += 1
	$ScoreLabel.text = "SCORE: " + str(score)

func playerhit() -> void:
	$minigame_2_character.falling = true
	stop_game()

func check_top():
	if $minigame_2_character.position.y < 0:
		$minigame_2_character.falling = true
		stop_game()

func stop_game() -> void:
	if game_over:
		return
	$Timer.stop()
	character.flying = false
	game_running = false
	game_over = true
	$minigame_2_gameover.show()

func _on_minigame_2_ground_body_entered(body: Node2D) -> void:
	$minigame_2_character.falling = false
	stop_game()

func _on_minigame_2_gameover_restart() -> void:
	score = -1
	scored()
	new_game()
