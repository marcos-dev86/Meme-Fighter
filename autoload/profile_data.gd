extends Node
## Perfil local persistido em ConfigFile. Não depende de conta online.

signal changed
signal achievement_unlocked(id: String, reward: int)

const DEFAULT_PATH := "user://profile.cfg"
const NICK_MAX := 14
const DEFAULTS := {
	"nick": "JOGADOR",
	"diamonds": 0,
	"avatar": "dogge",
	"background": "solid_gold",
	"frame": "frame_default",
	"favorite": "dogge",
	"created_at": "—",
	"avatars_owned": ["dogge", "gadigago"],
	"backgrounds_owned": [
		"solid_gold", "solid_red", "solid_orange", "solid_green", "solid_teal",
		"solid_blue", "solid_violet", "solid_pink", "solid_gray", "solid_dark"
	],
	"frames_owned": ["frame_default"],
	"fighters_unlocked": ["dogge", "gadigago"],
	"sets": {
		"bosses": [], "islands": [], "clears": [], "fighters": ["dogge", "gadigago"],
		"cosmetics": [], "avatars": ["dogge", "gadigago"],
		"backgrounds": [
			"solid_gold", "solid_red", "solid_orange", "solid_green", "solid_teal",
			"solid_blue", "solid_violet", "solid_pink", "solid_gray", "solid_dark"
		],
		"frames": ["frame_default"]
	},
	"stats": {
		"level": 1,
		"level_max": 1,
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
		"diamonds_earned": 0,
		"bought_avatars": 0,
		"bought_backgrounds": 0,
		"bought_frames": 0,
		"nick_set": 0,
		"worlds_created": 0
	},
	"achievements": {}
}

const ACHIEVEMENT_RARITY_REWARDS := {
	"common": 1,
	"uncommon": 2,
	"rare": 5,
	"epic": 10,
	"legendary": 25,
	"secret": 50
}

var config_path: String = DEFAULT_PATH
var data: Dictionary = {}
var _achievement_rewards: Dictionary = {}
var _achievement_conditions: Dictionary = {}
var _evaluating_achievements := false

func _ready() -> void:
	load_profile()
	if str(data.get("created_at", "—")) == "—":
		data["created_at"] = Time.get_date_string_from_system()
		save()

func load_profile() -> void:
	data = DEFAULTS.duplicate(true)
	var config := ConfigFile.new()
	if config.load(config_path) != OK:
		_migrate_profile_values()
		_evaluate_achievements()
		return
	for key: String in DEFAULTS:
		var loaded: Variant = config.get_value("profile", key, DEFAULTS[key])
		if key in ["stats", "achievements", "sets"]:
			if loaded is Dictionary:
				data[key] = loaded.duplicate(true)
		elif key in ["avatars_owned", "backgrounds_owned", "frames_owned", "fighters_unlocked"]:
			if loaded is Array:
				data[key] = loaded.duplicate(true)
		elif typeof(loaded) == typeof(DEFAULTS[key]):
			data[key] = loaded
	for stat_key: String in DEFAULTS.stats:
		if not data.stats.has(stat_key):
			data.stats[stat_key] = DEFAULTS.stats[stat_key]
	if not (data.get("sets", {}) is Dictionary):
		data["sets"] = DEFAULTS.sets.duplicate(true)
	else:
		for set_key: String in DEFAULTS.sets:
			if not (data.sets.get(set_key, []) is Array):
				data.sets[set_key] = DEFAULTS.sets[set_key].duplicate(true)
	_migrate_profile_values()
	_evaluate_achievements()
	# Persiste IDs normalizados e coleções reconciliadas para não repetir a migração em todo início.
	save()

func save() -> Error:
	var config := ConfigFile.new()
	for key: String in data:
		config.set_value("profile", key, data[key])
	return config.save(config_path)

func get_value(key: String) -> Variant:
	return data.get(key, DEFAULTS.get(key))

func set_value(key: String, value: Variant) -> void:
	if not DEFAULTS.has(key):
		return
	if key == "nick":
		if typeof(value) != TYPE_STRING:
			return
		var clean_nick := str(value).replace("\n", " ").replace("\r", " ").replace("\t", " ").strip_edges()
		if clean_nick.is_empty():
			return
		value = clean_nick.left(NICK_MAX)
	if key == "favorite" and typeof(value) == TYPE_STRING and not str(value).is_empty() and not is_fighter_unlocked(str(value)):
		return
	if key in ["stats", "achievements", "sets"]:
		if not value is Dictionary:
			return
		data[key] = value.duplicate(true)
		save()
		changed.emit()
		return
	if key in ["avatars_owned", "backgrounds_owned", "frames_owned", "fighters_unlocked"]:
		if not value is Array:
			return
		data[key] = value.duplicate(true)
		save()
		changed.emit()
		return
	if typeof(value) != typeof(DEFAULTS[key]):
		return
	data[key] = value
	save()
	changed.emit()

func get_stat(key: String) -> int:
	if key in ["level", "level_max"]:
		var stats: Dictionary = data.get("stats", {})
		return maxi(1, maxi(int(stats.get("level_max", 1)), int(stats.get("level", 1))))
	if key == "achievements":
		return unlocked_count()
	if key in ["bosses", "islands", "fighters", "cosmetics"]:
		return _collection_values(key).size()
	return int(data.get("stats", {}).get(key, 0))

func set_stat(key: String, value: int) -> void:
	var stats: Dictionary = data.get("stats", {}).duplicate(true)
	var normalized_value := maxi(1, value) if key in ["level", "level_max"] else maxi(0, value)
	stats[key] = normalized_value
	if key in ["level", "level_max"]:
		stats["level"] = normalized_value
		stats["level_max"] = normalized_value
	data["stats"] = stats
	save()
	changed.emit()
	_evaluate_achievements()

func add_stat(key: String, amount: int = 1) -> void:
	set_stat(key, get_stat(key) + amount)

func set_best_stat(key: String, value: int) -> void:
	set_stat(key, maxi(get_stat(key), value))

func record_set(set_name: String, id: String) -> bool:
	if id.is_empty() or not DEFAULTS.sets.has(set_name):
		return false
	var sets: Dictionary = data.get("sets", {}).duplicate(true)
	var values: Array = sets.get(set_name, []).duplicate(true)
	if values.has(id):
		return false
	values.append(id)
	sets[set_name] = values
	data["sets"] = sets
	# Mantém as listas públicas da conta alinhadas com o índice genérico de coleções.
	var owned_key := _owned_key_for_set(set_name)
	if not owned_key.is_empty():
		var owned: Array = data.get(owned_key, []).duplicate(true)
		if not owned.has(id):
			owned.append(id)
		data[owned_key] = owned
	if set_name == "fighters":
		var stats: Dictionary = data.get("stats", {}).duplicate(true)
		stats["fighters"] = _collection_values("fighters").size()
		data["stats"] = stats
	save()
	changed.emit()
	_evaluate_achievements()
	return true

func get_achievement_progress(id: String) -> Dictionary:
	_load_achievement_catalog()
	var condition: Dictionary = _achievement_conditions.get(id, {})
	if condition.is_empty() or str(condition.get("type", "")) == "has":
		return {}
	var current := 0
	var target := 1
	var values: Array = []
	var ids: Array = []
	match str(condition.get("type", "")):
		"stat":
			target = maxi(1, int(condition.get("gte", 1)))
			current = mini(target, get_stat(str(condition.get("key", ""))))
		"count":
			values = _collection_values(str(condition.get("set", "")))
			target = maxi(1, int(condition.get("gte", 1)))
			current = mini(target, values.size())
		"all":
			values = _collection_values(str(condition.get("set", "")))
			ids = condition.get("ids", [])
			target = maxi(1, ids.size())
			for required_id: Variant in ids:
				if values.has(required_id):
					current += 1
	return {"current": current, "target": target}

func is_achievement_unlocked(id: String) -> bool:
	return bool(data.get("achievements", {}).get(id, false))

## Desbloqueia uma conquista apenas uma vez e credita a recompensa em Diamond Meme.
func unlock_achievement(id: String) -> bool:
	if id.is_empty() or is_achievement_unlocked(id):
		return false
	var reward := _achievement_reward_for_id(id)
	if not _achievement_rewards.has(id):
		return false
	var achievements: Dictionary = data.get("achievements", {}).duplicate(true)
	achievements[id] = true
	data["achievements"] = achievements
	if reward > 0:
		data["diamonds"] = int(data.get("diamonds", 0)) + reward
		var stats: Dictionary = data.get("stats", {}).duplicate(true)
		stats["diamonds_earned"] = int(stats.get("diamonds_earned", 0)) + reward
		data["stats"] = stats
	save()
	changed.emit()
	achievement_unlocked.emit(id, reward)
	return true

func unlocked_count() -> int:
	var total := 0
	for value: Variant in data.get("achievements", {}).values():
		if bool(value):
			total += 1
	return total

func owns_profile_item(kind: String, id: String) -> bool:
	var key := _owned_array_key(kind)
	if key.is_empty():
		return false
	return (data.get(key, []) as Array).has(id)

func is_fighter_unlocked(id: String) -> bool:
	return (data.get("fighters_unlocked", []) as Array).has(id)

func unlock_fighter(id: String) -> bool:
	if id.is_empty() or is_fighter_unlocked(id):
		return false
	var unlocked: Array = data.get("fighters_unlocked", []).duplicate(true)
	unlocked.append(id)
	data["fighters_unlocked"] = unlocked
	record_set("fighters", id)
	set_stat("fighters", unlocked.size())
	save()
	changed.emit()
	return true

## Retorna: "purchased", "owned", "locked", "poor" ou "invalid".
func purchase_profile_item(kind: String, id: String, price: int, requires_fighter: bool = false) -> String:
	var key := _owned_array_key(kind)
	if key.is_empty() or id.is_empty() or price < 0:
		return "invalid"
	if owns_profile_item(kind, id):
		return "owned"
	if requires_fighter and not is_fighter_unlocked(id):
		return "locked"
	if int(data.get("diamonds", 0)) < price:
		return "poor"
	if price > 0:
		data["diamonds"] = int(data.get("diamonds", 0)) - price
	var owned: Array = data.get(key, []).duplicate(true)
	owned.append(id)
	data[key] = owned
	var set_name := "avatars" if kind == "avatar" else "backgrounds" if kind == "background" else "frames"
	record_set(set_name, id)
	match kind:
		"avatar":
			add_stat("bought_avatars", 1)
		"background":
			add_stat("bought_backgrounds", 1)
		"frame":
			add_stat("bought_frames", 1)
	save()
	changed.emit()
	return "purchased"

func equip_profile_item(kind: String, id: String) -> bool:
	if not owns_profile_item(kind, id):
		return false
	var field := "avatar" if kind == "avatar" else "background" if kind == "background" else "frame" if kind == "frame" else ""
	if field.is_empty():
		return false
	data[field] = id
	save()
	changed.emit()
	return true

func grant_diamonds(amount: int) -> void:
	if amount <= 0:
		return
	data["diamonds"] = int(data.get("diamonds", 0)) + amount
	var stats: Dictionary = data.get("stats", {}).duplicate(true)
	stats["diamonds_earned"] = int(stats.get("diamonds_earned", 0)) + amount
	data["stats"] = stats
	save()
	changed.emit()
	_evaluate_achievements()

func _owned_array_key(kind: String) -> String:
	return "avatars_owned" if kind == "avatar" else "backgrounds_owned" if kind == "background" else "frames_owned" if kind == "frame" else ""

func _collection_values(set_name: String) -> Array:
	match set_name:
		"avatars":
			var avatars: Array = data.get("avatars_owned", [])
			return avatars
		"backgrounds":
			var backgrounds: Array = data.get("backgrounds_owned", [])
			return backgrounds
		"frames":
			var frames: Array = data.get("frames_owned", [])
			return frames
		"fighters":
			var fighters: Array = data.get("fighters_unlocked", [])
			return fighters
		_:
			var sets: Dictionary = data.get("sets", {})
			var values: Array = sets.get(set_name, [])
			return values

func _owned_key_for_set(set_name: String) -> String:
	match set_name:
		"avatars": return "avatars_owned"
		"backgrounds": return "backgrounds_owned"
		"frames": return "frames_owned"
		"fighters": return "fighters_unlocked"
		_: return ""

func _load_achievement_catalog() -> void:
	if not _achievement_rewards.is_empty() and not _achievement_conditions.is_empty():
		return
	var file := FileAccess.open("res://data/achievements.json", FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return
	for definition: Variant in parsed.get("achievements", []):
		if not definition is Dictionary:
			continue
		var achievement_id := str(definition.get("id", ""))
		if achievement_id.is_empty():
			continue
		var rarity := str(definition.get("rarity", "common"))
		_achievement_rewards[achievement_id] = int(ACHIEVEMENT_RARITY_REWARDS.get(rarity, 0))
		var condition: Variant = definition.get("condition", {})
		if condition is Dictionary:
			_achievement_conditions[achievement_id] = condition.duplicate(true)

func _achievement_reward_for_id(id: String) -> int:
	_load_achievement_catalog()
	return int(_achievement_rewards.get(id, 0))

func _condition_is_met(condition: Dictionary) -> bool:
	var condition_type := str(condition.get("type", ""))
	var values: Array = []
	var ids: Array = []
	match condition_type:
		"stat":
			return get_stat(str(condition.get("key", ""))) >= int(condition.get("gte", 1))
		"count":
			values = _collection_values(str(condition.get("set", "")))
			return values.size() >= int(condition.get("gte", 1))
		"has":
			values = _collection_values(str(condition.get("set", "")))
			return values.has(str(condition.get("id", "")))
		"all":
			values = _collection_values(str(condition.get("set", "")))
			ids = condition.get("ids", [])
			if ids.is_empty():
				return false
			for required_id: Variant in ids:
				if not values.has(required_id):
					return false
			return true
	return false

func _evaluate_achievements() -> void:
	if _evaluating_achievements:
		return
	_load_achievement_catalog()
	if _achievement_conditions.is_empty():
		return
	_evaluating_achievements = true
	var found_new := true
	while found_new:
		found_new = false
		for achievement_id: Variant in _achievement_conditions:
			if is_achievement_unlocked(str(achievement_id)):
				continue
			var condition: Dictionary = _achievement_conditions[achievement_id]
			if _condition_is_met(condition) and unlock_achievement(str(achievement_id)):
				found_new = true
	_evaluating_achievements = false

func _migrate_profile_values() -> void:
	var old_backgrounds := {
		"#C79A3C": "solid_gold", "#B33A3A": "solid_red", "#D9772B": "solid_orange",
		"#3E9B4F": "solid_green", "#2A9D9D": "solid_teal", "#3A6FC4": "solid_blue",
		"#7B4FC4": "solid_violet", "#D56AA5": "solid_pink", "#6B6F78": "solid_gray", "#22242B": "solid_dark",
		"#FF8A3C": "fx_sunset", "#2AB5E8": "fx_ocean", "#0B1030": "fx_stars",
		"#04130A": "fx_matrix", "#08122B": "fx_aurora", "#2A0A1A": "fx_pulse", "#762C9D": "fx_rainbow"
	}
	var old_frames := {
		"#3A2A12": "frame_default", "#D8DCE3": "frame_silver", "#FFC21A": "frame_gold",
		"#4DA6FF": "frame_pixel", "#37E2FF": "frame_neon", "#FF6A1A": "frame_fire",
		"#FF4D4D": "frame_rainbow", "#B05CFF": "frame_rainbow"
	}
	for key: String in ["avatars_owned", "backgrounds_owned", "frames_owned", "fighters_unlocked"]:
		if not (data.get(key, []) is Array):
			data[key] = DEFAULTS[key].duplicate(true)
	# Converte tanto o item equipado quanto itens guardados em arrays de versões anteriores.
	for key: String in ["backgrounds_owned", "frames_owned"]:
		var mapping: Dictionary = old_backgrounds if key == "backgrounds_owned" else old_frames
		var normalized: Array = []
		for item_id: Variant in data.get(key, []):
			var mapped_id := str(mapping.get(str(item_id), str(item_id)))
			if not normalized.has(mapped_id):
				normalized.append(mapped_id)
		data[key] = normalized
	var background := str(data.get("background", DEFAULTS["background"]))
	var frame := str(data.get("frame", DEFAULTS["frame"]))
	data["background"] = str(old_backgrounds.get(background, background))
	data["frame"] = str(old_frames.get(frame, frame))
	# Itens que já estavam equipados em versões anteriores continuam pertencendo à conta.
	var equipped_items := {"avatar": "avatars_owned", "background": "backgrounds_owned", "frame": "frames_owned"}
	for field: String in equipped_items:
		var value := str(data.get(field, ""))
		var owned_key := str(equipped_items[field])
		var owned: Array = data.get(owned_key, []).duplicate(true)
		if not value.is_empty() and not owned.has(value):
			owned.append(value)
			data[owned_key] = owned
	var sets: Dictionary = data.get("sets", DEFAULTS.sets).duplicate(true)
	for set_name: String in ["avatars", "backgrounds", "frames", "fighters"]:
		var current: Array = sets.get(set_name, []).duplicate(true)
		# Normaliza entradas antigas que também existiam no índice genérico.
		var mapping: Dictionary = {}
		if set_name == "backgrounds":
			mapping = old_backgrounds
		elif set_name == "frames":
			mapping = old_frames
		var normalized_set: Array = []
		for item_id: Variant in current:
			var mapped_id := str(mapping.get(str(item_id), str(item_id)))
			if not normalized_set.has(mapped_id):
				normalized_set.append(mapped_id)
		var owned_key := _owned_key_for_set(set_name)
		if not owned_key.is_empty():
			for item_id: Variant in data.get(owned_key, []):
				if not normalized_set.has(item_id):
					normalized_set.append(item_id)
		sets[set_name] = normalized_set
	data["sets"] = sets
	var profile_stats: Dictionary = data.get("stats", {}).duplicate(true)
	var migrated_level := maxi(1, maxi(int(profile_stats.get("level", 1)), int(profile_stats.get("level_max", 1))))
	profile_stats["level"] = migrated_level
	profile_stats["level_max"] = migrated_level
	data["stats"] = profile_stats
	var favorite := str(data.get("favorite", ""))
	if not favorite.is_empty() and not is_fighter_unlocked(favorite):
		data["favorite"] = "dogge"
	var nickname := str(data.get("nick", "JOGADOR")).replace("\n", " ").replace("\r", " ").replace("\t", " ").strip_edges()
	data["nick"] = nickname.left(NICK_MAX) if not nickname.is_empty() else "JOGADOR"
