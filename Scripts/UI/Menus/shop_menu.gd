class_name ShopMenu
extends GameMenu
## Sells in-game money through whatever StoreProvider the game was given.

var _buttons: Array[Button] = []
var _notice: Label

func _init(p_game: GameController) -> void:
	super(p_game, UIKit.page())

func _ready() -> void:
	var close := UIKit.close_button()
	close.pressed.connect(close_requested.emit)
	panel.add_child(close)
	SaloonPage.dress(panel, "Shop", close)
	var column := UIKit.board_column(panel)
	for pack: Dictionary in StoreProvider.PACKS:
		column.add_child(_pack_card(pack))
	_notice = UIKit.label("", 32)
	column.add_child(_notice)

func on_open(_context: Variant) -> void:
	_notice.text = game.store.notice()
	_set_enabled(game.store.is_available())

func _pack_card(pack: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(560, 160)
	card.add_theme_stylebox_override("panel", WoodStyle.card())
	var row := HBoxContainer.new()
	card.add_child(row)
	row.add_child(UIKit.picture(preload("res://Assets/UI/Money Icon.png"), 96))
	var info := UIKit.label("%s\n+$%d" % [pack.name, pack.coins], 40)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	var buy := UIKit.button(pack.price)
	UIKit.style_button(buy, 40, Palette.LIGHT_WOOD)
	buy.custom_minimum_size = Vector2(160, 90)
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buy.pressed.connect(_on_buy_pressed.bind(pack))
	row.add_child(buy)
	_buttons.append(buy)
	return card

func _on_buy_pressed(pack: Dictionary) -> void:
	_set_enabled(false)
	var bought := await game.buy_coins(pack)
	_notice.text = "Added $%d" % pack.coins if bought else "Purchase did not go through."
	_set_enabled(game.store.is_available())

func _set_enabled(enabled: bool) -> void:
	for button in _buttons:
		button.disabled = not enabled
