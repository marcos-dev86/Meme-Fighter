extends TestCase
## Teste de fumaça do protótipo: todas as telas abrem e reconstroem sem erro.
## (Substitui tools/smoke/smoke_prototipo.gd da Fase 0.)

const PAGES: Array[String] = [
	"home", "play", "options", "status", "progress", "versus", "slots", "missions", "skills", "tower",
	"inventory", "profile", "tutorial", "controls", "exit", "ranking", "cutscene", "world", "battle", "ending",
]
const OPTION_PAGES: Array[String] = ["audio", "game", "controls", "language", "cutscenes"]
const STATUS_PAGES: Array[String] = ["character", "skills", "power", "look"]
const VERSUS_STEPS: Array[String] = ["mode", "difficulty", "characters", "stage", "items"]

var _main: Control


func before_each() -> void:
	_main = (load("res://Main.tscn") as PackedScene).instantiate() as Control
	tree.root.add_child(_main)
	await tree.process_frame


func after_each() -> void:
	_main.queue_free()


func test_all_pages_render() -> void:
	for page: String in PAGES:
		_main.set("page", page)
		_main.call("_render")
		await tree.process_frame
		check(_main.get_child_count() > 0, "página '%s' tem conteúdo" % page)


func test_subpages_render() -> void:
	for option: String in OPTION_PAGES:
		_open("options", "option_page", option)
		check(_main.get_child_count() > 0, "opções/%s" % option)
	for status: String in STATUS_PAGES:
		_open("status", "status_page", status)
		check(_main.get_child_count() > 0, "status/%s" % status)
	for step: String in VERSUS_STEPS:
		_open("versus", "versus_step", step)
		check(_main.get_child_count() > 0, "versus/%s" % step)
	await tree.process_frame


func test_language_switch_keeps_working() -> void:
	for language: String in GameConstants.SUPPORTED_LANGUAGES:
		_main.call("_change_language", language)
		await tree.process_frame
		check(_main.get_child_count() > 0, "idioma %s" % language)
	_main.call("_change_language", GameConstants.DEFAULT_LANGUAGE)


func _open(page: String, variable: String, value: String) -> void:
	_main.set("page", page)
	_main.set(variable, value)
	_main.call("_render")
