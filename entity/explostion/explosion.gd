extends Node2D

var speed = 200
var direction = Vector2.DOWN
var damage = 1
var lifetime = 5.0  # How long explosion exists
var screen_width = 400
var screen_height = 600
var margin = 25

signal explosion_hit_player

func _ready():
	# Connect area detection for player collision
	if has_node("ExplosionArea"):
		$ExplosionArea.area_entered.connect(_on_area_entered)
	
	# Add random movement pattern
	direction.x = randf_range(-0.5, 0.5)  # Slight horizontal movement
	direction.y = randf_range(0.3, 1.0)   # Mostly downward
	speed = randf_range(150, 250)
	
	# Normalize direction
	direction = direction.normalized()
	
	# Auto-destroy after lifetime
	var timer = Timer.new()
	timer.wait_time = lifetime
	timer.one_shot = true
	timer.timeout.connect(queue_free)
	add_child(timer)
	timer.start()

func _process(delta):
	# Move explosion
	position += direction * speed * delta
	
	# Bounce off screen boundaries like enemies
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
	# Check if we hit the player
	if area.name == "PlayerArea":
		var player = area.get_parent()
		if player.has_method("take_damage"):
			player.take_damage(damage)
			emit_signal("explosion_hit_player")
			queue_free()  # Explosion disappears after hitting player
