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
## Horizontal distance, in pixels, from the tank's centre to the points under
## the rear and front track where the ground is probed to tilt the hull.
@export var track_offset: float = 24.0
## How far below the tank's centre, in pixels, the ground is probed.
@export var ground_probe_length: float = 80.0

## Physics layer 1, "Map".
const GROUND_LAYER_MASK := 1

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
## Whether the tank is held up by two walls instead of a floor; see is_wedged().
var wedged: bool = false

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
	# floor, so gravity only builds up in the air. While wedged, the tank gets
	# one frame's worth of gravity each frame instead: enough to keep it
	# pressed against both walls, so it stays wedged, without building speed.
	if is_on_floor() or wedged:
		if Input.is_action_just_pressed("p" + str(player_id) + "_jump"):
			velocity.y = -jump_force
		elif wedged:
			velocity.y = get_gravity().y * delta
	else:
		velocity.y += get_gravity().y * delta
	move_and_slide()
	wedged = not is_on_floor() and is_wedged()
	update_tilt(delta)


## Whether the tank rests between surfaces that are each too steep to stand on
## but together hold it up, as at the bottom of a steep, narrow valley.
## is_on_floor() is false there, so without this check the tank could neither
## jump out nor tilt. Supported means the upward-facing contact normals of the
## last move add up to a direction no steeper than max_climbing_angle.
func is_wedged() -> bool:
	var normal_sum := Vector2.ZERO
	var contacts := 0
	for i in get_slide_collision_count():
		var normal := get_slide_collision(i).get_normal()
		if normal.y < 0:
			normal_sum += normal
			contacts += 1
	return contacts >= 2 and absf(normal_sum.angle_to(up_direction)) <= floor_max_angle


## Tilts the hull, turret, collision shape and hurt box to match the ground the
## tank rests on, so the flat bottom of the collision shape lies on the slope.
## All of them pivot around the body's origin. The health bar stays upright.
## In the air the hull keeps its last tilt.
func update_tilt(delta: float) -> void:
	if is_on_floor() or wedged:
		var target_tilt = ground_tilt()
		if target_tilt != null:
			tilt = lerp_angle(tilt, target_tilt, 1.0 - exp(-tilt_speed * delta))
	$Body.rotation = tilt
	$Turret.position = turret_mount.rotated(tilt)
	$Turret.rotation = tilt + aim_angle
	var tilt_transform := Transform2D(tilt, Vector2.ZERO)
	$CollisionPolygon2D.transform = tilt_transform * collision_base
	$HurtBox.transform = tilt_transform * hurt_box_base


## Returns the hull angle that lays the tank across the ground under its rear
## and front track, or null if no ground is found. Vertical rays at both tracks
## find the ground; the angle of the line between the two hits is the tilt. The
## rays do not depend on the current tilt, so rotating the collision shape
## cannot feed back into the result, and in a dip or crater the tank rests
## across both sides instead of flipping between them. If a ray misses (e.g. its
## start lies inside a very steep uphill slope), the floor normal is used.
func ground_tilt() -> Variant:
	var rear = ground_point(-track_offset)
	var front = ground_point(track_offset)
	if rear != null and front != null:
		return (front - rear).angle()
	if is_on_floor():
		return get_floor_normal().angle() + PI / 2
	return null


## Returns the global position of the ground below the point offset_x pixels
## from the tank's centre, or null if there is none within reach.
func ground_point(offset_x: float) -> Variant:
	var from := global_position + Vector2(offset_x, 0)
	var to := from + Vector2(0, ground_probe_length)
	var query := PhysicsRayQueryParameters2D.create(from, to, GROUND_LAYER_MASK, [get_rid()])
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.position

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
	# The unflipped turret sprite points left; game_scene.gd flips Player1's
	# turret so it points right.
	var barrel = Vector2.RIGHT if $Turret.flip_h else Vector2.LEFT
	var direction = barrel.rotated($Turret.rotation)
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
