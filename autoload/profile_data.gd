extends Node
## Perfil local persistido em ConfigFile. Não depende de conta online.

const DEFAULT_PATH := "user://profile.cfg"
const DEFAULTS := {
	"nick": "JOGADOR",
	"diamonds": 0,
	"avatar": "dogge",
	"background": "#C79A3C",
	"frame": "#3A2A12",
	"favorite": "dogge",
	"created_at": "—",
	"stats": {
		"level": 1,
		"fights_won": 0,
		"versus_wins": 0,
		"tower_best": 0,
		"bosses": 0,
		"islands": 0,
		"fighters": 2,
		"cosmetics": 0,
		"worlds": 0,
		"deaths": 0,
		"revives": 0,
		"diamonds_earned": 0
	},
	"achievements": {}
}

var config_path: String = DEFAULT_PATH
var data: Dictionary = {}

func _ready() -> void:
	load_profile()
	if str(data.get("created_at", "—")) == "—":
		data["created_at"] = Time.get_date_string_from_system()
		save()

func load_profile() -> void:
	data = DEFAULTS.duplicate(true)
	var config := ConfigFile.new()
	if config.load(config_path) != OK:
		return
	for key in DEFAULTS:
		var loaded: Variant = config.get_value("profile", key, DEFAULTS[key])
		if key == "stats" or key == "achievements":
			if loaded is Dictionary:
				data[key] = loaded.duplicate(true)
		elif typeof(loaded) == typeof(DEFAULTS[key]):
			data[key] = loaded
	for stat_key in DEFAULTS.stats:
		if not data.stats.has(stat_key):
			data.stats[stat_key] = DEFAULTS.stats[stat_key]

func save() -> Error:
	var config := ConfigFile.new()
	for key in data:
		config.set_value("profile", key, data[key])
	return config.save(config_path)

func get_value(key: String) -> Variant:
	return data.get(key, DEFAULTS.get(key))

func set_value(key: String, value: Variant) -> void:
	if not DEFAULTS.has(key):
		return
	if key == "stats" or key == "achievements":
		if not value is Dictionary:
			return
		data[key] = value.duplicate(true)
		save()
		return
	if typeof(value) != typeof(DEFAULTS[key]):
		return
	data[key] = value
	save()

func get_stat(key: String) -> int:
	if key == "achievements":
		return unlocked_count()
	return int(data.get("stats", {}).get(key, 0))

func set_stat(key: String, value: int) -> void:
	var stats: Dictionary = data.get("stats", {}).duplicate(true)
	stats[key] = maxi(0, value)
	data["stats"] = stats
	save()

func add_stat(key: String, amount: int = 1) -> void:
	set_stat(key, get_stat(key) + amount)

func is_achievement_unlocked(id: String) -> bool:
	return bool(data.get("achievements", {}).get(id, false))

func unlock_achievement(id: String) -> void:
	var achievements: Dictionary = data.get("achievements", {}).duplicate(true)
	achievements[id] = true
	data["achievements"] = achievements
	save()

func unlocked_count() -> int:
	var total := 0
	for value in data.get("achievements", {}).values():
		if bool(value):
			total += 1
	return total
