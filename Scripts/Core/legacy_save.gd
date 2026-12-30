class_name LegacySave
extends RefCounted
## Reads saves written before SaveCodec had a version number, which stored resource paths.

static func decode(data: Dictionary, catalog: ContentCatalog) -> GameState:
	var state := GameState.new()
	state.sim_time = data.get("last_login_time", 0.0)
	state.money = data.get("money", GameConfig.STARTING_MONEY)

	var drink := _load(data.get("drink")) as DrinkData
	if drink != null:
		state.drink = catalog.find_drink(drink.drink_name)
		state.drink_placed_at = data.get("drink_time_placed", 0.0)

	for saved: Dictionary in data.get("purchased_attractions", []):
		var attraction := _load(saved.attraction) as AttractionData
		if attraction != null:
			state.own(attraction)

	var paths: Array = data.get("attractions", [])
	for i in mini(paths.size(), state.attractions.size()):
		var attraction := _load(paths[i]) as AttractionData
		if attraction != null:
			state.attractions[i] = PlacedAttraction.new(catalog.find_attraction(attraction.attraction_name))

	var visited: Array = data.get("all_visited_chars", [])
	for character in catalog.characters:
		if character.id < visited.size() and visited[character.id] == true:
			state.record_visit(character, state.sim_time)

	for saved: Dictionary in data.get("characters", []):
		_seat(state, catalog, saved)
	for saved: Dictionary in data.get("unclaimed_gifts", []):
		var character := _character(saved.char, catalog)
		if character != null:
			state.add_gift(Gift.new(character, saved.amount))
	return state

## The old seat indexes depended on node order, so use any free seat that fits instead.
static func _seat(state: GameState, catalog: ContentCatalog, saved: Dictionary) -> void:
	var character := _character(saved.char, catalog)
	if character == null or state.is_present(character):
		return
	for placed in state.attractions:
		if placed == null:
			continue
		for i in placed.visits.size():
			if placed.visits[i] == null and character in catalog.characters_for_seat(placed.data.slots[i]):
				placed.visits[i] = Visit.new(character, saved.arrival, saved.departure)
				return

static func _character(path: Variant, catalog: ContentCatalog) -> CharacterData:
	var character := _load(path) as CharacterData
	return catalog.find_character(character.char_name) if character != null else null

static func _load(path: Variant) -> Resource:
	if not path is String or path == "":
		return null
	if "::" in path:  # A resource embedded in another file; the catalog keeps those cached.
		return load(path) if ResourceLoader.has_cached(path) else null
	return load(path) if ResourceLoader.exists(path) else null
