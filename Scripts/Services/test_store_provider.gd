class_name TestStoreProvider
extends StoreProvider
## Debug builds only: every purchase succeeds and no money changes hands.

func is_available() -> bool:
	return true

func notice() -> String:
	return "Test shop: nothing is charged."

func purchase(_pack: Dictionary) -> bool:
	return true
