class_name AttractionMenu
extends GameMenu

const CardScene = preload("res://Scenes/attraction_card.tscn")

var _slot := -1

@onready var _grid: Container = panel.get_node("MarginContainer/ScrollContainer/AttractionGrid")
@onready var _remove_button: Button = panel.get_node("RemoveButton")

func _ready() -> void:
	var close: Control = panel.get_node("CloseButton")
	close.pressed.connect(close_requested.emit)
	SaloonPage.dress(panel, "Attractions", close)
	SaloonPage.mount_board(_grid.get_parent().get_parent(), _grid.get_parent())
	_remove_button.pressed.connect(_on_remove_pressed)
	UIKit.style_button(_remove_button, 44)
	_remove_button.offset_top = -SaloonPage.BOARD_AREA.bottom - 100
	_remove_button.offset_bottom = -SaloonPage.BOARD_AREA.bottom - 10

## `context` is the index of the slot being filled.
func on_open(context: Variant) -> void:
	_slot = context
	_remove_button.visible = game.state.attractions[_slot] != null
	var below: int = SaloonPage.BOARD_AREA.bottom + SaloonPage.BOARD_PADDING + (120 if _remove_button.visible else 0)
	_grid.get_parent().get_parent().add_theme_constant_override("margin_bottom", below)
	for attraction in game.catalog.attractions:
		var card: AttractionCard = CardScene.instantiate()
		card.setup(attraction, game.assets.attraction(attraction),
			game.state.is_owned(attraction), game.state.slot_of(attraction) >= 0)
		card.selected.connect(_on_card_selected.bind(attraction))
		_grid.add_child(card)

func on_close() -> void:
	UIKit.clear(_grid)

func _on_card_selected(attraction: AttractionData) -> void:
	if game.state.is_owned(attraction):
		game.place_attraction(_slot, attraction)
	else:
		var can_afford := game.state.money >= attraction.price
		if not await AttractionPurchaseCheckMenu.ask_price(panel, attraction.price, can_afford):
			return
		game.buy_attraction(_slot, attraction)
	close_requested.emit()

func _on_remove_pressed() -> void:
	game.remove_attraction(_slot)
	close_requested.emit()
