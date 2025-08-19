extends Control

@onready var play_button = $Play

func _ready():
	print("Home screen loaded")
	
	# Make sure the button exists and connect it
	if play_button:
		print("Play button found - connecting signal")
		play_button.pressed.connect(_on_play_pressed)
		
		# Add hover effects
		play_button.mouse_entered.connect(_on_play_hover)
		play_button.mouse_exited.connect(_on_play_unhover)
	else:
		print("ERROR: Play button not found!")

func _on_play_pressed():
	print("Play button clicked! Starting game...")
	
	# Change to game scene
	var result = get_tree().change_scene_to_file("res://game_manager.tscn")
	if result != OK:
		print("ERROR: Could not load game scene!")

func _on_play_hover():
	print("Button hovered")
	# Scale up on hover
	var tween = create_tween()
	tween.tween_property(play_button, "scale", Vector2(1.1, 1.1), 0.2)

func _on_play_unhover():
	print("Button unhovered")
	# Scale back down
	var tween = create_tween()
	tween.tween_property(play_button, "scale", Vector2(1.0, 1.0), 0.2)

# Alternative input method
func _input(event):
	if event.is_action_pressed("ui_accept"):
		print("Enter key pressed - starting game")
		_on_play_pressed()
