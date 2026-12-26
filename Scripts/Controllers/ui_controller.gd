extends CanvasLayer

@onready var game_controller = $"../GameController"

@onready var slot_buttons_container = $AttractionSlotButtons
@onready var slot_buttons = slot_buttons_container.get_children()

@onready var attractions_menu = $AttractionMenu
@onready var attraction_grid = $AttractionMenu/MarginContainer/ScrollContainer/AttractionGrid
@onready var attraction_menu_close_button = $AttractionMenu/CloseButton
@onready var purchased_attractions = game_controller.purchased_attractions

@onready var drinks_menu = $DrinkMenu
@onready var drink_grid = $DrinkMenu/Panel/MarginContainer/ScrollContainer/AttractionGrid
@onready var drink_menu_close_button = $DrinkMenu/Panel/CloseButton

@onready var gifts_menu_button = $GiftsButton
@onready var gifts_menu = $GiftsMenu
@onready var gifts_vbox = $GiftsMenu/MarginContainer/ScrollContainer/VBoxContainer

@onready var back_wall_button = $WallPictures/Button

@onready var settings_button = $SettingsButton
@onready var settings_menu = $SettingsMenu
@onready var settings_menu_close_button = $SettingsMenu/CloseWindowButton
@onready var reset_button = $SettingsMenu/VBoxContainer/TextureButton

# ---------- START TUTORIAL CODE ---------- #
@onready var picture_menu = $PicturesMenu
@onready var picture_flow_box = $PicturesMenu/Control/MarginContainer/HScrollBar/VFlowContainer
var picture_menu_card = preload("res://Scenes/picture_menu_card.tscn")
# ---------- END TUTORIAL CODE ---------- #
var character_data_card = preload("res://Scenes/CharacterDataCard.tscn")

#@onready var tutorial_button = $TutorialMenu/TextureButton

@onready var money_label = $MoneyDisplay/MoneyLabel

signal attraction_card_selected(slot_idx: int, attraction: AttractionData)
signal attraction_purchase_requested(slot_indx: int, attraction: AttractionData)
signal attraction_removal_requested(slot_indx: int)
signal drink_card_selected(drink: DrinkData)
signal gift_claimed(idx: int, amount: int)
signal reset_confirmed()

var attraction_card = preload("res://Scenes/attraction_card.tscn")
var drink_card = preload("res://Scenes/drink_card.tscn")
var gift_card = preload("res://Scenes/gift_card.tscn")
var purchase_check_menu = preload("res://Scenes/purchase_check_menu.tscn")
var slot_idx = null

func _ready():
	var drink_slot = $DrinkSlotButton/SlotButton1
	drink_slot.pressed.connect(_on_drink_slot_pressed)
	gifts_menu_button.pressed.connect(_on_gifts_menu_button_pressed)
	
	var close_gifts_menu_button = $GiftsMenu/CloseButton
	close_gifts_menu_button.pressed.connect(_on_close_gifts_menu_button_pressed)
	
	attraction_menu_close_button.pressed.connect(close_attraction_menu)
	drink_menu_close_button.pressed.connect(close_drink_menu)
	for i in range(slot_buttons.size()):
		# We use the bind function here to pass extra data on a signal that does not normally have it
		# The button.pressed signal does not emit an index normally but in this case we need it, so we use bind
		slot_buttons[i].pressed.connect(_on_slot_button_pressed.bind(i))
	back_wall_button.pressed.connect(_on_back_wall_button_pressed)
	var close_button = picture_menu.get_child(2)
	close_button.pressed.connect(_on_picture_menu_close_button_pressed)
	
	settings_button.pressed.connect(_on_settings_button_pressed)
	settings_menu_close_button.pressed.connect(_on_close_settings_button_pressed)
	reset_button.pressed.connect(_on_reset_button_pressed)

func _on_settings_button_pressed():
	settings_menu.visible = true

func _on_close_settings_button_pressed():
	settings_menu.visible = false

#func _close_tutorial_menu():
	#var tutorial_panel = $TutorialMenu
	#tutorial_panel.visible = false
#
#func _open_tutorial_menu():
	#var tutorial_panel = $TutorialMenu
	#tutorial_panel.visible = true

# ---------- START TUTORIAL CODE ---------- #

func fade_out():
	var blackout_rect = $BlackOut
	blackout_rect.visible = true
	var animation_player: AnimationPlayer = $AnimationPlayer
	animation_player.play("fade_out")
	await animation_player.animation_finished

func fade_in():
	var blackout_rect = $BlackOut
	var animation_player: AnimationPlayer = $AnimationPlayer
	animation_player.play("fade_in")
	await animation_player.animation_finished
	blackout_rect.visible = false

func pull_up():
	var animation_player: AnimationPlayer = $AnimationPlayer
	animation_player.play("pull_up")
	await animation_player.animation_finished

func pull_down():
	var animation_player: AnimationPlayer = $AnimationPlayer
	animation_player.play("pull_down")
	await animation_player.animation_finished

func pull_up_attr():
	var animation_player: AnimationPlayer = $AnimationPlayer
	animation_player.play("pull_up_attr")
	await animation_player.animation_finished

func pull_down_attr():
	var animation_player: AnimationPlayer = $AnimationPlayer
	animation_player.play("pull_down_attr")
	await animation_player.animation_finished

func _on_back_wall_button_pressed():
	
	# Fade out Animation
	await fade_out()
	
	print("back wall button pressed")
	picture_menu.visible = true
	var chars = game_controller.all_visited_chars
	var char_order = game_controller.all_chars_order
	for char in char_order:
		var menu_card = picture_menu_card.instantiate()
		picture_flow_box.add_child(menu_card)
		if chars[char.id]:
			menu_card.get_child(1).texture = char.icon
			menu_card.get_child(3).pressed.connect(_on_character_picture_pressed.bind(char))
		else:
			menu_card.get_child(1).visible = false
	await fade_in()
	
func _on_picture_menu_close_button_pressed():
	await fade_out()
	for obj in picture_flow_box.get_children():
		obj.queue_free()
	picture_menu.visible = false
	await fade_in()
	
# ---------- END TUTORIAL CODE ---------- #

func _on_character_picture_pressed(char: CharacterData):
	var data_card = character_data_card.instantiate()
	picture_menu.add_child(data_card)
	data_card.setup(char)
	data_card.get_child(0).get_child(3).pressed.connect(_close_char_data_card.bind(data_card))

func _close_char_data_card(data_card):
	data_card.queue_free()

func _on_gifts_menu_button_pressed() -> void:
	await fade_out()
	gifts_menu.visible = true
	
	var gifts = game_controller.unclaimed_gifts
	for key in gifts:
		var char = gifts[key][0]
		var amount = gifts[key][1]
		var card = gift_card.instantiate()
		print(char, amount)
		card.setup(char, amount)
		gifts_vbox.add_child(card)
		var child_button = card.get_child(2)
		child_button.pressed.connect(_on_gift_claimed.bind(card, key, amount))
	await fade_in()

func _on_gift_claimed(card: GiftCard, key: int, amount: int):
	gift_claimed.emit(key, amount)
	card.queue_free()

func _on_close_gifts_menu_button_pressed():
	await fade_out()
	gifts_menu.visible = false
	for child in gifts_vbox.get_children():
		child.queue_free()
	await fade_in()

func update_money_label(updated_value: int):
	money_label.text = "$%d" % updated_value

func _on_drink_slot_pressed() -> void:
	var drinks = load_drinks_from_dir()
	populate_drink_menu(drinks)
	drinks_menu.visible = true
	await pull_up()
	return

func load_drinks_from_dir() -> Array[DrinkData]:
	var drinks: Array[DrinkData] = []
	var dir_name = "res://Resources/drinks/"
	var dir = DirAccess.open(dir_name)
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if file_name.ends_with(".tres") or file_name.ends_with(".tres.remap"):
			if file_name.ends_with(".remap"):
				file_name = file_name.left(-6)
			var drink = load(dir_name + file_name)
			drinks.append(drink)
		file_name = dir.get_next()
	dir.list_dir_end()
	return drinks

func populate_drink_menu(drink_data: Array[DrinkData]) -> void:
	for drink in drink_data:
		var card = drink_card.instantiate()
		card.setup(drink)
		drink_grid.add_child(card)
		card.get_child(4).pressed.connect(_on_drink_purchase_request.bind(drink))
	return

func _on_drink_purchase_request(drink: DrinkData):
	var check_menu = purchase_check_menu.instantiate()
	drinks_menu.add_child(check_menu)
	check_menu.setup(drink.price)
	
	if game_controller.money >= drink.price:
		check_menu.get_child(1).get_child(2).get_child(0).pressed.connect(_on_drink_card_selected.bind(drink, check_menu))
	else:
		check_menu.get_child(1).get_child(2).get_child(0).text = "Not Enough"
	check_menu.get_child(1).get_child(2).get_child(1).pressed.connect(_on_purchase_declined.bind(check_menu))

func _on_drink_card_selected(drink: DrinkData, check_menu):
	check_menu.queue_free()
	drink_card_selected.emit(drink)
	close_drink_menu()

func close_drink_menu():
	await pull_down()
	drinks_menu.visible = false
	slot_idx = null
	for child in drink_grid.get_children():
		child.queue_free()

func _on_slot_button_pressed(slot_index: int):
	slot_idx = slot_index
	var attractions = load_attractions_from_dir()
	populate_attraction_menu(attractions)
	
	var remove_attraction_button = $AttractionMenu/RemoveButton
	remove_attraction_button.pressed.connect(_on_remove_attraction_button_pressed.bind(slot_index))
	
	attractions_menu.visible = true
	await pull_up_attr()
	# print("Slot ", slot_idx, " Pressed!")
	
func load_attractions_from_dir() -> Array[AttractionData]:
	var attractions: Array[AttractionData] = []
	var dir_name = "res://Resources/attractions/"
	var dir = DirAccess.open(dir_name)
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if file_name.ends_with(".tres") or file_name.ends_with(".tres.remap"):
			if file_name.ends_with(".remap"):
				file_name = file_name.left(-6)
			var attraction = load(dir_name + file_name)
			attractions.append(attraction)
		file_name = dir.get_next()
	dir.list_dir_end()
	return attractions
	
func populate_attraction_menu(attraction_data: Array[AttractionData]) -> void:
	if slot_idx == null:
		push_error("Slot index is null!")
		attractions_menu.visible = false
		return
	
	for attraction in attraction_data:
		var card = attraction_card.instantiate()
		card.setup(attraction)
		attraction_grid.add_child(card)
		if attraction not in purchased_attractions:
			var panel = card.get_child(4)
			var style = panel.get_theme_stylebox("panel").duplicate()
			style.bg_color.a = 0.5  # 50% transparent
			panel.add_theme_stylebox_override("panel", style)
			card.get_child(5).pressed.connect(_on_locked_attraction_selected.bind(slot_idx, attraction))
		else:
			var placed_attractions = game_controller.attractions
			for attr_display in placed_attractions:
				if attr_display != null and attraction == attr_display.data:
					card.get_child(6).visible = true
					var panel = card.get_child(4)
					var style = panel.get_theme_stylebox("panel").duplicate()
					style.bg_color.a = 0.5  # 50% transparent
					panel.add_theme_stylebox_override("panel", style)
			card.get_child(5).pressed.connect(_on_attraction_card_selected.bind(slot_idx, attraction))
	return

func _on_attraction_card_selected(slot_index: int, attraction: AttractionData):
	attraction_card_selected.emit(slot_index, attraction)
	close_attraction_menu()

func _on_remove_attraction_button_pressed(slot_index: int):
	attraction_removal_requested.emit(slot_index)
	close_attraction_menu()
	pass

func _on_locked_attraction_selected(slot_idx: int, attraction: AttractionData):
	var check_menu = purchase_check_menu.instantiate()
	attractions_menu.add_child(check_menu)
	check_menu.setup(attraction.price)
	if game_controller.money >= attraction.price:
		check_menu.get_child(1).get_child(2).get_child(0).pressed.connect(_on_purchase_requested.bind(slot_idx, attraction, check_menu))
	else:
		check_menu.get_child(1).get_child(2).get_child(0).text = "Not Enough"
	check_menu.get_child(1).get_child(2).get_child(1).pressed.connect(_on_purchase_declined.bind(check_menu))

func _on_purchase_requested(slot_idx: int, attraction: AttractionData, check_menu):
	check_menu.queue_free()
	attraction_purchase_requested.emit(slot_idx, attraction)
	close_attraction_menu()

func _on_purchase_declined(check_menu):
	check_menu.queue_free()

func close_attraction_menu():
	await pull_down_attr()
	attractions_menu.visible = false
	slot_idx = null
	for child in attraction_grid.get_children():
		child.queue_free()
	
	var remove_attraction_button = $AttractionMenu/RemoveButton
	remove_attraction_button.pressed.disconnect(_on_remove_attraction_button_pressed)

# <----------    RESET BUTTON    ---------->
func _on_reset_button_pressed():
	reset_confirmed.emit()
	settings_menu.visible = false
