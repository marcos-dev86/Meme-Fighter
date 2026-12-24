extends TestCase
## Toda a biblioteca de assets recebida do autor deve permanecer inventariada.
## Áudio sem licença confirmada fica sinalizado para revisão; não é removido automaticamente.

const LEDGER_PATH := "res://docs/ASSETS_LEDGER.md"
const ASSETS_ROOT := "res://assets"
const ALLOWED_STATUS: Array[String] = ["autoral-confirmado", "audio-a-revisar", "licenca-confirmada"]

func test_every_asset_folder_is_in_the_ledger() -> void:
	var rows: Dictionary = _parse_ledger()
	check(not rows.is_empty(), "ledger tem linhas de tabela")
	for folder: String in DirAccess.get_directories_at(ASSETS_ROOT):
		check(rows.has(folder), "pasta assets/%s está no ledger" % folder)
	check(DirAccess.get_files_at(ASSETS_ROOT).is_empty(), "nenhum arquivo solto em assets/")

func test_file_counts_match_ledger() -> void:
	var rows: Dictionary = _parse_ledger()
	for folder: String in rows:
		var path := "%s/%s" % [ASSETS_ROOT, folder]
		if not DirAccess.dir_exists_absolute(path):
			check(false, "ledger cita pasta inexistente: %s" % folder)
			continue
		var expected: int = (rows[folder] as Dictionary)["count"]
		check_eq(_count_assets(path), expected, "contagem de arquivos em assets/%s" % folder)

func test_asset_statuses_are_allowed() -> void:
	var rows: Dictionary = _parse_ledger()
	for folder: String in rows:
		var status: String = (rows[folder] as Dictionary)["status"]
		check(ALLOWED_STATUS.has(status), "status permitido em assets/%s: '%s'" % [folder, status])

func _parse_ledger() -> Dictionary:
	var rows: Dictionary = {}
	for line: String in FileAccess.get_file_as_string(LEDGER_PATH).split("\n"):
		if not line.begins_with("| `assets/"):
			continue
		var cells: PackedStringArray = line.split("|")
		if cells.size() < 5:
			continue
		var folder := cells[1].strip_edges().trim_prefix("`assets/").trim_suffix("`").trim_suffix("/")
		rows[folder] = {"count": cells[2].strip_edges().to_int(), "status": cells[3].strip_edges()}
	return rows

func _count_assets(path: String) -> int:
	var total := 0
	for file_name: String in DirAccess.get_files_at(path):
		if not file_name.ends_with(".import"):
			total += 1
	for sub: String in DirAccess.get_directories_at(path):
		total += _count_assets("%s/%s" % [path, sub])
	return total
