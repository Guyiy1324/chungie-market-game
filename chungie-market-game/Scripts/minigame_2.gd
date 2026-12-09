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
var background_texture: Texture2D
var ground_texture: Texture2D
var pipe_texture: Texture2D
var bird_texture: Texture2D
@export_enum("1", "2", "3") var tile_tier: String = "3" #torres u can switch the tier with this
@export var pipe_scene: PackedScene
@onready var character = $minigame_2_character
@onready var backgroun = $Background


func _ready() -> void:
	randomize()
	load_tier_textures()
	backgroun.texture = background_texture
	var ground_sprite = $minigame_2_ground.get_node("Sprite2D") as Sprite2D
	ground_sprite.texture = ground_texture
	ground_height = ground_sprite.texture.get_height()
	var bird_sprite = character.get_node_or_null("Sprite2D") as Sprite2D
	if bird_sprite != null:
		bird_sprite.texture = bird_texture
	screen_size = get_window().size
	new_game()

func load_tier_textures() -> void:
	background_texture = load("res://Assets/minigame_2/background_" + tile_tier + ".jpg")
	ground_texture = load("res://Assets/minigame_2/ground_" + tile_tier + ".png")
	pipe_texture = load("res://Assets/minigame_2/pipe_" + tile_tier + ".svg")
	bird_texture = load("res://Assets/minigame_2/bird_" + tile_tier + ".png")
	#error helpers
	if background_texture == null:
		push_error("Could not load background texture for tier " + tile_tier)
	if ground_texture == null:
		push_error("Could not load ground texture for tier " + tile_tier)
	if pipe_texture == null:
		push_error("Could not load pipe texture for tier " + tile_tier)
	if bird_texture == null:
		push_error("Could not load bird texture for tier " + tile_tier)

func new_game() -> void:
	$Timer.stop()
	game_running = false
	game_over = false
	scroll = 0.0
	score = 0
	$ScoreLabel.text = "SCORE: 0"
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
	$ScoreLabel.text = "SCORE: 0"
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
	for i in range(pipes.size() - 1, -1, -1):
		var pipe = pipes[i]
		if not is_instance_valid(pipe):
			pipes.remove_at(i)
			continue
		pipe.position.x -= SCROLL_SPEED
		if pipe.position.x < -PIPE_DELAY:
			pipe.queue_free()
			pipes.remove_at(i)

func _on_timer_timeout() -> void:
	if game_running:
		generate_pipes()

func generate_pipes() -> void:
	if pipe_scene == null:
		push_error("pipe_scene has not been assigned.")
		return
	var pipe = pipe_scene.instantiate()
	add_child(pipe)
	pipe.position.x = screen_size.x + PIPE_DELAY
	var minimum_y: float = PIPE_MARGIN / 2 + 50
	var maximum_y: float = screen_size.y - ground_height - PIPE_MARGIN
	if maximum_y < minimum_y:
		maximum_y = minimum_y
	pipe.position.y = randf_range(minimum_y, maximum_y)
	apply_pipe_texture(pipe)
	pipe.hit.connect(playerhit)
	pipe.scored.connect(scored)
	pipes.append(pipe)

func apply_pipe_texture(pipe_instance: Node) -> void:
	if pipe_texture == null:
		return
	var sprites = pipe_instance.find_children("*", "Sprite2D", true, false)
	for sprite in sprites:
		sprite.texture = pipe_texture

func scored() -> void:
	score += 1
	$ScoreLabel.text = "SCORE: " + str(score)

func playerhit() -> void:
	$minigame_2_character.falling = true
	stop_game()

func check_top() -> void:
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
	new_game()
