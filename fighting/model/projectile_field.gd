class_name ProjectileField
extends RefCounted
## Os SUPERs que estão voando na arena.

signal launched(shot: Projectile)

## Distância em que a CPU percebe um projétil vindo na direção dela.
const THREAT_RANGE := 260.0

var shots: Array[Projectile] = []


## Um passo de luta: lança, move e resolve acertos. Devolve os golpes que encostaram.
func update(fighters: Array[FighterModel], delta: float, rng: RandomNumberGenerator) -> Array[HitResult]:
	for index in fighters.size():
		var attack := fighters[index].attack
		if attack == null or attack.launched or not attack.def.projectile or attack.phase != AttackState.ACTIVE:
			continue
		attack.launched = true
		var shot := Projectile.new(index, fighters[index], attack.def)
		shots.append(shot)
		launched.emit(shot)
	step(delta)
	var results: Array[HitResult] = []
	for shot in shots:
		var result := CombatResolver.resolve_shot(shot, fighters[shot.owner_index], fighters[1 - shot.owner_index], rng)
		if result != null:
			result.attacker_index = shot.owner_index
			results.append(result)
	return results


## Só o movimento (também usado depois do fim do round).
func step(delta: float) -> void:
	for shot in shots:
		shot.advance(delta)
	shots = shots.filter(func(shot: Projectile) -> bool: return not shot.is_gone())


func threatens(index: int, target: FighterModel) -> bool:
	for shot in shots:
		var gap := (target.center_x() - shot.position.x) * shot.direction
		if shot.owner_index != index and not shot.has_hit and gap > 0.0 and gap < THREAT_RANGE:
			return true
	return false


func clear() -> void:
	shots.clear()
