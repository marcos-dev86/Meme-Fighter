class_name BattleAudio
extends Node
## Sons da luta (variação de tom e ganho) e a trilha que reage ao momento (MusicDynamics).

const SFX := "res://assets/audio/sfx/%s.mp3"
const MUSIC := "res://assets/audio/music/%s.mp3"
const MIN_GAP := 0.05
const RATE_JITTER := 0.06
const GAIN_JITTER := 0.08
const COMBO_PITCH_STEP := 0.015
const COMBO_PITCH_CAP := 0.12
const RATE_TAU := 0.7
const GAIN_DOWN_TAU := 0.09
const GAIN_UP_TAU := 0.5
const MUSIC_RATE_MIN := 0.88
const MUSIC_RATE_MAX := 1.08

var light := false
var rng := RandomNumberGenerator.new()
var _last_time: Dictionary[StringName, float] = {}
var _last_rate: Dictionary[StringName, float] = {}
var _clock := 0.0
var _music: AudioStreamPlayer
var _music_rate := 1.0
var _music_gain := 1.0


func _exit_tree() -> void:
	stop_music()


func stop_music() -> void:
	if _music != null and is_instance_valid(_music):
		_music.stop()
	_music = null


## A música da luta toca num player próprio para variar tom e volume sem afetar os menus.
func play_music(track: String) -> void:
	var path := MUSIC % track
	if not ResourceLoader.exists(path):
		return
	if AudioBus.is_music_playing():
		AudioBus.stop_music(0.3)
	if _music == null:
		_music = AudioStreamPlayer.new()
		_music.bus = GameConstants.BUS_MUSIC
		add_child(_music)
	var stream := load(path) as AudioStreamMP3
	stream.loop = true
	_music.stream = stream
	_music.play()


func play(sound: StringName, gain: float = 1.0, combo: int = 0) -> void:
	var path := SFX % sound
	if not ResourceLoader.exists(path) or _clock - float(_last_time.get(sound, -1.0)) < MIN_GAP:
		return
	_last_time[sound] = _clock
	var spread := RATE_JITTER * (0.5 if light else 1.0)
	var rate := 1.0 + rng.randf_range(-spread, spread)
	# Evita repetir quase o mesmo tom duas vezes seguidas.
	if absf(rate - float(_last_rate.get(sound, 0.0))) < 0.02:
		rate += 0.025 if rate <= 1.0 else -0.025
	_last_rate[sound] = rate
	if combo > 1:
		rate += minf(COMBO_PITCH_CAP, COMBO_PITCH_STEP * (combo - 1))
	var volume := gain * (1.0 + rng.randf_range(-GAIN_JITTER, GAIN_JITTER) * (0.5 if light else 1.0))
	AudioBus.play_sfx(load(path) as AudioStream, linear_to_db(clampf(volume, 0.05, 1.5)), rate)


func hit(result: HitResult, combo: int) -> void:
	if result.blocked:
		play(&"block")
		return
	var sound := &"hit_flesh"
	if result.kind == &"ult":
		sound = &"fire"
		play(&"earth", 0.9)
	elif result.kind == &"crit" or result.kind == &"strong":
		sound = &"hit_heavy"
	play(sound, 1.0, combo)
	for status in result.applied_status:
		if status == &"burn":
			play(&"fire", 0.6)
		elif status == &"freeze":
			play(&"ice", 0.7)
		elif status == &"poison":
			play(&"poison", 0.7)
		else:
			play(&"debuff", 0.7)


## health é a menor fração de vida em jogo; final_round e combo aceleram um pouco a trilha.
func update(delta: float, health: float, final_round: bool, combo: int, knockout: bool, ultimate: bool) -> void:
	_clock += delta
	if _music == null:
		return
	var rate := 1.0
	var gain := 1.0
	if health <= 0.25:
		rate += 0.04 * (1.0 - health / 0.25 * 0.5)
		gain = 1.08
	if final_round:
		rate += 0.02
	if combo >= 5:
		rate += 0.02 * clampf((combo - 4) / 6.0, 0.0, 1.0)
	if ultimate:
		gain *= 0.55
	if knockout:
		rate -= 0.1
		gain *= 0.65
	rate = clampf(rate, MUSIC_RATE_MIN, MUSIC_RATE_MAX)
	if light:
		rate = 1.0
		gain = lerpf(1.0, gain, 0.5)
	_music_rate = lerpf(_music_rate, rate, 1.0 - exp(-delta / RATE_TAU))
	var tau := GAIN_DOWN_TAU if gain < _music_gain else GAIN_UP_TAU
	_music_gain = lerpf(_music_gain, gain, 1.0 - exp(-delta / tau))
	_music.pitch_scale = _music_rate
	_music.volume_db = linear_to_db(maxf(0.05, _music_gain))
