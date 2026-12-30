extends Node2D
class_name AttractionDisplay
## Draws one placed attraction and the characters sitting at it.

const SlotScene = preload("res://Scenes/AttractionSlotNode.tscn")
## From the corner of a slot button to the centre of the attraction above it.
const SLOT_OFFSET := Vector2(128, -128)

var placed: PlacedAttraction
var slot_nodes: Array[AttractionSlotNode] = []

var _assets: AssetLibrary

@onready var sprite: Sprite2D = $Sprite2D

func setup(p_placed: PlacedAttraction, slot_position: Vector2, assets: AssetLibrary) -> void:
	placed = p_placed
	_assets = assets
	position = slot_position + SLOT_OFFSET

func _ready() -> void:
	sprite.texture = _assets.attraction(placed.data)
	sprite.scale = AssetLibrary.canvas_scale(sprite.texture)
	for seat in placed.visits.size():
		var slot_node: AttractionSlotNode = SlotScene.instantiate()
		add_child(slot_node)
		slot_nodes.append(slot_node)
	refresh()

func refresh() -> void:
	for seat in slot_nodes.size():
		var visit := placed.visits[seat]
		var texture := _assets.pose(placed.data, placed.data.slots[seat], visit.character) if visit != null else null
		slot_nodes[seat].show_visit(visit, texture)
