class_name FighterMotion
extends RefCounted
## Escolhe o quadro de cada animação. Só aparência: lê a simulação e não altera nada.
## Quem não tem quadros extras (sprites.extended) continua exatamente como antes.

const JUMP := &"jump"
const TAKEOFF_TIME := 0.07
const LANDING_TIME := 0.09
## Velocidade vertical (px por passo) que separa subida, topo e queda.
const APEX_RISING := -4.0
const APEX_FALLING := 5.0
const IDLE_FRAME_TIME := 0.1
const CHARGE_FRAME_TIME := 0.07
## Passos originais do ciclo de caminhada.
const WALK_STEPS := 5.0
const GUARD_FRAME_TIME := 0.2
const KO_FRAME_TIME := 0.6
const INTRO_FRAME_TIME := 0.3
const VICTORY_FRAME_TIME := 0.22

var _air_time := 0.0
var _land_time := 0.0


## delta é o da luta: no hit-stop o pulo congela junto.
func track(model: FighterModel, delta: float) -> void:
	if not model.grounded:
		_air_time += delta
		_land_time = LANDING_TIME
		return
	_air_time = 0.0
	_land_time = maxf(0.0, _land_time - delta)


func is_jumping(model: FighterModel) -> bool:
	return not model.grounded or _land_time > 0.0


func frame(animation: StringName, model: FighterModel, sprites: FighterSprites, mood_clock: float) -> int:
	var count := sprites.frame_count(animation)
	if count <= 1:
		return 0
	var time := model.state_time
	match animation:
		&"walk":
			# Com quadros a mais, o ciclo de passos mantém a mesma duração.
			var step := CombatConfig.WALK_FRAME_TIME
			if sprites.extended.has(animation):
				step *= WALK_STEPS / float(count)
			return int(time / step) % count
		&"intro":
			return int(mood_clock / _paced(INTRO_FRAME_TIME, animation, sprites)) % count
		&"victory":
			return int(mood_clock / _paced(VICTORY_FRAME_TIME, animation, sprites)) % count
		JUMP:
			return _jump_frame(model)
	if not sprites.extended.has(animation):
		return _original_frame(animation, model, count)
	match animation:
		&"idle":
			return int(time / IDLE_FRAME_TIME) % count
		&"charge":
			return int(time / CHARGE_FRAME_TIME) % count
		&"strong":
			return _uppercut_frame(model)
		&"flash":
			if model.attack == null or model.attack.phase == AttackState.ACTIVE:
				return 1
			return 0 if model.attack.phase == AttackState.STARTUP else 2
		&"cast":
			var progress := 0.0 if model.attack == null else model.attack.time / maxf(0.01, model.attack.def.startup)
			return clampi(int(progress * count), 0, count - 1)
		&"dash":
			return _original_frame(animation, model, count)
		&"guard":
			return 0 if time < 0.05 else 1 + int(time / GUARD_FRAME_TIME) % 2
		&"hurt":
			return 0 if time < 0.05 else (1 if time < 0.16 else 2)
		&"ko":
			return 0 if time < 0.14 else 1 + int(time / KO_FRAME_TIME) % 2
	return 0


func _original_frame(animation: StringName, model: FighterModel, count: int) -> int:
	if animation == &"dash":
		var progress := 1.0 - model.dash_time / CombatConfig.DASH_DURATION
		return clampi(int(progress * count), 0, count - 1)
	return int(model.state_time / CombatConfig.WALK_FRAME_TIME) % count


func _paced(time: float, animation: StringName, sprites: FighterSprites) -> float:
	return time * 0.5 if sprites.extended.has(animation) else time


## Agacha e sobe no preparo, golpeia com o braço no alto e volta.
func _uppercut_frame(model: FighterModel) -> int:
	var attack := model.attack
	if attack == null:
		return 4
	if attack.phase == AttackState.STARTUP:
		return 0 if attack.time < attack.def.startup * 0.6 else 1
	if attack.phase == AttackState.ACTIVE:
		return 2 if attack.time < attack.def.active * 0.5 else 3
	return 3 if attack.time < attack.def.recovery * 0.4 else 4


func _jump_frame(model: FighterModel) -> int:
	if model.grounded:
		return 4
	if _air_time < TAKEOFF_TIME:
		return 0
	if model.velocity_y < APEX_RISING:
		return 1
	return 2 if model.velocity_y <= APEX_FALLING else 3
