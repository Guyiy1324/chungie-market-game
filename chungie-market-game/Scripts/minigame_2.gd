extends Node

const BASE_SCROLL_SPEED: float = 240.0
const SPEEDUP_DURATION: float = 60.0
const MAX_SPEED_MULTIPLIER: float = 3.0
const PIPE_DELAY: float = 100.0
const GODOT_ICON_HEIGHT: float = 128.0
const PIPE_MARGIN: float = GODOT_ICON_HEIGHT * 3.0 + 50.0
var game_running: bool = false
var game_over: bool = false
var scroll: float = 0.0
var score: int = 0
var highscore: int = 0
var gameplay_time: float = 0.0
var screen_size: Vector2
var ground_height: int
var pipes: Array[Node] = []
var background_texture: Texture2D
var ground_texture: Texture2D
var pipe_texture: Texture2D
var bird_texture: Texture2D
var bug_level: int = 7
var bug_timer: float = 0.0
var ground_bug_offset: float = 0.0
var bird_bug_rotation: float = 0.0
var game_session_id: int = 0
@export_enum("1", "2", "3", "4", "5", "6")
var design_tier: String = str(Global.currentGameStats[0])
@export_enum("1", "2", "3", "4", "5", "6", "7")
var bug_tier: String = str(Global.currentGameStats[1])
@export_enum("1", "2", "3")
var gameDesign_tier: String = str(Global.currentGameStats[2])

@export var pipe_scene: PackedScene
@onready var character = $minigame_2_character
@onready var background = $Background
@onready var highscore_label: Label = $HighscoreLabel
@onready var score_label: Label = $ScoreLabel
@onready var timer: Timer = $Timer
@onready var gameover_screen = $minigame_2_gameover
@onready var ground = $minigame_2_ground


func _ready() -> void:
	randomize()
	setup_tier_bugs()
	load_tier_textures()
	background.texture = background_texture
	var ground_sprite := ground.get_node("Sprite2D") as Sprite2D
	var ground_sprite_2 := ground.get_node("Sprite2D2") as Sprite2D
	if ground_sprite != null:
		ground_sprite.texture = ground_texture
		ground_height = ground_sprite.texture.get_height()
	if ground_sprite_2 != null:
		ground_sprite_2.texture = ground_texture
	var bird_sprite := character.get_node_or_null("Sprite2D") as Sprite2D
	if bird_sprite != null:
		bird_sprite.texture = bird_texture
	screen_size = get_viewport().get_visible_rect().size
	load_highscore()
	new_game()

func load_tier_textures() -> void:
	background_texture = load("res://Assets/Tiers Assets/background_" + design_tier + ".jpeg")
	ground_texture = load("res://Assets/Tiers Assets/ground_" + design_tier + ".png")
	pipe_texture = load("res://Assets/Tiers Assets/pipe_" + design_tier + ".png")
	bird_texture = load("res://Assets/Tiers Assets/bird_" + design_tier + ".png")
	if background_texture == null:
		push_error("Could not load background texture for design tier " + design_tier)
	if ground_texture == null:
		push_error("Could not load ground texture for design tier " + design_tier)
	if pipe_texture == null:
		push_error("Could not load pipe texture for design tier " + design_tier)
	if bird_texture == null:
		push_error("Could not load bird texture for design tier " + design_tier)

func setup_tier_bugs() -> void:
	bug_level = clampi(int(bug_tier), 1, 7)
	bug_timer = 0.0

func new_game() -> void:
	game_session_id += 1
	timer.stop()
	game_running = false
	game_over = false
	scroll = 0.0
	score = 0
	gameplay_time = 0.0
	bug_timer = 0.0
	ground_bug_offset = 0.0
	bird_bug_rotation = 0.0
	clear_pipes()
	update_score_label()
	gameover_screen.hide()
	character.reset()

func clear_pipes() -> void:
	for pipe in pipes:
		if not is_instance_valid(pipe):
			continue
		pipe.set_process(false)
		pipe.set_physics_process(false)
		pipe.queue_free()
	pipes.clear()

func start_game() -> void:
	if game_over:
		return
	game_running = true
	game_over = false
	character.flying = true
	character.falling = false
	character.flap()
	update_score_label()
	generate_pipes()
	timer.start()

func handle_flap() -> void:
	if game_over:
		return
	if not game_running:
		start_game()
		return
	if not character.flying:
		return
	if bug_level == 1 and randf() < 0.18:
		return
	if bug_level == 2 and randf() < 0.12:
		character.velocity.y *= 0.65
	else:
		character.flap()
	check_top()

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

func get_current_speed() -> float:
	var progress := clampf(
		gameplay_time / SPEEDUP_DURATION,
		0.0,
		1.0
	)
	var speed_multiplier := lerpf(
		1.0,
		MAX_SPEED_MULTIPLIER,
		progress
	)
	return BASE_SCROLL_SPEED * speed_multiplier

func _process(delta: float) -> void:
	if not game_running:
		return
	gameplay_time += delta
	process_tier_bugs(delta)
	var current_speed := get_current_speed()
	scroll += current_speed * delta
	if scroll >= screen_size.x:
		scroll = fmod(scroll, screen_size.x)
	ground.position.x = -scroll + ground_bug_offset
	update_pipe_timer(current_speed)
	for i in range(pipes.size() - 1, -1, -1):
		var pipe := pipes[i]
		if not is_instance_valid(pipe):
			pipes.remove_at(i)
			continue
		var pipe_speed := current_speed
		if bug_level == 1:
			pipe_speed += 90.0
		elif bug_level == 2:
			pipe_speed += 45.0
		pipe.position.x -= pipe_speed * delta
		if pipe.position.x < -PIPE_DELAY:
			pipe.set_process(false)
			pipe.set_physics_process(false)
			pipe.queue_free()
			pipes.remove_at(i)

func process_tier_bugs(delta: float) -> void:
	if not game_running:
		return
	bug_timer += delta
	match bug_level:
		1:
			if fmod(bug_timer, 4.0) < 1.0:
				for pipe in pipes:
					if is_instance_valid(pipe):
						pipe.position.x -= 3.0
		2:
			if randf() < 0.01:
				for pipe in pipes:
					if is_instance_valid(pipe):
						pipe.position.x -= 35.0
			if randf() < 0.02:
				character.velocity.y *= 0.55
		3:
			if randf() < 0.035:
				scroll -= BASE_SCROLL_SPEED * 2.0 * delta
			if randf() < 0.02:
				for pipe in pipes:
					if is_instance_valid(pipe):
						pipe.position.x -= 1.5
		4:
			if randf() < 0.025:
				character.position.y += randf_range(-3.0, 3.0)
		5:
			if randf() < 0.02:
				for pipe in pipes:
					if is_instance_valid(pipe):
						pipe.position.y += randf_range(-5.0, 5.0)
			if randf() < 0.02:
				ground_bug_offset -= 2.0
		6:
			if randf() < 0.015:
				ground_bug_offset += randf_range(-1.0, 1.0)
			if randf() < 0.01:
				bird_bug_rotation = randf_range(-0.05, 0.05)
				character.rotation = bird_bug_rotation
		7:
			pass

func update_pipe_timer(current_speed: float) -> void:
	var base_wait_time := 3.0
	var speed_ratio := current_speed / BASE_SCROLL_SPEED
	timer.wait_time = base_wait_time / speed_ratio

func _on_timer_timeout() -> void:
	if game_running and not game_over:
		generate_pipes()

func generate_pipes() -> void:
	if pipe_scene == null:
		push_error("pipe_scene has not been assigned.")
		return
	var pipe := pipe_scene.instantiate()
	add_child(pipe)
	pipe.position.x = screen_size.x + PIPE_DELAY
	var minimum_y := PIPE_MARGIN / 2.0 + 50.0
	var maximum_y := screen_size.y - ground_height - PIPE_MARGIN
	if maximum_y < minimum_y:
		maximum_y = minimum_y
	pipe.position.y = randf_range(minimum_y, maximum_y)
	apply_pipe_texture(pipe)
	pipe.set_meta("game_session_id", game_session_id)
	pipe.hit.connect(
		func() -> void:
			if not is_instance_valid(pipe):
				return
			if pipe.get_meta("game_session_id", -1) != game_session_id:
				return
			playerhit()
)

	pipe.scored.connect(
		func() -> void:
			if not is_instance_valid(pipe):
				return

			if pipe.get_meta("game_session_id", -1) != game_session_id:
				return

			scored()
	)
	pipes.append(pipe)

func apply_pipe_texture(pipe_instance: Node) -> void:
	if pipe_texture == null:
		return
	var sprites := pipe_instance.find_children(
		"*",
		"Sprite2D",
		true,
		false
	)
	for sprite in sprites:
		sprite.texture = pipe_texture

func scored() -> void:
	if not game_running or game_over:
		return
	score += 1
	update_score_label()
	update_highscore()

func update_score_label() -> void:
	score_label.text = "SCORE: " + str(score)

func update_highscore() -> void:
	if score <= highscore:
		return
	highscore = score
	save_highscore()
	update_highscore_label()

func update_highscore_label() -> void:
	highscore_label.text = "HIGHSCORE: " + str(highscore)

func load_highscore() -> void:
	pass
	#var file := FileAccess.open(
	#	"user://highscore.save",
	#	FileAccess.READ
	#)
	#if file == null:
	#	highscore = 0
	#else:
	#	highscore = int(file.get_var())
	#	file.close()
	#update_highscore_label()

func save_highscore() -> void:
	pass
	#var file := FileAccess.open(
	#	"user://highscore.save",
	#	FileAccess.WRITE
	#)
	#if file == null:
	#	push_error("Could not save highscore.")
	#	return
	#file.store_var(highscore)
	#file.close()
	
func playerhit() -> void:
	if not game_running or game_over:
		return
	character.falling = true
	stop_game()

func check_top() -> void:
	if character.position.y < 0.0:
		character.falling = true
		stop_game()

func stop_game() -> void:
	if game_over:
		return
	timer.stop()
	character.flying = false
	character.falling = true
	game_running = false
	game_over = true
	update_score_label()
	update_highscore()
	gameover_screen.show()

func _on_minigame_2_ground_body_entered(_body: Node2D) -> void:
	if game_over:
		return
	character.falling = false
	stop_game()

func _on_minigame_2_gameover_restart() -> void:
	new_game()
