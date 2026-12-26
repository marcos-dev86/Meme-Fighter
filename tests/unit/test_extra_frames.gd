extends TestCase
## Quadros extras (seis personagens): carga, andar refeito, pulo, apoio e quem ficou de fora.

const TRIAL: Array[StringName] = [&"dogge", &"gadigago", &"orc", &"soldier", &"ninja", &"mystic"]
## Quem tem o andar refeito, com as duas pernas se mexendo.
const STRIDING: Array[StringName] = [&"dogge", &"gadigago", &"soldier", &"ninja"]
## Quem tem a aura de seis quadros feita a partir das artes do autor.
const AURA: Array[StringName] = [&"orc", &"soldier", &"ninja", &"mystic"]


func test_trial_fighters_load_every_extra_frame() -> void:
	for id in TRIAL:
		var sprites := FighterSprites.load_for(id)
		check_eq(sprites.frame_count(&"jump"), 5, "%s tem o pulo" % id)
		for animation: StringName in [&"flash", &"guard", &"hurt", &"cast", &"ko"]:
			check_eq(sprites.frame_count(animation), 3, "%s: %s com 3 quadros" % [id, animation])
		# O Orc é o único do lote com um segundo quadro original de investida.
		check_eq(sprites.frame_count(&"dash"), 4 if id == &"orc" else 3, "%s: investida" % id)
		check_eq(sprites.frame_count(&"idle"), 8, "%s: respiração em 8 passos" % id)
		check_eq(sprites.frame_count(&"walk"), 10, "%s: caminhada em 10 passos" % id)
		check_eq(sprites.frame_count(&"charge"), 6 if id in AURA else 5, "%s: quadros da aura" % id)
		check_eq(sprites.frame_count(&"strong"), 5, "%s: gancho em 5 quadros" % id)
		check_eq(sprites.ult_frames.size(), 3, "%s: efeito do SUPER" % id)
		# O Ninja não tem esfera própria no material original.
		check_eq(sprites.orb_frames.size(), 0 if id == &"ninja" else 3, "%s: orbe" % id)


func test_striding_fighters_use_the_new_walk_cycle() -> void:
	for id in STRIDING:
		var sprites := FighterSprites.load_for(id)
		for i in 10:
			var path := sprites.frames.get_frame_texture(&"walk", i).resource_path
			check(path.ends_with("%s/stride_%d.png" % [id, i]), "%s passo %d: %s" % [id, i, path])
			# Apoio fixo: o corpo não treme de um passo para o outro.
			check_eq(sprites.anchor(&"walk", i), sprites.anchor(&"walk", 0), "%s apoio %d" % [id, i])


func test_new_aura_stays_centered_on_the_feet() -> void:
	for id in AURA:
		var sprites := FighterSprites.load_for(id)
		for i in 6:
			var tex := sprites.frames.get_frame_texture(&"charge", i)
			check(tex.resource_path.ends_with("%s/%s.png" % [id, FighterSprites.AURA_POSES[i]]), "%s aura %d" % [id, i])
			check_eq(sprites.anchor(&"charge", i), 0.0, "%s aura %d sem tremer" % [id, i])
			check_eq(sprites.lift(&"charge", i), (sprites.frame_height - tex.get_height()) * 0.5, "%s aura %d no chão" % [id, i])


func test_orc_is_about_as_tall_as_the_soldier() -> void:
	var orc := CombatLibrary.fighter(&"orc").draw_width / FighterLayout.aspect(&"orc")
	var soldier := CombatLibrary.fighter(&"soldier").draw_width / FighterLayout.aspect(&"soldier")
	check(absf(orc - soldier) / soldier < 0.1, "Orc %.0f, Soldado %.0f" % [orc, soldier])


func test_padded_frames_keep_the_feet_on_the_floor() -> void:
	for id in TRIAL:
		var sprites := FighterSprites.load_for(id)
		for i in 5:
			var tex := sprites.frames.get_frame_texture(&"jump", i)
			check_eq(sprites.lift(&"jump", i), (sprites.frame_height - tex.get_height()) * 0.5, "%s jump%d" % [id, i + 1])


## Pulo e gancho saem de outra pose: o apoio usado tem de bater com o desenho, sem teleporte.
func test_rigged_frames_stand_where_the_fighter_is() -> void:
	for id in TRIAL:
		var sprites := FighterSprites.load_for(id)
		for case: Array in [[&"jump", 0], [&"jump", 4], [&"strong", 4]]:
			var animation: StringName = case[0]
			var index: int = case[1]
			var tex := sprites.frames.get_frame_texture(animation, index)
			var drift := sprites._support_offset(tex, false) - sprites.anchor(animation, index)
			check(absf(drift) <= 16.0, "%s %s %d deslocado em %.0f px" % [id, animation, index, drift])


func test_other_fighters_are_unchanged() -> void:
	var sprites := FighterSprites.load_for(&"tank")
	check_eq(sprites.frame_count(&"jump"), 0, "sem pulo novo")
	check_eq(sprites.frame_count(&"idle"), 1, "parado como antes")
	check(sprites.extended.is_empty(), "nenhuma animação trocada")


func test_jump_frames_follow_the_arc() -> void:
	var setup := BattleModes.versus(&"dogge", &"gadigago", 1, false, &"medium")
	var sim := BattleSim.new(setup, Vector2(0.75, 0.75), RandomNumberGenerator.new())
	var model := sim.fighters[0]
	var sprites := FighterSprites.load_for(&"dogge")
	var motion := FighterMotion.new()
	model.grounded = false
	motion.track(model, 0.02)
	check_eq(motion.frame(&"jump", model, sprites, 0.0), 0, "decolagem")
	motion.track(model, 0.2)
	model.velocity_y = -10.0
	check_eq(motion.frame(&"jump", model, sprites, 0.0), 1, "subida")
	model.velocity_y = 0.0
	check_eq(motion.frame(&"jump", model, sprites, 0.0), 2, "topo")
	model.velocity_y = 9.0
	check_eq(motion.frame(&"jump", model, sprites, 0.0), 3, "queda")
	model.grounded = true
	motion.track(model, 0.02)
	check(motion.is_jumping(model), "ainda aterrissando")
	check_eq(motion.frame(&"jump", model, sprites, 0.0), 4, "aterrissagem")
	motion.track(model, 0.2)
	check(not motion.is_jumping(model), "voltou ao chão")
