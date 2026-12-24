class_name TimeScaler
extends RefCounted
## Hit-stop e câmera lenta. step() devolve quanto do tempo real a luta deve usar (0 = congelada).

const SLOW_FINAL_TIME := 0.95
const SLOW_FINAL_SCALE := 0.28
const SLOW_ROUND_TIME := 0.42
const SLOW_ROUND_SCALE := 0.55
const SLOW_HOLD := 0.6

var _stop_left := 0.0
var _slow_left := 0.0
var _slow_total := 0.0
var _slow_scale := 1.0


func hit_stop(seconds: float) -> void:
	if seconds > 0.0:
		_stop_left = minf(HitTuning.STOP_CAP, maxf(_stop_left, seconds))


func slow_motion(seconds: float, scale: float) -> void:
	if seconds > 0.0 and (_slow_left <= 0.0 or scale < _slow_scale):
		_slow_total = seconds
		_slow_left = seconds
		_slow_scale = scale


func reset() -> void:
	_stop_left = 0.0
	_slow_left = 0.0


func is_stopped() -> bool:
	return _stop_left > 0.0


func is_slow() -> bool:
	return _slow_left > 0.0


## O congelamento conta em tempo real (sempre termina); a câmera lenta volta ao normal em rampa.
func step(real_delta: float) -> float:
	if _stop_left > 0.0:
		_stop_left = maxf(0.0, _stop_left - real_delta)
		return 0.0
	if _slow_left <= 0.0:
		return 1.0
	_slow_left = maxf(0.0, _slow_left - real_delta)
	var progress := 1.0 - _slow_left / _slow_total
	var ramp := clampf((progress - SLOW_HOLD) / (1.0 - SLOW_HOLD), 0.0, 1.0)
	return lerpf(_slow_scale, 1.0, JuiceEase.out_cubic(ramp))
