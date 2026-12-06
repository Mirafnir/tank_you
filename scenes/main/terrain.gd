extends Node2D

const geoData = preload("res://scripts/data/baerschwil_to_laufen.gd")

## Pieces of terrain with a smaller area (in px²) are dropped after a cut.
const MIN_CHUNK_AREA := 16.0

@export var terrain_color := Color(0.26122543, 0.2612251, 0.26389873, 1)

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
	for chunk in $Chunks.get_children():
		_remove_chunk(chunk)
	_add_chunk(createMap())

## Cuts `area` (a polygon in global coordinates) out of the terrain. A chunk
## that the cut splits apart turns into several chunks.
func destroy(area: PackedVector2Array) -> void:
	var local_area: PackedVector2Array = global_transform.affine_inverse() * area
	for chunk: Polygon2D in $Chunks.get_children():
		if Geometry2D.intersect_polygons(chunk.polygon, local_area).is_empty():
			continue
		var pieces := _clip(chunk.polygon, local_area)
		_remove_chunk(chunk)
		for piece in pieces:
			if _area(piece) >= MIN_CHUNK_AREA:
				_add_chunk(piece)

## Each chunk is a Polygon2D under Chunks, drawn in the terrain color, plus a
## CollisionPolygon2D with the same polygon under StaticBody2D.
func _add_chunk(polygon: PackedVector2Array) -> void:
	var collision := CollisionPolygon2D.new()
	collision.polygon = polygon
	$StaticBody2D.add_child(collision)
	var chunk := Polygon2D.new()
	chunk.polygon = polygon
	chunk.color = terrain_color
	chunk.set_meta("collision", collision)
	$Chunks.add_child(chunk)

func _remove_chunk(chunk: Polygon2D) -> void:
	var collision: CollisionPolygon2D = chunk.get_meta("collision")
	$StaticBody2D.remove_child(collision)
	collision.queue_free()
	$Chunks.remove_child(chunk)
	chunk.queue_free()

## Returns `polygon` minus `area` as a list of polygons without holes.
func _clip(polygon: PackedVector2Array, area: PackedVector2Array) -> Array[PackedVector2Array]:
	var result := Geometry2D.clip_polygons(polygon, area)
	if not _has_holes(result):
		return result
	# The cut lies fully inside the polygon, which leaves a hole. Polygon2D and
	# CollisionPolygon2D cannot represent holes, so split the polygon vertically
	# through the cut: in each half the cut then reaches the outline.
	var rect := _bounding_rect(polygon).grow(1)
	var split_x := _bounding_rect(area).get_center().x
	var left := PackedVector2Array([
		rect.position, Vector2(split_x, rect.position.y),
		Vector2(split_x, rect.end.y), Vector2(rect.position.x, rect.end.y)])
	var right := PackedVector2Array([
		Vector2(split_x, rect.position.y), Vector2(rect.end.x, rect.position.y),
		rect.end, Vector2(split_x, rect.end.y)])
	var pieces: Array[PackedVector2Array] = []
	for half in [left, right]:
		for part in Geometry2D.intersect_polygons(polygon, half):
			var clipped := Geometry2D.clip_polygons(part, area)
			# A strongly concave cut can still leave a hole; drop it.
			pieces.append_array(_outlines(clipped))
	return pieces

## Clipping returns outlines and holes with opposite winding. The largest
## polygon is always an outline, so its winding identifies the outlines.
func _outlines(polygons: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	if polygons.size() < 2:
		return polygons
	var largest := polygons[0]
	for polygon in polygons:
		if _area(polygon) > _area(largest):
			largest = polygon
	var clockwise := Geometry2D.is_polygon_clockwise(largest)
	var outlines: Array[PackedVector2Array] = []
	for polygon in polygons:
		if Geometry2D.is_polygon_clockwise(polygon) == clockwise:
			outlines.append(polygon)
	return outlines

func _has_holes(polygons: Array[PackedVector2Array]) -> bool:
	return _outlines(polygons).size() < polygons.size()

func _area(polygon: PackedVector2Array) -> float:
	var sum := 0.0
	for i in polygon.size():
		sum += polygon[i].cross(polygon[(i + 1) % polygon.size()])
	return absf(sum) / 2.0

func _bounding_rect(polygon: PackedVector2Array) -> Rect2:
	var rect := Rect2(polygon[0], Vector2.ZERO)
	for point in polygon:
		rect = rect.expand(point)
	return rect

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
