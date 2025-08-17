extends Node2D

var enemy_scene = preload("res://entity/enemy/enemy.tscn")
var spawn_timer = 0.0
var spawn_delay = 2.0
var spawn_positions = []

signal enemy_spawned(enemy)

func _ready():
	# Define spawn positions across the screen width
	for i in range(5):
		spawn_positions.append(Vector2(50 + i * 75, -50))

func _process(delta):
	spawn_timer -= delta
	if spawn_timer <= 0:
		spawn_enemy()
		spawn_timer = randf_range(1.0, spawn_delay)

func spawn_enemy():
	var enemy = enemy_scene.instantiate()
	var spawn_pos = spawn_positions[randi() % spawn_positions.size()]
	enemy.global_position = spawn_pos
	
	get_parent().add_child(enemy)
	emit_signal("enemy_spawned", enemy)

func increase_difficulty():
	spawn_delay = max(0.5, spawn_delay - 0.2)
