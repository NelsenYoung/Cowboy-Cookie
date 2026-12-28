extends Node
## Run headless: godot --headless --path . tests/test_scene.tscn
## Exits with code 1 if any check fails. Never touches the real save.

const TEST_SAVE := "user://test_savegame.save"
const NOW := 1_800_000_000.0

var _assets := AssetLibrary.new()
var _catalog := ContentCatalog.new(_assets)
var _failures := 0
var _checks := 0

func _ready() -> void:
	for method in get_method_list():
		if method.name.begins_with("test_"):
			print(method.name)
			call(method.name)
	print("%d checks, %d failures" % [_checks, _failures])
	get_tree().quit(1 if _failures > 0 else 0)

func check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("  FAILED: ", message)

# --- Helpers ---

func _state_with(attraction := "Table", drink := "Whole Milk") -> GameState:
	var state := GameState.new()
	state.sim_time = NOW
	state.set_attraction(0, PlacedAttraction.new(_catalog.find_attraction(attraction)))
	state.place_drink(_catalog.find_drink(drink), NOW)
	return state

func _simulation(state: GameState, random_seed := 1) -> VisitorSimulation:
	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed
	return VisitorSimulation.new(state, _catalog, rng)

# --- Content and assets ---

func test_names_match_despite_spelling() -> void:
	check(AssetNaming.key("Adam S. Apple") == AssetNaming.key("Adam S Apple"), "punctuation ignored")
	check(AssetNaming.key("Otto Reo") == AssetNaming.key("Otto Reno"), "alias applied")
	var parsed := AssetNaming.parse_variant("Poker Table(Banana Bob) 2.png")
	check(parsed.owner == "Poker Table" and parsed.variant == "Banana Bob" and parsed.seat == 2, "seat suffix")
	check(AssetNaming.parse_variant("Table.png").is_empty(), "no brackets")

func test_catalog_loads_existing_content() -> void:
	check(_catalog.characters.size() == 15, "15 characters, got %d" % _catalog.characters.size())
	check(_catalog.attractions.size() == 6, "6 attractions, got %d" % _catalog.attractions.size())
	check(_catalog.drinks.size() == 3, "3 drinks")

func test_every_seat_has_art_for_every_character() -> void:
	for attraction in _catalog.attractions:
		for seat in attraction.slots:
			check(not _catalog.characters_for_seat(seat).is_empty(), "%s has sitters" % attraction.attraction_name)
			for character: CharacterData in _catalog.characters_for_seat(seat):
				check(_assets.pose(attraction, seat, character) != AssetLibrary.missing_texture(),
					"%s at %s" % [character.char_name, attraction.attraction_name])

func test_missing_art_uses_placeholder() -> void:
	var character := CharacterData.new()
	character.char_name = "Nobody"
	check(_assets.icon(character) == AssetLibrary.missing_texture(), "icon")
	check(_assets.trinket(character) == AssetLibrary.missing_texture(), "trinket")

func test_new_art_creates_content() -> void:
	var assets := AssetLibrary.new()
	var image := "res://Assets/Table.png"
	assets.attraction_files["Jukebox"] = image
	assets.pose_files.append({"owner": "Jukebox", "variant": "Banana Bob", "seat": 2, "path": image})
	assets.pose_files.append({"owner": "Table", "variant": "Donut Don", "seat": 0, "path": image})
	var catalog := ContentCatalog.new(assets)
	var jukebox := catalog.find_attraction("Jukebox")
	var bob := catalog.find_character("Banana Bob")
	check(jukebox != null and jukebox.slots.size() == 2, "attraction with two seats")
	check(bob != null and bob in catalog.candidates(jukebox.slots[1], catalog.find_drink("Milk")), "new character can visit")
	check(catalog.find_character("Donut Don") in catalog.characters_for_seat(catalog.find_attraction("Table").slots[0]),
		"existing character gains a seat")
	check(catalog.find_attraction("Barstools") == null, "art without poses is not sold")

# --- Simulation ---

func test_nobody_comes_without_a_drink() -> void:
	var state := _state_with()
	state.drink = null
	_simulation(state).advance(NOW + 36000)
	check(state.active_visits().is_empty() and state.gifts.is_empty(), "empty saloon")

func test_customers_arrive_live() -> void:
	var state := _state_with()
	var simulation := _simulation(state)
	var time := NOW
	while state.active_visits().is_empty() and time < NOW + 3600:
		time += 5.02
		simulation.advance(time)
	check(state.active_visits().size() == 1, "someone arrived")
	var visit := state.active_visits()[0]
	var stay := visit.departure - visit.arrival
	check(stay >= GameConfig.MIN_STAY and stay <= GameConfig.MAX_STAY, "stay length %d" % stay)

func test_guests_wait_for_returning_player() -> void:
	for random_seed in 20:
		var state := _state_with("Table", "Milk")
		var simulation := _simulation(state, random_seed)
		var back := NOW + 8 * 3600
		simulation.advance(back)
		if state.records.is_empty():
			continue
		check(state.active_visits().size() == 1, "guest visible after 8 hours")
		simulation.advance(back + 30)
		check(state.active_visits().size() == 1, "still there 30s later")
		for i in 12:
			simulation.advance(back + 30 * (i + 2))
		check(state.active_visits().is_empty(), "leaves after lingering")
		var again := _simulation(state, random_seed)
		again.advance(back + 90000)
		check(state.active_visits().is_empty(), "does not come back without a drink")

func test_no_duplicate_characters() -> void:
	var state := _state_with("Poker Table", "Half and Half")
	state.set_attraction(1, PlacedAttraction.new(_catalog.find_attraction("Table")))
	var simulation := _simulation(state)
	for i in 1500:
		simulation.advance(NOW + i * 5)
		var seen := {}
		for visit in state.active_visits():
			if seen.has(visit.character):
				check(false, "%s is in two seats" % visit.character.char_name)
				return
			seen[visit.character] = true
	check(true, "")

func test_clock_moving_backwards_is_harmless() -> void:
	var state := _state_with()
	_simulation(state).advance(NOW - 5000)
	check(state.sim_time == NOW - 5000, "resynchronised")

func test_trinkets_need_loyalty_and_drop_once() -> void:
	var state := _state_with()
	var simulation := _simulation(state)
	var character := _catalog.find_character("Ghost Apple")
	var first_drop := 0
	var drops := 0
	for visit_number in range(1, 400):
		state.record_visit(character, NOW)
		state.attractions[0].visits[0] = Visit.new(character, NOW, NOW + 1800)
		simulation.clear_slot(0, NOW + 1800)
		for id in state.gifts.keys():
			if state.gifts[id].is_trinket:
				drops += 1
				first_drop = visit_number
			state.claim_gift(id)
	check(drops == 1, "one trinket, got %d" % drops)
	check(first_drop >= GameConfig.TRINKET_MIN_VISITS, "not before enough visits")
	check(state.record_of(character).has_trinket, "claiming records it")

# --- State ---

func test_money() -> void:
	var state := GameState.new()
	check(not state.spend(101) and state.money == 100, "cannot overspend")
	check(state.spend(100) and state.money == 0, "can spend everything")

# --- Saving ---

func test_save_round_trip() -> void:
	var state := _state_with("Poker Table", "Half and Half")
	state.own(_catalog.find_attraction("Poker Table"))
	state.money = 77
	_simulation(state).advance(NOW + 9000)
	state.add_gift(Gift.new(_catalog.find_character("Omar Reo"), 0, true))
	var saves := SaveService.new(TEST_SAVE)
	saves.save(state)
	var loaded := saves.load_state(_catalog)
	check(SaveCodec.encode(loaded) == SaveCodec.encode(state), "identical after reload")
	check(loaded.active_visits().size() == state.active_visits().size(), "visitors kept")
	saves.erase()
	check(saves.load_state(_catalog).money == GameConfig.STARTING_MONEY, "fresh after erase")

func test_unreadable_save_starts_fresh() -> void:
	var file := FileAccess.open(TEST_SAVE, FileAccess.WRITE)
	file.store_var("nonsense")
	file.close()
	check(SaveService.new(TEST_SAVE).load_state(_catalog).money == GameConfig.STARTING_MONEY, "fresh")
	DirAccess.remove_absolute(TEST_SAVE)

func test_old_save_format() -> void:
	var visited := []
	visited.resize(15)
	visited[2] = true
	var state := SaveCodec.decode({
		"last_login_time": NOW, "money": 340,
		"drink": "res://Resources/drinks/first_drink.tres", "drink_time_placed": NOW - 60,
		"attractions": [null, "res://Resources/attractions/table.tres", null],
		"characters": [{"char": "res://Resources/characters/Apples/Ghost_Apple.tres", "arrival": NOW - 50,
			"departure": NOW + 500, "slot_index": 1, "attraction_index": 0}],
		"unclaimed_gifts": [{"char": "res://Resources/characters/Oreos/Omar_Reo.tres", "amount": 12}],
		"purchased_attractions": [{"attraction": "res://Resources/attractions/table.tres"}],
		"all_visited_chars": visited,
	}, _catalog)
	check(state.money == 340 and state.drink.drink_name == "Milk", "money and drink")
	check(state.slot_of(_catalog.find_attraction("Table")) == 1, "attraction slot")
	check(state.is_owned(_catalog.find_attraction("Table")), "ownership")
	check(state.active_visits().size() == 1, "seated visitor")
	check(state.gifts.size() == 1 and state.gifts[0].amount == 12, "gift amount")
	check(state.record_of(_catalog.find_character("Ghost Apple")).is_discovered(), "discovered")

# --- Services ---

func test_ads_come_after_enough_actions() -> void:
	var ads := AdService.new(AdProvider.new())
	for i in GameConfig.ACTIONS_PER_AD - 1:
		ads.record_action()
	check(not ads.is_due(), "not yet")
	ads.record_action()
	check(ads.is_due(), "due")
	ads.show_if_due(self)
	check(not ads.is_due(), "counter restarts")
