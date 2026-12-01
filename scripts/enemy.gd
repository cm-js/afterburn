extends Area2D

# Specifies the enemy type. Only really used to calculate movement,
# POSSIBLY damage amt if health is added later
# VALID TYPES:
#    Border
#    Missile
#    Car
@export var enemyType: String
var speed
var dir

# Other scripts, to call functions if necessary
var game_manager
var player

func _ready() -> void:
	if enemyType == "Border": 
		game_manager = $"%Managers/GameManager"
	else:
		game_manager = get_parent()
		player = get_tree().root.get_node("Game").get_node("Player")
	
	# Initialise enemy by type
	if enemyType == "Missile":
		speed = 100
		dir = -1 if randfn(0.0, 1.0) < 0 else 1
		position = Vector2(dir * 1000, -(randi() % 1000))
	
	if enemyType == "Car":
		speed = 650
		dir = -1 if randfn(0.0, 1.0) < 0 else 1
		position = Vector2(dir * 1200, -60)

func _process(delta: float) -> void:
	if !game_manager.game_state == "active": return
	
	if enemyType == "Missile":
		# Constantly move towards the player,
		# slowly gaining speed
		global_position = global_position.move_toward(player.position, speed * delta)
		look_at(player.position)
		speed += 0.1
	
	if enemyType == "Car":
		# Moves really fast across the ground
		position += Vector2(speed * delta * -dir, 0)
		
		if (abs(position.x) > 1300):
			despawn()

func _on_body_entered(body: Node2D) -> void:
	print("Entered body on layer: " + str(body.collision_layer))
	if body.collision_layer == 1:
		game_manager.game_over()
	else:
		despawn()

func despawn() -> void:
	game_manager.score += 1
	queue_free()
