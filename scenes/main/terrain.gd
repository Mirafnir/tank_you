extends Node2D

const geoData = preload("res://scripts/data/baerschwil_to_laufen.gd")

func _ready() -> void:
	generate_map()
	
func _process(delta: float) -> void:
	if (Input.is_action_just_pressed("regenerate_map")):
		generate_map()
		reposition_player("Player1")
		reposition_player("Player2")
		
func reposition_player(playerId: String) -> void:
	var player = get_parent().get_node(playerId)
	player.position.y = 0
		
	
func generate_map() -> void:
	$Polygon2D.polygon = createMap()
	$StaticBody2D/CollisionPolygon2D.polygon = $Polygon2D.polygon

func createMap() -> PackedVector2Array:
	var data = getRandomDataSection()
	var size = data.size()
	
	var width = 1500
	var height = 800
	
	var heightDelta = 400
	var offset = (height - heightDelta) / 2
	
	var smallest = 0
	var smallestSet = false
	var biggest = 0
	var biggestSet = false
	
	for i in range(size):
		var h = data[i]
		if (not smallestSet) or (h < smallest):
			smallest = h
			smallestSet = true
		if (not biggestSet) or (h > biggest):
			biggest = h
			biggestSet = true
	
	var delta = biggest - smallest
	if (delta <= 0):
		delta = 1
	
	var poly = Array()
	poly.append(Vector2(width, height))
	poly.append(Vector2(0, height))
	
	for i in range(size):
		var standardized = (data[i] - smallest) * heightDelta / delta
		var x = width * i / (size - 1)
		var y = height - offset - standardized
		poly.append(Vector2(x,y))
	
	return PackedVector2Array(poly)
	
func getRandomDataSection() -> Array:
	var full = geoData.new().getReliefFromBaerschwilToLaufen()
	var fullSize = full.size()
	var min = fullSize / 5
	var remainder = fullSize - min
	var partialSize = min + randi() % remainder
	var offset = randi() % (fullSize - partialSize)
	print(fullSize, " ", offset, " ", partialSize)
	return full.slice(offset, offset + partialSize)
