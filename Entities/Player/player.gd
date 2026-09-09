class_name Player extends CharacterBody3D


@export var camera_hub: CameraHub

var cam_reference: PlayerCameraNode
var ray_collision: InteractableComponent

var tank: bool = false
var can_move: bool = true

var max_speed: float = 3.0
var rot_speed: float = 2.5


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if camera_hub:
		# Get Camera Hub Signals in here
		camera_hub.cam_changed.connect(_on_cam_changed)
		camera_hub.menu_opened.connect(_on_menu_opened)
		camera_hub.menu_closed.connect(_on_menu_closed)
		
		# Find the First Person camera in the Camera Hub and obtain a reference for it
		for child in camera_hub.get_children():
			if child is PlayerCameraNode:
				cam_reference = child
	
	else:
		print("No Camera Hub found, switching to First Person Local")
		cam_reference = %BackupCam
		tank = false


func _unhandled_input(event: InputEvent) -> void:
	# Early Return flags
	if !can_move: return
	if tank: return
	
	# First Person Mouse Movement
	if event is InputEventMouseMotion:
		rotation.y -= event.screen_relative.x * 0.005
		
		if cam_reference:
			cam_reference.rotation.x -= event.screen_relative.y * 0.005
			cam_reference.rotation.x = clamp(cam_reference.rotation.x, deg_to_rad(-65), deg_to_rad(75))


func _process(_delta: float) -> void:
	if ray_collision == null: return
	
	if Input.is_action_just_pressed("interact"): 
		ray_collision.do_interaction()
		print("Interaction Engaged")


func _physics_process(delta: float) -> void:
	
	# Sight Ray Stuff
	
	# Fire if the sight ray is colliding with an Interactable Component once
	if %SightRay.is_colliding() && %SightRay.get_collider() is InteractableComponent && ray_collision == null:
		ray_collision = %SightRay.get_collider() # Get a reference to the Interactable Component
		print("Sight Collision Found")
	elif !%SightRay.is_colliding() && !ray_collision == null:
		ray_collision = null # Get rid of Interactable Component reference (avoids yucky-ness)
		print("Sight Collision Lost")
	
	# Movement Stuff
	
	if !can_move: return # early return if movement flag is false
	if tank:
		# Tank Controls Implementation
		if Input.is_action_pressed("left"):
			rotation.y += 1 * rot_speed * delta
		elif Input.is_action_pressed("right"):
			rotation.y -= 1 * rot_speed * delta
	
		var input_dir := Input.get_axis("forward", "back")
		var direction := (transform.basis * Vector3(0, 0, input_dir)).normalized()
	
		# move in direction, else stop moving
		if direction:
			velocity.x = direction.x * max_speed
			velocity.z = direction.z * max_speed
		else:
			velocity.x = move_toward(velocity.x, 0, max_speed)
			velocity.z = move_toward(velocity.z, 0, max_speed)

		move_and_slide()
	
	else:
		# First Person controls implementation
		var input_dir: Vector2 = Input.get_vector("left", "right", "forward", "back")
		var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
		# move in direction, else stop moving
		if direction:
			velocity.x = direction.x * max_speed
			velocity.z = direction.z * max_speed
		else:
			velocity.x = move_toward(velocity.x, 0, max_speed)
			velocity.z = move_toward(velocity.z, 0, max_speed)
		
		move_and_slide()


func _on_cam_changed(new_cam: CameraNode):
	if new_cam is PlayerCameraNode:
		tank = false
	else:
		cam_reference.rotation.x = 0
		tank = true


func _on_menu_opened():
	can_move = false


func _on_menu_closed():
	can_move = true
