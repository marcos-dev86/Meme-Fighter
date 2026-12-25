class_name BattlePresenter
extends RefCounted
## Transforma os sinais da luta em efeitos: partículas, números, câmera, hit-stop, som e letreiros.
## Só lê a simulação; nada aqui muda dano, vida ou balanceamento.

const EFFECT_SIZES: Dictionary[StringName, Array] = {
	&"block": ["hit_block", 90.0], &"ult": ["hit_ult", 190.0], &"crit": ["hit_strong", 150.0],
	&"strong": ["hit_strong", 110.0], &"normal": ["hit_flash", 80.0],
}
const ITEM_EFFECTS: Dictionary[StringName, String] = {
	&"heal": "item_heal", &"damage": "item_attack", &"speed": "item_haste",
	&"guard": "item_guard", &"energy": "charge_up",
}

var sim: BattleSim
var views: Array[FighterView] = []
var effects: Node2D
var particles: ParticleField
var numbers: DamageNumbers
var camera: CameraDirector
var time_scaler: TimeScaler
var audio: BattleAudio
var announcer: Announcer
var combos: Array[ComboManager] = []
var translate: Callable
var names: Array[String] = ["", ""]
var hud: BattleHud
var reduce := false
var light := false

var _last_health: Array[float] = [0.0, 0.0]
var _energy_full: Array[bool] = [false, false]
var _knockout := false
var _ko_power := 1.0
var _aura_clock := 0.0


func bind(battle: BattleSim) -> void:
	sim = battle
	sim.round_started.connect(_on_round_started)
	sim.fight_called.connect(_on_fight_called)
	sim.attack_started.connect(_on_attack_started)
	sim.jumped.connect(func(_index: int) -> void: audio.play(&"jump", 0.6))
	sim.landed.connect(_on_landed)
	sim.dashed.connect(_on_dashed)
	sim.hit_landed.connect(_on_hit)
	sim.projectiles.launched.connect(_on_launched)
	sim.phase_two.connect(_on_phase_two)
	sim.item_used.connect(_on_item_used)
	sim.ability_triggered.connect(_on_ability)
	sim.round_ended.connect(_on_round_ended)
	for index in combos.size():
		combos[index].tier_changed.connect(_on_tier_changed)


## Depois de cada quadro: aura, energia cheia, câmera do nocaute e trilha.
func tick(delta: float, real_delta: float) -> void:
	var lowest := 1.0
	var ultimate := false
	for index in 2:
		var fighter := sim.fighters[index]
		lowest = minf(lowest, fighter.health / maxf(1.0, fighter.max_health))
		ultimate = ultimate or fighter.attack_id() == &"ultimate"
		var full := fighter.is_energy_full() and not fighter.def.no_energy
		if full and not _energy_full[index] and sim.phase == BattleSim.FIGHT:
			audio.play(&"buff_atk", 0.55)
		_energy_full[index] = full
		_last_health[index] = fighter.health
	_emit_aura(delta)
	for combo in combos:
		combo.step(delta)
	if _knockout:
		var loser := 0 if sim.fighters[0].is_ko else 1
		camera.ko_track(sim.fighters[loser].center(), sim.fighters[1 - loser].center())
	particles.step(delta)
	numbers.step(real_delta)
	camera.step(real_delta)
	var best_combo := combos[0].count if not combos.is_empty() else 0
	audio.update(real_delta, lowest, _is_final_round(), best_combo, time_scaler.is_slow() and _knockout, ultimate)


## Partículas subindo enquanto concentra a AURA.
func _emit_aura(delta: float) -> void:
	_aura_clock += delta
	if _aura_clock < (0.1 if light else 0.05):
		return
	_aura_clock = 0.0
	for fighter in sim.fighters:
		if not fighter.charging:
			continue
		var at := fighter.feet() + Vector2(particles.rng.randf_range(-0.3, 0.3) * fighter.def.draw_width, -8.0)
		particles.add(at, Vector2(0, -particles.rng.randf_range(2.0, 4.0)), 0.4, Color(1.0, 0.82, 0.3, 0.85), 8.0, 0.3)


func _is_final_round() -> bool:
	return (sim.setup.rounds_to_win >= 2 and sim.fighters[0].rounds_won == sim.setup.rounds_to_win - 1
		and sim.fighters[1].rounds_won == sim.setup.rounds_to_win - 1)


func _on_round_started(number: int) -> void:
	_knockout = false
	time_scaler.reset()
	camera.reset()
	particles.clear()
	numbers.clear()
	for combo in combos:
		combo.break_combo()
	for index in 2:
		_last_health[index] = sim.fighters[index].health
		_energy_full[index] = false
		views[index].set_mood(&"intro")
	if _is_final_round():
		announcer.announce(Announcer.FINAL, _t("battle_final_round"), 0.85)
	else:
		announcer.announce(Announcer.ROUND, "%s %d" % [_t("battle_round"), number], 0.85)


func _on_fight_called() -> void:
	announcer.announce(Announcer.FIGHT, _t("battle_fight"), 0.75)
	announcer.flash(0.45, 0.17)
	audio.play(&"hit_heavy", 0.6)
	for view in views:
		view.set_mood(&"")


func _on_attack_started(index: int, attack_id: StringName) -> void:
	if attack_id == &"ultimate":
		announcer.announce(Announcer.BANNER, _t("ult_impact"), 0.8)
		audio.play(&"charge")
		particles.burst(sim.fighters[index].center(), 12, 3.0, 0.3, Color(1.0, 0.8, 0.3))
	else:
		audio.play(&"swing", 0.35)


func _on_launched(shot: Projectile) -> void:
	particles.burst(shot.position, 10, 4.0, 0.3, Color(1.0, 0.75, 0.25))
	audio.play(&"earth", 0.6)
	camera.shake(3.0)


func _on_landed(index: int) -> void:
	particles.dust(sim.fighters[index].feet(), 0.8, 0)
	audio.play(&"landing", 0.5)


func _on_dashed(index: int) -> void:
	var fighter := sim.fighters[index]
	particles.dust(fighter.feet(), 1.0, fighter.dash_direction)
	audio.play(&"dodge", 0.5)


func _on_hit(result: HitResult) -> void:
	var fraction := result.dealt / maxf(1.0, result.defender_max_health)
	var effect: Array = EFFECT_SIZES[result.kind]
	EffectSprite.spawn(effects, str(effect[0]), result.point, float(effect[1]), result.direction < 0)
	if result.blocked:
		particles.block_sparks(result.point, result.direction)
	else:
		particles.impact(result.point, result.direction, result.kind)
	var attacker := views[result.attacker_index]
	if result.kind == &"ult" and attacker.sprites.burst != null:
		_show_burst(attacker, result.point)
	var defender := 1 - result.attacker_index
	if result.dealt > 0.0:
		numbers.add(result.number_point, result.dealt, result.kind, defender, _t("battle_crit") if result.kind == &"crit" else "")
	var combo_count := _count_combo(result)
	audio.hit(result, combo_count)
	if sim.setup.training and result.attacker_index == 0:
		_log_training(result, combo_count)
	time_scaler.hit_stop(HitTuning.hit_stop(result.kind, fraction, combo_count, light, reduce))
	if result.kind == &"crit" or result.kind == &"ult":
		camera.kick(result.point, CameraDirector.KICK_CRIT)
	elif result.kind == &"strong":
		camera.kick(result.point, CameraDirector.KICK_STRONG)
	camera.shake(float(HitTuning.STYLE[result.kind]["shake"]))
	_ko_power = HitTuning.ko_power(fraction, result.kind)


## Explosão desenhada do SUPER (burst.png), no ponto do impacto: cresce um pouco e some.
func _show_burst(attacker: FighterView, at: Vector2) -> void:
	var burst := Sprite2D.new()
	burst.texture = attacker.sprites.burst
	burst.position = at
	var size := attacker.model.def.draw_width * 1.2 / burst.texture.get_width()
	burst.scale = Vector2.ONE * size * (1.0 if reduce else 0.6)
	effects.add_child(burst)
	var tween := burst.create_tween().set_parallel(true)
	if not reduce:
		tween.tween_property(burst, "scale", Vector2.ONE * size * 1.15, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(burst, "modulate:a", 0.0, 0.25).set_delay(0.2)
	tween.chain().tween_callback(burst.queue_free)


func _log_training(result: HitResult, combo: int) -> void:
	var text := "%s  %d" % [String(result.attack_id).to_upper(), DamageNumbers.display_damage(result.dealt)]
	if result.blocked:
		text += "  ·  BLOCK"
	elif result.kind == &"crit":
		text += "  ·  " + _t("battle_crit")
	if combo > 1:
		text += "  ·  %s %d" % [_t("combo_label"), combo]
	hud.training_log.push_front(text)
	hud.training_log.resize(mini(hud.training_log.size(), 5))


## Conta o golpe para quem acertou (bloqueado não conta) e quebra o combo de quem apanhou.
func _count_combo(result: HitResult) -> int:
	if result.blocked or result.dealt <= 0.0:
		return 0
	var attacker := result.attacker_index
	combos[1 - attacker].break_combo()
	combos[attacker].confirm_hit(camera.world_transform() * result.point)
	return combos[attacker].count + combos[attacker].sparks.size()


func _on_tier_changed(tier: int) -> void:
	if tier > 0:
		audio.play(&"speed_up", 0.45)


func _on_phase_two(index: int) -> void:
	announcer.announce(Announcer.BANNER, _t("boss_phase2"), 1.3)
	announcer.flash(0.3, 0.2)
	audio.play(&"encounter")
	audio.play(&"charge", 0.8)
	camera.shake(9.0)
	particles.burst(sim.fighters[index].center(), 20, 6.0, 0.5, Color(1.0, 0.3, 0.2))


## Passiva do personagem em ação. A sorte é discreta; as que salvam da derrota são anunciadas.
func _on_ability(index: int, ability: StringName) -> void:
	var at := sim.fighters[index].center()
	if sim.fighters[index].perks.dodged:
		particles.burst(at, 8, 2.5, 0.4, Color(1.0, 0.84, 0.35))
		audio.play(&"dodge", 0.5)
		return
	announcer.announce(Announcer.BANNER, _t("ability_" + String(ability)), 1.0)
	particles.burst(at, 18, 4.0, 0.5, Color(0.55, 1.0, 0.6))
	audio.play(&"heal")


func _on_item_used(index: int, item: StringName) -> void:
	var effect: StringName = ItemTable.ITEMS[item]["effect"]
	if effect == &"bomb":
		var target := 1 - index
		var victim := sim.fighters[target]
		EffectSprite.spawn(effects, "bomb", victim.center(), 150.0)
		var dealt := _last_health[target] - victim.health
		if dealt > 0.0:
			numbers.add(victim.center() - Vector2(0, victim.height() * 0.4), dealt, &"strong", target)
			combos[target].break_combo()
			_ko_power = HitTuning.ko_power(dealt / maxf(1.0, victim.max_health), &"strong")
		camera.shake(6.0)
		audio.play(&"earth")
		return
	EffectSprite.spawn(effects, str(ITEM_EFFECTS[effect]), sim.fighters[index].center(), 140.0)
	audio.play(&"heal" if effect == &"heal" else &"use_item")


func _on_round_ended(winner: int, by_time: bool) -> void:
	var final := winner >= 0 and sim.fighters[winner].rounds_won >= sim.setup.rounds_to_win
	if not by_time:
		_knockout = true
		var loser := 0 if sim.fighters[0].is_ko else 1
		time_scaler.hit_stop(HitTuning.KO_STOP * (0.5 if light else 1.0) if not reduce else 0.0)
		if not reduce:
			if final:
				time_scaler.slow_motion(TimeScaler.SLOW_FINAL_TIME, TimeScaler.SLOW_FINAL_SCALE)
			else:
				time_scaler.slow_motion(TimeScaler.SLOW_ROUND_TIME, TimeScaler.SLOW_ROUND_SCALE)
		camera.ko_zoom(sim.fighters[loser].center(), sim.fighters[1 - loser].center(), final, _ko_power)
		announcer.flash(0.5 if final else 0.3, 0.2)
		audio.play(&"enemy_death", 0.8)
	var sub := _t("battle_draw_round")
	if winner >= 0:
		views[winner].set_mood(&"victory")
		sub = "%s %s" % [names[winner], _t("battle_wins_round")]
	for combo in combos:
		combo.break_combo()
	announcer.announce(Announcer.RESULT, _t("battle_ko") if not by_time else _t("battle_time_up"), CombatConfig.ROUND_END_TIME, sub)


func _t(key: String) -> String:
	return str(translate.call(key))
