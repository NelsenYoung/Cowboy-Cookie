class_name VisitorSimulation
extends RefCounted
## Decides who arrives, who leaves and what they leave behind. The same code runs live
## (every few seconds) and to catch up on the time the game was closed.

var _state: GameState
var _catalog: ContentCatalog
var _rng: RandomNumberGenerator

func _init(state: GameState, catalog: ContentCatalog, rng := RandomNumberGenerator.new()) -> void:
	_state = state
	_catalog = catalog
	_rng = rng

func advance(now: float) -> void:
	if _state.sim_time <= 0.0 or now < _state.sim_time:
		_state.sim_time = now  # First run, or the device clock moved backwards.
		return
	var was_away := now - _state.sim_time > GameConfig.AWAY_THRESHOLD
	var drink_end := _state.drink_expires_at()
	var seats: Array[Dictionary] = []
	if _state.sim_time < drink_end:
		seats = _open_seats()
	var changed := false
	var time := _state.sim_time

	while time < drink_end and time + GameConfig.TICK_SECONDS <= now:
		time += GameConfig.TICK_SECONDS
		changed = _depart_due(time) or changed
		if time < drink_end:
			changed = _try_arrivals(seats, time) or changed

	if time >= drink_end:
		# Nobody new comes without a drink, so skip straight to the present.
		if was_away:
			_hold_guests_for_player(now)
		changed = _depart_due(now) or changed
		time = now
	_state.sim_time = time
	if changed:
		_state.visitors_changed.emit()

## Sends everyone at a slot home early, e.g. because the attraction is being removed.
func clear_slot(slot: int, now: float) -> void:
	var placed := _state.attractions[slot]
	if placed == null:
		return
	for seat in placed.visits.size():
		if placed.visits[seat] != null:
			_leave(placed, seat, now)
	_state.visitors_changed.emit()

func _open_seats() -> Array[Dictionary]:
	var seats: Array[Dictionary] = []
	for placed in _state.attractions:
		if placed != null:
			for i in placed.visits.size():
				seats.append({
					"placed": placed,
					"index": i,
					"candidates": _catalog.candidates(placed.data.slots[i], _state.drink),
				})
	return seats

func _try_arrivals(seats: Array[Dictionary], time: float) -> bool:
	var changed := false
	for seat in seats:
		var placed: PlacedAttraction = seat.placed
		if placed.visits[seat.index] != null:
			continue
		var available: Array = seat.candidates.filter(
			func(c: CharacterData) -> bool: return not _state.is_present(c))
		if available.is_empty():
			continue
		var character: CharacterData = available[_rng.randi_range(0, available.size() - 1)]
		if _rng.randf() < character.hit_rate:
			var stay := _rng.randf_range(GameConfig.MIN_STAY, GameConfig.MAX_STAY)
			placed.visits[seat.index] = Visit.new(character, time, time + stay)
			_state.record_visit(character, time)
			changed = true
	return changed

func _depart_due(time: float) -> bool:
	var changed := false
	for placed in _state.attractions:
		if placed == null:
			continue
		for seat in placed.visits.size():
			var visit := placed.visits[seat]
			if visit != null and visit.departure <= time:
				_leave(placed, seat, visit.departure)
				changed = true
	return changed

func _hold_guests_for_player(now: float) -> void:
	for visit in _state.active_visits():
		if visit.departure <= now and not visit.lingered:
			visit.departure = now + GameConfig.RETURN_LINGER
			visit.lingered = true

func _leave(placed: PlacedAttraction, seat: int, time: float) -> void:
	var visit := placed.visits[seat]
	placed.visits[seat] = null
	var stayed := clampf(time - visit.arrival, 0.0, GameConfig.MAX_STAY)
	var amount := roundi(GameConfig.GIFT_BASE * visit.character.money_rate * _rng.randf()
		* stayed / GameConfig.GIFT_PERIOD)
	if amount > 0:
		_state.add_gift(Gift.new(visit.character, amount))
	if _drops_trinket(visit.character):
		_state.add_gift(Gift.new(visit.character, 0, true))

func _drops_trinket(character: CharacterData) -> bool:
	var record := _state.record_of(character)
	return (record.visits >= GameConfig.TRINKET_MIN_VISITS
		and not record.has_trinket
		and not _state.has_pending_trinket(character)
		and _rng.randf() < GameConfig.TRINKET_CHANCE)
