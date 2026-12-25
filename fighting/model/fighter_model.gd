class_name FighterModel
extends FighterBody
## Simulação de um lutador, sem nós: posição, estados, golpes, defesa, energia e vida.
## Porte de Fighter.ts. "x" é a borda esquerda da largura de desenho e "y" é o topo.

signal damaged(amount: float, blocked: bool)
signal knocked_out
signal ability_used(ability: StringName)

var state: StringName = &"idle"
var state_time := 0.0

var health := 100.0
var max_health := 100.0
var energy := 0.0
var rounds_won := 0
var is_ko := false

var speed := 4.0
var dash_speed := 16.0
var flash_damage := 10.0
var strong_damage := 15.0
var ultimate_damage := 30.0
var shield_cost := CombatConfig.SHIELD_COST
var damage_dealt_mult := 1.0
var damage_taken_mult := 1.0
var status_chance_mult := 1.0
var status_procs: Array[Dictionary] = []
var status := FighterStatus.new()

var shielding := false
var charging := false
var attack: AttackState = null
var hitstun := 0.0
var invulnerable := 0.0
var dash_time := 0.0
var dash_cooldown := 0.0
var dash_direction := 1
var phase := 1
var base_procs: Array[Dictionary] = []
var perks := FighterPerks.new()


func _init(fighter_def: FighterDef, aspect: float = 1.0, hp_mult: float = 1.0, dmg_mult: float = 1.0) -> void:
	def = fighter_def
	idle_aspect = maxf(aspect, 0.05)
	max_health = def.max_health * hp_mult
	health = max_health
	speed = def.speed
	dash_speed = def.dash_speed
	flash_damage = def.flash_damage * dmg_mult
	strong_damage = def.strong_damage * dmg_mult
	ultimate_damage = def.ultimate_damage * dmg_mult
	shield_cost = def.shield_cost
	status.immune = def.status_immunities.duplicate()
	status.duration_mult = def.status_duration_mult
	status_procs = def.status_procs.duplicate(true)
	energy = CombatConfig.MAX_ENERGY if def.no_energy else 0.0


## Vazio (tamanho zero) fora da fase ativa.
func hitbox() -> Rect2:
	if attack == null or attack.phase != AttackState.ACTIVE or attack.def.projectile:
		return Rect2()
	var hurt := hurtbox()
	var x: float = hurt.end.x if facing == 1 else hurt.position.x - attack.def.reach
	return Rect2(x, hurt.position.y - attack.def.rise, attack.def.reach, hurt.size.y + attack.def.rise)


func attack_id() -> StringName:
	return attack.def.id if attack != null else &""


func attack_damage(id: StringName) -> float:
	match id:
		&"flash":
			return flash_damage
		&"strong":
			return strong_damage
		&"ultimate":
			return ultimate_damage
	return 0.0


func is_energy_full() -> bool:
	return energy >= CombatConfig.MAX_ENERGY


func can_act() -> bool:
	return (not is_ko and not shielding and not charging and hitstun <= 0.0 and attack == null
		and dash_time <= 0.0 and not status.has(&"stun"))


func can_dash() -> bool:
	return can_act() and grounded and dash_cooldown <= 0.0 and not status.has(&"freeze")


func set_state(next: StringName) -> void:
	if state != next:
		state = next
		state_time = 0.0


func walk(direction: int, frame_scale: float) -> void:
	if not can_act() or direction == 0:
		return
	var slow: float = CombatConfig.FREEZE_SPEED if status.has(&"freeze") else 1.0
	position.x += float(direction) * speed * slow * frame_scale
	facing = 1 if direction > 0 else -1
	set_state(&"walk")


func stop_walking() -> void:
	if can_act() and state == &"walk":
		set_state(&"idle")


func jump() -> bool:
	if not can_act() or not grounded:
		return false
	velocity_y = -CombatConfig.JUMP_POWER
	grounded = false
	return true


func start_dash(direction: int) -> bool:
	if not can_dash():
		return false
	dash_time = CombatConfig.DASH_DURATION
	dash_cooldown = CombatConfig.DASH_COOLDOWN * perks.dash_cooldown_mult
	dash_direction = 1 if direction >= 0 else -1
	set_state(&"dash")
	return true


func start_attack(attack_def: AttackDef) -> bool:
	if not can_act():
		return false
	if attack_def.id == &"ultimate" and not def.no_energy:
		if not is_energy_full():
			return false
		energy = 0.0
	attack = AttackState.new(attack_def)
	# O SUPER usa o estado "dash" no original; aqui ele tem nome próprio para a animação.
	set_state(attack_def.id)
	return true


func gain_energy(amount: float) -> void:
	if not def.no_energy:
		energy = minf(CombatConfig.MAX_ENERGY, energy + amount)


func set_shield(held: bool) -> void:
	if held and not shielding and can_act():
		shielding = true
		set_state(&"shield")
	elif not held and shielding:
		shielding = false
		if not is_ko and hitstun <= 0.0:
			set_state(&"idle")


func set_charge(held: bool) -> void:
	if held and not charging and can_act() and not def.no_energy:
		charging = true
		set_state(&"charge")
	elif not held and charging:
		charging = false
		if not is_ko and hitstun <= 0.0:
			set_state(&"idle")


func would_block() -> bool:
	return shielding and energy >= shield_cost


## Aplica um golpe. Devolve o dano que realmente saiu da vida.
func take_hit(damage: float) -> float:
	perks.dodged = false
	if is_ko or invulnerable > 0.0:
		return 0.0
	var blocked := would_block()
	if not blocked and perks.roll_dodge():
		ability_used.emit(perks.ability)
		return 0.0
	var amount := damage
	hit_flash = CombatConfig.HIT_FLASH_TIME
	hit_flash_power = 0.45 if blocked else 1.0
	if blocked:
		amount = damage * (1.0 - CombatConfig.SHIELD_REDUCTION)
		energy -= shield_cost
		hitstun = CombatConfig.BLOCK_HITSTUN
		health = minf(max_health, health + max_health * perks.block_heal)
		gain_energy(perks.block_energy)
	else:
		attack = null
		dash_time = 0.0
		charging = false
		shielding = false
		hitstun = CombatConfig.HITSTUN_BASE + damage * CombatConfig.HITSTUN_PER_DAMAGE
		set_state(&"hurt")
	var before := health
	health = maxf(0.0, health - amount * damage_taken_mult)
	var dealt := before - health
	damaged.emit(dealt, blocked)
	_check_knockout()
	return dealt


func apply_status(kind: StringName, seconds: float) -> bool:
	if is_ko or not status.apply(kind, seconds):
		return false
	if kind == &"stun":
		attack = null
		dash_time = 0.0
		charging = false
		shielding = false
		set_state(&"idle")
	return true


## Volta ao começo de um round. Bônus de itens usados continuam (como no protótipo).
func reset_for_round(spawn_x: float, feet_y: float, look: int) -> void:
	if phase == 2:
		PhaseTwo.revert(self)
	health = max_health
	energy = CombatConfig.MAX_ENERGY if def.no_energy else perks.start_energy
	is_ko = false
	shielding = false
	charging = false
	attack = null
	status.clear()
	hitstun = 0.0
	invulnerable = 0.0
	dash_time = 0.0
	dash_cooldown = 0.0
	hit_flash = 0.0
	react_time = 0.0
	react_power = 0.0
	place(spawn_x, feet_y, look)
	set_state(&"idle")
	state_time = 0.0


func update(delta: float) -> void:
	var frame_scale := delta * 60.0
	state_time += delta
	if charging:
		gain_energy(CombatConfig.CHARGE_PER_SECOND * perks.energy_gain_mult * delta)
	invulnerable = maxf(0.0, invulnerable - delta)
	tick_visuals(delta)
	_tick_status(delta)
	if hitstun > 0.0:
		hitstun = maxf(0.0, hitstun - delta)
		if hitstun <= 0.0 and not is_ko and not shielding:
			set_state(&"idle")
	_apply_gravity(frame_scale)
	if is_ko:
		return
	if dash_time > 0.0:
		position.x += float(dash_direction) * dash_speed * frame_scale
		dash_time -= delta
		if dash_time <= 0.0001:
			dash_time = 0.0
			if hitstun <= 0.0 and not shielding and attack == null:
				set_state(&"idle")
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	if attack != null and attack.advance(delta):
		attack = null
		set_state(&"idle")


func _tick_status(delta: float) -> void:
	if is_ko:
		return
	var dps := status.tick(delta)
	if dps > 0.0 and invulnerable <= 0.0:
		health = maxf(0.0, health - dps * delta)
		_check_knockout()


func _check_knockout() -> void:
	if not is_ko:
		perks.survive(self)
	if health <= 0.0 and not is_ko:
		is_ko = true
		shielding = false
		charging = false
		attack = null
		set_state(&"ko")
		knocked_out.emit()
