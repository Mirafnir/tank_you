extends RigidBody2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_contact_monitor(true)
	set_max_contacts_reported(1)


func _physics_process(delta):
	if (get_colliding_bodies().size() > 0):
		spawn_explosion()
		clip_terrain()
		queue_free()

func clip_terrain() -> void:
	var radius = $Area2D/ExplosionRadius
	get_parent().get_node("Terrain").destroy(radius.global_transform * radius.polygon)

func spawn_explosion() -> void:
	var explosion = preload("res://scenes/effects/explosion.tscn").instantiate()
	explosion.position = position
	get_parent().add_child(explosion)
