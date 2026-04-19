extends CharacterBody3D


const SPEED = 10.0
const CRAWL_SPEED: float = 2.0
const CROUCH_SPEED: float = 3.0
const WALK_SPEED: float = 5.0
const SPRINT_SPEED: float = WALK_SPEED * 2
const JUMP_VELOCITY: float = 4.5
const SENSITIVITY: float = 0.005

@export_category("Variables")
@export_group("Camera Settings")
@export var TILT_LOWER_LIMIT:= deg_to_rad(-90.0)
@export var TILT_UPPER_LIMIT:= deg_to_rad(90.0)
@export var CAMERA_CONTROLLER: Node3D

@export_group("Mouse Settings")
@export var MOUSE_SENSITIVITY:= 0.5

var _mouse_input:= false 
var _mouse_rotation: Vector3
var _rotation_input: float
var _tilt_input: float

var _player_rotation: Vector3
var _camera_rotation: Vector3 


#Default gravity taken from project setting (9.8 ms-2)
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")




func _input(event):
	if event.is_action_pressed("exit"):
		get_tree().quit()
		

func _unhandled_input(event: InputEvent) -> void:
	_mouse_input = event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if _mouse_input:
		_rotation_input = -event.relative.x * MOUSE_SENSITIVITY
		_tilt_input = -event.relative.y * MOUSE_SENSITIVITY
	print(Vector2(_rotation_input, _tilt_input))
		

func _update_camera(delta):
	
	_mouse_rotation.x += _tilt_input * delta
	_mouse_rotation.y += _rotation_input * delta
	
	_mouse_rotation.x = clamp(_mouse_rotation.x, TILT_LOWER_LIMIT, TILT_UPPER_LIMIT)
	
	_player_rotation = Vector3(0.0, _mouse_rotation.y, 0.0)
	_camera_rotation = Vector3(_mouse_rotation.x, 0.0, 0.0)
	
	CAMERA_CONTROLLER.transform.basis = Basis.from_euler(_camera_rotation)
	CAMERA_CONTROLLER.rotation.z = 0.0
	
	global_transform.basis = Basis.from_euler(_player_rotation)
	
	_rotation_input = 0.0
	_tilt_input = 0.0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	_update_camera(delta)
		

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
