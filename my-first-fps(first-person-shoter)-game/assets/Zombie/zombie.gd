extends CharacterBody3D

@export var base_speed = 3.5
@export var lunge_speed = 7.0
@export var gravity = -18.0
@export var player: CharacterBody3D 
@export var damage_dist = 2.0

var current_speed = 3.5
var my_offset = Vector3.ZERO
var is_lunging = false
var attack_cooldown = 0.0

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var anim_player: AnimationPlayer = $holder/AnimationPlayer
@onready var timer: Timer = $Timer 

func _ready() -> void:
	var angle = randf() * TAU
	my_offset = Vector3(cos(angle), 0, sin(angle)) * randf_range(0.5, 2.5)
	
	if anim_player and anim_player.has_animation("mixamo_com"):
		anim_player.play("mixamo_com")
		anim_player.seek(randf_range(0, anim_player.current_animation_length))
	
	timer.start(randf_range(0.5, 1.5))

func _physics_process(delta: float) -> void:
	# --- SAFETY CHECKS ---
	# 1. Stop if zombie or its navigation is being deleted
	if not is_inside_tree() or not nav_agent.is_inside_tree(): 
		return 
	
	# 2. Stop if the player is gone or currently being removed from the map
	if not is_instance_valid(player) or not player.is_inside_tree():
		return

	# 1. Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# 2. Update Target Position (Safe because of check above)
	nav_agent.target_position = player.global_position + my_offset

	# 3. Movement Logic
	var next_path_pos = nav_agent.get_next_path_position()
	var direction = (next_path_pos - global_position).normalized()
	
	var target_s = lunge_speed if is_lunging else base_speed
	current_speed = lerp(current_speed, target_s, delta * 3.0)
	
	velocity.x = direction.x * current_speed
	velocity.z = direction.z * current_speed
	
	# 4. Damage Logic
	if attack_cooldown > 0:
		attack_cooldown -= delta
	
	var dist_to_player = global_position.distance_to(player.global_position)
	if dist_to_player <= damage_dist and attack_cooldown <= 0:
		if player.has_method("take_damage"):
			player.take_damage()
			attack_cooldown = 1.2

	# 5. Smooth Rotation
	# Only rotate if the visual model ($holder) still exists
	if has_node("holder"):
		var look_target = player.global_position
		look_target.y = global_position.y 
		var target_dir = global_position.direction_to(look_target)
		if target_dir.length() > 0.1:
			var target_basis = Basis.looking_at(target_dir)
			$holder.basis = $holder.basis.slerp(target_basis, delta * 6.0)

	move_and_slide()

func _on_timer_timeout() -> void:
	is_lunging = randf() > 0.8
	if anim_player:
		anim_player.speed_scale = 1.8 if is_lunging else 1.0
	timer.wait_time = randf_range(0.5, 1.5)
