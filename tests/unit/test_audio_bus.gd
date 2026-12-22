extends TestCase
## AudioBus (autoload): barramentos, volumes, ligação com Settings, SFX e música.

var _bus: Node
var _settings: Node
var _saved_music: float


func before_each() -> void:
	_bus = autoload_node("AudioBus")
	_settings = autoload_node("Settings")
	_saved_music = _settings.get_value("audio", "music") as float


func after_each() -> void:
	_settings.set_value("audio", "music", _saved_music)
	_bus.stop_music(0.0)
	_bus.stop_all_sfx()
	await tree.create_timer(0.15).timeout  # deixa o mixer de áudio soltar os playbacks


func test_buses_exist() -> void:
	check(_bus != null, "autoload AudioBus carregado")
	for bus_name: StringName in [GameConstants.BUS_MASTER, GameConstants.BUS_MUSIC, GameConstants.BUS_SFX, GameConstants.BUS_AMBIENT]:
		check(AudioServer.get_bus_index(bus_name) != -1, "barramento existe: %s" % bus_name)


func test_ensure_buses_is_idempotent() -> void:
	var count: int = AudioServer.bus_count
	_bus.ensure_buses()
	check_eq(AudioServer.bus_count, count, "não duplica barramentos")


func test_set_bus_volume_and_mute() -> void:
	_bus.set_bus_volume(GameConstants.BUS_SFX, 0.5)
	check_near(_bus.get_bus_volume(GameConstants.BUS_SFX) as float, 0.5, 0.01, "volume 0.5")
	_bus.set_bus_volume(GameConstants.BUS_SFX, 0.0)
	check_near(_bus.get_bus_volume(GameConstants.BUS_SFX) as float, 0.0, 0.0001, "volume 0 muta")
	_bus.apply_settings()


func test_settings_change_updates_bus() -> void:
	_settings.set_value("audio", "music", 0.3)
	check_near(_bus.get_bus_volume(GameConstants.BUS_MUSIC) as float, 0.3, 0.01, "Settings -> barramento Music")


func test_play_sfx_uses_pool() -> void:
	var player: AudioStreamPlayer = _bus.play_sfx(_silence(), 0.0, 1.0)
	check(player.playing, "SFX tocando")
	check_eq(player.bus, GameConstants.BUS_SFX, "SFX no barramento SFX")


func test_music_play_and_stop() -> void:
	var stream: AudioStreamWAV = _silence()
	_bus.play_music(stream, 0.0)
	check(_bus.is_music_playing(), "música tocando")
	_bus.stop_music(0.0)
	check(not _bus.is_music_playing(), "música parada")


func _silence() -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = 8000
	var data := PackedByteArray()
	data.resize(2000)
	wav.data = data
	return wav
