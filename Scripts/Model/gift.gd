class_name Gift
extends RefCounted
## What a character left behind: money, or their trinket.

var character: CharacterData
var amount: int
var is_trinket: bool

func _init(p_character: CharacterData, p_amount: int, p_is_trinket := false) -> void:
	character = p_character
	amount = p_amount
	is_trinket = p_is_trinket
