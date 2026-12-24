class_name FighterStatus
extends RefCounted
## Efeitos de status (queimadura, congelamento, veneno e atordoamento) de um lutador.

const KINDS: Array[StringName] = [&"burn", &"freeze", &"poison", &"stun"]

var immune: Array[StringName] = []
var duration_mult := 1.0
## Quem pôs a queimadura pode fazê-la doer mais.
var burn_mult := 1.0
var _left: Dictionary[StringName, float] = {}


func has(kind: StringName) -> bool:
	return _left.get(kind, 0.0) > 0.0


func has_any() -> bool:
	return not _left.is_empty()


func active_kinds() -> Array[StringName]:
	var result: Array[StringName] = []
	for kind in KINDS:
		if has(kind):
			result.append(kind)
	return result


func time_left(kind: StringName) -> float:
	return _left.get(kind, 0.0)


## Fica sempre a maior duração entre a atual e a nova. Devolve false se o alvo é imune.
func apply(kind: StringName, seconds: float) -> bool:
	if immune.has(kind):
		return false
	_left[kind] = maxf(_left.get(kind, 0.0), seconds * duration_mult)
	return true


func clear() -> void:
	_left.clear()
	burn_mult = 1.0


## Avança os tempos e devolve o dano por segundo ativo neste quadro.
func tick(delta: float) -> float:
	var dps := 0.0
	for kind in KINDS:
		var left: float = _left.get(kind, 0.0)
		if left <= 0.0:
			continue
		if kind == &"burn":
			dps += CombatConfig.BURN_DPS * burn_mult
		elif kind == &"poison":
			dps += CombatConfig.POISON_DPS
		if left - delta <= 0.0:
			_left.erase(kind)
		else:
			_left[kind] = left - delta
	return dps
