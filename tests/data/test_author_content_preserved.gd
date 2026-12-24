extends TestCase
## Evita que o conteúdo autoral (personagens e nomes do jogo) volte a ser removido por uma blacklist genérica.

const MAIN_PATH := "res://scripts/main.gd"
const I18N_PATH := "res://data/i18n.json"

func test_author_character_names_are_present() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	for name: String in ["TROLL FACE", "CARA TRANQUILO", "SAHUR GOD", "SAHUR EVIL", "KUROSHIO"]:
		check(source.contains(name), "nome autoral preservado: %s" % name)

func test_prototype_translation_tables_are_complete() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(I18N_PATH))
	check(parsed is Dictionary, "i18n.json é válido")
	if not parsed is Dictionary:
		return
	var strings: Dictionary = (parsed as Dictionary).get("strings", {})
	for language: String in ["pt", "en", "es", "fr", "ja"]:
		check(strings.has(language), "idioma presente: %s" % language)
		if not strings.has(language):
			continue
		var table: Dictionary = strings[language]
		for key: String in ["options_title", "profile_tab_info", "profile_tab_ach", "profile_tab_look", "vs_pick_p1", "battle_round", "ach_count", "ach_status_unlocked", "ach_status_locked", "profile_look_hint", "vs_keyboard_hint"]:
			check(table.has(key), "[%s] preserva chave %s" % [language, key])
