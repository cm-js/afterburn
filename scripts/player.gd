extends CharacterBody2D
@onready var animated_sprite = $AnimatedSprite2D

const SPEED = 300.0
const JUMP_VELOCITY = -450.0
var doubleJumped = false
@export var HOVER_TIME: float = 1.2
var hoverCooldown = HOVER_TIME

@onready var game_manager = $"%Managers/GameManager"
@onready var ground_manager = $"%Managers/GroundManager"

func _physics_process(delta: float) -> void:
	# Don't run physics calculations if the game isn't active
	if (game_manager.game_state != "active"): return
	
	# Add the gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump if any jump key is pressed and jumping is allowed
	if Input.is_action_just_pressed("jump") and (is_on_floor() || !doubleJumped):
		velocity.y = JUMP_VELOCITY
		doubleJumped = true
	
	# Let the player hover if having already double jumped
	# and is holding the jump key
	if Input.is_action_pressed("jump") && (floor(velocity.y / 20) == 0 || hoverCooldown < HOVER_TIME):
		hoverCooldown -= delta
		if (hoverCooldown > 0 && doubleJumped): velocity.y = 0
	
	# Get input direction
	var direction = Input.get_axis("move_left", "move_right")
	
	# Sprite direction handling
	if direction > 0:
		animated_sprite.play("move_R")
	elif direction < 0:
		animated_sprite.play("move_L")
	elif direction == 0:
		animated_sprite.play("idle")

	# Handle movement
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	# Handle on-floor functions
	if is_on_floor():
		if doubleJumped:
			doubleJumped = false
		hoverCooldown = HOVER_TIME
		
		# Only runs if "touching the ground" above y = 0 (platforms)
		if position.y < -100:
			position -= Vector2(ground_manager.speed, 0)

	move_and_slide()
