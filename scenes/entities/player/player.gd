extends CharacterBody2D

var player_id: int
@export var speed: int = 400
@export var turret_speed: float = 0.05
@export var attack_damage: int = 60
@export var hitpoints: int = 250
@export  var max_climbing_angle: float = 3*PI
@export var jump_force: int = 500

signal game_over(loser_id: int)

var move_direction: Vector2 = Vector2(0,0)
var turret_rotation: float
var shooting_force: float = 0

func _ready() -> void:
	$HealthBar.max_value = hitpoints
	$HealthBar.value = hitpoints
	#$HealthBar.set_as_top_level(true)


func _physics_process(delta):
	movement_loop(delta)
	shoot_loop(delta)

func movement_loop(delta: float) -> void:
	move_direction.x = speed * (int(Input.is_action_pressed("p" + str(player_id) + "_move_right")) - int(Input.is_action_pressed("p" + str(player_id) + "_move_left")))
	turret_rotation = turret_speed * (int(Input.is_action_pressed("p" + str(player_id) + "_aim_right")) - int(Input.is_action_pressed("p" + str(player_id) + "_aim_left")))
	
	$Turret.rotate(turret_rotation)
	
	if move_direction.x > 0:
		$Body.flip_h = true
	elif move_direction.x < 0:
		$Body.flip_h = false
	
	if get_slide_collision_count() == 0:
		move_direction.y += get_gravity().y * delta
	else:
		move_direction.y = 0
		for i in get_slide_collision_count():
			var touched = get_slide_collision(i)
			if abs(touched.get_angle()) < max_climbing_angle && move_direction.x != 0.0:
				move_direction.y = -1
				#print(touched.get_angle())
	if is_on_floor() && Input.is_action_just_pressed("p" + str(player_id) + "_jump"):
		move_direction.y -= jump_force
	move_direction.y += get_gravity().y * delta
	set_velocity(move_direction)
	#print(velocity)
	move_and_slide()
	
func shoot_loop(delta: float) -> void:
	if (Input.is_action_pressed("p" + str(player_id) + "_shoot")):
		shooting_force = shooting_force + delta * 2000
	elif (shooting_force > 0):
		spawnBullet()
		shooting_force = 0

func spawnBullet() -> void:
	var bullet = preload("res://scenes/entities/projectiles/catBullet.tscn").instantiate()
	owner.add_child(bullet)
	var pos = position + $Turret.position
	var offset = 80
	var angle = $Turret.rotation
	var flip = 1
	if ($Body.flip_h):
		flip = -1
	var direction = Vector2(-cos(angle)*flip, -sin(angle)*flip)
	pos = pos + direction * offset
	print(direction)
	print(shooting_force)
	bullet.position = pos
	bullet.apply_central_impulse(direction * shooting_force)


func take_dmg(dmg: int):
	hitpoints -= dmg
	$HealthBar.set_value(hitpoints)
	if hitpoints <= 0:
		game_over.emit(player_id)
