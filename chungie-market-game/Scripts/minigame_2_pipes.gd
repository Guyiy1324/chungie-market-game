extends Area2D

signal hit

func _on_area_entered(area):
	hit.emit()
