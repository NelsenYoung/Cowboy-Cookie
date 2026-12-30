class_name CharacterRecord
extends RefCounted
## Everything the player has learned about one character.

var visits := 0
var last_seen := 0.0
var has_trinket := false

func is_discovered() -> bool:
	return visits > 0
