class_name TrinketCatalog
extends RefCounted
## Names of the keepsakes characters can leave. Art goes in Assets/Trinkets/<Character>.png.

const NAMES := {
	"Adam S Apple": "Bitten Core",
	"Caramel Apple": "Sticky Stick",
	"Ghost Apple": "Spectral Seed",
	"Golden Apple": "Gold Leaf",
	"Granny Smith": "Reading Glasses",
	"Oliver Reo": "Plain Button",
	"Omar Reo": "Tiny Maraca",
	"Oscar Reo": "Pinstripe Tie",
	"Ottis Reo": "Lost Homework",
	"Otto Reno": "Lucky Thread",
	"Cowboy Cookie": "Sheriff Badge",
	"Donut Don": "Sprinkle Ring",
	"Evil SnickerDoodle": "Marked Card",
	"Jawbreaker Joe": "Cracked Tooth",
	"Professor Pickle": "Sad Sonata",
}

static func name_for(character: CharacterData) -> String:
	return NAMES.get(character.char_name, "%s's Keepsake" % character.char_name)
