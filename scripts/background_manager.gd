extends Node

@onready var game_manager: Node = $"../GameManager"

@export var bg_objs: Array[Sprite2D] = []
@export var speed: float = 1

func _process(delta: float) -> void:
	if game_manager.game_state == "active":
		for i in bg_objs.size():
			# Transform object
			if i < 4:
				bg_objs[i].position -= Vector2(speed * 0.666, 0)
			else:
				bg_objs[i].position -= Vector2(speed, 0)
			
			# Move object back to the right if off-screen
			if bg_objs[i].position.x < -2500:
				bg_objs[i].position += Vector2(bg_objs[i].get_rect().size.x * abs(bg_objs[i].scale.x) * 4, 0)
