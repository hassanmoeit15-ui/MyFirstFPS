extends CharacterBody3D

@export_group("Movement")
@export var SPEED = 7.0
@export var SPRINT_MULTIPLIER = 1.6
@export var JUMP_VELOCITY = 4.5
@export var gravity = -18.0 

@export_group("Combat & Health")
@export var max_health = 3
var current_health: int
var can_take_damage = true

@export_group("Camera")
@export var sensitvity = 0.002
@export var joy_sensitivity = 0.03 # Adjust this if it's too slow/fast
@onready var head: Node3D = $Head
@onready var camera_3d: Camera3D = $Head/Camera3D

var damage_timer: Timer

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	current_health = max_health
	
	damage_timer = Timer.new()
	add_child(damage_timer)
	damage_timer.wait_time = 1.0 
	damage_timer.one_shot = true
	damage_timer.timeout.connect(func(): can_take_damage = true)

func _unhandled_input(event: InputEvent) -> void:
	# Mouse Look
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		head.rotate_y(-event.relative.x * sensitvity)
		camera_3d.rotate_x(-event.relative.y * sensitvity)
		camera_3d.rotation.x = clamp(camera_3d.rotation.x, deg_to_rad(-60), deg_to_rad(80))

func _physics_process(delta: float) -> void:
	# --- JOYSTICK LOOK LOGIC ---
	var joy_look = Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if joy_look.length() > 0.1: # Deadzone check
		# Horizontal (Yaw)
		head.rotate_y(-joy_look.x * joy_sensitivity)
		# Vertical (Pitch)
		camera_3d.rotate_x(-joy_look.y * joy_sensitivity)
		camera_3d.rotation.x = clamp(camera_3d.rotation.x, deg_to_rad(-60), deg_to_rad(80))

	# --- MOVEMENT ---
	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var current_speed = SPEED
	if Input.is_action_pressed("sprint"): 
		current_speed = SPEED * SPRINT_MULTIPLIER

	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (head.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	move_and_slide()

func take_damage():
	if can_take_damage:
		current_health -= 1
		can_take_damage = false
		damage_timer.start()
		
		var ui = get_tree().root.find_child("UI", true, false)
		if ui:
			if ui.has_method("update_hearts"): ui.update_hearts(current_health)
			if ui.has_method("play_damage_flash"): ui.play_damage_flash()

		if current_health <= 0:
			get_tree().reload_current_scene()
