extends TestCase
## O perfil deve conter o mesmo catálogo e arte de conquistas do protótipo React Native.

const CATALOG_PATH := "res://data/achievements.json"
const ICON_DIR := "res://assets/achievements"

func test_catalog_has_136_complete_unique_definitions() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
	check(parsed is Dictionary, "catálogo de conquistas é JSON válido")
	if not parsed is Dictionary:
		return
	var entries: Array = parsed.get("achievements", [])
	check_eq(entries.size(), 136, "catálogo contém 136 conquistas")
	var ids: Dictionary = {}
	for entry: Variant in entries:
		if not entry is Dictionary:
			check(false, "cada conquista é um objeto")
			continue
		var id := str(entry.get("id", ""))
		check(not id.is_empty(), "ID da conquista não vazio")
		check(not ids.has(id), "ID único: %s" % id)
		ids[id] = true
		check(entry.get("rarity", "") in ["common", "uncommon", "rare", "epic", "legendary"], "raridade válida: %s" % id)
		var titles: Dictionary = entry.get("title", {})
		var descriptions: Dictionary = entry.get("description", {})
		check(not str(titles.get("pt", "")).is_empty(), "título pt presente: %s" % id)
		check(not str(titles.get("en", "")).is_empty(), "título en presente: %s" % id)
		check(not str(descriptions.get("pt", "")).is_empty(), "descrição pt presente: %s" % id)
		check(not str(descriptions.get("en", "")).is_empty(), "descrição en presente: %s" % id)
		check(FileAccess.file_exists("%s/%s.png" % [ICON_DIR, id]), "ícone original presente: %s" % id)

func test_profile_reads_the_full_catalog_and_keeps_secret_achievements_hidden() -> void:
	var source := FileAccess.get_file_as_string("res://scripts/main.gd")
	check(source.contains("_load_achievement_catalog()"), "perfil carrega catálogo de metadados")
	check(source.contains("_achievement_description(definition)"), "perfil exibe descrições das conquistas")
	check(source.contains('bool(definition.get("secret", false)) and not unlocked'), "conquistas secretas permanecem ocultas até serem desbloqueadas")
	check(source.contains("_achievement_reward(rarity)"), "perfil apresenta recompensa por raridade")
