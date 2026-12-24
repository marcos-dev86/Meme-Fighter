extends SceneTree
## Runner de testes. Uso (a partir da raiz do projeto, depois de `godot --headless --import`):
##   godot --headless --path . --script res://tests/run_tests.gd
##   godot --headless --path . --script res://tests/run_tests.gd -- --only=settings
##   godot --headless --path . --script res://tests/run_tests.gd -- --only=audio_bus::test_play_sfx
## Sai com código 0 se tudo passou e 1 se algo falhou.

const TEST_DIRS: Array[String] = ["res://tests/unit", "res://tests/data", "res://tests/integration"]

var _total_checks: int = 0
var _failed_tests: Array[String] = []
var _test_count: int = 0
var _method_filter: String = ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var only_parts: PackedStringArray = _only_filter().split("::")
	var only: String = only_parts[0]
	_method_filter = only_parts[1] if only_parts.size() > 1 else ""
	var started: int = Time.get_ticks_msec()
	for directory: String in TEST_DIRS:
		for file_name: String in DirAccess.get_files_at(directory):
			if file_name.begins_with("test_") and file_name.ends_with(".gd") and (only.is_empty() or only in file_name):
				await _run_file("%s/%s" % [directory, file_name])
	var seconds: float = (Time.get_ticks_msec() - started) / 1000.0
	print("")
	print("RESULTADO: %d testes, %d verificações, %d falha(s), %.1f s" % [
		_test_count, _total_checks, _failed_tests.size(), seconds,
	])
	for entry: String in _failed_tests:
		print("  FALHOU: ", entry)
	print("TESTES_OK" if _failed_tests.is_empty() else "TESTES_FALHARAM")
	quit(0 if _failed_tests.is_empty() else 1)


func _run_file(path: String) -> void:
	var script: GDScript = load(path) as GDScript
	if script == null:
		_failed_tests.append("%s: não carregou (erro de script)" % path)
		return
	var methods: Array[String] = []
	for info: Dictionary in script.get_script_method_list():
		var method_name: String = info["name"]
		if method_name.begins_with("test_"):
			methods.append(method_name)
	methods.sort()
	if methods.is_empty() or not script.can_instantiate():
		_failed_tests.append("%s: script com erro ou sem nenhum teste (test_*)" % path)
		print("  FALHA ", path.get_file(), ": não carregou ou não tem testes")
		return
	for method_name: String in methods:
		if not _method_filter.is_empty() and not method_name.contains(_method_filter):
			continue
		var instance: TestCase = script.new() as TestCase
		instance.tree = self
		await instance.before_each()
		await instance.call(method_name)
		await instance.after_each()
		_test_count += 1
		_total_checks += instance.checks
		var label: String = "%s::%s" % [path.get_file().get_basename(), method_name]
		if instance.failures.is_empty():
			print("  ok    ", label, " (", instance.checks, ")")
		else:
			print("  FALHA ", label)
			for failure: String in instance.failures:
				print("        - ", failure)
				_failed_tests.append("%s: %s" % [label, failure])


func _only_filter() -> String:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--only="):
			return argument.substr(7)
	return ""
