extends Node2D


@export var damage: int = 20


func _ready() -> void:
	$Sounds/peng.play()

func _on_animated_sprite_2d_animation_finished() -> void:
	queue_free()


func _on_explosion_area_area_entered(area: Area2D) -> void:
	if area.owner.name.begins_with("Player"):
		area.owner.take_dmg(damage)
