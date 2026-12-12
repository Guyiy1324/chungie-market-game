extends Node2D

# -99 is jump
# -98 is go backwards

const PLATFORM_HIGHSCORE_FILE := "user://platform_highscore.save"

var tier_3_structures = [
	[0, 0, 0, 0, 0],
	[0, 0, 0, 0],
	[0, 0, 0],
	[5, 0, 0, 1, 2, 3, 3, 4, 4, 4, 5, 5, 5],
	[3, 0, 1, 2, 3, 3, 3, 2, 1],
	[5, 0, 1, 2, 4, 5, 4, 2, 1],
	[0, -4, 0, -1, -2, -3, -2, -1, 0],
	[4, 0, 1, 2, 3, 4, 4, 4, 4, 3, 2],
	[3, -2, 0, 1, -1, 2, 0, 1, 3, 0],
	[4, 0, 1, 2, 3, 2, 1, 2, 3, 4, 3, 2],
	[0, -4, 0, 0, -1, -1, -2, -3, -4],
	[0, -3, 0, 0, -1, -1, -2, -3],
	[0, -2, 0, 0, -1, -2],
	[0, -1, 0, 0, -1],
	[0, 0, -99, 0],
	[0, 0, -99, -99, 0],
	[0, 0, -99, -99, -99, 0],
	[0, 0, -99, -99, -99, -99, 0],
	[0, 0, -99, -99, -99, -99, -99, 0],
	[1, 0, -99, -99, -99, 1],
	[1, 0, -99, -99, -99, -99, 1],
	[2, 0, -99, -99, -99, -99, 2],
	[2, 0, -99, -99, -99, 2],
	[3, 0, -99, -99, -99, 3],
	[3, 0, -99, -99, -99, -99, 3],
	[1, 0, -99, -99, -99, 1],
	[0, -1, -99, -99, -99, -99, -1],
	[0, -2, -99, -99, -99, -99, -2],
	[0, -2, -99, -99, -99, -2],
	[0, -3, -99, -99, -99, -3],
	[0, -4, -99, -99, -99, -99, -4],
	[0, -5, -99, -99, -99, -99, -5],
	[0, -6, -99, -99, -99, -99, -6],
	[0, -6, -99, -99, -99, -99, -99, -6],
	[4, 0, 0, 0, 0, 0, 0, 0, 0, -98, -1, 3, -1, 4, -1, -1, -98, 4, 4, 4],
	[5, 0, 0, 0, 0, 0, 0, 0, 0, -98, -1, -1, -1, 3, -1, 5, -98, 5, 5, 5],
	[4, 0, 0, 0, 0, 0, 0, 0, 0, -98, 3, -1, -1, -1, 4, -98, 4, 4, 4],
	[5, 0, 0, 0, 0, 0, 0, 0, 0, -98, -1, 2, 2, -98, 5, 5, 5],
	[6, 0, 0, 0, 0, 0, 0, 0, 0, -98, -1, 3, 3, 3, -1, 6, -98, 6, 6, 6],
	[6, 0, 0, 0, 0, 0, 0, 0, 0, -98, -1, -1, -1, 4, -1, 2, 2, -98, 6, 6, 6],
	[7, 0, 0, 0, 0, 0, 0, 0, 0, -98, -1, 6, 6, -1, 3, 3, -98, 7, 7, 7],
	[7, 0, 0, 0, 0, 0, 0, 0, 0, -98, -1, 3, -1, 6, 6, -1, -1, -98, 7, 7, 7]
]

@onready var block_template: StaticBody2D = $BlockTemplate
@onready var background: TextureRect = $TextureRect
@onready var highscore_label: Label = $playerOptions/Label
@onready var score_label: Label = $playerOptions/ScoreLabel

var active_blocks: Array[StaticBody2D] = []

@export var speed: float = 100.0
@export var block_width: float = 61.0
@export var spawn_x: float = 2500.0
@export var despawn_x: float = -500.0

var design_tier = ThisSucks.currentGameStats[2]
var tile_tier: String = str(ThisSucks.currentGameStats[0])
var code_tier = ThisSucks.currentGameStats[1]

var tile: Texture2D
var toptile: Texture2D

var distance_since_last_spawn: float = 0.0
var speed_up: int = 0
var current_height: int = 1
var pit: int = 0
var y_val: float = 1030.0
var hilly: int = 0
var hill_timer: int = 0
var double_pit: bool = true
var current_structure: Array = []
var structure_index: int = 0
var structure_base_height: int = 1

var score: int = 0
var high_score: int = 0

var background_path_1 := "res://Assets/Tiers Assets/background_1.jpeg"
var background_path_2 := "res://Assets/Tiers Assets/background_2.jpeg"
var background_path_3 := "res://Assets/Tiers Assets/background_3.jpeg"
var background_path_4 := "res://Assets/Tiers Assets/background_4.jpeg"
var background_path_5 := "res://Assets/Tiers Assets/background_5.jpeg"
var background_path_6 := "res://Assets/Tiers Assets/background_6.jpeg"


func _ready() -> void:
	randomize()

	tile = load(
		"res://Assets/Tiers Assets/dirt_" + tile_tier + ".png"
	) as Texture2D

	toptile = load(
		"res://Assets/Tiers Assets/grass_" + tile_tier + ".png"
	) as Texture2D

	var background_path: String

	match tile_tier:
		"1":
			background_path = background_path_1
		"2":
			background_path = background_path_2
		"3":
			background_path = background_path_3
		"4":
			background_path = background_path_4
		"5":
			background_path = background_path_5
		"6":
			background_path = background_path_6
		_:
			background_path = background_path_1

	var background_texture := load(background_path) as Texture2D

	if background_texture == null:
		push_error("Could not load background: " + background_path)
	else:
		background.texture = background_texture
		background.position = Vector2.ZERO
		background.size = get_viewport_rect().size
		background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		background.z_index = -10
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	block_template.visible = false

	if code_tier < 4:
		y_val = 966.0

	load_high_score()
	update_score_labels()

	for i in range(45):
		_spawn_block(spawn_x - (i * block_width), y_val, 1)


func _process(delta: float) -> void:
	for i in range(active_blocks.size() - 1, -1, -1):
		var block := active_blocks[i]

		if not is_instance_valid(block):
			active_blocks.remove_at(i)
			continue

		block.position.x -= speed * delta

		if block.position.x < despawn_x:
			block.queue_free()
			active_blocks.remove_at(i)

	distance_since_last_spawn += speed * delta

	while distance_since_last_spawn >= block_width:
		distance_since_last_spawn -= block_width

		if pit != 0:
			pit -= 1

			if pit == 0 and double_pit:
				_spawn_block(spawn_x, y_val, current_height)
				current_height = get_height(current_height, design_tier)
				pit = randi_range(2, 4)

				if randi_range(0, 5) > 0:
					double_pit = false
		else:
			_spawn_block(spawn_x, y_val, current_height)
			current_height = get_height(current_height, design_tier)

	speed_up += 1

	if speed_up >= 20:
		speed += 1.0
		speed_up = 0

	update_score_labels()


func _spawn_block(x_pos: float, y_pos: float, num: int) -> void:
	for i in range(num):
		var block := block_template.duplicate() as StaticBody2D

		if block == null:
			return

		if i == num - 1:
			block.get_node("Sprite2D").texture = toptile
		else:
			block.get_node("Sprite2D").texture = tile

		if randi_range(0, 100) == 0 and code_tier < 7:
			block.get_node("Sprite2D").texture = toptile

		if randi_range(0, 10) == 0 and code_tier < 6:
			block.get_node("Sprite2D").texture = toptile

		block.visible = true
		block.position = Vector2(x_pos, y_pos)

		add_child(block)
		active_blocks.append(block)

		y_pos -= 64.0


func get_height(height: int, tier: int) -> int:
	if tier == 1:
		if randi_range(0, 15) == 0:
			pit = randi_range(2, 3)

		height += randi_range(
			randi_range(-2, 0),
			randi_range(0, 2)
		)

	elif tier == 2:
		if randi_range(0, 10) == 0:
			pit = randi_range(2, 4)

			if randi_range(0, 2) == 0:
				double_pit = true

		height = get_height_tier_2(height)

	elif tier == 3:
		height = get_height_tier_3(height)

		if height == -1:
			return -1

	return clampi(height, 1, 12)


func get_height_tier_2(height: int) -> int:
	if hill_timer == 0:
		hilly = randi_range(-1, 1)
		hill_timer = randi_range(3, 10)

	if height < 8:
		height += randi_range(-1 + hilly, 2 + hilly)
	else:
		height += randi_range(-2 + hilly, 1 + hilly)

	hill_timer -= 1

	return height


func get_height_tier_3(height: int) -> int:
	var new_height: int

	if structure_index >= current_structure.size():
		structure_index = 2
		structure_base_height = height

		while true:
			current_structure = tier_3_structures.pick_random()

			if (
				current_structure[0] + height <= 12
				and height + current_structure[1] >= 0
			):
				break

	if structure_index >= current_structure.size():
		return height

	if current_structure[structure_index] == -99:
		structure_index += 1
		return -1

	elif current_structure[structure_index] == -98:
		structure_index += 1

		var steps := 1

		while structure_index < current_structure.size():
			var value = current_structure[structure_index]

			if value == -98:
				structure_index += 1
				break

			if value != -1:
				var normal_y := y_val - (
					64.0 * (structure_base_height - 1)
				)

				_spawn_block(
					spawn_x - (61.0 * steps),
					normal_y - (64.0 * value),
					1
				)

			steps += 1
			structure_index += 1

		if structure_index >= current_structure.size():
			return structure_base_height

		new_height = (
			structure_base_height
			+ current_structure[structure_index]
		)

	else:
		new_height = (
			structure_base_height
			+ current_structure[structure_index]
		)

	structure_index += 1

	return new_height


func load_high_score() -> void:
	var file := FileAccess.open(
		PLATFORM_HIGHSCORE_FILE,
		FileAccess.READ
	)

	if file == null:
		high_score = 0
		return

	high_score = int(file.get_var())
	file.close()


func save_high_score() -> void:
	var file := FileAccess.open(
		PLATFORM_HIGHSCORE_FILE,
		FileAccess.WRITE
	)

	if file == null:
		push_error("Could not save platform high score.")
		return

	file.store_var(high_score)
	file.close()


func update_high_score() -> void:
	if score <= high_score:
		return

	high_score = score
	save_high_score()


func update_score_labels() -> void:
	if is_instance_valid(score_label):
		score_label.text = "Score: " + str(score)

	if is_instance_valid(highscore_label):
		highscore_label.text = "High Score: " + str(high_score)


func _on_score_timer_timeout() -> void:
	score += 1
	update_high_score()
	update_score_labels()


func _on_button_pressed() -> void:
	update_high_score()
	save_high_score()
	ThisSucks.backToTheBasement(high_score)


func takeHighScore() -> void:
	update_high_score()
	save_high_score()
	score = 0
	update_score_labels()
