class_name FighterAbilities
extends RefCounted
## Liga a passiva de um personagem (AbilityTable) a um lutador recém-criado.


static func apply(fighter: FighterModel, rng: RandomNumberGenerator) -> void:
	var data: Dictionary = AbilityTable.ABILITIES.get(fighter.def.id, {})
	if data.is_empty():
		return
	var perks := fighter.perks
	perks.rng = rng
	perks.ability = data["id"]
	perks.crit_bonus = float(data.get("crit_bonus", 0.0))
	perks.start_energy = float(data.get("start_energy", 0.0))
	perks.second_wind = float(data.get("second_wind", 0.0))
	perks.extra_lives = int(data.get("extra_lives", 0))
	perks.energy_gain_mult = float(data.get("energy_gain", 1.0))
	perks.lifesteal = float(data.get("lifesteal", 0.0))
	perks.dodge_chance = float(data.get("dodge", 0.0))
	perks.ult_taken_mult = float(data.get("ult_taken", 1.0))
	perks.block_heal = float(data.get("block_heal", 0.0))
	perks.block_energy = float(data.get("block_energy", 0.0))
	perks.burn_dot_mult = float(data.get("burn_dot", 1.0))
	perks.dash_cooldown_mult = float(data.get("dash_cooldown", 1.0))
	fighter.damage_taken_mult *= float(data.get("damage_taken", 1.0))
	fighter.shield_cost *= float(data.get("shield_cost", 1.0))
	fighter.dash_speed *= float(data.get("dash_speed", 1.0))
	fighter.status.duration_mult *= float(data.get("status_duration", 1.0))
	for kind: StringName in data.get("immune", []):
		if not fighter.status.immune.has(kind):
			fighter.status.immune.append(kind)
	for proc: Dictionary in data.get("procs", []):
		fighter.status_procs.append(proc.duplicate(true))
	fighter.energy = maxf(fighter.energy, perks.start_energy)
