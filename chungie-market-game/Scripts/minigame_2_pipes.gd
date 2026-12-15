extends Area2D

signal hit
signal scored

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		hit.emit()


func _on_area_2d_body_entered(_body: Node2D) -> void:
	scored.emit()
