
extends Node2D

#-99 is jump -98 is go backwards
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
var active_blocks: Array[StaticBody2D] = []

@export var speed: float = 100.0
@export var block_width: float = 61.0
@export var spawn_x: float = 2500.0
@export var despawn_x: float = -500.0

var distance_since_last_spawn: float = 0.0
const design_tier = 3
const tile_tier = "2"
const code_tier = 1
var tile = preload("res://Assets/Tiers Assets/dirt_" + tile_tier + ".png")
var toptile = preload("res://Assets/Tiers Assets/grass_" + tile_tier + ".png")

var speed_up = 0
var current_height = 1
var pit = 0
var y_val:float = 1030
var hilly = 0
var hill_timer = 0
var double_pit = true
var current_structure: Array = []
var structure_index = 0
var structure_base_height = 1
func _ready() -> void:
	randomize()

	block_template.visible = false
	if code_tier < 4:
		y_val = 966

	for i in range(45):
		_spawn_block(spawn_x - (i * block_width), y_val, 1)
	await get_tree().create_timer(1.0).timeout
	
		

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
		if randi_range(0, 100) == 0 and code_tier < 7:
			block.get_node("Sprite2D").texture = toptile
		if randi_range(0, 10) == 0 and code_tier < 6:
			block.get_node("Sprite2D").texture = toptile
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
		if height == -1:
			return -1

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
	var new_height

	if structure_index >= current_structure.size():
		structure_index = 2
		structure_base_height = height

		while true:
			current_structure = tier_3_structures.pick_random()
			if current_structure[0] + height <= 12 and height + current_structure[1] >= 0:
				break

	if structure_index >= current_structure.size():
		return height

	if current_structure[structure_index] == -99:
		structure_index += 1
		return -1

	elif current_structure[structure_index] == -98:
		structure_index += 1
		var steps = 1

		while structure_index < current_structure.size():
			var value = current_structure[structure_index]

			if value == -98:
				structure_index += 1
				break

			if value != -1:
				var normal_y = y_val - (64 * (structure_base_height - 1))
				_spawn_block(
					spawn_x - (61 * steps),
					normal_y - (64 * value),
					1
				)

			steps += 1
			structure_index += 1
		new_height = structure_base_height + current_structure[structure_index]
	else:
		new_height = structure_base_height + current_structure[structure_index]

	structure_index += 1
	return new_height
