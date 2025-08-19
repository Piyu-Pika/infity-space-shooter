extends Node2D

var speed = 150
var direction = Vector2(1, 1)
var health = 1
var score_value = 10
var explosion_scene = preload("res://entity/explostion/explosion.tscn")

# Updated screen boundaries
var screen_width = 720   # Updated from 400
var screen_height = 1280 # Updated from 600
var margin = 50          # Increased margin for larger screen

signal enemy_destroyed(score)

func _ready():
	if has_node("EnemyArea"):
		$EnemyArea.area_entered.connect(_on_area_entered)
	
	# Randomize initial direction and speed
	direction.x = randf_range(-1, 1)
	direction.y = randf_range(0.5, 1)
	speed = randf_range(100, 200)
	direction = direction.normalized()

func _process(delta):
	position += direction * speed * delta
	
	# Bounce off boundaries with updated screen size
	if position.x <= margin:
		direction.x = abs(direction.x)
		position.x = margin
	elif position.x >= screen_width - margin:
		direction.x = -abs(direction.x)
		position.x = screen_width - margin
	
	if position.y <= margin:
		direction.y = abs(direction.y)
		position.y = margin
	elif position.y >= screen_height - margin:
		direction.y = -abs(direction.y)
		position.y = screen_height - margin
func move_bouncing(delta):
	position += direction * speed * delta
	
	# Bounce off boundaries
	if position.x <= margin:
		direction.x = abs(direction.x)
		position.x = margin
	elif position.x >= screen_width - margin:
		direction.x = -abs(direction.x)
		position.x = screen_width - margin
	
	if position.y <= margin:
		direction.y = abs(direction.y)
		position.y = margin
	elif position.y >= screen_height - margin:
		direction.y = -abs(direction.y)
		position.y = screen_height - margin

func move_sine_wave(delta):
	position.y += direction.y * speed * delta
	#position.x += sin(time_alive * 3.0) * 50 * delta
	
	# Keep within horizontal bounds
	position.x = clamp(position.x, margin, screen_width - margin)
	
	# Bounce off vertical boundaries
	if position.y <= margin:
		direction.y = abs(direction.y)
		position.y = margin
	elif position.y >= screen_height - margin:
		direction.y = -abs(direction.y)
		position.y = screen_height - margin

func move_zigzag(delta):
	position += direction * speed * delta
	
	# Change direction every second
	#if int(time_alive) % 2 == 0:
		#direction.x = abs(direction.x)
	#else:
		#direction.x = -abs(direction.x)
	
	# Keep within bounds
	if position.x <= margin:
		direction.x = abs(direction.x)
		position.x = margin
	elif position.x >= screen_width - margin:
		direction.x = -abs(direction.x)
		position.x = screen_width - margin
	
	if position.y <= margin:
		direction.y = abs(direction.y)
		position.y = margin
	elif position.y >= screen_height - margin:
		direction.y = -abs(direction.y)
		position.y = screen_height - margin

func _on_area_entered(area):
	if area.name == "laserArea":
		take_damage()

func take_damage():
	health -= 1
	if health <= 0:
		create_explosion()
		emit_signal("enemy_destroyed", score_value)
		queue_free()

func create_explosion():
	if explosion_scene:
		var explosion = explosion_scene.instantiate()
		explosion.global_position = global_position
		
		# Give explosion initial direction towards player area
		var player = get_tree().get_first_node_in_group("player")
		if player:
			var to_player = (player.global_position - global_position).normalized()
			explosion.direction = to_player + Vector2(randf_range(-0.3, 0.3), 0.5)
			explosion.direction = explosion.direction.normalized()
		
		get_tree().current_scene.add_child(explosion)
