extends CharacterBody3D

# ======================
# NODES
# ======================
@onready var head: Node3D = $Head

# ======================
# MOVEMENT
# ======================
@export var speed: float = 5.0
@export var acceleration: float = 18.0
@export var friction: float = 16.0
@export var jump_velocity: float = 4.5
@export var gravity: float = ProjectSettings.get_setting(
	"physics/3d/default_gravity"
) as float

# ======================
# CAMERA
# ======================
@export var mouse_sens := Vector2(0.15, 0.15)
@export var pitch_limit: float = 70.0

var yaw: float = 0.0
var pitch: float = 0.0
var camera_free: bool = false

# ======================
# STATE
# ======================
var wish_dir: Vector3 = Vector3.ZERO

# ======================
# READY
# ======================
func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# ======================
# INPUT
# ======================
func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		camera_free = event.pressed

	if event is InputEventMouseMotion and camera_free:
		yaw -= event.relative.x * mouse_sens.x
		pitch = clamp(
			pitch - event.relative.y * mouse_sens.y,
			-pitch_limit,
			pitch_limit
		)

# ======================
# PHYSICS
# ======================
func _physics_process(delta):
	handle_camera()
	handle_input()
	rotate_character(delta)
	apply_gravity(delta)
	handle_jump()
	apply_movement(delta)

	move_and_slide()

# ======================
# CAMERA
# ======================
func handle_camera():
	head.rotation_degrees.x = pitch
	head.rotation_degrees.y = yaw

# ======================
# INPUT (CAMERA-INDEPENDENT)
# ======================
func handle_input():
	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	var forward := -global_transform.basis.z
	var right := global_transform.basis.x

	wish_dir = (right * input.x + forward * input.y).normalized()

# ======================
# ROTATION
# ======================
func rotate_character(delta):
	if wish_dir == Vector3.ZERO:
		return

	var target_yaw := atan2(wish_dir.x, wish_dir.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, delta * 10.0)

# ======================
# MOVEMENT
# ======================
func apply_movement(delta):
	if wish_dir != Vector3.ZERO:
		var target := wish_dir * speed
		velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
		velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, friction * delta)
		velocity.z = move_toward(velocity.z, 0, friction * delta)

# ======================
# JUMP
# ======================
func handle_jump():
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

# ======================
# GRAVITY
# ======================
func apply_gravity(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta
