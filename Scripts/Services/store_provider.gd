class_name StoreProvider
extends RefCounted
## Connects the shop to a real payment system. This base class sells nothing: subclass it
## around the Google Play / App Store plugin and return it from create().

const PACKS := [
	{"id": "coins_small", "name": "Coin Pouch", "coins": 500, "price": "$0.99"},
	{"id": "coins_medium", "name": "Coin Sack", "coins": 3000, "price": "$4.99"},
	{"id": "coins_large", "name": "Coin Chest", "coins": 7500, "price": "$9.99"},
]

static func create() -> StoreProvider:
	return TestStoreProvider.new() if OS.is_debug_build() else StoreProvider.new()

func is_available() -> bool:
	return false

func notice() -> String:
	return "The shop is not open yet."

## Must return true only after the payment has been confirmed. May await.
func purchase(_pack: Dictionary) -> bool:
	return false
