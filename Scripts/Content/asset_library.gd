class_name AssetLibrary
extends RefCounted
## Finds art by file name. Lookup order: file in the right folder, then the texture set on
## the .tres, then a generated "missing" texture. It never returns null.

const DRINK_STAGES := ["Full", "Mid", "Empty"]

## Pose files as [{owner, variant, seat, path}], used by ContentCatalog to add new content.
var pose_files: Array[Dictionary] = []
## Attraction display name -> path.
var attraction_files: Dictionary[String, String] = {}

var _poses: Dictionary[String, String] = {}
var _attractions: Dictionary[String, String] = {}
var _drinks: Dictionary[String, String] = {}
var _icons: Dictionary[String, String] = {}
var _trinkets: Dictionary[String, String] = {}

static var _missing: Texture2D

func _init(root := "res://Assets") -> void:
	for file in _list_images(root + "/Characters"):
		var pose := AssetNaming.parse_variant(file.get_file())
		if pose.is_empty():
			push_warning("Ignored '%s': expected 'Attraction(Character).png'" % file)
			continue
		pose["path"] = file
		pose_files.append(pose)
		_poses[AssetNaming.variant_key(pose.owner, pose.variant)] = file
	for file in _list_images(root + "/Drinks"):
		var stage := AssetNaming.parse_variant(file.get_file())
		if not stage.is_empty():
			_drinks[AssetNaming.variant_key(stage.owner, stage.variant)] = file
	for file in _list_images(root + "/Attractions"):
		attraction_files[file.get_file().get_basename()] = file
	_attractions = _index_by_name(root + "/Attractions")
	_icons = _index_by_name(root + "/Icons")
	_trinkets = _index_by_name(root + "/Trinkets")

func pose(attraction: AttractionData, seat: AttractionSlotData, character: CharacterData) -> Texture2D:
	var file: String = _poses.get(AssetNaming.variant_key(attraction.attraction_name, character.char_name), "")
	return _first_available(file, character.poses.get(seat.id))

func attraction(data: AttractionData) -> Texture2D:
	return _first_available(_attractions.get(AssetNaming.key(data.attraction_name), ""), data.texture)

func icon(character: CharacterData) -> Texture2D:
	return _first_available(_icons.get(AssetNaming.key(character.char_name), ""), character.icon)

func drink(data: DrinkData, stage: int) -> Texture2D:
	var file: String = _drinks.get(AssetNaming.variant_key(data.drink_name, DRINK_STAGES[stage]), "")
	return _first_available(file, data.textures[stage] if stage < data.textures.size() else null)

## The milk cartons cut out of the full-width bar art, for use as a small picture.
func drink_icon(data: DrinkData) -> Texture2D:
	var texture := drink(data, 0)
	var size := texture.get_size()
	if size.x < size.y * 4.0:
		return texture
	var icon := AtlasTexture.new()
	icon.atlas = texture
	icon.region = Rect2(size * Vector2(0.84, 0.07), size * Vector2(0.077, 0.73))
	return icon

func trinket(character: CharacterData) -> Texture2D:
	return _first_available(_trinkets.get(AssetNaming.key(character.char_name), ""), null)

## Scale that makes odd-sized art fill the standard canvas. Near-standard sizes are untouched.
static func canvas_scale(texture: Texture2D) -> Vector2:
	var ratio := GameConfig.ART_CANVAS / maxf(1.0, maxf(texture.get_width(), texture.get_height()))
	return Vector2.ONE if absf(ratio - 1.0) < 0.1 else Vector2.ONE * ratio

static func missing_texture() -> Texture2D:
	if _missing == null:
		var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		image.fill(Color.BLACK)
		for x in 2:
			image.fill_rect(Rect2i(x * 32, x * 32, 32, 32), Color.MAGENTA)
		_missing = ImageTexture.create_from_image(image)
	return _missing

## `fallback` is untyped because Godot puts a MissingResource, not null, where a deleted
## texture was referenced from a Dictionary.
static func _first_available(path: String, fallback: Variant) -> Texture2D:
	if path != "":
		var texture := load(path) as Texture2D
		if texture != null:
			return texture
	return fallback if fallback is Texture2D else missing_texture()

static func _index_by_name(folder: String) -> Dictionary[String, String]:
	var index: Dictionary[String, String] = {}
	for file in _list_images(folder):
		index[AssetNaming.key(file.get_file().get_basename())] = file
	return index

static func _list_images(folder: String) -> PackedStringArray:
	var files := PackedStringArray()
	if not DirAccess.dir_exists_absolute(folder):
		return files
	# ResourceLoader (not DirAccess) so this also works in exported builds.
	for file in ResourceLoader.list_directory(folder):
		if file.get_extension().to_lower() in ["png", "jpg", "jpeg", "webp", "svg"]:
			files.append(folder.path_join(file))
	return files
