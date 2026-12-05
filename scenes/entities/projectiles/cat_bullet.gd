extends RigidBody2D

@export var damage: int = 20

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_contact_monitor(true)
	set_max_contacts_reported(1)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	
func _physics_process(delta):
	if (get_colliding_bodies().size() > 0):
		var terrain = get_parent().get_node("Terrain")
		var map = terrain.get_node("Polygon2D")
		var radius = $Area2D/ExplosionRadius
		#$Area2D/ExplosionRadius.disabled = false
		var radiusPolygon = radius.global_transform * radius.polygon
		print(radiusPolygon)
		var result = Geometry2D.clip_polygons(map.polygon, radiusPolygon)
		map.polygon = result[0]
		terrain.get_node("StaticBody2D/CollisionPolygon2D").polygon = map.polygon
		queue_free()


func _on_hit_box_area_entered(area: Area2D) -> void:
	print("send dmg")
	if area.owner.name.begins_with("Player"):
		area.owner.take_dmg(damage)
