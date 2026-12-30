extends Node2D
class_name CharacterDisplay

var visit: Visit

var _texture: Texture2D

@onready var sprite: Sprite2D = $Sprite2D

func setup(p_visit: Visit, texture: Texture2D) -> void:
	visit = p_visit
	_texture = texture

func _ready() -> void:
	sprite.texture = _texture
	sprite.scale = AssetLibrary.canvas_scale(_texture)
