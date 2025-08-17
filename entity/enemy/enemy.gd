extends Node2D

var speed = 150
var direction = Vector2(1, 1)  # X: horizontal direction, Y: vertical direction
var health = 1
var score_value = 10
var explosion_scene = preload("res://entity/explostion/explosion.tscn")  # Adjust path as needed

# Screen boundaries (adjust to match your game window)
var screen_width = 400
var screen_height = 600
var margin = 25  # Keep enemies away from exact edges

signal enemy_destroyed(score)

func _ready():
	# Connect the area entered signal for collision with bullets
	if has_node("EnemyArea"):
		$EnemyArea.area_entered.connect(_on_area_entered)
	
	# Randomize initial direction and speed
	direction.x = randf_range(-1, 1)  # Random horizontal direction
	direction.y = randf_range(0.5, 1)  # Mostly downward initially
	speed = randf_range(100, 200)
	
	# Normalize direction to maintain consistent speed
	direction = direction.normalized()

func _process(delta):
	# Move enemy
	position += direction * speed * delta
	
	# Bounce off left and right screen boundaries
	if position.x <= margin:
		direction.x = abs(direction.x)  # Force move right
		position.x = margin
	elif position.x >= screen_width - margin:
		direction.x = -abs(direction.x)  # Force move left
		position.x = screen_width - margin
	
	# Bounce off top and bottom boundaries
	if position.y <= margin:
		direction.y = abs(direction.y)  # Force move down
		position.y = margin
	elif position.y >= screen_height - margin:
		direction.y = -abs(direction.y)  # Force move up
		position.y = screen_height - margin

func _on_area_entered(area):
	# Check if it's a bullet
	if area.name == "laserArea":
		take_damage()

func take_damage():
	health -= 1
	if health <= 0:
		# Create explosion at enemy position
		create_explosion()
		emit_signal("enemy_destroyed", score_value)
		queue_free()

func create_explosion():
	if explosion_scene:
		var explosion = explosion_scene.instantiate()
		explosion.global_position = global_position
		
		# Give explosion similar movement pattern as enemy
		explosion.direction = direction
		explosion.speed = speed * 0.8
		
		# Add explosion to the main scene
		get_tree().current_scene.add_child(explosion)
