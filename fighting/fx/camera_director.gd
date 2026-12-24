class_name CameraDirector
extends RefCounted
## Pancada de câmera nos golpes fortes, zoom no nocaute e tremor (CameraKick do protótipo).
## Não move nós: devolve a transformação que a arena aplica no mundo.

const KICK_UP := 0.06
const KICK_TIME := 0.26
const KICK_STRONG := 0.014
const KICK_CRIT := 0.028
const KO_ROUND := 0.035
const KO_FINAL := 0.075
const KO_HOLD := 0.52
const KO_OUT := 0.42
const KO_ROLL_ROUND := 0.9
const KO_ROLL_FINAL := 1.7
const SHAKE_TIME := 0.14

var reduce := false
var light := false
var rng := RandomNumberGenerator.new()
var _kick_age := -1.0
var _kick_amount := 0.0
var _kick_focus := Vector2.ZERO
var _ko_age := -1.0
var _ko_amount := 0.0
var _ko_roll := 0.0
var _ko_focus := Vector2.ZERO
var _winner_focus := Vector2.ZERO
var _shake_amount := 0.0
var _shake_left := 0.0


func reset() -> void:
	_kick_age = -1.0
	_ko_age = -1.0
	_shake_left = 0.0


func kick(focus: Vector2, amount: float) -> void:
	if reduce or amount <= 0.0:
		return
	var scaled := amount * (0.5 if light else 1.0)
	if _kick_age >= 0.0 and scaled < _kick_amount * (1.0 - _kick_age / KICK_TIME):
		return
	_kick_age = 0.0
	_kick_amount = scaled
	_kick_focus = focus


func shake(amount: float) -> void:
	var scaled := amount * (0.5 if light else 1.0)
	if reduce or scaled <= 0.0:
		return
	_shake_amount = maxf(_shake_amount * (_shake_left / SHAKE_TIME), scaled)
	_shake_left = SHAKE_TIME


func ko_zoom(focus: Vector2, winner_focus: Vector2, final: bool, power: float) -> void:
	if reduce:
		return
	var strength := clampf(power, 0.5, 1.5)
	var side := -1.0 if focus.x <= winner_focus.x else 1.0
	_ko_age = 0.0
	_ko_amount = (KO_FINAL if final else KO_ROUND) * strength * (0.6 if light else 1.0)
	_ko_roll = (KO_ROLL_FINAL if final else KO_ROLL_ROUND) * strength * side * (0.5 if light else 1.0)
	_ko_focus = focus
	_winner_focus = winner_focus


## Segue o corpo caindo enquanto o zoom do nocaute está ativo.
func ko_track(focus: Vector2, winner_focus: Vector2) -> void:
	if _ko_age >= 0.0:
		_ko_focus = _ko_focus.lerp(focus, 0.25)
		_winner_focus = winner_focus


func step(real_delta: float) -> void:
	if _kick_age >= 0.0:
		_kick_age += real_delta
		if _kick_age > KICK_TIME:
			_kick_age = -1.0
	if _ko_age >= 0.0:
		_ko_age += real_delta
		if _ko_age > KO_HOLD + KO_OUT + 0.12:
			_ko_age = -1.0
	_shake_left = maxf(0.0, _shake_left - real_delta)


## Transformação do mundo (arena 1280x720) neste quadro.
func world_transform() -> Transform2D:
	var kick_zoom := 0.0
	if _kick_age >= 0.0:
		var up := clampf(_kick_age / KICK_UP, 0.0, 1.0)
		var down := clampf((_kick_age - KICK_UP) / (KICK_TIME - KICK_UP), 0.0, 1.0)
		kick_zoom = _kick_amount * up * (1.0 - JuiceEase.out_cubic(down))
	var ko_zoom_amount := 0.0
	var roll := 0.0
	var focus := _ko_focus
	if _ko_age >= 0.0:
		var envelope := JuiceEase.out_cubic(_ko_age / 0.14) * (1.0 - JuiceEase.out_cubic((_ko_age - KO_HOLD) / KO_OUT))
		ko_zoom_amount = _ko_amount * envelope
		roll = deg_to_rad(_ko_roll * envelope)
		var slide := 0.5 * JuiceEase.out_cubic((_ko_age - KO_HOLD * 0.45) / (KO_HOLD * 0.8))
		focus = focus.lerp(_winner_focus, slide)
	if ko_zoom_amount < kick_zoom:
		focus = _kick_focus
	var zoom := 1.0 + kick_zoom + ko_zoom_amount
	var middle := Vector2(CombatConfig.ARENA_SIZE) * 0.5
	var offset := Vector2.ZERO
	if _shake_left > 0.0:
		var size := _shake_amount * _shake_left / SHAKE_TIME
		offset = Vector2(rng.randf_range(-size, size), rng.randf_range(-size, size))
	var shift := (middle - focus) * (zoom - 1.0) if zoom > 1.0 else Vector2.ZERO
	var result := Transform2D(roll, Vector2(zoom, zoom), 0.0, Vector2.ZERO)
	result.origin = middle + shift + offset - result.basis_xform(middle)
	return result
