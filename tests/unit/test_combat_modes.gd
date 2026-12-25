extends TestCase
## Modos, dificuldade e recursos de combate conferidos contra o protótipo.

# Saída de towerOpponent(1..60) do battleModes.ts original.
const TOWER_REFERENCE: Array[StringName] = [
	&"orc", &"orc", &"orc", &"soldier", &"ninja", &"gadigago", &"soldier", &"ninja", &"gadigago", &"ninja",
	&"gadigago", &"gadigago", &"ninja", &"ninja", &"soldier", &"soldier", &"ninja", &"ninja", &"ninja", &"mystic",
	&"mystic", &"mystic", &"dogking", &"mystic", &"gadigago", &"tank", &"mystic", &"mystic", &"ninja", &"green_dragon",
	&"dogking", &"tank", &"dogking", &"dogking", &"dogking", &"ninja", &"mystic", &"ninja", &"tank", &"ice_dragon",
	&"tank", &"dogking", &"green_dragon", &"mystic", &"green_dragon", &"dogking", &"dogking", &"mystic", &"dogking", &"shadow_dragon",
	&"green_dragon", &"mystic", &"tank", &"green_dragon", &"green_dragon", &"mystic", &"ice_dragon", &"green_dragon", &"dogking", &"ninja",
]


func test_all_fighters_and_attacks_load() -> void:
	for id in CombatLibrary.FIGHTER_IDS:
		var def := CombatLibrary.fighter(id)
		check(def != null and def.id == id, "lutador %s carrega" % id)
		check(def.max_health > 0.0 and def.draw_width > 0.0 and def.speed > 0.0, "%s tem atributos" % id)
	for id: StringName in [&"flash", &"strong", &"ultimate"]:
		var attack := CombatLibrary.attack(id)
		check(attack != null and attack.id == id, "golpe %s carrega" % id)


func test_attack_timings_match_prototype() -> void:
	var flash := CombatLibrary.attack(&"flash")
	var strong := CombatLibrary.attack(&"strong")
	var ultimate := CombatLibrary.attack(&"ultimate")
	check_eq([flash.startup, flash.active, flash.recovery], [0.09, 0.11, 0.17], "tempos do FLASH")
	check_eq([strong.startup, strong.active, strong.recovery], [0.21, 0.14, 0.38], "tempos do FORTE")
	check_eq([ultimate.startup, ultimate.active, ultimate.recovery], [0.3, 0.18, 0.45], "tempos do SUPER")
	check_eq([flash.reach, strong.reach, ultimate.reach], [75.0, 55.0, 130.0], "alcances (gancho é o mais curto)")
	check_eq([flash.energy_gain, strong.energy_gain, ultimate.energy_gain], [8.0, 14.0, 0.0], "energia por golpe")


func test_tower_matches_prototype() -> void:
	for index in TOWER_REFERENCE.size():
		check_eq(BattleModes.tower_opponent(index + 1), TOWER_REFERENCE[index], "andar %d" % (index + 1))


func test_tower_rules_and_scaling() -> void:
	var setup := BattleModes.tower(&"dogge", 10, 1, 0)
	check_eq(setup.rounds_to_win, 1, "torre é 1 round")
	check_near(setup.round_time, 90.0, 0.001, "90 segundos")
	check_near(setup.hp_mult, 1.0 + 10 * 0.07 + 0.5, 0.001, "vida do chefe de andar")
	check_near(setup.dmg_mult, 1.0 + 10 * 0.035 + 0.15, 0.001, "dano do chefe de andar")
	check(setup.boss_fight, "andar 10 é de chefe")
	check_eq(BattleModes.tower(&"dogge", 25, 3, 5).extra_procs.size(), 3, "rival da torre ganha status")


func test_boss_and_rival() -> void:
	var boss := BattleModes.boss(&"dogge", "boss_gelo")
	check_eq(boss.opponent_id, &"ice_dragon", "chefe do gelo")
	check_near(boss.hp_mult, 2.0, 0.001, "vida do chefe")
	check_eq(boss.rounds_to_win, 2, "chefe: 2 vitórias")
	check(BattleModes.boss(&"dogge", "nao_existe") == null, "chefe desconhecido")
	for entry in BossTable.BOSSES:
		check(CombatLibrary.FIGHTER_IDS.has(entry["fighter"]), "chefe %s usa lutador existente" % entry["id"])
	var rival := BattleModes.rival(&"dogge", 4, 2)
	check_near(rival.hp_mult, 1.0 + 4 * 0.045 + 2 * 0.12, 0.001, "vida do rival")
	check_eq(rival.extra_procs.size(), 1, "2 vitórias: só congelar")


func test_versus_items() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var offer := BattleItems.draw_offer(rng)
	check_eq(offer.size(), 4, "oferta de 4")
	for id in offer:
		check_eq(offer.count(id), 1, "sem repetição na oferta")
		check(ResourceLoader.exists(ItemTable.icon_path(id)), "ícone de %s existe" % id)
	for id in ItemTable.POOL:
		check(ItemTable.ITEMS.has(id) and ItemTable.NAMES[id].size() == 5, "item %s completo" % id)
		check(ResourceLoader.exists(ItemTable.icon_path(id)), "ícone de %s" % id)
