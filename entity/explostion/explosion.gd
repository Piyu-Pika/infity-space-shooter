extends Node2D

var speed = 200
var direction = Vector2.DOWN
var damage = 1
var lifetime = 8.0  # Increased lifetime for straight movement
var screen_width = 400
var screen_height = 600

signal explosion_hit_player

func _ready():
	# Connect area detection for player collision
	if has_node("ExplosionArea"):
		$ExplosionArea.area_entered.connect(_on_area_entered)
	
	# Set random direction - mostly downward with some horizontal variation
	direction.x = randf_range(-0.8, 0.8)  # More horizontal variation
	direction.y = randf_range(0.5, 1.0)   # Always moving down
	speed = randf_range(120, 180)  # Slightly slower for better dodging
	
	# Normalize direction to maintain consistent speed
	direction = direction.normalized()
	
	# Auto-destroy after lifetime (backup)
	var timer = Timer.new()
	timer.wait_time = lifetime
	timer.one_shot = true
	timer.timeout.connect(queue_free)
	add_child(timer)
	timer.start()

func _process(delta):
	# Move explosion in straight line
	position += direction * speed * delta
	
	# Remove explosion when it exits the screen boundaries
	if position.y > screen_height + 50:  # Exit bottom
		queue_free()
	elif position.x < -50 or position.x > screen_width + 50:  # Exit sides
		queue_free()
	elif position.y < -50:  # Exit top (rare but possible)
		queue_free()

func _on_area_entered(area):
	# Check if we hit the player
	if area.name == "PlayerArea":
		var player = area.get_parent()
		if player.has_method("take_damage"):
			player.take_damage(damage)
			emit_signal("explosion_hit_player")
			queue_free()  # Explosion disappears after hitting player
