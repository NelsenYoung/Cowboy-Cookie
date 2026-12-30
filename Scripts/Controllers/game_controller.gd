class_name GameController
extends Node
## Owns the game state and its services, and is the only API the UI uses to change them.

## Emitted after loading or resetting replaces `state`.
signal state_replaced
## Emitted after anything the player deliberately did.
signal player_acted

var state: GameState
var assets := AssetLibrary.new()
var catalog := ContentCatalog.new(assets)
var store := StoreProvider.create()
var world := WorldView.new()

var _saves := SaveService.new()
var _simulation: VisitorSimulation

func _ready() -> void:
	add_child(world)
	var slot_positions: Array[Vector2] = []
	for button: Control in $"../UIController/AttractionSlotButtons".get_children():
		slot_positions.append(button.position)
	world.setup(assets, $"../EntitiesContainer/Attractions", $"../EntitiesContainer/Drinks", slot_positions)
	_use_state(_saves.load_state(catalog))

	var timer := Timer.new()
	timer.wait_time = GameConfig.TICK_SECONDS
	timer.timeout.connect(_tick)
	add_child(timer)
	timer.start()

func _notification(what: int) -> void:
	if state != null and what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_GO_BACK_REQUEST]:
		_saves.save(state)

# --- Player actions ---

func buy_drink(drink: DrinkData) -> bool:
	if not state.spend(drink.price):
		return false
	_simulation.advance(_now())
	state.place_drink(drink, _now())
	_finish_action()
	return true

func buy_attraction(slot: int, attraction: AttractionData) -> bool:
	if state.is_owned(attraction) or not state.spend(attraction.price):
		return false
	state.own(attraction)
	place_attraction(slot, attraction)
	return true

## Places an owned attraction. If it is already in another slot, it moves.
func place_attraction(slot: int, attraction: AttractionData) -> void:
	var current_slot := state.slot_of(attraction)
	if current_slot == slot or not state.is_owned(attraction):
		return
	if current_slot >= 0:
		_clear_slot(current_slot)
	_clear_slot(slot)
	state.set_attraction(slot, PlacedAttraction.new(attraction))
	_finish_action()

func remove_attraction(slot: int) -> void:
	_clear_slot(slot)
	_finish_action()

func claim_gift(id: int) -> void:
	state.claim_gift(id)
	_finish_action()

func buy_coins(pack: Dictionary) -> bool:
	if not await store.purchase(pack):
		return false
	state.earn(pack.coins)
	_finish_action()
	return true

func reset() -> void:
	_saves.erase()
	_use_state(GameState.new())
	_saves.save(state)

## Debug tool: behaves as if the game had been closed for this long.
func debug_skip_time(seconds: float) -> void:
	state.sim_time -= seconds
	state.drink_placed_at -= seconds
	for visit in state.active_visits():
		visit.arrival -= seconds
		visit.departure -= seconds
	_tick()

# --- Internals ---

func _use_state(new_state: GameState) -> void:
	state = new_state
	_simulation = VisitorSimulation.new(state, catalog)
	_simulation.advance(_now())
	world.bind(state)
	state_replaced.emit()

func _clear_slot(slot: int) -> void:
	_simulation.clear_slot(slot, _now())
	state.set_attraction(slot, null)

func _finish_action() -> void:
	_saves.save(state)
	player_acted.emit()

func _tick() -> void:
	_simulation.advance(_now())
	world.refresh_drink()

func _now() -> float:
	return Time.get_unix_time_from_system()
