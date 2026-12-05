extends Node2D


func _ready() -> void:
	$Area2D/CollisionPolygon2D.polygon = $Polygon2D.polygon
