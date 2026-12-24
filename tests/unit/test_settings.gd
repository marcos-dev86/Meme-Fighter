extends TestCase
## Settings: valores, validação, persistência e resistência a arquivo ruim.

const SettingsScript: GDScript = preload("res://autoload/settings.gd")
const TMP_PATH := "user://test_settings.cfg"

var _settings: Node


func before_each() -> void:
	_settings = SettingsScript.new()
	_settings.config_path = TMP_PATH
	_remove_tmp()


func after_each() -> void:
	_settings.free()
	_remove_tmp()


func test_defaults_without_file() -> void:
	check_eq(_settings.load_settings(), OK, "arquivo ausente não é erro")
	check_eq(_settings.get_value("game", "language"), "pt", "idioma padrão")
	check_near(_settings.get_value("audio", "master") as float, 1.0, 0.0001, "volume master padrão")
	check_eq(_settings.get_value("video", "show_fps"), false, "FPS oculto por padrão")
	check_eq(_settings.get_value("video", "fullscreen"), false, "janela inicia em modo janela")
	check_eq(_settings.get_value("video", "vsync"), true, "V-Sync vem ativo por padrão")


func test_set_get_and_clamp() -> void:
	check(_settings.set_value("audio", "music", 0.25), "aceita float válido")
	check_near(_settings.get_value("audio", "music") as float, 0.25, 0.0001, "valor gravado")
	_settings.set_value("audio", "music", 7.0)
	check_near(_settings.get_value("audio", "music") as float, 1.0, 0.0001, "limita em 1.0")
	_settings.set_value("audio", "music", -3)
	check_near(_settings.get_value("audio", "music") as float, 0.0, 0.0001, "limita em 0.0 (aceita int)")


func test_rejects_invalid() -> void:
	check(not _settings.set_value("audio", "inexistente", 1.0), "chave desconhecida")
	check(not _settings.set_value("nada", "x", 1), "seção desconhecida")
	check(not _settings.set_value("video", "fullscreen", "sim"), "tipo errado (bool)")
	check(not _settings.set_value("audio", "sfx", "alto"), "tipo errado (float)")
	check(not _settings.set_value("game", "language", "xx"), "idioma não suportado")
	check_eq(_settings.get_value("game", "language"), "pt", "idioma intacto após rejeição")


func test_changed_signal_only_on_change() -> void:
	var emitted: Array[String] = []
	_settings.changed.connect(func(section: String, key: String, _value: Variant) -> void: emitted.append(section + "/" + key))
	_settings.set_value("game", "language", "en")
	_settings.set_value("game", "language", "en")
	check_eq(emitted, ["game/language"] as Array[String], "emite uma vez, só quando muda")


func test_save_and_reload_roundtrip() -> void:
	_settings.set_value("game", "language", "ja")
	_settings.set_value("audio", "sfx", 0.4)
	_settings.set_value("video", "show_fps", true)
	check_eq(_settings.save(), OK, "salva")
	var other: Node = SettingsScript.new()
	other.config_path = TMP_PATH
	check_eq(other.load_settings(), OK, "relê")
	check_eq(other.get_value("game", "language"), "ja", "idioma persistiu")
	check_near(other.get_value("audio", "sfx") as float, 0.4, 0.0001, "volume persistiu")
	check_eq(other.get_value("video", "show_fps"), true, "bool persistiu")
	other.free()


func test_corrupt_file_falls_back_to_defaults() -> void:
	var file: FileAccess = FileAccess.open(TMP_PATH, FileAccess.WRITE)
	file.store_string("[audio\nmaster = = =\n@@@ lixo sem formato")
	file.close()
	var err: Error = _settings.load_settings()
	check(err != OK, "reporta erro de leitura")
	check_eq(_settings.get_value("game", "language"), "pt", "usa padrões")


func test_out_of_range_values_in_file_are_sanitized() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", 9.5)
	cfg.set_value("game", "language", "klingon")
	cfg.set_value("video", "vsync", "talvez")
	cfg.save(TMP_PATH)
	check_eq(_settings.load_settings(), OK, "arquivo bem formado")
	check_near(_settings.get_value("audio", "master") as float, 1.0, 0.0001, "float limitado")
	check_eq(_settings.get_value("game", "language"), "pt", "idioma inválido vira padrão")
	check_eq(_settings.get_value("video", "vsync"), true, "tipo inválido vira padrão")


func test_new_game_options_validate_integer_values() -> void:
	check(_settings.set_value("game", "autosave_interval", 60), "aceita intervalo de autosave disponível")
	check_eq(_settings.get_value("game", "autosave_interval"), 60, "guarda intervalo")
	check(not _settings.set_value("game", "autosave_interval", 45), "rejeita intervalo não listado")
	check(_settings.set_value("game", "combo_preset", 5), "aceita preset numérico")
	check_eq(_settings.get_value("game", "combo_preset"), 5, "guarda um dos 12 presets")
	_settings.set_value("game", "combo_preset", 40)
	check_eq(_settings.get_value("game", "combo_preset"), 12, "limita preset ao intervalo permitido")

func test_reset_defaults() -> void:
	_settings.set_value("game", "language", "fr")
	_settings.reset_defaults()
	check_eq(_settings.get_value("game", "language"), "pt", "voltou ao padrão")


func _remove_tmp() -> void:
	if FileAccess.file_exists(TMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP_PATH))
