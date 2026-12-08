extends Node

var game_running: bool = false
var game_over: bool = false
var scroll: float = 0.0
var score: int = 0
const SCROLL_SPEED: float = 4.0
const PIPE_DELAY: int = 100
const PIPE_RANGE: int = 200
var screen_size: Vector2
var ground_height: int
var pipes: Array[Node] = []
@onready var character = $minigame_2_character
@export var pipe_scene : PackedScene

func _ready() -> void:
	screen_size = get_window().size
	ground_height = $minigame_2_ground.get_node("Sprite2D").texture.get_height()
	new_game()

func new_game() -> void:
	game_running = false
	game_over = false
	scroll = 0.0
	score = 0
	character.reset()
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

func start_game() -> void:
	game_running = true
	game_over = false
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
	if game_running:
			scroll += SCROLL_SPEED
			if scroll >= screen_size.x:
				scroll = 0
			$minigame_2_ground.position.x = -scroll
			for pipe in pipes:
				pipe.position.x -= SCROLL_SPEED

func _on_timer_timeout() -> void:
	generate_pipes()

func generate_pipes():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + PIPE_DELAY
	pipe.position.y = (screen_size.y - ground_height) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	pipe.hit.connect(playerhit)
	add_child(pipe)
	pipes.append(pipe)
	
func playerhit():
	pass
