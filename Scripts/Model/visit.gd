class_name Visit
extends RefCounted
## One character sitting in one seat.

var character: CharacterData
var arrival: float
var departure: float
## True once the departure was postponed so a returning player could see them.
var lingered := false

func _init(p_character: CharacterData, p_arrival: float, p_departure: float, p_lingered := false) -> void:
	character = p_character
	arrival = p_arrival
	departure = p_departure
	lingered = p_lingered
