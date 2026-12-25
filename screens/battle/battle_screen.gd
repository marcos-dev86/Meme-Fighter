class_name BattleScreen
extends Control
## A luta na tela: monta a arena, roda a simulação, lê os comandos e cuida de pausa e fim.

## action é "rematch", "next_floor" ou "exit".
signal finished(action: StringName)
signal paused
signal match_recorded(earned: Dictionary)

const MAX_FRAME := 0.05
const STEP := 1.0 / 60.0
const MUSIC_BATTLE := "move_forward"
const MUSIC_BOSS := "goblin_king"
const MUSIC_TOWER := "retrofuture"

var sim: BattleSim
var setup: BattleSetup
var translate: Callable
var language := "pt"
var fighter_names: Array[String] = ["", ""]

var _frame := Control.new()
var _world := Node2D.new()
var _presenter := BattlePresenter.new()
var _hud := BattleHud.new()
var _combo_views: Array[ComboView] = []
var _shots := ProjectileView.new()
var _inputs: Array[PlayerInput] = []
var _menu: BattleMenu
var _paused := false
var _ended := false


## Chame antes de pôr na árvore.
func configure(battle_setup: BattleSetup, translator: Callable, lang: String, names: Array[String]) -> void:
	setup = battle_setup
	translate = translator
	language = lang
	fighter_names = names


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var backdrop := ColorRect.new()
	backdrop.color = Color.BLACK
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	_frame.size = CombatConfig.ARENA_SIZE
	_frame.clip_contents = true
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_frame)
	_build_match()
	_fit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_fit()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and sim != null and sim.phase == BattleSim.FIGHT and not _paused:
		_set_paused(true)


func is_paused() -> bool:
	return _paused


func _build_match() -> void:
	var reduce := bool(Settings.get_value("game", "reduce_fx"))
	var light := bool(Settings.get_value("game", "light_mode"))
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	sim = BattleSim.new(setup, Vector2(FighterLayout.aspect(setup.player_id), FighterLayout.aspect(setup.opponent_id)), rng)

	var arena := ArenaView.new()
	arena.setup(setup.stage)
	_frame.add_child(_world)
	_world.add_child(arena)
	for index in 2:
		var view := FighterView.new()
		view.reduce = reduce
		view.light = light
		_world.add_child(view)
		_presenter.views.append(view)
	_shots.views = _presenter.views
	_world.add_child(_shots)
	_presenter.effects = Node2D.new()
	_presenter.particles = ParticleField.new()
	_presenter.particles.light = light
	_presenter.numbers = DamageNumbers.new()
	for node: Node2D in [_presenter.effects, _presenter.particles, _presenter.numbers]:
		_world.add_child(node)

	_presenter.camera = CameraDirector.new()
	_presenter.camera.reduce = reduce
	_presenter.camera.light = light
	_presenter.time_scaler = TimeScaler.new()
	_presenter.audio = BattleAudio.new()
	_presenter.audio.light = light
	add_child(_presenter.audio)
	_presenter.translate = translate
	_presenter.hud = _hud
	_presenter.names = fighter_names
	_presenter.reduce = reduce
	_presenter.light = light

	_build_hud(reduce, light)
	_shots.sim = sim
	_presenter.bind(sim)
	sim.match_ended.connect(_on_match_ended)
	for index in 2:
		_presenter.views[index].setup(sim.fighters[index])
		_hud.sprites.append(_presenter.views[index].sprites)
	_build_inputs()
	_presenter.audio.play_music(MUSIC_TOWER if setup.kind == BattleSetup.TOWER else (MUSIC_BOSS if setup.boss_fight else MUSIC_BATTLE))
	sim.start()


func _build_hud(reduce: bool, light: bool) -> void:
	_hud.sim = sim
	_hud.names = fighter_names
	_hud.reduce = reduce
	_hud.light = light
	_hud.round_label = str(translate.call("battle_round"))
	_hud.size = CombatConfig.ARENA_SIZE
	_frame.add_child(_hud)
	var words: Array[String] = []
	for index in 5:
		words.append(str(translate.call("combo_word_%d" % (index + 1))))
	var preset := int(Settings.get_value("game", "combo_preset"))
	for side in 2:
		var combo := ComboManager.new()
		combo.light = light
		combo.anchor = ComboManager.ANCHOR if side == 0 else Vector2(1280.0 - ComboManager.ANCHOR.x, ComboManager.ANCHOR.y)
		combo.set_preset(preset if side == 0 or setup.is_versus_humans() else ComboManager.OFF)
		_presenter.combos.append(combo)
		var view := ComboView.new()
		view.combo = combo
		view.words = words
		view.label = str(translate.call("combo_label"))
		view.size = CombatConfig.ARENA_SIZE
		_frame.add_child(view)
		_combo_views.append(view)
	var announcer := Announcer.new()
	announcer.reduce = reduce
	announcer.light = light
	announcer.size = CombatConfig.ARENA_SIZE
	_frame.add_child(announcer)
	_presenter.announcer = announcer


func _build_inputs() -> void:
	if setup.opponent_is_cpu:
		_inputs.append(PlayerInput.new(0, InputActions.SOLO_PREFIX))
		_hud.item_keys = ["E", "E"]
	else:
		_inputs.append(PlayerInput.new(0, &"p1"))
		_inputs.append(PlayerInput.new(1, &"p2"))
		_hud.item_keys = ["R", "KP6 / P"]


## Encaixa os 1280x720 na janela, com faixas pretas se a proporção for outra.
func _fit() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var factor := minf(size.x / CombatConfig.ARENA_SIZE.x, size.y / CombatConfig.ARENA_SIZE.y)
	_frame.scale = Vector2(factor, factor)
	_frame.position = (size - CombatConfig.ARENA_SIZE * factor) * 0.5


func _process(delta: float) -> void:
	if sim == null or _paused:
		return
	advance(minf(delta, MAX_FRAME))


## Um quadro da luta. Separado do _process para os testes e capturas controlarem o tempo.
func advance(real_delta: float) -> void:
	for input in _inputs:
		input.poll(sim)
	var scaled := real_delta * _presenter.time_scaler.step(real_delta)
	# Passos curtos: nenhuma fase de golpe é pulada em um quadro longo.
	var steps := ceili(scaled / STEP - 0.001)
	for i in steps:
		sim.step(scaled / steps, real_delta / steps)
	_presenter.tick(scaled, real_delta)
	for view in _presenter.views:
		view.sync(scaled, real_delta)
	_shots.queue_redraw()
	_world.transform = _presenter.camera.world_transform()
	_hud.step(real_delta)
	for view in _combo_views:
		view.step(real_delta)
	_presenter.announcer.step(real_delta)


func _unhandled_input(event: InputEvent) -> void:
	if sim == null:
		return
	if event.is_action_pressed(InputActions.PAUSE) and not event.is_echo():
		get_viewport().set_input_as_handled()
		if not _ended:
			_set_paused(not _paused)
		return
	if _paused or _ended:
		return
	var now := Time.get_ticks_msec() / 1000.0
	var used := false
	for input in _inputs:
		used = input.handle(event, sim, now) or used
	if used:
		get_viewport().set_input_as_handled()


func _set_paused(value: bool) -> void:
	_paused = value
	for input in _inputs:
		input.forget_taps()
	_close_menu()
	if not value:
		return
	paused.emit()
	_open_menu(str(translate.call("battle_paused")), [], [
		[translate.call("battle_continue"), func() -> void: _set_paused(false)],
		[translate.call("battle_rematch"), func() -> void: finished.emit(&"rematch")],
		[translate.call("battle_exit_menu"), func() -> void: finished.emit(&"exit")],
	])


func _open_menu(title: String, lines: Array[String], options: Array[Array], armed_later: bool = false) -> void:
	_close_menu()
	_menu = BattleMenu.new()
	_frame.add_child(_menu)
	_menu.open(title, lines, options, armed_later)


func _close_menu() -> void:
	if _menu != null:
		_menu.queue_free()
		_menu = null


func _on_match_ended(winner: int) -> void:
	_ended = true
	var now := Time.get_datetime_dict_from_system()
	var earned := BattleRewards.apply(ProfileData, sim, int(Time.get_unix_time_from_system() / 86400.0), int(now["hour"]))
	match_recorded.emit(earned)
	if winner == 0 and not setup.training:
		_presenter.audio.play(&"levelup", 0.8)
	var lines: Array[String] = []
	var stars := _victory_stars(winner)
	if stars > 0:
		lines.append("★".repeat(stars) + "☆".repeat(3 - stars))
	if int(earned["diamonds"]) > 0:
		lines.append("+%d Diamond Meme" % int(earned["diamonds"]))
	for id: String in earned["unlocked"]:
		lines.append("+ %s" % CombatLibrary.fighter(StringName(id)).display_name)
	_open_menu(_result_title(winner), lines, _result_options(winner), true)


## Uma estrela por vencer, mais uma por não perder round e outra por terminar com metade da vida.
func _victory_stars(winner: int) -> int:
	if winner != 0 and setup.opponent_is_cpu:
		return 0
	var champion := sim.fighters[winner]
	var clean := sim.fighters[1 - winner].rounds_won <= 0
	var healthy := champion.health >= champion.max_health * 0.5
	return 1 + int(clean or healthy) + int(clean and healthy)


## Fração de vida com que o jogador terminou a luta.
func player_health_ratio() -> float:
	return clampf(sim.fighters[0].health / maxf(1.0, sim.fighters[0].max_health), 0.0, 1.0)


func _result_title(winner: int) -> String:
	if setup.kind == BattleSetup.BOSS and winner == 0:
		return str(translate.call("boss_victory"))
	if setup.kind == BattleSetup.RIVAL and winner == 0:
		return str(translate.call("rival_victory"))
	if setup.kind == BattleSetup.TOWER and winner != 0:
		return str(translate.call("tower_fell"))
	return "%s %s" % [fighter_names[winner], translate.call("battle_wins_match")]


func _result_options(winner: int) -> Array[Array]:
	var options: Array[Array] = []
	if setup.kind == BattleSetup.TOWER and winner == 0:
		options.append([translate.call("tower_next"), func() -> void: finished.emit(&"next_floor")])
		options.append([translate.call("tower_leave"), func() -> void: finished.emit(&"exit")])
		return options
	options.append([translate.call("battle_rematch"), func() -> void: finished.emit(&"rematch")])
	options.append([translate.call("battle_menu"), func() -> void: finished.emit(&"exit")])
	return options
