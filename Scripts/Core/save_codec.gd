class_name SaveCodec
extends RefCounted
## Converts GameState to and from a plain Dictionary. Content is stored by name so that
## characters and attractions created from art files can be saved too.

const VERSION := 2

static func encode(state: GameState) -> Dictionary:
	var attractions := []
	for placed in state.attractions:
		attractions.append(_encode_attraction(placed) if placed != null else null)
	var gifts := []
	for gift: Gift in state.gifts.values():
		gifts.append({"character": gift.character.char_name, "amount": gift.amount, "trinket": gift.is_trinket})
	var records := {}
	for key in state.records:
		var record := state.records[key]
		records[key] = {"visits": record.visits, "last_seen": record.last_seen, "trinket": record.has_trinket}
	return {
		"version": VERSION,
		"sim_time": state.sim_time,
		"money": state.money,
		"drink": state.drink.drink_name if state.drink != null else "",
		"drink_placed_at": state.drink_placed_at,
		"attractions": attractions,
		"gifts": gifts,
		"purchased": state.purchased.keys(),
		"records": records,
	}

static func decode(data: Dictionary, catalog: ContentCatalog) -> GameState:
	if not data.has("version"):
		return LegacySave.decode(data, catalog)
	var state := GameState.new()
	state.sim_time = data.get("sim_time", 0.0)
	state.money = data.get("money", GameConfig.STARTING_MONEY)
	state.drink = catalog.find_drink(data.get("drink", ""))
	state.drink_placed_at = data.get("drink_placed_at", 0.0)
	for key: String in data.get("purchased", []):
		state.purchased[key] = true
	var saved_records: Dictionary = data.get("records", {})
	for key: String in saved_records:
		var record := CharacterRecord.new()
		record.visits = saved_records[key].visits
		record.last_seen = saved_records[key].last_seen
		record.has_trinket = saved_records[key].trinket
		state.records[key] = record
	for saved: Dictionary in data.get("gifts", []):
		var character := catalog.find_character(saved.character)
		if character != null:
			state.add_gift(Gift.new(character, saved.amount, saved.trinket))
	var saved_attractions: Array = data.get("attractions", [])
	for i in mini(saved_attractions.size(), state.attractions.size()):
		if saved_attractions[i] != null:
			state.attractions[i] = _decode_attraction(saved_attractions[i], catalog)
	return state

static func _encode_attraction(placed: PlacedAttraction) -> Dictionary:
	var visits := []
	for visit in placed.visits:
		visits.append(null if visit == null else {
			"character": visit.character.char_name,
			"arrival": visit.arrival,
			"departure": visit.departure,
			"lingered": visit.lingered,
		})
	return {"name": placed.data.attraction_name, "visits": visits}

static func _decode_attraction(saved: Dictionary, catalog: ContentCatalog) -> PlacedAttraction:
	var data := catalog.find_attraction(saved.name)
	if data == null:
		return null
	var placed := PlacedAttraction.new(data)
	for i in mini(saved.visits.size(), placed.visits.size()):
		var visit: Variant = saved.visits[i]
		if visit != null:
			var character := catalog.find_character(visit.character)
			if character != null:
				placed.visits[i] = Visit.new(character, visit.arrival, visit.departure, visit.lingered)
	return placed
