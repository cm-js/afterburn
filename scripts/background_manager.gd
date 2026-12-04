extends Node

@onready var game_manager: Node = $"../GameManager"

@export var bg_objs: Array[Sprite2D] = []

var speed = 3

func _process(delta: float) -> void:
	if game_manager.game_state == "active":
		for i in bg_objs.size():
			# Transform object
			bg_objs[i].position -= Vector2(speed, 0)
			
			# Move object back to the right if off-screen
			if bg_objs[i].position.x < -2500:
				bg_objs[i].position += Vector2(6400, 0)
