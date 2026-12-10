extends Area2D

# Specifies the enemy type. Only really used to calculate movement
@export_enum ("Border", "Missile", "Car", "Drone") var enemyType
var speed
var dir
var despawning = false # For animations

# For drone movement
var targetPos
var t = 0
var stillTimer = 0
@export var DRONE_STILL_TIME: float = 5

# Other scripts, to call functions if necessary
var game_manager
var player

func _ready() -> void:
	if enemyType == 0: # Border is already in the game scene
		game_manager = $"%Managers/GameManager"
	else:
		game_manager = get_parent()
		player = get_tree().root.get_node("Game").get_node("Player")
	
	# Enemy-generic declaration(s)
	dir = -1 if randfn(0.0, 1.0) < 0 else 1
	
	# Initialise enemy by type
	if enemyType == 1: # Missile
		speed = 100
		position = Vector2(dir * 1000, -(randi() % 1000))
	
	if enemyType == 2: # Car
		speed = 650
		position = Vector2(dir * 1200, -60)
		
	if enemyType == 3: # Drone
		speed = 0.005 # Linear Interpolation SUCKS
		position = Vector2(dir * 1000, -(randi() % 1000))

func _process(delta: float) -> void:
	# Don't run if the game is inactive
	if !game_manager.game_state == "active": return
	# Don't run if the enemy is despawning 
	if despawning: return
	
	if enemyType == 1: # Missile
		# Constantly move towards the player, slowly gaining speed
		global_position = global_position.move_toward(player.position, speed * delta)
		look_at(player.position)
		speed += 0.04
	
	if enemyType == 2: # Car
		# Moves really fast across the ground
		position += Vector2(speed * delta * -dir, 0)
		
		# Despawn if the car is now off-screen
		if (abs(position.x) > 1300):
			despawn()
		
	if enemyType == 3: # Drone
		var refPos = Vector2(player.position)
		var side = -1 if randfn(0.0, 1.0) < 0 else 1
		stillTimer += delta
		
		# Reset the target position if too close to or too far from the player
		var distance = global_position.distance_to(player.global_position)
		if distance < 50 || distance > 300 || targetPos == null || stillTimer > DRONE_STILL_TIME:
			targetPos = Vector2(refPos.x + ((randi() % 200) * side), refPos.y - ((randi() % 100) + 50))
			if distance < 50: t = 0
			if distance < 400: speed = 0.001
			stillTimer = 0
		
		#    Time    Speed   Easing
		t += delta * speed * (sin(3.14 * t) + 1) 
		if t > 1: t = 1
		# Apply movement over time
		position = position.lerp(targetPos, t)



func _on_body_entered(body: Node2D) -> void:
	print("Entered body on layer: " + str(body.collision_layer))
	if body.collision_layer == 1: # The player's collision layer
		game_manager.game_over()
	else:
		despawn()

func _on_area_entered(area: Area2D) -> void:
	print("Entered area on layer: " + str(area.collision_layer))
	despawn() # Only areas can cause despawns


func despawn() -> void:
	despawning = true
	if enemyType == 1 || enemyType == 3:
		get_child(0).queue_free() # Remove the collider
		get_child(1).play("explode") # Play the animation
		await get_tree().create_timer(0.5).timeout # Let the anim play
	game_manager.points += 1
	queue_free()
