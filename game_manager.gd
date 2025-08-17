extends Node2D

var score = 0
var lives = 3
var level = 1
var enemies_destroyed = 0

@onready var score_label = get_node_or_null("UI/ScoreLabel")
@onready var lives_label = get_node_or_null("UI/LivesLabel") 
@onready var level_label = get_node_or_null("UI/LevelLabel")
@onready var player = get_node_or_null("Player")
@onready var enemy_spawner = get_node_or_null("EnemySpawner")
@onready var boundary_area = get_node_or_null("Area2D")
@onready var player_spawn_point = get_node_or_null("PlayerSpawnPoint")

func _ready():
	# Connect boundary detection
	if boundary_area:
		boundary_area.area_entered.connect(_on_boundary_entered)
	
	# Connect enemy spawner signals
	if enemy_spawner and enemy_spawner.has_signal("enemy_spawned"):
		enemy_spawner.enemy_spawned.connect(_on_enemy_spawned)
	if player:
		player.player_damaged.connect(_on_player_damaged)
		player.player_died.connect(_on_player_died)
	
	update_ui()

func _on_boundary_entered(area):
	# Check if an enemy hit the boundary
	if area.name == "EnemyArea":
		var enemy = area.get_parent()
		_on_enemy_reached_border()
		enemy.queue_free()

func _on_enemy_spawned(enemy):
	if enemy.has_signal("enemy_destroyed"):
		enemy.enemy_destroyed.connect(_on_enemy_destroyed)
	if enemy.has_signal("enemy_reached_border"):
		enemy.enemy_reached_border.connect(_on_enemy_reached_border)

func _on_enemy_destroyed(score_value):
	score += score_value
	enemies_destroyed += 1
	
	# Increase difficulty every 10 enemies
	if enemies_destroyed % 10 == 0:
		level += 1
		if enemy_spawner and enemy_spawner.has_method("increase_difficulty"):
			enemy_spawner.increase_difficulty()
	
	update_ui()

func _on_enemy_reached_border():
	lives -= 1
	update_ui()
	
	if lives <= 0:
		game_over()

func update_ui():
	if score_label:
		score_label.text = "Score: " + str(score)
	if lives_label:
		lives_label.text = "Lives: " + str(lives)
	if level_label:
		level_label.text = "Level: " + str(level)

func game_over():
	print("Game Over! Final Score: ", score)
	# Add a small delay before restarting
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()

func _on_player_damaged(damage):
	print("Player took ", damage, " damage from explosion!")
	# Optional: Screen shake, sound effects, etc.

func _on_player_died():
	print("Player killed by explosion!")
	lives -= 1
	update_ui()
	
	if lives <= 0:
		game_over()
	else:
		# Respawn player after delay
		await get_tree().create_timer(2.0).timeout
		respawn_player()

func respawn_player():
	var spawn_position = Vector2(192, 575)  # Default fallback
	
	# Use spawn point if available
	if player_spawn_point:
		spawn_position = player_spawn_point.global_position
	
	if player and is_instance_valid(player):
		player.global_position = spawn_position
		player.health = player.max_health
		player.invulnerable = false
		player.modulate = Color.WHITE
		print("Player respawned at safe position: ", spawn_position)
	else:
		var player_scene = preload("res://entity/player/player.tscn")
		player = player_scene.instantiate()
		player.global_position = spawn_position
		add_child(player)
		
		# Reconnect signals
		if player.has_signal("player_damaged"):
			player.player_damaged.connect(_on_player_damaged)
		if player.has_signal("player_died"):
			player.player_died.connect(_on_player_died)
