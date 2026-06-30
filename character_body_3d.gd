extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const SENSITIVITY = 0.003
const HOLD_FORCE = 25.0

@onready var head = $Head
@onready var camera = $Head/Camera3D
@onready var raycast = $Head/Camera3D/RayCast3D
@onready var hold_point = $Head/Camera3D/HoldPoint

var held_object: RigidBody3D = null


func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event):
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * SENSITIVITY)

		camera.rotate_x(-event.relative.y * SENSITIVITY)
		camera.rotation.x = clamp(
			camera.rotation.x,
			deg_to_rad(-90),
			deg_to_rad(90)
		)

	if Input.is_action_just_pressed("mouse_left"):
		if raycast.is_colliding():
			var obj = raycast.get_collider()

			if obj is RigidBody3D:
				held_object = obj

	if Input.is_action_just_released("mouse_left"):
		held_object = null

	if Input.is_action_just_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir = Input.get_vector("ui_left","ui_right","ui_up","ui_down")

	var forward = -head.global_transform.basis.z
	var right = head.global_transform.basis.x

	var direction = (right * input_dir.x - forward * input_dir.y).normalized()

	if direction != Vector3.ZERO:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x,0,SPEED)
		velocity.z = move_toward(velocity.z,0,SPEED)

	move_and_slide()

	if held_object:
		var dir = hold_point.global_position - held_object.global_position
		held_object.linear_velocity = dir * HOLD_FORCE
