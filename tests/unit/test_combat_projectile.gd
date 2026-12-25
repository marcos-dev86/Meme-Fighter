extends TestCase
## SUPER arremessado e o alcance curto do gancho.

const STEP := 1.0 / 60.0

var _hits: Array[HitResult] = []


func _fight() -> BattleSim:
	_hits.clear()
	var setup := BattleModes.versus(&"dogge", &"gadigago", 1, false, &"medium")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	var sim := BattleSim.new(setup, Vector2(FighterLayout.aspect(setup.player_id), FighterLayout.aspect(setup.opponent_id)), rng)
	sim.hit_landed.connect(func(result: HitResult) -> void: _hits.append(result))
	sim.start()
	_run(sim, 1.45)
	return sim


func _run(sim: BattleSim, seconds: float) -> void:
	for i in roundi(seconds / STEP):
		sim.step(STEP, STEP)


func test_ultimate_flies_forward_until_it_leaves_the_map() -> void:
	var sim := _fight()
	var player := sim.fighters[0]
	player.energy = 100.0
	sim.command(0, &"ultimate")
	_run(sim, 0.35)
	check_eq(sim.projectiles.shots.size(), 1, "saiu um projétil")
	var shot := sim.projectiles.shots[0]
	var start := shot.position.x
	check(player.hitbox().size == Vector2.ZERO, "sem hitbox no corpo")
	_run(sim, 0.2)
	check(shot.position.x > start + 100.0, "vai para a frente")
	_run(sim, 2.0)
	check(sim.projectiles.shots.is_empty(), "some depois do mapa")
	check_eq(_hits.size(), 1, "acertou de longe, uma vez só")


func test_ultimate_can_be_jumped_over() -> void:
	var sim := _fight()
	var player := sim.fighters[0]
	var foe := sim.fighters[1]
	player.energy = 100.0
	sim.command(0, &"ultimate")
	_run(sim, 0.35)
	var shot := sim.projectiles.shots[0]
	while foe.hurtbox().position.x - shot.hitbox().end.x > 170.0:
		_run(sim, 0.02)
	foe.jump()
	_run(sim, 2.0)
	check(_hits.is_empty(), "passou por baixo")


func test_uppercut_is_shorter_than_flash() -> void:
	var flash := CombatLibrary.attack(&"flash")
	var strong := CombatLibrary.attack(&"strong")
	check(strong.reach < flash.reach, "gancho alcança menos")
	var sim := _fight()
	var player := sim.fighters[0]
	var foe := sim.fighters[1]
	foe.position.x = player.hurtbox().end.x + 65.0 - foe.def.draw_width * CombatConfig.HURTBOX_OFFSET_RATIO
	sim.command(0, &"strong")
	_run(sim, 0.8)
	check(_hits.is_empty(), "a 65 px o gancho não chega")
	sim.command(0, &"flash")
	_run(sim, 0.5)
	check_eq(_hits.size(), 1, "o flash chega")
