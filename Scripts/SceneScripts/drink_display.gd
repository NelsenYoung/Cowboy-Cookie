extends Node2D
class_name DrinkDisplay

var _texture: Texture2D

@onready var sprite: Sprite2D = $Sprite2D

## Safe to call before the node is ready, which happens when a save is loaded at startup.
func show_texture(texture: Texture2D) -> void:
	_texture = texture
	if is_node_ready():
		sprite.texture = texture

func _ready() -> void:
	sprite.texture = _texture
