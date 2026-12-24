class_name PhaseTwo
extends RefCounted
## Segunda fase de chefe: liga e desliga o reforço sem apagar bônus de itens.

const STRONG_MULT := 1.25
const FLASH_MULT := 1.25
const ULTIMATE_MULT := 1.2
const SPEED_MULT := 1.2
const DASH_MULT := 1.1
const PROC_MULT := 1.6


static func can_enter(fighter: FighterModel) -> bool:
	return (fighter.def.has_phases and fighter.phase == 1 and not fighter.is_ko
		and fighter.health <= fighter.max_health * CombatConfig.PHASE2_HEALTH_RATIO)


## Fase 2: mais forte e rápido, energia cheia e um rugido curto sem levar dano.
static func enter(fighter: FighterModel) -> void:
	fighter.base_procs = fighter.status_procs.duplicate(true)
	apply(fighter)
	fighter.energy = CombatConfig.MAX_ENERGY
	fighter.attack = null
	fighter.hitstun = 0.0
	fighter.dash_time = 0.0
	fighter.invulnerable = CombatConfig.PHASE2_INVULN
	fighter.set_state(&"idle")


static func apply(fighter: FighterModel) -> void:
	fighter.phase = 2
	fighter.strong_damage *= STRONG_MULT
	fighter.flash_damage *= FLASH_MULT
	fighter.ultimate_damage *= ULTIMATE_MULT
	fighter.speed *= SPEED_MULT
	fighter.dash_speed *= DASH_MULT
	for proc in fighter.status_procs:
		proc["chance"] = minf(1.0, float(proc["chance"]) * PROC_MULT)


static func revert(fighter: FighterModel) -> void:
	fighter.phase = 1
	fighter.strong_damage /= STRONG_MULT
	fighter.flash_damage /= FLASH_MULT
	fighter.ultimate_damage /= ULTIMATE_MULT
	fighter.speed /= SPEED_MULT
	fighter.dash_speed /= DASH_MULT
	fighter.status_procs = fighter.base_procs
