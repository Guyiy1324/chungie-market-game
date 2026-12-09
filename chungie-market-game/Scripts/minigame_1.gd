
extends Node2D

var tier_3_structures = [
	# Flat ground
	[0, 0, 0, 0],
	
	# Flat ground2
	[0, 0,],
	
	# Flat ground3
	[0, 0, 0],
	
	#AI for now
	# Gradual hill
	[1, 2, 3, 3, 4, 4, 4, 5, 5, 5],

	# Small hill
	[1, 2, 3, 3, 2, 1],

	# Sharp hill
	[1, 2, 4, 5, 4, 2, 1],

	# Valley
	[4, 3, 2, 1, 2, 3, 4],

	# Stepped plateau
	[1, 2, 3, 4, 4, 4, 4, 3, 2],

	# Uneven terrain
	[2, 3, 1, 4, 2, 3, 5, 2],

	# Large flat section
	[2, 3, 4, 4, 4, 4, 4, 4, 3, 2],

	# Multiple peaks
	[1, 2, 3, 2, 1, 2, 3, 4, 3, 2]
]
@onready var block_template: StaticBody2D = $BlockTemplate
var active_blocks: Array[StaticBody2D] = []

@export var speed: float = 100.0
@export var block_width: float = 62.0
@export var spawn_x: float = 2500.0
@export var despawn_x: float = -500.0

var distance_since_last_spawn: float = 0.0
const design_tier = 3
const tile_tier = "3"
var tile = preload("res://Assets/minigame_1/tile_" + tile_tier + ".png")
var toptile = preload("res://Assets/minigame_1/toptile_" + tile_tier + ".png")

var speed_up = 0
var current_height = 1
var pit = 0
var y_val = 1030
var hilly = 0
var hill_timer = 0
var double_pit = true
var current_structure: Array = []
var structure_index = 0
var structure_base_height = 1
func _ready() -> void:
	randomize()

	block_template.visible = false

	for i in range(45):
		_spawn_block(spawn_x - (i * block_width), 1030, 1)


func _process(delta: float) -> void:

	for i in range(active_blocks.size() - 1, -1, -1):
		var block = active_blocks[i]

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
	if speed_up == 20:
		speed += 1
		speed_up = 0


func _spawn_block(x_pos: float, y_pos: float, num: int) -> void:
	for i in range(num):
		var block := block_template.duplicate() as StaticBody2D
		if i == num-1:
			block.get_node("Sprite2D").texture = toptile
		else:
			block.get_node("Sprite2D").texture = tile
		if block == null:
			return

		block.visible = true
		block.position = Vector2(x_pos, y_pos)

		add_child(block)
		active_blocks.append(block)
		y_pos -= 64

func get_height(height: int, tier: int) -> int:
	if tier == 1:
		if randi_range(0, 15) == 0:
			pit = randi_range(2, 3)
		height += randi_range(randi_range(-2, 0), randi_range(0, 2))
	elif tier == 2:
		if randi_range(0, 10) == 0:
			pit = randi_range(2, 4)
			if randi_range(0, 2) == 0:
				double_pit = true
		height = get_height_tier_2(height)
	elif tier == 3:
		height = get_height_tier_3(height)
		

	if height > 12:
		height = 12
	if height < 1:
		height = 1
	return height
	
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

	if structure_index >= current_structure.size():

		current_structure = tier_3_structures.pick_random()
		structure_index = 0

		structure_base_height = height

	var new_height = structure_base_height + current_structure[structure_index]

	structure_index += 1

	new_height = clampi(new_height, 1, 12)

	return new_height
