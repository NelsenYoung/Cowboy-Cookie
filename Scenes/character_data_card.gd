extends Panel
## A character's page in the album: who they are, how often they visit and their trinket.
## Extends the layout in CharacterDataCard.tscn from code.

const CARD_SIZE := Vector2(620, 900)
const FRAME_SIDE := 230.0

@onready var card: Panel = $Panel
@onready var details: Control = $Panel/Control

func _ready() -> void:
	SaloonStyle.apply(self)
	add_theme_stylebox_override("panel", _dim_style())
	card.add_theme_stylebox_override("panel", WoodStyle.board())
	card.custom_minimum_size = CARD_SIZE
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	$Panel/CharacterPanel.add_theme_stylebox_override("panel", WoodStyle.paper())
	$Panel/DescriptionContainer/Panel.add_theme_stylebox_override("panel", WoodStyle.paper())
	$Panel/CharacterPanel.position = Vector2(62, 62)
	details.visible = false  # Replaced by the wrapping text in _add_details().
	var close: TextureButton = $Panel/CloseButton
	close.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, -6)
	close.pressed.connect(queue_free)
	var description: Control = $Panel/DescriptionContainer
	description.set_anchors_preset(Control.PRESET_TOP_LEFT)
	description.position = Vector2(85, 290)
	description.custom_minimum_size = Vector2.ZERO
	description.size = Vector2(450, 320)  # Its inner panel is 100 shorter.
	var text: RichTextLabel = $Panel/DescriptionContainer/Panel/RichTextLabel
	text.add_theme_color_override("default_color", Palette.LINE)
	text.add_theme_font_override("normal_font", UIKit.FONT)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.custom_minimum_size = Vector2.ZERO
	text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20)

func setup(character: CharacterData, record: CharacterRecord, assets: AssetLibrary) -> void:
	var portrait: TextureRect = $Panel/CharacterPanel/TextureRect
	portrait.texture = assets.icon(character)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	var description: RichTextLabel = $Panel/DescriptionContainer/Panel/RichTextLabel
	description.text = character.description
	_add_details(character, record)

	var trinket: Texture2D = assets.trinket(character) if record.has_trinket else null
	var caption := TrinketCatalog.name_for(character) if record.has_trinket else "Trinket"
	_add_frame(Vector2((CARD_SIZE.x - FRAME_SIDE) / 2.0, 560), caption, trinket, "Loyal customers\nleave a trinket")

func _add_details(character: CharacterData, record: CharacterRecord) -> void:
	var column := VBoxContainer.new()
	column.position = Vector2(278, 62)
	column.custom_minimum_size = Vector2(280, 200)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_child(UIKit.label(character.char_name, 44, true))
	column.add_child(UIKit.label("Visits: %d" % record.visits, 34))
	column.add_child(UIKit.label("Last seen: %s" % _format_date(record.last_seen), 34))
	card.add_child(column)

func _add_frame(at: Vector2, caption: String, texture: Texture2D, empty_text: String) -> void:
	var frame := PanelContainer.new()
	frame.position = at
	frame.custom_minimum_size = Vector2(FRAME_SIDE, FRAME_SIDE)
	frame.add_theme_stylebox_override("panel", WoodStyle.paper())
	if texture != null:
		frame.add_child(UIKit.picture(texture, FRAME_SIDE - 52))
	else:
		var hint := UIKit.label(empty_text, 26)
		UIKit.style_text(hint, 28, Palette.LINE)
		frame.add_child(hint)
	frame.get_theme_stylebox("panel").set_content_margin_all(26)
	card.add_child(frame)
	var title := UIKit.label(caption, 34)
	title.position = at + Vector2(0, FRAME_SIDE + 8)
	title.custom_minimum_size.x = FRAME_SIDE
	card.add_child(title)

static func _format_date(unix_time: float) -> String:
	var bias_minutes: int = Time.get_time_zone_from_system().bias
	var date := Time.get_date_dict_from_unix_time(int(unix_time) + bias_minutes * 60)
	return "%d/%d/%d" % [date.month, date.day, date.year]

static func _dim_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.6)
	return style
