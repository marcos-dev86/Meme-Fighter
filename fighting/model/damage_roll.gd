class_name DamageRoll
extends RefCounted
## Dano aleatório dentro da faixa do golpe e acerto crítico (damageRoll.ts).


static func roll(base: float, spread: float, crit_chance: float, crit_mult: float, rng: RandomNumberGenerator) -> Dictionary:
	var damage := base * (1.0 - spread + 2.0 * spread * rng.randf())
	var chance := clampf(crit_chance, 0.0, CombatConfig.CRIT_CHANCE_CAP)
	var crit := chance > 0.0 and rng.randf() < chance
	if crit:
		damage *= crit_mult
	return {"damage": damage, "crit": crit}
