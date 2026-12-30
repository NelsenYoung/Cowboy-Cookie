extends Control
class_name AttractionCard

signal selected

var _data: AttractionData
var _texture: Texture2D
var _owned: bool
var _placed: bool

@onready var icon: TextureRect = $IconContainer/Icon
@onready var name_label: Label = $Name
@onready var cost_label: Label = $CostContainer/Cost
@onready var shade: Panel = $Panel2
@onready var button: Button = $Button
@onready var placed_banner: Control = $ColorRect

func setup(data: AttractionData, texture: Texture2D, owned: bool, placed: bool) -> void:
	_data = data
	_texture = texture
	_owned = owned
	_placed = placed

func _ready() -> void:
	SaloonStyle.apply(self)
	icon.texture = _texture
	name_label.text = _data.attraction_name
	cost_label.text = "Owned" if _owned else "$%d" % _data.price
	name_label.add_theme_font_size_override("font_size", 34)
	placed_banner.visible = _placed
	placed_banner.position += Vector2(-20, -44)  # Over the picture, clear of the name.
	placed_banner.color = Color.TRANSPARENT  # The scene's straight-edged ribbon is redrawn by hand.
	var ribbon := Panel.new()
	ribbon.add_theme_stylebox_override("panel", WoodStyle.tag())
	ribbon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ribbon.show_behind_parent = true
	placed_banner.add_child(ribbon)
	shade.visible = false
	if _placed or not _owned:
		icon.modulate = Color(0.65, 0.65, 0.65)
		($Panel.get_theme_stylebox("panel") as WoodStyle).color = Palette.GREY_WOOD
	UIKit.style_price(cost_label)
	PressFeel.attach(button, self)
	button.pressed.connect(selected.emit)
