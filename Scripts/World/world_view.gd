class_name WorldView
extends Node
## Mirrors GameState into the saloon: attractions, characters and the bar.

const AttractionScene = preload("res://Scenes/AttractionDisplay.tscn")
const DrinkScene = preload("res://Scenes/DrinkDisplay.tscn")

enum DrinkStage { FULL, MID, EMPTY }

var _state: GameState
var _assets: AssetLibrary
var _attraction_parent: Node
var _drink_parent: Node
var _slot_positions: Array[Vector2]
var _displays: Array[AttractionDisplay] = []
var _drink_display: DrinkDisplay = null

func setup(assets: AssetLibrary, attraction_parent: Node, drink_parent: Node, slot_positions: Array[Vector2]) -> void:
	_assets = assets
	_attraction_parent = attraction_parent
	_drink_parent = drink_parent
	_slot_positions = slot_positions
	_displays.resize(slot_positions.size())

## Shows a different GameState, e.g. after loading or resetting.
func bind(state: GameState) -> void:
	_state = state
	state.attraction_changed.connect(_rebuild_slot)
	state.visitors_changed.connect(_refresh_visitors)
	state.drink_changed.connect(refresh_drink)
	for slot in _displays.size():
		_rebuild_slot(slot)
	refresh_drink()

func refresh_drink() -> void:
	if _state.drink == null:
		if _drink_display != null:
			_drink_display.queue_free()
			_drink_display = null
		return
	if _drink_display == null:
		_drink_display = DrinkScene.instantiate()
		_drink_parent.add_child(_drink_display)
	_drink_display.show_texture(_assets.drink(_state.drink, drink_stage(_state, Time.get_unix_time_from_system())))

static func drink_stage(state: GameState, now: float) -> DrinkStage:
	var remaining := state.drink_expires_at() - now
	if remaining <= 0.0:
		return DrinkStage.EMPTY
	return DrinkStage.FULL if remaining > state.drink.time / 2.0 else DrinkStage.MID

func _rebuild_slot(slot: int) -> void:
	if _displays[slot] != null:
		_displays[slot].queue_free()
		_displays[slot] = null
	var placed := _state.attractions[slot]
	if placed != null:
		var display: AttractionDisplay = AttractionScene.instantiate()
		display.setup(placed, _slot_positions[slot], _assets)
		_attraction_parent.add_child(display)
		_displays[slot] = display

func _refresh_visitors() -> void:
	for display in _displays:
		if display != null:
			display.refresh()
