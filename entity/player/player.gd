extends Node2D

var speed = 300
var directions = 0
var bullet_scene = preload("res://entity/bullets/bullet.tscn")
var shoot_timer = 0.0
var shoot_delay = 0.2
var health = 3
var max_health = 3
var invulnerable = false
var invulnerable_time = 1.5

signal bullet_fired(bullet_position)
signal player_damaged(damage)
signal player_died

func _ready():
	# Connect area detection for explosion collision
	if has_node("PlayerArea"):
		$PlayerArea.area_entered.connect(_on_area_entered)

func _process(delta):
	# Handle movement (only if not dead)
	if health > 0:
		if Input.is_action_pressed("move_left"):
			directions = -1
		elif Input.is_action_pressed("move_right"):
			directions = 1
		else:
			directions = 0
		
		position.x = clamp(position.x + directions * speed * delta, 25, 375)
		
		# Handle continuous shooting
		shoot_timer -= delta
		if shoot_timer <= 0:
			shoot_bullet()
			shoot_timer = shoot_delay

func shoot_bullet():
	if health <= 0:
		return
		
	var bullet = bullet_scene.instantiate()
	bullet.global_position = global_position + Vector2(0, -20)
	get_parent().add_child(bullet)
	emit_signal("bullet_fired", bullet.global_position)

func _on_area_entered(area):
	# Check if we hit an explosion or enemy
	if (area.name == "ExplosionArea" or area.name == "EnemyArea") and not invulnerable:
		take_damage(1)

func take_damage(damage_amount):
	if invulnerable or health <= 0:
		return
	
	health -= damage_amount
	emit_signal("player_damaged", damage_amount)
	
	print("Player hit by explosion! Health: ", health)
	
	if health <= 0:
		die()
	else:
		start_invulnerability()

func start_invulnerability():
	invulnerable = true
	
	# Visual feedback - blink effect
	var tween = create_tween()
	tween.set_loops(int(invulnerable_time * 5))  # Blink 5 times per second
	tween.tween_method(set_blink, 0.3, 1.0, 0.1)
	tween.tween_method(set_blink, 1.0, 0.3, 0.1)
	
	# End invulnerability
	await get_tree().create_timer(invulnerable_time).timeout
	invulnerable = false
	modulate = Color.WHITE

func set_blink(alpha_value):
	modulate = Color(1, 1, 1, alpha_value)

func die():
	health = 0
	print("Player destroyed by explosion!")
	emit_signal("player_died")
	
	# Death animation - fade out
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	await tween.finished
	
	queue_free()

func respawn():
	health = max_health
	invulnerable = false
	modulate = Color.WHITE
	position = Vector2(192, 575)  # Reset position
