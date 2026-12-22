extends TestCase
## Política de direitos: todo asset precisa estar no ledger, com contagem exata e status permitido.

const LEDGER_PATH := "res://docs/ASSETS_LEDGER.md"
const ASSETS_ROOT := "res://assets"
const ALLOWED_STATUS: Array[String] = ["propria-codigo", "placeholder-cc0", "propria-confirmada", "cc0"]


func test_every_asset_folder_is_in_the_ledger() -> void:
	var rows: Dictionary = _parse_ledger()
	check(not rows.is_empty(), "ledger tem linhas de tabela")
	for folder in DirAccess.get_directories_at(ASSETS_ROOT):
		check(rows.has(folder), "pasta assets/%s está no ledger" % folder)
	check(DirAccess.get_files_at(ASSETS_ROOT).size() == 0 or _only_imports(ASSETS_ROOT), "nenhum arquivo solto em assets/")


func test_file_counts_match_ledger() -> void:
	var rows: Dictionary = _parse_ledger()
	for folder: String in rows:
		var path: String = "%s/%s" % [ASSETS_ROOT, folder]
		if not DirAccess.dir_exists_absolute(path):
			check(false, "ledger cita pasta inexistente: %s" % folder)
			continue
		var expected: int = (rows[folder] as Dictionary)["count"]
		check_eq(_count_assets(path), expected, "contagem de arquivos em assets/%s" % folder)


func test_ledger_statuses_are_allowed() -> void:
	var rows: Dictionary = _parse_ledger()
	for folder: String in rows:
		var statuses: Array = (rows[folder] as Dictionary)["status"]
		check(not statuses.is_empty(), "assets/%s tem status" % folder)
		for status: String in statuses:
			check(ALLOWED_STATUS.has(status), "status permitido em assets/%s: '%s'" % [folder, status])


func test_no_audio_or_font_files_without_ledger_decision() -> void:
	for extension: String in ["mp3", "ogg", "wav", "ttf", "otf", "woff", "woff2"]:
		var hits: int = _count_by_extension(ASSETS_ROOT, extension)
		check_eq(hits, 0, "nenhum .%s no projeto (política de direitos)" % extension)


func _parse_ledger() -> Dictionary:
	var rows: Dictionary = {}
	for line in FileAccess.get_file_as_string(LEDGER_PATH).split("\n"):
		if not line.begins_with("| `assets/"):
			continue
		var cells: PackedStringArray = line.split("|")
		if cells.size() < 5:
			continue
		var folder: String = cells[1].strip_edges().trim_prefix("`assets/").trim_suffix("`").trim_suffix("/")
		var statuses: Array = []
		for token in cells[3].split("+"):
			statuses.append(token.strip_edges())
		rows[folder] = {"count": cells[2].strip_edges().to_int(), "status": statuses}
	return rows


func _count_assets(path: String) -> int:
	var total: int = 0
	for file_name in DirAccess.get_files_at(path):
		if not file_name.ends_with(".import"):
			total += 1
	for sub in DirAccess.get_directories_at(path):
		total += _count_assets("%s/%s" % [path, sub])
	return total


func _only_imports(path: String) -> bool:
	for file_name in DirAccess.get_files_at(path):
		if not file_name.ends_with(".import"):
			return false
	return true


func _count_by_extension(path: String, extension: String) -> int:
	var total: int = 0
	for file_name in DirAccess.get_files_at(path):
		if file_name.get_extension().to_lower() == extension:
			total += 1
	for sub in DirAccess.get_directories_at(path):
		total += _count_by_extension("%s/%s" % [path, sub], extension)
	return total
