extends Node2D
class_name AttractionSlotNode
## One seat. Keeps the displayed character in step with the Visit it is given.

const CharacterScene = preload("res://Scenes/CharacterDisplay.tscn")

var character: CharacterDisplay = null

func show_visit(visit: Visit, texture: Texture2D) -> void:
	if character != null:
		if character.visit == visit:
			return
		character.queue_free()
		character = null
	if visit != null:
		character = CharacterScene.instantiate()
		character.setup(visit, texture)
		add_child(character)
