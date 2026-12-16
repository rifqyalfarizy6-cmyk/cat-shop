extends RefCounted
# Persistent records for endless mode. Saved to user:// with ConfigFile.
# Every helper takes an optional path so tests can use a throwaway file.

const PATH := "user://records.cfg"
const SECTION := "records"
const KEYS: Array[String] = ["best_customers", "best_coins", "best_stars", "best_perfect", "best_combo"]

# Tests can point this at a throwaway file so real player records stay intact.
static var path_override: String = ""


static func _resolve_path(path: String) -> String:
	if not path.is_empty():
		return path
	if not path_override.is_empty():
		return path_override
	return PATH


static func load_records(path: String = "") -> Dictionary:
	var resolved := _resolve_path(path)
	var data := {}
	for key in KEYS:
		data[key] = 0
	var config := ConfigFile.new()
	if config.load(resolved) == OK:
		for key in KEYS:
			data[key] = int(config.get_value(SECTION, key, 0))
	return data


static func submit(coins: int, customers: int, stars: int, perfect: int, combo: int, path: String = "") -> Dictionary:
	var resolved := _resolve_path(path)
	var best := load_records(resolved)
	var result := {
		"best_customers": int(best["best_customers"]),
		"best_coins": int(best["best_coins"]),
		"best_stars": int(best["best_stars"]),
		"best_perfect": int(best["best_perfect"]),
		"best_combo": int(best["best_combo"]),
		"new_customers": false,
		"new_coins": false,
		"new_combo": false,
		"new_any": false,
	}
	if customers > int(best["best_customers"]):
		result["best_customers"] = customers
		result["new_customers"] = true
		result["new_any"] = true
	if coins > int(best["best_coins"]):
		result["best_coins"] = coins
		result["new_coins"] = true
		result["new_any"] = true
	if stars > int(best["best_stars"]):
		result["best_stars"] = stars
		result["new_any"] = true
	if perfect > int(best["best_perfect"]):
		result["best_perfect"] = perfect
		result["new_any"] = true
	if combo > int(best["best_combo"]):
		result["best_combo"] = combo
		result["new_combo"] = true
		result["new_any"] = true
	if result["new_any"]:
		var config := ConfigFile.new()
		for key in KEYS:
			config.set_value(SECTION, key, int(result[key]))
		var save_error := config.save(resolved)
		if save_error != OK:
			push_warning("Could not save records to %s (error %d)." % [resolved, save_error])
	return result
