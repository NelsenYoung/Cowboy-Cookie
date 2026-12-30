extends Control

@onready var picture: TextureRect = $PictureContainer/Picture
@onready var container: Control = $PictureContainer
@onready var frame: TextureRect = $Frame

func setup(icon: Texture2D) -> void:
	picture.texture = icon

func set_unlocked(unlocked: bool) -> void:
	container.visible = unlocked
	frame.visible = unlocked
