extends RigidBody2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_contact_monitor(true)
	set_max_contacts_reported(1)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	
func _physics_process(delta):
	if (get_colliding_bodies().size() > 0):
		var map = get_parent().get_node("Terrain/Polygon2D")
		var radius = $Area2D/ExplosionRadius.polygon
		$Area2D/ExplosionRadius.disabled = false
		var result = Geometry2D.clip_polygons(radius, map.polygon)
		print(result)
		map.polygon = result[0]
		queue_free()
	
