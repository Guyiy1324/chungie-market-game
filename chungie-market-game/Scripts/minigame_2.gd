extends Node

var game_running: bool = false
var game_over: bool = false
var scroll: float = 0.0
var score: int = 0
const BASE_SCROLL_SPEED: float = 240.0
const SPEEDUP_DURATION: float = 60.0
const MAX_SPEED_MULTIPLIER: float = 3.0
var gameplay_time: float = 0.0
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
var bug_level = ThisSucks.currentGameStats[1]
var bug_timer: float = 0.0
var ground_bug_offset: float = 0.0
var bird_bug_rotation: float = 0.0
@export_enum("1", "2", "3", "4", "5", "6")
var design_tier = str(ThisSucks.currentGameStats[0]) #torres u can switch the design tier with this
@export_enum("1", "2", "3", "4", "5", "6", "7")
var bug_tier = str(ThisSucks.currentGameStats[1]) #torres u can switch the bug tier with this
@export var pipe_scene: PackedScene
@onready var character = $minigame_2_character
@onready var backgroun = $Background

func setup_tier_bugs() -> void:
	bug_level = clampi(int(bug_tier), 1, 7)
	bug_timer = 0.0

func process_tier_bugs(delta: float) -> void:
	if not game_running:
		return
	bug_timer += delta
	match bug_level:
		1:
			# movement speed goes zoom sometimes
			if fmod(bug_timer, 4.0) < 1.0:
				for pipe in pipes:
					if is_instance_valid(pipe):
						pipe.position.x -= 3.0
			# button presses don't matter sometimes (they are further in le code)
		2:
			# pipes go wierd soemtimes
			if randf() < 0.01:
				for pipe in pipes:
					if is_instance_valid(pipe):
						pipe.position.x -= 35.0
			# birdie go flap less sometimes
			if randf() < 0.02:
				character.velocity.y *= 0.55
		3:
			# shaky scrolling
			if randf() < 0.035:
				scroll -= BASE_SCROLL_SPEED * 2.0 * delta
			# too fast pipes
			if randf() < 0.02:
				for pipe in pipes:
					if is_instance_valid(pipe):
						pipe.position.x -= 1.5
		4:
			# bird has parkinsons disease
			if randf() < 0.025:
				character.position.y += randf_range(-3.0, 3.0)
			# the scores are a lie
			if randf() < 0.01:
				$ScoreLabel.text = "SCORE: " + str(max(score - 1, 0))
		5:
			# pipes are a little smol but only a little
			if randf() < 0.02:
				for pipe in pipes:
					if is_instance_valid(pipe):
						pipe.position.y += randf_range(-5.0, 5.0)
			# ground be slight wierd sometime
			if randf() < 0.02:
				ground_bug_offset -= 2.0
		6:
			# little move and visual
			if randf() < 0.015:
				ground_bug_offset += randf_range(-1.0, 1.0)
			# a little rotate
			if randf() < 0.01:
				bird_bug_rotation = randf_range(-0.05, 0.05)
		7:
			# score refreshes (not much)
			if randf() < 0.01:
				$ScoreLabel.text = "SCORE: " + str(score)

func _ready() -> void:
	randomize()
	setup_tier_bugs()
	load_tier_textures()
	backgroun.texture = background_texture
	var ground_sprite = $minigame_2_ground.get_node("Sprite2D") as Sprite2D
	var ground_sprite2 = $minigame_2_ground.get_node("Sprite2D2") as Sprite2D
	ground_sprite.texture = ground_texture
	ground_sprite2.texture = ground_texture
	ground_height = ground_sprite.texture.get_height()
	var bird_sprite = character.get_node_or_null("Sprite2D") as Sprite2D
	if bird_sprite != null:
		bird_sprite.texture = bird_texture
	screen_size = get_window().size
	new_game()

func load_tier_textures() -> void:
	background_texture = load("res://Assets/Tiers Assets/background_" + design_tier + ".jpeg")
	ground_texture = load("res://Assets/Tiers Assets/ground_" + design_tier + ".png")
	pipe_texture = load("res://Assets/Tiers Assets/pipe_" + design_tier + ".png")
	bird_texture = load("res://Assets/Tiers Assets/bird_" + design_tier + ".png")
	#error testers because there WILL be bugs in the future
	if background_texture == null:
		push_error("Could not load background texture for design tier " + design_tier)
	if ground_texture == null:
		push_error("Could not load ground texture for design tier " + design_tier)
	if pipe_texture == null:
		push_error("Could not load pipe texture for design tier " + design_tier)
	if bird_texture == null:
		push_error("Could not load bird texture for design tier " + design_tier)

func new_game() -> void:
	$Timer.stop()
	game_running = false
	game_over = false
	scroll = 0.0
	score = 0
	gameplay_time = 0.0
	bug_timer = 0.0
	$ScoreLabel.text = "SCORE: 0"
	$minigame_2_gameover.hide()
	character.reset()
	for pipe in pipes:
		if is_instance_valid(pipe):
			pipe.queue_free()
	pipes.clear()
	generate_pipes()
	
func get_current_speed() -> float:
	var progress: float = clampf(gameplay_time / SPEEDUP_DURATION, 0.0, 1.0)
	var speed_multiplier: float = lerpf(1.0, MAX_SPEED_MULTIPLIER, progress)
	return BASE_SCROLL_SPEED * speed_multiplier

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
		if bug_level == 1 and randf() < 0.18:
			return
		if bug_level == 2 and randf() < 0.12:
			character.velocity.y *= 0.65
		else:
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
	
func update_pipe_timer(current_speed: float) -> void:
	var base_wait_time: float = 2.0
	var speed_ratio: float = current_speed / BASE_SCROLL_SPEED
	$Timer.wait_time = base_wait_time / speed_ratio

func _process(delta: float) -> void:
	if not game_running:
		return
	gameplay_time += delta
	process_tier_bugs(delta)
	var current_speed: float = get_current_speed()
	scroll += current_speed * delta
	if scroll >= screen_size.x:
		scroll = 0.0
	$minigame_2_ground.position.x = -scroll
	update_pipe_timer(current_speed)
	for i in range(pipes.size() - 1, -1, -1):
		var pipe = pipes[i]
		if not is_instance_valid(pipe):
			pipes.remove_at(i)
			continue
		var pipe_speed: float = current_speed
		if bug_level == 1:
			pipe_speed += 90.0
		elif bug_level == 2:
			pipe_speed += 45.0
		pipe.position.x -= pipe_speed * delta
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
