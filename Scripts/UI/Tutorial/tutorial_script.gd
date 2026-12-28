class_name TutorialScript
extends RefCounted
## What the tutorial says. Add, remove or reorder steps here.

static func build(ui: UIController) -> Array[TutorialStep]:
	return [
		TutorialStep.new("Welcome to your saloon! Let's get some customers through the door."),
		TutorialStep.new("Customers come for a drink. Tap the bar to pour one.", ui.drink_button()),
		TutorialStep.new("Milk is free. Better drinks last longer and attract rarer customers.", null, ui.drink_menu),
		TutorialStep.new("They also need something to do. Tap a dark spot on the floor to add an attraction.", ui.slot_button(0)),
		TutorialStep.new("Buy attractions here. Each one brings in different customers. The Table is a good start!", null, ui.attraction_menu, 0),
		TutorialStep.new("Customers arrive on their own, even while you're away. When they leave, their gifts wait in the menu.", ui.gifts_tile, ui.main_menu),
		TutorialStep.new("Your money. Spend it on better drinks and attractions.", ui.hud.money_tag),
		TutorialStep.new("Everyone you've met hangs on the wall. Tap it to open the album.", ui.album_button()),
		TutorialStep.new("Tap a portrait to see their visits and trinket. Loyal customers may leave one!", null, ui.album_menu),
		TutorialStep.new("Everything is in the menu, including this guide. Now pour a drink and place a Table!", ui.hud.menu_button),
	]
