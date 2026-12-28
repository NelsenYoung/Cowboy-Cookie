class_name GameState
extends RefCounted
## The whole save-able game. Holds data and announces changes; knows nothing about nodes.

signal money_changed(money: int)
signal drink_changed
signal attraction_changed(slot: int)
signal visitors_changed
signal gifts_changed
signal records_changed

var money := GameConfig.STARTING_MONEY
var drink: DrinkData = null
var drink_placed_at := 0.0
var attractions: Array[PlacedAttraction] = []
var gifts: Dictionary[int, Gift] = {}
var purchased: Dictionary[String, bool] = {}
var records: Dictionary[String, CharacterRecord] = {}
## The moment the visitor simulation has been advanced to.
var sim_time := 0.0

var _next_gift_id := 0

func _init() -> void:
	attractions.resize(GameConfig.ATTRACTION_SLOT_COUNT)

# --- Money ---

func earn(amount: int) -> void:
	money += amount
	money_changed.emit(money)

func spend(amount: int) -> bool:
	if amount > money:
		return false
	money -= amount
	money_changed.emit(money)
	return true

# --- Drink ---

func place_drink(data: DrinkData, time: float) -> void:
	drink = data
	drink_placed_at = time
	drink_changed.emit()

func drink_expires_at() -> float:
	return drink_placed_at + drink.time if drink != null else 0.0

# --- Attractions ---

func is_owned(data: AttractionData) -> bool:
	return purchased.has(AssetNaming.key(data.attraction_name))

func own(data: AttractionData) -> void:
	purchased[AssetNaming.key(data.attraction_name)] = true

func slot_of(data: AttractionData) -> int:
	for i in attractions.size():
		if attractions[i] != null and attractions[i].data == data:
			return i
	return -1

func set_attraction(slot: int, placed: PlacedAttraction) -> void:
	attractions[slot] = placed
	attraction_changed.emit(slot)

# --- Visitors ---

func active_visits() -> Array[Visit]:
	var result: Array[Visit] = []
	for placed in attractions:
		if placed != null:
			for visit in placed.visits:
				if visit != null:
					result.append(visit)
	return result

func is_present(character: CharacterData) -> bool:
	return active_visits().any(func(visit: Visit) -> bool: return visit.character == character)

# --- Gifts ---

func add_gift(gift: Gift) -> void:
	gifts[_next_gift_id] = gift
	_next_gift_id += 1
	gifts_changed.emit()

func claim_gift(id: int) -> Gift:
	if not gifts.has(id):
		return null
	var gift := gifts[id]
	gifts.erase(id)
	if gift.is_trinket:
		record_of(gift.character).has_trinket = true
		records_changed.emit()
	else:
		earn(gift.amount)
	gifts_changed.emit()
	return gift

func has_pending_trinket(character: CharacterData) -> bool:
	return gifts.values().any(func(gift: Gift) -> bool: return gift.is_trinket and gift.character == character)

# --- Records ---

func record_of(character: CharacterData) -> CharacterRecord:
	return records.get_or_add(AssetNaming.key(character.char_name), CharacterRecord.new())

func record_visit(character: CharacterData, time: float) -> void:
	var record := record_of(character)
	record.visits += 1
	record.last_seen = time
	records_changed.emit()
