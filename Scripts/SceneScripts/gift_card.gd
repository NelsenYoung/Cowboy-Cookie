extends Control
class_name GiftCard

signal claimed

var _gift: Gift
var _icon: Texture2D

@onready var label: Label = $HBoxContainer/Label
@onready var icon: TextureRect = $HBoxContainer/TextureRect
@onready var name_label: Label = $NameLabel
var button: Button

func setup(gift: Gift, texture: Texture2D) -> void:
	_gift = gift
	_icon = texture

func _ready() -> void:
	SaloonStyle.apply(self)
	icon.texture = _icon
	name_label.text = _gift.character.char_name
	label.text = TrinketCatalog.name_for(_gift.character) if _gift.is_trinket else "$%d" % _gift.amount
	$TextureButton.visible = false  # A labelled button is clearer than the scene's red X.
	button = UIKit.button("Collect")
	UIKit.style_button(button, 36, Palette.LIGHT_WOOD)
	add_child(button)
	button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 28)
	button.pressed.connect(claimed.emit)
