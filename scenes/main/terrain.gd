extends Node2D

const geoData = preload("res://scripts/data/baerschwil_to_laufen.gd")

func _ready() -> void:
	$Polygon2D.polygon = createMap()
	$StaticBody2D/CollisionPolygon2D.polygon = $Polygon2D.polygon

func createMap() -> PackedVector2Array:
	var data: Array = geoData.new().getReliefFromBaerschwilToLaufen()
	var size = data.size()
	
	var width = 1500
	var height = 800
	
	var heightDelta = 400
	var offset = (height - heightDelta) / 2
	
	var smallest = 1000
	var biggest = 0
	
	for i in range(size):
		var h = data[i]
		if h < smallest:
			smallest = h
		if h > biggest:
			biggest = h
	
	var delta = biggest - smallest
	
	var poly: Array = Array()
	poly.append(Vector2(width, height))
	poly.append(Vector2(0, height))
	
	for i in range(size):
		var standardized = data[i] * heightDelta / delta
		var x = width * i / (size-1)
		var y = height + offset - standardized
		poly.append(Vector2(x,y))
	
	return PackedVector2Array(poly)
