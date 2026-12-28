class_name PlacedAttraction
extends RefCounted
## An attraction in the room. `visits` has one entry (Visit or null) per seat.

var data: AttractionData
var visits: Array[Visit] = []

func _init(p_data: AttractionData) -> void:
	data = p_data
	visits.resize(data.slots.size())
