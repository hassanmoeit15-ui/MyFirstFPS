extends Node3D

@export var enemy_scene: PackedScene 
@export var player: CharacterBody3D   
@export var spawn_radius = 20.0       
@export var spawn_limit = 15          

var current_enemy_count = 0
@onready var spawn_timer: Timer = $Timer 

func _ready() -> void:
	if not enemy_scene: return
	spawn_timer.timeout.connect(_on_timer_timeout)
	spawn_timer.start(randf_range(1.0, 3.0))

func _on_timer_timeout() -> void:
	if current_enemy_count < spawn_limit:
		var enemy = enemy_scene.instantiate()
		
		# Calculate where to put them first
		var angle = randf() * TAU
		var spawn_pos = global_position + Vector3(cos(angle), 0, sin(angle)) * spawn_radius
		
		# 1. ADD TO TREE FIRST
		get_parent().add_child(enemy)
		
		# 2. SET POSITION SECOND (Safe now)
		enemy.global_position = spawn_pos
		enemy.player = player
		
		current_enemy_count += 1
		enemy.tree_exited.connect(func(): current_enemy_count -= 1)
	
	spawn_timer.wait_time = randf_range(1.0, 3.0)
