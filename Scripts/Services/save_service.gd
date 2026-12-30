class_name SaveService
extends RefCounted
## Reads and writes the save file.

var _path: String

func _init(path := GameConfig.SAVE_PATH) -> void:
	_path = path

func save(state: GameState) -> void:
	# Write to a second file first so a crash midway cannot destroy the existing save.
	var temp := _path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		push_error("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_var(SaveCodec.encode(state))
	file.close()
	DirAccess.rename_absolute(temp, _path)

## Returns a fresh GameState if there is no usable save.
func load_state(catalog: ContentCatalog) -> GameState:
	if FileAccess.file_exists(_path):
		var file := FileAccess.open(_path, FileAccess.READ)
		var data: Variant = file.get_var() if file != null else null
		if data is Dictionary:
			return SaveCodec.decode(data, catalog)
		push_warning("Save file is unreadable; starting a new game")
	return GameState.new()

func erase() -> void:
	if FileAccess.file_exists(_path):
		DirAccess.remove_absolute(_path)
