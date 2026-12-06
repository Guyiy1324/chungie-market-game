
extends Node2D

@onready var block_template: StaticBody2D = $BlockTemplate
var active_blocks: Array[StaticBody2D] = []

@export var scroll_speed: float = 100.0
@export var block_width: float = 62.0
@export var spawn_x: float = 2050.0
@export var despawn_x: float = -500.0

var distance_since_last_spawn: float = 0.0
const tile_tier = "3"
var tile = preload("res://Assets/minigame_1/tile_" + tile_tier + ".png")
var toptile = preload("res://Assets/minigame_1/toptile_" + tile_tier + ".png")

func _ready() -> void:
	randomize()

	block_template.visible = false

	for i in range(35):
		_spawn_block(spawn_x - (i * block_width), 1030, 1)

func _process(delta: float) -> void:

	for i in range(active_blocks.size() - 1, -1, -1):
		var block = active_blocks[i]

		if not is_instance_valid(block):
			active_blocks.remove_at(i)
			continue

		block.position.x -= scroll_speed * delta

		if block.position.x < despawn_x:
			block.queue_free()
			active_blocks.remove_at(i)

	distance_since_last_spawn += scroll_speed * delta

	while distance_since_last_spawn >= block_width:
		distance_since_last_spawn -= block_width
		var random_num = randi_range(1, 4)
		if random_num == 1:
			_spawn_block(spawn_x, 1030, 1)
		elif random_num == 2:
			_spawn_block(spawn_x, 1030, 2)
		elif random_num == 3:
			_spawn_block(spawn_x, 1030, 3)
		elif random_num == 4:
			_spawn_block(spawn_x, 1030, 4)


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
