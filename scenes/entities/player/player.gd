extends CharacterBody2D

var player_id: int
@export var speed: int = 100
@export var turret_speed: float = 0.05
@export var attack_damage: int = 60
@export var hitpoints: int = 250
## Steepest slope, in degrees, the tank can drive up and stand on without
## sliding down. Steeper surfaces act as walls.
@export_range(0, 89, 1) var max_climbing_angle: float = 75.0
## How far, in pixels, the tank is pulled down onto the ground each frame so it
## stays on steep downhill slopes instead of launching off them.
@export var floor_snap: float = 32.0
@export var jump_force: int = 500
## How quickly the hull follows the ground's slope; higher is snappier.
@export var tilt_speed: float = 20.0

signal game_over(loser_id: int)

var turret_rotation: float
var shooting_force: float = 0
var max_shooting_force: float = 1000
## Turret angle relative to the hull, changed by the aim inputs.
var aim_angle: float = 0.0
## Current hull angle, following the slope of the ground beneath the tank.
var tilt: float = 0.0
## Turret position on an untilted hull.
var turret_mount: Vector2
## Transforms of the collision shape and hurt box on an untilted hull.
var collision_base: Transform2D
var hurt_box_base: Transform2D

func _ready() -> void:
	turret_mount = $Turret.position
	collision_base = $CollisionPolygon2D.transform
	hurt_box_base = $HurtBox.transform
	floor_max_angle = deg_to_rad(max_climbing_angle)
	floor_snap_length = floor_snap
	# Drive up slopes at full speed instead of slowing down with steepness.
	floor_constant_speed = true
	$HealthBar.max_value = hitpoints
	$HealthBar.value = hitpoints
	$ChargeBar.value = 0


func _physics_process(delta):
	movement_loop(delta)
	shoot_loop(delta)

func movement_loop(delta: float) -> void:
	var press_right = Input.is_action_pressed("p" + str(player_id) + "_move_right")
	var press_left = Input.is_action_pressed("p" + str(player_id) + "_move_left")
	velocity.x = speed * (int(press_right) - int(press_left))
	turret_rotation = turret_speed * (int(Input.is_action_pressed("p" + str(player_id) + "_aim_right")) - int(Input.is_action_pressed("p" + str(player_id) + "_aim_left")))

	aim_angle += turret_rotation

	if velocity.x > 0:
		$Body.flip_h = true
	elif velocity.x < 0:
		$Body.flip_h = false
		
	var any_pressed = press_left or press_right
	var any_playing = $Sounds/driving.playing or $Sounds/standby.playing
	if any_pressed:
		$Sounds/standby.stop()
		if (not $Sounds/driving.playing):
			$Sounds/driving.play()
	elif not any_playing:
		$Sounds/standby.play()


	# move_and_slide() clears the vertical velocity while the tank is on the
	# floor, so gravity only builds up in the air.
	if is_on_floor():
		if Input.is_action_just_pressed("p" + str(player_id) + "_jump"):
			velocity.y = -jump_force
	else:
		velocity.y += get_gravity().y * delta
	move_and_slide()
	update_tilt(delta)


## Tilts the hull, turret, collision shape and hurt box to match the ground the
## tank rests on, so the flat bottom of the collision shape lies on the slope.
## All of them pivot around the body's origin. The health bar stays upright.
## In the air the hull keeps its last tilt.
func update_tilt(delta: float) -> void:
	var ground_normal := Vector2.ZERO
	for i in get_slide_collision_count():
		var normal := get_slide_collision(i).get_normal()
		if normal.y < 0:
			ground_normal += normal
	if ground_normal != Vector2.ZERO:
		var target_tilt := ground_normal.angle() + PI / 2
		tilt = lerp_angle(tilt, target_tilt, 1.0 - exp(-tilt_speed * delta))
	$Body.rotation = tilt
	$Turret.position = turret_mount.rotated(tilt)
	$Turret.rotation = tilt + aim_angle
	var tilt_transform := Transform2D(tilt, Vector2.ZERO)
	$CollisionPolygon2D.transform = tilt_transform * collision_base
	$HurtBox.transform = tilt_transform * hurt_box_base

func shoot_loop(delta: float) -> void:
	if (Input.is_action_pressed("p" + str(player_id) + "_shoot")) && shooting_force < max_shooting_force:
		shooting_force = shooting_force + delta * 2000
		$ChargeBar.set_value(100 * shooting_force / max_shooting_force)
	elif shooting_force > max_shooting_force:
		#spawnBullet in face
		spawnBullet("face")
		shooting_force = 0
		$ChargeBar.set_value(0)
	elif (shooting_force > 0):
		spawnBullet()
		shooting_force = 0
		$ChargeBar.set_value(0)

func spawnBullet(place: String = "") -> void:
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
	if place != "face":
		bullet.apply_central_impulse(direction * shooting_force)
	else:
		bullet.position = position	
	$Sounds/shot.play()
			
func take_dmg(dmg: int):
	hitpoints -= dmg
	$HealthBar.set_value(hitpoints)
	if hitpoints <= 0:
		game_over.emit(player_id)
