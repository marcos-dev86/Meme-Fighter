class_name CpuBrain
extends RefCounted
## IA de luta (CpuController.ts): toma uma decisão e a mantém pelo tempo de reação.

const THREAT_RANGE := 200.0
const ATTACK_RANGE := 150.0
const DASH_RANGE := 260.0
const CHARGE_STOP_RANGE := 260.0
const CHARGE_START_RANGE := 420.0
const CHARGE_CHANCE := 0.02
## O SUPER atravessa a arena, então pode ser lançado de longe.
const ULT_RANGE := 700.0
const FLASH_SHARE := 0.64

var params: Dictionary = {}
var rng: RandomNumberGenerator
var _decision_timer := 0.0
var _move_direction := 0


func _init(difficulty: StringName, random: RandomNumberGenerator) -> void:
	params = DifficultyTable.params(difficulty)
	rng = random


## Fase 2 do chefe: decide mais rápido, ataca, defende e usa o SUPER com mais frequência.
func enrage() -> void:
	params["react_min"] = float(params["react_min"]) * 0.7
	params["react_max"] = float(params["react_max"]) * 0.7
	params["attack"] = minf(0.92, float(params["attack"]) + 0.2)
	params["ult"] = minf(1.0, float(params["ult"]) + 0.3)
	params["shield"] = minf(0.8, float(params["shield"]) + 0.1)


## incoming: há um SUPER voando na direção dela.
func tick(me: FighterModel, foe: FighterModel, delta: float, incoming: bool = false) -> void:
	if me.is_ko:
		return
	var distance := absf(me.position.x - foe.position.x)
	var swinging := foe.attack != null and not foe.attack.def.projectile and foe.attack.phase != AttackState.RECOVERY
	var threatened := incoming or (swinging and distance < THREAT_RANGE)
	if incoming and me.energy < me.shield_cost and rng.randf() < float(params["shield"]):
		me.jump()
	elif threatened and me.can_act() and rng.randf() < float(params["shield"]):
		me.set_shield(true)
	elif me.shielding and not threatened:
		me.set_shield(false)
	if me.shielding:
		return
	if bool(params["farms_aura"]) and not me.def.no_energy:
		_farm_aura(me, distance)
		if me.charging:
			return
	_decision_timer -= delta
	if _decision_timer <= 0.0:
		_decide(me, foe, distance)
	if me.can_act() and _move_direction != 0:
		me.walk(_move_direction, delta * 60.0)
	else:
		me.stop_walking()


func _farm_aura(me: FighterModel, distance: float) -> void:
	if me.charging and (distance < CHARGE_STOP_RANGE or me.is_energy_full()):
		me.set_charge(false)
	elif (not me.charging and distance > CHARGE_START_RANGE and me.energy < CombatConfig.MAX_ENERGY * 0.6
			and me.can_act() and rng.randf() < CHARGE_CHANCE):
		me.set_charge(true)


func _decide(me: FighterModel, foe: FighterModel, distance: float) -> void:
	_decision_timer = rng.randf_range(float(params["react_min"]), float(params["react_max"]))
	_move_direction = 0
	var facing_foe := (foe.center_x() - me.center_x()) * me.facing > 0.0
	if me.is_energy_full() and facing_foe and distance < ULT_RANGE and me.can_act() and rng.randf() < float(params["ult"]):
		me.start_attack(CombatLibrary.attack(&"ultimate"))
	elif distance < ATTACK_RANGE and me.can_act():
		var roll := rng.randf()
		var aggression := float(params["attack"])
		if roll < aggression * FLASH_SHARE:
			me.start_attack(CombatLibrary.attack(&"flash"))
		elif roll < aggression:
			# O gancho é curto: de longe ele só bateria no ar.
			var gap := absf(foe.center_x() - me.center_x()) - (me.hurtbox().size.x + foe.hurtbox().size.x) * 0.5
			var close := gap < CombatLibrary.attack(&"strong").reach
			me.start_attack(CombatLibrary.attack(&"strong" if close else &"flash"))
		elif roll < aggression + (1.0 - aggression) * 0.5:
			_move_direction = -me.facing
	elif distance > DASH_RANGE and me.can_dash():
		me.start_dash(me.facing)
	elif distance >= ATTACK_RANGE:
		_move_direction = 1 if foe.position.x > me.position.x else -1
