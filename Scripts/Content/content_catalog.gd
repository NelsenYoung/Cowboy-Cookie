class_name ContentCatalog
extends RefCounted
## All drinks, attractions and characters: the .tres files plus anything that can be
## derived from art files that have no .tres yet.

const DRINK_DIR := "res://Resources/drinks"
const ATTRACTION_DIR := "res://Resources/attractions"
const CHARACTER_DIR := "res://Resources/characters"

var drinks: Array[DrinkData] = []
var attractions: Array[AttractionData] = []
var characters: Array[CharacterData] = []

var _drinks: Dictionary[String, DrinkData] = {}
var _attractions: Dictionary[String, AttractionData] = {}
var _characters: Dictionary[String, CharacterData] = {}
## AttractionSlotData -> Array of the characters that can sit there.
var _seat_characters: Dictionary = {}
## Characters without a .tres are not on any drink's list, so every drink attracts them.
var _likes_every_drink: Dictionary[CharacterData, bool] = {}

func _init(assets: AssetLibrary) -> void:
	_load_resources()
	_add_attractions_from_art(assets)
	_build_seats()
	_add_characters_from_art(assets)

func find_drink(name: String) -> DrinkData:
	return _drinks.get(AssetNaming.key(name))

func find_attraction(name: String) -> AttractionData:
	return _attractions.get(AssetNaming.key(name))

func find_character(name: String) -> CharacterData:
	return _characters.get(AssetNaming.key(name))

func characters_for_seat(seat: AttractionSlotData) -> Array:
	return _seat_characters.get(seat, [])

## Characters that both fit the seat and are attracted by the drink.
func candidates(seat: AttractionSlotData, drink: DrinkData) -> Array[CharacterData]:
	var attracted := {}
	for character in drink.possible_chars:
		if character != null:
			attracted[find_character(character.char_name)] = true
	var result: Array[CharacterData] = []
	for character: CharacterData in characters_for_seat(seat):
		if attracted.has(character) or _likes_every_drink.has(character):
			result.append(character)
	return result

func _load_resources() -> void:
	# A deleted image should show the missing texture, not stop its .tres from loading.
	ResourceLoader.set_abort_on_missing_resources(false)
	for resource in _load_dir(DRINK_DIR):
		drinks.append(resource)
		_drinks[AssetNaming.key(resource.drink_name)] = resource
	for resource in _load_dir(ATTRACTION_DIR):
		attractions.append(resource)
		_attractions[AssetNaming.key(resource.attraction_name)] = resource
	for resource in _load_dir(CHARACTER_DIR):
		_register_character(resource)
	ResourceLoader.set_abort_on_missing_resources(true)
	drinks.sort_custom(func(a: DrinkData, b: DrinkData) -> bool: return a.price < b.price)
	attractions.sort_custom(func(a: AttractionData, b: AttractionData) -> bool: return a.price < b.price)
	characters.sort_custom(func(a: CharacterData, b: CharacterData) -> bool: return a.id < b.id)

func _register_character(character: CharacterData) -> void:
	characters.append(character)
	_characters[AssetNaming.key(character.char_name)] = character

func _build_seats() -> void:
	for attraction in attractions:
		for seat in attraction.slots:
			var sitters := []
			for listed in seat.possible_chars:
				# Some .tres files embed partial copies of a character; use the real one.
				var character := find_character(listed.char_name) if listed != null else null
				if character != null:
					sitters.append(character)
			_seat_characters[seat] = sitters

## New attraction art becomes buyable once at least one character has a pose for it.
func _add_attractions_from_art(assets: AssetLibrary) -> void:
	for display_name: String in assets.attraction_files:
		if find_attraction(display_name) != null:
			continue
		var seat_count := 0
		for pose in assets.pose_files:
			if AssetNaming.key(pose.owner) == AssetNaming.key(display_name):
				seat_count = maxi(seat_count, maxi(1, pose.seat))
		if seat_count == 0:
			continue
		var data := AttractionData.new()
		data.attraction_name = display_name
		data.price = GameConfig.AUTO_ATTRACTION_PRICE
		for i in seat_count:
			var seat := AttractionSlotData.new()
			seat.id = -1
			data.slots.append(seat)
		attractions.append(data)
		_attractions[AssetNaming.key(display_name)] = data

func _add_characters_from_art(assets: AssetLibrary) -> void:
	for pose in assets.pose_files:
		var attraction := find_attraction(pose.owner)
		if attraction == null or attraction.slots.is_empty():
			push_warning("Pose '%s' does not match any attraction" % pose.path)
			continue
		var character := find_character(pose.variant)
		if character == null:
			character = CharacterData.new()
			character.id = characters.size()
			character.char_name = pose.variant
			character.icon = load(pose.path)
			character.hit_rate = GameConfig.AUTO_HIT_RATE
			character.money_rate = GameConfig.AUTO_MONEY_RATE
			character.description = "A mysterious new customer."
			_register_character(character)
			_likes_every_drink[character] = true
		var already_seated := attraction.slots.any(
			func(seat: AttractionSlotData) -> bool: return character in characters_for_seat(seat))
		if not already_seated:
			var seat_number: int = pose.seat if pose.seat > 0 else attraction.slots.size()
			var index := clampi(seat_number, 1, attraction.slots.size()) - 1
			_seat_characters[attraction.slots[index]].append(character)

static func _load_dir(folder: String) -> Array[Resource]:
	var result: Array[Resource] = []
	for entry in ResourceLoader.list_directory(folder):
		var path := folder.path_join(entry)
		if entry.ends_with("/"):
			result.append_array(_load_dir(path.trim_suffix("/")))
		elif entry.ends_with(".tres"):
			var resource := load(path)
			if resource != null:
				result.append(resource)
	return result
