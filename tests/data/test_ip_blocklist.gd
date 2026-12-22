extends TestCase
## Política de direitos: nenhum texto visível ao jogador cita obras, marcas ou memes de terceiros.
## A lista abaixo cresce conforme novos riscos são identificados.

const I18N_PATH := "res://data/i18n.json"
const BLOCKED_TERMS: Array[String] = [
	"troll face", "trollface", "sahur", "tung tung", "sigma boy", "cara tranquilo", "chill guy", "doge",
	"pokemon", "pokémon", "nintendo", "mario", "zelda", "sonic", "mortal kombat", "street fighter",
	"disney", "marvel", "minecraft", "roblox", "fortnite", "naruto", "dragon ball", "pikachu",
]
# Ids internos tolerados por enquanto (dívida técnica: viram FighterDef na Fase 2/4).
const LEGACY_IDS: Array[String] = ["troll_face", "sahur", "sahur_god", "sahur_evil", "cara_tranquilo", "npc_seis_sete"]


func test_player_visible_texts_have_no_blocked_terms() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(I18N_PATH))
	check(data is Dictionary, "i18n.json é um JSON válido")
	var strings: Dictionary = (data as Dictionary)["strings"]
	var scanned: int = 0
	for language: String in strings:
		var table: Dictionary = strings[language]
		for key: String in table:
			scanned += 1
			var text: String = str(table[key]).to_lower()
			for term in BLOCKED_TERMS:
				if _contains_word(text, term):
					check(false, "[%s] %s cita '%s'" % [language, key, term])
	check(scanned > 4000, "varreu todas as traduções (%d)" % scanned)


func test_legacy_ids_stay_confined_to_the_prototype() -> void:
	for folder: String in ["res://autoload", "res://core", "res://systems", "res://fighting", "res://ui", "res://screens"]:
		for path in _text_files(folder):
			var text: String = FileAccess.get_file_as_string(path)
			for legacy_id in LEGACY_IDS:
				check(not text.contains(legacy_id), "%s não deve usar o id legado '%s'" % [path, legacy_id])


func _contains_word(text: String, term: String) -> bool:
	var regex := RegEx.new()
	regex.compile("(^|[^a-zà-ú0-9])" + term + "([^a-zà-ú0-9]|$)")
	return regex.search(text) != null


func _text_files(folder: String) -> Array[String]:
	var result: Array[String] = []
	if not DirAccess.dir_exists_absolute(folder):
		return result
	for file_name in DirAccess.get_files_at(folder):
		if file_name.get_extension() in ["gd", "tscn", "tres", "json"]:
			result.append("%s/%s" % [folder, file_name])
	for sub in DirAccess.get_directories_at(folder):
		result.append_array(_text_files("%s/%s" % [folder, sub]))
	return result
