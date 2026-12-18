extends CharacterBody3D

const SPEED_RUN: float = 5.0
const SPEED_WALK: float = 2.0
const JUMP_VELOCITY: float = 4.5
const RUN_THRESHOLD: float = 0.55
const WALK_THRESHOLD: float = 0.45
const ISOMETRIC_RATIO: float = 0.4
const ROTATION_SPEED: float = 12.0

var is_running: bool = false

@onready var player_mesh: MeshInstance3D = $PlayerMesh

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("RS") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var raw_input := Input.get_vector("LS_left", "LS_right", "LS_up", "LS_down")
	var input_strength: float = raw_input.length()
	var input_direction: Vector2 = raw_input.normalized()
	
	if input_strength >= RUN_THRESHOLD:
		is_running = true
	elif input_strength <= WALK_THRESHOLD:
		is_running = false
	
	var current_speed: float = SPEED_RUN if is_running else SPEED_WALK
	
	var iso_direction := Vector2(
		input_direction.x,
		input_direction.y * ISOMETRIC_RATIO
	)
	
	if iso_direction.length() > 0.0:
		iso_direction = iso_direction.normalized()

	var look_input := Input.get_vector("RS_left", "RS_right", "RS_up", "RS_down")
	var look_direction: Vector2 = look_input.normalized()
	var iso_look_dir := Vector2(
		look_direction.x,
		look_direction.y * ISOMETRIC_RATIO
	)
	
	if iso_look_dir.length() > 0.0:
		iso_look_dir = iso_look_dir.normalized()
		var target_yaw: float = atan2(iso_look_dir.x, iso_look_dir.y)
		player_mesh.rotation.y = lerp_angle(
			player_mesh.rotation.y,
			target_yaw,
			ROTATION_SPEED * delta
		)
		
	velocity.x = iso_direction.x * current_speed
	velocity.z = iso_direction.y * current_speed

	move_and_slide()
