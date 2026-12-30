class_name WallGallery
extends Node
## The small framed pictures on the back wall, one per discovered character.

const PictureScene = preload("res://Scenes/wall_picture.tscn")

var _game: GameController
var _container: Container
var _pictures: Dictionary[CharacterData, Control] = {}

func _init(game: GameController, container: Container) -> void:
	_game = game
	_container = container

func _ready() -> void:
	for character in _game.catalog.characters:
		var picture := PictureScene.instantiate()
		_container.add_child(picture)
		picture.setup(_game.assets.icon(character))
		_pictures[character] = picture
	_game.state_replaced.connect(_bind_state)
	_bind_state()

func _bind_state() -> void:
	_game.state.records_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	for character in _pictures:
		_pictures[character].set_unlocked(_game.state.record_of(character).is_discovered())
