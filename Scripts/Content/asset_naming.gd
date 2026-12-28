class_name AssetNaming
extends RefCounted
## Turns art file names into lookup keys. See Assets/README.md for the convention.

## Spellings that differ between the art files and the game data.
const ALIASES := {
	"ottoreo": "ottoreno",
	"armwrestlingmachine": "armwrestling",
}

## Lower-case letters and digits only, so "Adam S. Apple" and "Adam S Apple" match.
static func key(text: String) -> String:
	var result := ""
	for c in text.to_lower():
		if c.to_upper() != c or c.is_valid_int():
			result += c
	return ALIASES.get(result, result)

## Splits "Owner(Variant) 2.png" into its parts. Returns {} if the name has no brackets.
static func parse_variant(file_name: String) -> Dictionary:
	var base := file_name.get_basename()
	var open := base.find("(")
	var close := base.rfind(")")
	if open <= 0 or close <= open + 1:
		return {}
	var suffix := base.substr(close + 1).strip_edges()
	return {
		"owner": base.substr(0, open).strip_edges(),
		"variant": base.substr(open + 1, close - open - 1).strip_edges(),
		"seat": suffix.to_int() if suffix.is_valid_int() else 0,
	}

static func variant_key(owner: String, variant: String) -> String:
	return key(owner) + "|" + key(variant)
