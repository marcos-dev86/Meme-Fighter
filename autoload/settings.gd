extends Node
## Configurações do jogador, persistidas em user://settings.cfg (ConfigFile).
## Valores desconhecidos ou inválidos no arquivo caem nos padrões; nunca derrubam o jogo.

signal changed(section: String, key: String, value: Variant)
signal loaded

const DEFAULT_PATH := "user://settings.cfg"

const DEFAULTS: Dictionary = {
	"audio": {"master": 1.0, "music": 0.8, "ambient": 0.7, "sfx": 0.9},
	"video": {"fullscreen": false, "vsync": true, "show_fps": false},
	"game": {
		"language": "pt", "autosave": true, "tips": true, "light_mode": false,
		"reduce_fx": false, "fight_tutorial": true, "weather": true,
		"waves": true, "night": true, "cutscenes": false, "haptics": true,
		"autosave_interval": 30, "combo_preset": 12,
	},
}

## Caminho do arquivo. Testes apontam para um arquivo temporário.
var config_path: String = DEFAULT_PATH
## Erro da última leitura (OK também quando o arquivo simplesmente não existe).
var last_load_error: Error = OK

var _values: Dictionary = {}


func _init() -> void:
	_values = DEFAULTS.duplicate(true)


func _ready() -> void:
	load_settings()
	apply_video()


func has_key(section: String, key: String) -> bool:
	return DEFAULTS.has(section) and (DEFAULTS[section] as Dictionary).has(key)


func get_value(section: String, key: String) -> Variant:
	assert(has_key(section, key), "Configuração desconhecida: %s/%s" % [section, key])
	return (_values[section] as Dictionary)[key]


## Retorna false se a chave não existe ou o valor é inválido (nada é alterado).
func set_value(section: String, key: String, value: Variant) -> bool:
	if not has_key(section, key):
		return false
	var clean: Variant = _sanitize(section, key, value)
	if clean == null:
		return false
	var current: Variant = (_values[section] as Dictionary)[key]
	if current == clean:
		return true
	(_values[section] as Dictionary)[key] = clean
	changed.emit(section, key, clean)
	return true


func reset_defaults() -> void:
	for section: String in DEFAULTS:
		for key: String in DEFAULTS[section]:
			set_value(section, key, DEFAULTS[section][key])


## Lê o arquivo. Arquivo ausente é normal (usa padrões). Arquivo corrompido: usa padrões e devolve o erro.
func load_settings() -> Error:
	_values = DEFAULTS.duplicate(true)
	var file := ConfigFile.new()
	var err: Error = file.load(config_path)
	last_load_error = OK if err == ERR_FILE_NOT_FOUND else err
	if err == OK:
		for section: String in DEFAULTS:
			for key: String in DEFAULTS[section]:
				var raw: Variant = file.get_value(section, key, DEFAULTS[section][key])
				var clean: Variant = _sanitize(section, key, raw)
				(_values[section] as Dictionary)[key] = clean if clean != null else DEFAULTS[section][key]
	loaded.emit()
	return last_load_error


func save() -> Error:
	var file := ConfigFile.new()
	for section: String in _values:
		for key: String in _values[section]:
			file.set_value(section, key, (_values[section] as Dictionary)[key])
	return file.save(config_path)


func apply_video() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if get_value("video", "fullscreen") \
			else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)
	var vsync := DisplayServer.VSYNC_ENABLED if get_value("video", "vsync") \
			else DisplayServer.VSYNC_DISABLED
	DisplayServer.window_set_vsync_mode(vsync)


## Devolve o valor válido (coagido ao tipo do padrão) ou null se for inválido.
func _sanitize(section: String, key: String, value: Variant) -> Variant:
	var expected: Variant = DEFAULTS[section][key]
	match typeof(expected):
		TYPE_BOOL:
			return value if typeof(value) == TYPE_BOOL else null
		TYPE_FLOAT:
			if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
				return null
			return clampf(float(value), 0.0, 1.0)
		TYPE_INT:
			if typeof(value) != TYPE_INT:
				return null
			if key == "autosave_interval":
				return value if value in [15, 30, 60] else null
			if key == "combo_preset":
				return clampi(value, 0, 12)
			return value
		TYPE_STRING:
			if typeof(value) != TYPE_STRING:
				return null
			if key == "language" and not GameConstants.SUPPORTED_LANGUAGES.has(value):
				return null
			return value
	return null
