extends Node2D

const ARENA_CENTER_X := 750.0
const CAMERA_TRAVEL := 32.0
const CLOUD_DRIFT := 48.0
const CLOUD_PERIOD := 36.0

var cloud_time := 0.0

@onready var player_one: CharacterBody2D = $Player1
@onready var player_two: CharacterBody2D = $Player2
@onready var camera: Camera2D = $Camera2D
@onready var clouds: Parallax2D = $Clouds


func _ready() -> void:
	$Player1.player_id = 1
	$Player2.player_id = 2
	$Player1/Body.flip_h = true
	$Player1/TurretOrigin/Turret.flip_h = true


func _process(delta: float) -> void:
	var players_center := (player_one.position.x + player_two.position.x) * 0.5
	var camera_offset := (players_center - ARENA_CENTER_X) * 0.2
	camera.position.x = ARENA_CENTER_X + clampf(camera_offset, -CAMERA_TRAVEL, CAMERA_TRAVEL)

	cloud_time = fposmod(cloud_time + delta, CLOUD_PERIOD)
	clouds.scroll_offset.x = sin(cloud_time * TAU / CLOUD_PERIOD) * CLOUD_DRIFT
