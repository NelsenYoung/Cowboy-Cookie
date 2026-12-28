class_name AdProvider
extends RefCounted
## Connects to a real ad network. This base class shows nothing: subclass it around the
## ad plugin and return it from create().

static func create() -> AdProvider:
	return PlaceholderAdProvider.new() if OS.is_debug_build() else AdProvider.new()

## Shows one ad and returns when it has been dismissed.
func show_ad(_host: Node) -> void:
	pass
