extends TestCase
## Combo, hit-stop, câmera lenta, números de dano e toque duplo.

const STEP := 1.0 / 60.0


func test_combo_counts_and_times_out() -> void:
	var combo := _combo(4) # só a barra de tempo
	combo.confirm_hit(Vector2.ZERO)
	combo.confirm_hit(Vector2.ZERO)
	check_eq(combo.count, 2, "dois golpes seguidos")
	_advance(combo, 0.9)
	check_eq(combo.count, 2, "ainda dentro da janela de 1 s")
	check(combo.timer_ratio() < ComboManager.TIMER_WARN, "barra perto do fim")
	_advance(combo, 0.2)
	check_eq(combo.count, 0, "a janela acabou")


func test_combo_breaks_and_tiers() -> void:
	var combo := _combo(3)
	var tiers: Array[int] = []
	combo.tier_changed.connect(func(tier: int) -> void: tiers.append(tier))
	for i in 9:
		combo.confirm_hit(Vector2.ZERO)
	check_eq(tiers, [1, 2], "sobe de cor nos golpes 5 e 9")
	combo.break_combo()
	check_eq(combo.count, 0, "apanhar zera")


func test_combo_spark_delays_the_count_and_off_disables() -> void:
	var combo := _combo(6) # faísca
	combo.confirm_hit(Vector2(600, 300))
	check_eq(combo.count, 0, "conta quando a faísca chega")
	_advance(combo, ComboManager.SPARK_TIME + 0.02)
	check_eq(combo.count, 1, "a faísca chegou")
	combo.set_preset(ComboManager.OFF)
	combo.confirm_hit(Vector2.ZERO)
	check(not combo.is_visible(), "desligado não mostra")
	check_eq(ComboManager.next_preset(12), 0, "depois do 12 vem desligado")
	check_eq(ComboManager.next_preset(0), 1, "desligado volta ao 1")
	check_eq(ComboManager.PRESETS[ComboManager.DEFAULT_PRESET].size(), 6, "padrão com os seis módulos")


func test_hit_stop_by_strength() -> void:
	var normal := HitTuning.hit_stop(&"normal", 0.05, 0, false, false)
	var strong := HitTuning.hit_stop(&"strong", 0.15, 0, false, false)
	var ult := HitTuning.hit_stop(&"ult", 0.3, 0, false, false)
	check(normal < strong and strong < ult, "golpe mais forte congela mais")
	check(ult <= HitTuning.STOP_CAP, "respeita o teto")
	check_eq(HitTuning.hit_stop(&"block", 0.1, 0, false, false), 0.0, "bloqueio não congela")
	check_eq(HitTuning.hit_stop(&"ult", 0.3, 0, false, true), 0.0, "reduzir efeitos desliga")
	# Como no protótipo, o MODO LEVE corta pela metade antes do teto, então compara um golpe abaixo dele.
	check_near(HitTuning.hit_stop(&"strong", 0.15, 0, true, false), strong * 0.5, 0.001, "modo leve corta pela metade")


func test_time_scaler_freezes_then_slows_and_recovers() -> void:
	var scaler := TimeScaler.new()
	scaler.hit_stop(0.05)
	check_eq(scaler.step(STEP), 0.0, "congelado")
	for i in 4:
		scaler.step(STEP)
	scaler.slow_motion(TimeScaler.SLOW_ROUND_TIME, TimeScaler.SLOW_ROUND_SCALE)
	check_near(scaler.step(STEP), TimeScaler.SLOW_ROUND_SCALE, 0.01, "câmera lenta")
	for i in 60:
		scaler.step(STEP)
	check_eq(scaler.step(STEP), 1.0, "volta ao normal")


func test_damage_numbers_scale() -> void:
	check_eq(DamageNumbers.display_damage(10.0), 100, "escala de RPG")
	check_eq(DamageNumbers.display_damage(500.0), 999, "teto")
	check(DamageNumbers.number_size(30.0, &"ult") > DamageNumbers.number_size(10.0, &"normal"), "golpe maior, número maior")


func test_double_tap_and_dash_key() -> void:
	var setup := BattleModes.versus(&"dogge", &"gadigago", 1, false, &"medium")
	var sim := BattleSim.new(setup, Vector2(0.9, 0.66), RandomNumberGenerator.new())
	sim.start()
	for i in 100:
		sim.step(STEP, STEP)
	var input := PlayerInput.new(0, &"p1")
	input.handle(_press(&"p1_move_right"), sim, 1.0)
	check_eq(sim.fighters[0].dash_time, 0.0, "um toque só anda")
	input.handle(_press(&"p1_move_right"), sim, 1.2)
	check(sim.fighters[0].dash_time > 0.0, "dois toques dão dash")
	input.handle(_press(&"p1_jump"), sim, 2.0)
	check(sim.fighters[0].grounded, "sem pular no meio do dash")
	var other := PlayerInput.new(1, &"p2")
	check(not other.handle(_press(&"p1_attack_light"), sim, 2.0), "o jogador 2 ignora as teclas do 1")
	other.handle(_press(&"p2_attack_light"), sim, 2.0)
	check_eq(sim.fighters[1].attack_id(), &"flash", "jogador 2 ataca")


func _combo(preset: int) -> ComboManager:
	var combo := ComboManager.new()
	combo.set_preset(preset)
	return combo


func _advance(combo: ComboManager, seconds: float) -> void:
	for i in ceili(seconds / STEP):
		combo.step(STEP)


func _press(action: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event
