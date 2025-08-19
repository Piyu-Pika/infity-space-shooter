extends Node2D

var speed = 300
var bullet_scene = preload("res://entity/bullets/bullet.tscn")
var shoot_timer = 0.0
var shoot_delay = 0.15
var health = 3
var max_health = 3
var invulnerable = false
var invulnerable_time = 1.5

# Updated screen dimensions
var screen_width = 720   # Updated from 400
var screen_height = 1280 # Updated from 600

# Touch/Drag variables for Android
var is_dragging = false
var drag_start_pos = Vector2.ZERO
var touch_offset = Vector2.ZERO


signal bullet_fired(bullet_position)
signal player_damaged(damage)
signal player_died

func _ready():
	add_to_group("player")
	if has_node("PlayerArea"):
		$PlayerArea.area_entered.connect(_on_area_entered)

func _process(delta):
	if health <= 0:
		return
	
	# Handle keyboard movement for desktop testing
	handle_keyboard_movement(delta)
	
	# Handle automatic shooting
	shoot_timer -= delta
	if shoot_timer <= 0:
		shoot_bullet()
		shoot_timer = shoot_delay
		

func handle_movement(delta):
	# Check if we're on a mobile platform
	if is_mobile_platform():
		handle_touch_movement(delta)
	else:
		handle_keyboard_movement(delta)

func is_mobile_platform() -> bool:
	# Check if running on mobile platforms
	var os_name = OS.get_name()
	return os_name == "Android" or os_name == "iOS" or os_name == "Web"

func handle_keyboard_movement(delta):
	var move_delta = 0
	if Input.is_action_pressed("move_left"):
		move_delta = -1
	elif Input.is_action_pressed("move_right"):
		move_delta = 1
	
	if move_delta != 0:
		# Updated boundaries for new screen size
		position.x = clamp(position.x + move_delta * speed * delta, 50, 670)	
func handle_touch_movement(delta):
	# Mobile controls (touch/drag)
	# The position will be updated in the input events
	# Just clamp the position to screen bounds
	position.x = clamp(position.x, 25, 1265)

func _input(event):
	# Handle touch input
	if event is InputEventScreenTouch and event.pressed:
		move_to_touch_position(event.position)
	elif event is InputEventScreenDrag:
		move_to_touch_position(event.position)
		
func move_to_touch_position(touch_pos):
	# Convert screen touch to world position
	var viewport_size = get_viewport().get_visible_rect().size
	
	# Map touch X to world X coordinates
	var world_x = (touch_pos.x / viewport_size.x) * screen_width
	
	# Update player position with new boundaries
	position.x = clamp(world_x, 50, 670)

func handle_touch_input(event):
	if event.pressed:
		# Touch started
		is_dragging = true
		drag_start_pos = event.position
		
		# Calculate offset between touch point and player position
		var viewport_size = get_viewport().get_visible_rect().size
		var world_touch_pos = Vector2(
			(event.position.x / viewport_size.x) * screen_width,
			(event.position.y / viewport_size.y) * 600  # screen height
		)
		
		touch_offset = global_position - world_touch_pos
		print("Touch started at: ", event.position)
		
	else:
		# Touch released
		is_dragging = false
		print("Touch released")

func handle_drag_input(event):
	if is_dragging:
		# Convert screen coordinates to world coordinates
		var viewport_size = get_viewport().get_visible_rect().size
		var world_touch_pos = Vector2(
			(event.position.x / viewport_size.x) * screen_width,
			(event.position.y / viewport_size.y) * 600
		)
		
		# Update player position based on drag
		position.x = world_touch_pos.x + touch_offset.x
		
		# Clamp to screen bounds
		position.x = clamp(position.x, 25, 1215)

func handle_shooting(delta):
	# Automatic shooting for mobile-friendly gameplay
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
	if (area.name == "ExplosionArea" or area.name == "EnemyArea") and not invulnerable:
		take_damage(1)

func take_damage(damage_amount):
	if invulnerable or health <= 0:
		return
	
	health -= damage_amount
	emit_signal("player_damaged", damage_amount)
	
	print("Player hit! Health: ", health)
	
	if health <= 0:
		die()
	else:
		start_invulnerability()

func start_invulnerability():
	invulnerable = true
	
	# Visual feedback - blink effect
	var tween = create_tween()
	tween.set_loops(int(invulnerable_time * 5))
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
	print("Player destroyed!")
	emit_signal("player_died")
	
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.TRANSPARENT, 0.5)
	await tween.finished
	
	queue_free()

func respawn():
	health = max_health
	invulnerable = false
	is_dragging = false
	modulate = Color.WHITE
	position = Vector2(355,1217)
