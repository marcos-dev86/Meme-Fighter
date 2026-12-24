class_name HitTuning
extends RefCounted
## Intensidade de cada tipo de acerto (KIND_STYLE de combatFx.ts e combatDynamics.ts).

const STYLE: Dictionary = {
	&"normal": {"sparks": 6, "speed": 3.0, "color": Color8(255, 225, 90), "flash_size": 52.0, "flash_time": 0.09, "shake": 0.0, "react": 0.7, "number_scale": 1.0, "number_color": Color("#ff4545"), "number_life": 0.9},
	&"strong": {"sparks": 10, "speed": 4.2, "color": Color8(255, 170, 60), "flash_size": 84.0, "flash_time": 0.11, "shake": 3.0, "react": 1.1, "number_scale": 1.2, "number_color": Color("#ff3030"), "number_life": 0.95},
	&"crit": {"sparks": 14, "speed": 5.2, "color": Color8(255, 70, 70), "flash_size": 118.0, "flash_time": 0.13, "shake": 5.0, "react": 1.4, "number_scale": 1.45, "number_color": Color("#ff1f1f"), "number_life": 1.15},
	&"ult": {"sparks": 26, "speed": 7.2, "color": Color8(255, 140, 30), "flash_size": 230.0, "flash_time": 0.19, "shake": 10.0, "react": 2.2, "number_scale": 1.6, "number_color": Color("#ff2a2a"), "number_life": 1.3},
	&"block": {"sparks": 5, "speed": 2.6, "color": Color8(90, 205, 255), "flash_size": 60.0, "flash_time": 0.09, "shake": 0.0, "react": 0.4, "number_scale": 0.8, "number_color": Color("#c94c4c"), "number_life": 0.8},
}

## Hit-stop base por tipo, em segundos.
const STOP: Dictionary = {&"strong": 0.045, &"crit": 0.07, &"ult": 0.11}
const NORMAL_STOP := 0.018
const STOP_CAP := 0.14
const KO_STOP := 0.12


static func react_power(kind: StringName) -> float:
	return float(STYLE.get(kind, STYLE[&"normal"])["react"])


## Congelamento curto do acerto, proporcional ao dano e à sequência (hitStopForDamage).
static func hit_stop(kind: StringName, fraction: float, combo: int, light: bool, reduce: bool) -> float:
	if reduce or kind == &"block" or fraction <= 0.0:
		return 0.0
	var weight := minf(1.0, fraction / 0.12)
	var seconds := 0.0
	if kind == &"normal":
		if fraction >= 0.05:
			seconds = NORMAL_STOP * clampf((fraction - 0.05) / 0.07, 0.0, 1.0)
	else:
		seconds = float(STOP.get(kind, 0.0)) * (0.55 + 0.95 * weight)
	if combo > 3:
		seconds *= maxf(0.55, 1.0 - 0.06 * float(combo - 3))
	if light:
		seconds *= 0.5
	return minf(STOP_CAP, seconds)


## Força do zoom do nocaute conforme o golpe que derrubou (koPower).
static func ko_power(fraction: float, kind: StringName) -> float:
	var bonus := 0.25 if kind == &"ult" else (0.15 if kind == &"crit" else (0.07 if kind == &"strong" else 0.0))
	return minf(1.5, 0.7 + 0.55 * clampf(fraction / 0.12, 0.0, 1.0) + bonus)
