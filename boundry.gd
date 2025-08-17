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
@onready var boundary = get_node_or_null("Area2D")

func _ready():
	# Connect boundary detection
	if boundary and boundary.has_signal("enemy_hit_boundary"):
		boundary.enemy_hit_boundary.connect(_on_enemy_hit_boundary)
	
	# Connect enemy spawner signals
	if enemy_spawner and enemy_spawner.has_signal("enemy_spawned"):
		enemy_spawner.enemy_spawned.connect(_on_enemy_spawned)
	update_ui()

func _on_enemy_hit_boundary(enemy):
	print("Enemy reached boundary - Life lost!")
	lives -= 1
	update_ui()
	
	if lives <= 0:
		game_over()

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
	# This is backup - boundary.gd should handle this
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
