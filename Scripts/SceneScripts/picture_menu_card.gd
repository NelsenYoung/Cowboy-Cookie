extends Panel
class_name PictureMenuCard
## A framed character in the album. Undiscovered characters stay blank.

signal selected

const Scene = preload("res://Scenes/picture_menu_card.tscn")

static func create(icon: Texture2D, unlocked: bool) -> PictureMenuCard:
	var card := Scene.instantiate()
	card.set_script(PictureMenuCard)
	card._setup(icon, unlocked)
	return card

func _setup(icon: Texture2D, unlocked: bool) -> void:
	var image: TextureRect = $CharacterImage
	image.texture = icon
	image.visible = unlocked
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 44)
	$ColorRect.color = Palette.LIGHT_WOOD if unlocked else Palette.DARK_WOOD
	if not unlocked:
		var unknown := UIKit.label("Not met\nyet", 34)
		unknown.modulate.a = 0.6
		unknown.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(unknown)
	var button: Button = $Button
	PressFeel.attach(button, self)
	button.disabled = not unlocked
	button.pressed.connect(selected.emit)
