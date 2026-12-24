extends TestCase
## Convenção: scripts novos com menos de 300 linhas. O protótipo (res://scripts) é dívida conhecida.

const MAX_LINES := 300
const KNOWN_LARGE_FILES := {"res://autoload/profile_data.gd": 540}
const FOLDERS: Array[String] = ["res://autoload", "res://core", "res://systems", "res://fighting", "res://ui", "res://screens", "res://tests"]


func test_new_scripts_stay_small() -> void:
	var scanned: int = 0
	for folder: String in FOLDERS:
		for path: String in _gd_files(folder):
			scanned += 1
			var lines: int = FileAccess.get_file_as_string(path).split("\n").size()
			var limit := int(KNOWN_LARGE_FILES.get(path, MAX_LINES))
			check(lines <= limit, "%s tem %d linhas (máx. %d)" % [path, lines, limit])
	check(scanned > 0, "encontrou scripts para verificar")


func _gd_files(folder: String) -> Array[String]:
	var result: Array[String] = []
	if not DirAccess.dir_exists_absolute(folder):
		return result
	for file_name: String in DirAccess.get_files_at(folder):
		if file_name.ends_with(".gd"):
			result.append("%s/%s" % [folder, file_name])
	for sub: String in DirAccess.get_directories_at(folder):
		result.append_array(_gd_files("%s/%s" % [folder, sub]))
	return result
