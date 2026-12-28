class_name AdService
extends RefCounted
## Counts player actions and shows an ad once there have been enough of them.

var _provider: AdProvider
var _actions := 0
var _showing := false

func _init(provider := AdProvider.create()) -> void:
	_provider = provider

func record_action() -> void:
	_actions += 1

func reset() -> void:
	_actions = 0

func is_due() -> bool:
	return _actions >= GameConfig.ACTIONS_PER_AD and not _showing

## Call at a natural pause, never in the middle of something.
func show_if_due(host: Node) -> void:
	if not is_due():
		return
	_showing = true
	_actions = 0
	await _provider.show_ad(host)
	_showing = false
