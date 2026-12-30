class_name GiftsMenu
extends GameMenu

const CardScene = preload("res://Scenes/gift_card.tscn")

@onready var _list: Container = panel.get_node("MarginContainer/ScrollContainer/VBoxContainer")

func _ready() -> void:
	transition = Transition.FADE
	var close: Control = panel.get_node("CloseButton")
	close.pressed.connect(close_requested.emit)
	SaloonPage.dress(panel, "Gifts", close)
	SaloonPage.mount_board(_list.get_parent().get_parent(), _list.get_parent())

func on_open(_context: Variant) -> void:
	for id in game.state.gifts:
		var gift := game.state.gifts[id]
		var card: GiftCard = CardScene.instantiate()
		card.setup(gift, game.assets.trinket(gift.character) if gift.is_trinket else game.assets.icon(gift.character))
		card.claimed.connect(_on_claimed.bind(card, id))
		_list.add_child(card)
	if game.state.gifts.is_empty():
		var empty := UIKit.label("No gifts yet. Customers leave them when they go home.", 40, true)
		empty.custom_minimum_size.x = 540
		_list.add_child(empty)

func on_close() -> void:
	UIKit.clear(_list)

func _on_claimed(card: GiftCard, id: int) -> void:
	card.queue_free()
	game.claim_gift(id)
