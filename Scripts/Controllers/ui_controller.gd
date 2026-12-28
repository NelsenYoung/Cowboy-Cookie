class_name UIController
extends CanvasLayer
## Creates the UI pieces and connects them. Behaviour lives in the pieces themselves.

@onready var game: GameController = $"../GameController"
@onready var _drink_button: Button = $DrinkSlotButton/SlotButton1
@onready var _album_button: Button = $WallPictures/Button

var hud: Hud
var menus := MenuManager.new()
var tutorial := TutorialOverlay.new(menus)
var slot_spots: SlotSpots
var ads := AdService.new()

var _tutorial_active := false

var attraction_menu: AttractionMenu
var drink_menu: DrinkMenu
var gifts_menu: GiftsMenu
var album_menu: AlbumMenu
var settings_menu: SettingsMenu
var shop_menu: ShopMenu
var main_menu: MainMenu
var gifts_tile: Control

func _ready() -> void:
	hud = Hud.new(game, self)
	add_child(hud)
	add_child(WallGallery.new(game, $WallPictures/MarginContainer/VFlowContainer))
	slot_spots = SlotSpots.new(game, $AttractionSlotButtons)
	add_child(slot_spots)
	add_child(menus)
	_create_menus()
	add_child(tutorial)
	move_child($BlackOut, -1)
	menus.setup($BlackOut)
	UIKit.make_invisible(_drink_button)
	UIKit.make_invisible(_album_button)
	_connect_signals()

func play_tutorial() -> void:
	if _tutorial_active:
		return
	_tutorial_active = true
	if menus.current != null:
		await menus.close()
	await tutorial.play(TutorialScript.build(self))
	_tutorial_active = false

func slot_button(slot: int) -> Control:
	return slot_spots.button_at(slot)

func drink_button() -> Control:
	return _drink_button

func album_button() -> Control:
	return _album_button

func _create_menus() -> void:
	attraction_menu = AttractionMenu.new(game, $AttractionMenu)
	drink_menu = DrinkMenu.new(game, $DrinkMenu)
	gifts_menu = GiftsMenu.new(game, $GiftsMenu)
	album_menu = AlbumMenu.new(game, $PicturesMenu)
	settings_menu = SettingsMenu.new(game, $SettingsMenu)
	shop_menu = ShopMenu.new(game)
	main_menu = MainMenu.new(game)
	for menu: GameMenu in [shop_menu, main_menu]:
		add_child(menu.panel)
		move_child(menu.panel, hud.money_tag.get_index())  # Money stays readable on top.
	for menu: GameMenu in [attraction_menu, drink_menu, gifts_menu, album_menu, settings_menu]:
		SaloonStyle.apply(menu.panel)
		menus.register(menu)
	menus.register(shop_menu)
	menus.register(main_menu)

	var donut := UIKit.crop(preload("res://Assets/Donut Don.png"), Rect2(45, 40, 165, 175))
	var jawbreaker := UIKit.crop(preload("res://Assets/Jawbreaker Joe.png"), Rect2(40, 41, 165, 175))
	main_menu.add_entry("Drinks", game.assets.drink_icon(game.catalog.drinks[0]), drink_menu)
	gifts_tile = main_menu.add_entry("Gifts", preload("res://Assets/UI/Coin Icon(Silver).png"), gifts_menu)
	main_menu.add_entry("Characters", donut, album_menu)
	main_menu.add_entry("Shop", preload("res://Assets/UI/Money Icon.png"), shop_menu)
	main_menu.add_entry("Settings", jawbreaker, settings_menu)
	main_menu.add_close_entry()

func _connect_signals() -> void:
	slot_spots.pressed.connect(func(slot: int) -> void: _open(attraction_menu, slot))
	_drink_button.pressed.connect(_open.bind(drink_menu))
	_album_button.pressed.connect(_open.bind(album_menu))
	hud.gifts_pressed.connect(_open.bind(gifts_menu))
	hud.menu_pressed.connect(_open.bind(main_menu))
	main_menu.chosen.connect(menus.switch_to)
	menus.opening.connect(func(_menu: GameMenu) -> void: hud.set_buttons_visible(false))
	menus.closed.connect(func(_menu: GameMenu) -> void: _return_to_room())
	settings_menu.tutorial_requested.connect(play_tutorial)
	game.player_acted.connect(ads.record_action)
	game.state_replaced.connect(ads.reset)

func _open(menu: GameMenu, context: Variant = null) -> void:
	if not menus.is_idle():
		return
	ads.record_action()
	menus.open(menu, context)

func _return_to_room() -> void:
	hud.set_buttons_visible(true)
	if not _tutorial_active:
		ads.show_if_due(self)
