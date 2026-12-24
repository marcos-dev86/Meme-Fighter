extends Node
## Barramentos de áudio (Master, Music, SFX, Ambient), música com cross-fade e pool de SFX.
## Os volumes vêm de Settings (audio/*) e são reaplicados quando mudam.

const SFX_POOL_SIZE := 8
const SILENT_DB := -80.0
const SETTINGS_TO_BUS := {
	"master": GameConstants.BUS_MASTER, "music": GameConstants.BUS_MUSIC,
	"sfx": GameConstants.BUS_SFX, "ambient": GameConstants.BUS_AMBIENT,
}

var _music_players: Array[AudioStreamPlayer] = []
var _active_music: int = 0
var _music_tween: Tween
var _sfx_players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ensure_buses()
	for i: int in 2:
		_music_players.append(_make_player(GameConstants.BUS_MUSIC))
	for i: int in SFX_POOL_SIZE:
		_sfx_players.append(_make_player(GameConstants.BUS_SFX))
	Settings.changed.connect(_on_setting_changed)
	Settings.loaded.connect(apply_settings)
	apply_settings()


## Cria Music/SFX/Ambient sob o Master, se ainda não existirem. Pode ser chamado várias vezes.
func ensure_buses() -> void:
	for bus_name: StringName in [GameConstants.BUS_MUSIC, GameConstants.BUS_SFX, GameConstants.BUS_AMBIENT]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var index: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus_name)
			AudioServer.set_bus_send(index, GameConstants.BUS_MASTER)


func set_bus_volume(bus_name: StringName, linear: float) -> void:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index == -1:
		return
	var value: float = clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_volume_db(index, SILENT_DB if value <= 0.0001 else linear_to_db(value))
	AudioServer.set_bus_mute(index, value <= 0.0001)


func get_bus_volume(bus_name: StringName) -> float:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index == -1 or AudioServer.is_bus_mute(index):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(index))


func apply_settings() -> void:
	for key: String in SETTINGS_TO_BUS:
		set_bus_volume(SETTINGS_TO_BUS[key], Settings.get_value("audio", key) as float)


func play_sfx(stream: AudioStream, volume_db: float = 0.0, pitch_scale: float = 1.0) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = _free_sfx_player()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch_scale
	player.play()
	return player


func stop_all_sfx() -> void:
	for player: AudioStreamPlayer in _sfx_players:
		player.stop()
		player.stream = null


func play_music(stream: AudioStream, fade: float = 0.8) -> void:
	var current: AudioStreamPlayer = _music_players[_active_music]
	if current.playing and current.stream == stream:
		return
	_active_music = 1 - _active_music
	var next: AudioStreamPlayer = _music_players[_active_music]
	next.stream = stream
	next.volume_db = SILENT_DB if fade > 0.0 else 0.0
	next.play()
	_cross_fade(current, next, fade)


func stop_music(fade: float = 0.8) -> void:
	_cross_fade(_music_players[_active_music], null, fade)
	if fade <= 0.0:
		for player: AudioStreamPlayer in _music_players:
			player.stream = null


func is_music_playing() -> bool:
	return _music_players[_active_music].playing


func _cross_fade(from: AudioStreamPlayer, to: AudioStreamPlayer, fade: float) -> void:
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	if fade <= 0.0:
		from.stop()
		if to != null:
			to.volume_db = 0.0
		return
	_music_tween = create_tween().set_parallel(true)
	if from.playing:
		_music_tween.tween_property(from, "volume_db", SILENT_DB, fade)
		_music_tween.chain().tween_callback(from.stop)
	if to != null:
		_music_tween.tween_property(to, "volume_db", 0.0, fade)


func _free_sfx_player() -> AudioStreamPlayer:
	for player: AudioStreamPlayer in _sfx_players:
		if not player.playing:
			return player
	return _sfx_players[0]


func _make_player(bus_name: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus_name
	add_child(player)
	return player


func _on_setting_changed(section: String, key: String, value: Variant) -> void:
	if section == "audio" and SETTINGS_TO_BUS.has(key):
		set_bus_volume(SETTINGS_TO_BUS[key], value as float)
