class_name FighterPerks
extends RefCounted
## Passiva exclusiva do personagem (applyAbility do protótipo). Os valores começam neutros.

const SECOND_WIND_AT := 0.2
const REVIVE_HEALTH := 1.0
const REVIVE_INVULNERABLE := 1.0

var ability: StringName = &""
var crit_bonus := 0.0
var start_energy := 0.0
var second_wind := 0.0
var second_wind_used := false
var extra_lives := 0
## Vale para a energia dos golpes e para a da AURA.
var energy_gain_mult := 1.0
var lifesteal := 0.0
var dodge_chance := 0.0
var ult_taken_mult := 1.0
var block_heal := 0.0
var block_energy := 0.0
var burn_dot_mult := 1.0
var dash_cooldown_mult := 1.0
## Verdadeiro quando o último golpe recebido foi desviado pela sorte.
var dodged := false
var rng: RandomNumberGenerator = null


func roll_dodge() -> bool:
	dodged = rng != null and dodge_chance > 0.0 and rng.randf() < dodge_chance
	return dodged


## Segundo Fôlego e vida extra, conferidos depois de perder vida. Valem uma vez por luta.
func survive(fighter: FighterModel) -> void:
	if fighter.health > 0.0:
		if second_wind > 0.0 and not second_wind_used and fighter.health <= fighter.max_health * SECOND_WIND_AT:
			second_wind_used = true
			fighter.health = minf(fighter.max_health, fighter.health + fighter.max_health * second_wind)
			fighter.ability_used.emit(ability)
	elif extra_lives > 0:
		extra_lives -= 1
		fighter.health = REVIVE_HEALTH
		fighter.status.clear()
		fighter.hitstun = 0.0
		fighter.attack = null
		fighter.dash_time = 0.0
		fighter.shielding = false
		fighter.charging = false
		fighter.invulnerable = REVIVE_INVULNERABLE
		fighter.set_state(&"idle")
		fighter.ability_used.emit(ability)
