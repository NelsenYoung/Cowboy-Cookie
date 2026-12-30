class_name DrinkMenu
extends GameMenu

const CardScene = preload("res://Scenes/drink_card.tscn")

@onready var _grid: Container = panel.get_node("Panel/MarginContainer/ScrollContainer/AttractionGrid")

func _ready() -> void:
	var close: Control = panel.get_node("Panel/CloseButton")
	close.pressed.connect(close_requested.emit)
	SaloonPage.dress(panel.get_node("Panel"), "Drinks", close)
	SaloonPage.mount_board(_grid.get_parent().get_parent(), _grid.get_parent())

func on_open(_context: Variant) -> void:
	for drink in game.catalog.drinks:
		var card: DrinkCard = CardScene.instantiate()
		card.setup(drink, game.assets.drink_icon(drink))
		card.selected.connect(_on_card_selected.bind(drink))
		_grid.add_child(card)

func on_close() -> void:
	UIKit.clear(_grid)

func _on_card_selected(drink: DrinkData) -> void:
	if await AttractionPurchaseCheckMenu.ask_price(panel, drink.price, game.state.money >= drink.price):
		game.buy_drink(drink)
		close_requested.emit()
