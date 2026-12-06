
extends Node2D

@onready var block_template: StaticBody2D = $BlockTemplate

var active_blocks: Array[StaticBody2D] = []

@export var scroll_speed: float = 200.0
@export var block_width: float = 400.0
@export var spawn_x: float = 1200.0
@export var despawn_x: float = -500.0

var distance_since_last_spawn: float = 0.0


func _ready() -> void:
	randomize()

	# Hide the original template
	block_template.visible = false

	# Spawn starting blocks
	for i in range(4):
		_spawn_block(spawn_x + (i * block_width))


func _process(delta: float) -> void:

	# Move blocks from right to left
	for i in range(active_blocks.size() - 1, -1, -1):
		var block = active_blocks[i]

		if not is_instance_valid(block):
			active_blocks.remove_at(i)
			continue

		block.position.x -= scroll_speed * delta

		# Remove blocks outside the screen
		if block.position.x < despawn_x:
			block.queue_free()
			active_blocks.remove_at(i)

	# Track movement distance
	distance_since_last_spawn += scroll_speed * delta

	# Spawn new blocks regularly
	while distance_since_last_spawn >= block_width:
		distance_since_last_spawn -= block_width
		_spawn_block(spawn_x)


func _spawn_block(x_pos: float) -> void:

	var block := block_template.duplicate() as StaticBody2D

	if block == null:
		return

	block.visible = true
	block.position = Vector2(x_pos, randf_range(300.0, 500.0))

	add_child(block)
	active_blocks.append(block)
