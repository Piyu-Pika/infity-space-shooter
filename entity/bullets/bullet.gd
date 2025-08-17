extends Node2D

var speed = 400
var direction = Vector2.UP

func _ready():
	# Connect collision detection
	$laserArea.area_entered.connect(_on_area_entered)

func _process(delta):
	position += direction * speed * delta
	
	# Remove bullet if it goes off screen
	if position.y < -50:
		queue_free()

func _on_area_entered(area):
	# Check if we hit an enemy
	if area.name == "EnemyArea":
		var enemy = area.get_parent()
		if enemy.has_method("take_damage"):
			enemy.take_damage()
		queue_free()
