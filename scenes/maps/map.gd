extends Node2D


func _ready() -> void:
	$Player1.player_id = 1
	$Player2.player_id = 2
	$Player1/Body.flip_h = true
	$Player1/TurretOrigin/Turret.flip_h = true
