extends CollisionShape2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

func sync_collision() -> void:
	if sprite.texture and collision.shape is RectangleShape2D:
		var tex_size: Vector2 = sprite.texture.get_size()
		collision.shape.size = tex_size * sprite.scale
