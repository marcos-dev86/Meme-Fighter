extends TestCase
## Garantias da entrega PC: sprites reais de lutadores e ausência de HUDs virtuais.

const MAIN_PATH := "res://scripts/main.gd"
const FIGHTERS := [
	"dogge", "gadigago", "orc", "soldier", "dogking", "tank", "ninja", "poseidon",
	"mystic", "green_dragon", "ice_dragon", "shadow_dragon", "troll_face", "cara_tranquilo",
	"sahur", "sahur_god", "sahur_evil"
]

func test_every_playable_fighter_has_required_fight_poses() -> void:
	for fighter in FIGHTERS:
		for pose in ["idle", "portrait", "walk1", "walk2", "flash", "strong", "hurt", "ult"]:
			check(
				FileAccess.file_exists("res://assets/sprites-v2/%s/%s.png" % [fighter, pose]),
				"pose %s disponível para %s" % [pose, fighter]
			)

func test_profile_has_the_full_achievement_icon_set() -> void:
	var files := DirAccess.get_files_at("res://assets/achievements")
	var icons := 0
	for filename in files:
		if filename.get_extension().to_lower() in ["png", "webp", "jpg"]:
			icons += 1
	check_eq(icons, 136, "136 ícones de conquistas preservados")

func test_game_screens_do_not_create_virtual_combat_buttons() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(not source.contains("_add_virtual_controls"), "sem gerador de controles virtuais")
	check(not source.contains("TouchScreenButton"), "sem TouchScreenButton no HUD PC")
	check(not source.contains("func _draw_controls_edit"), "editor de D-pad touch não faz parte da versão PC")
	check(source.contains('_fighter_asset_path(selected_character, "idle")'), "combate usa sprite idle real do lutador")

func test_character_selection_uses_supplied_portrait_art() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(source.contains('_fighter_asset_path(versus_cursor, "portrait")'), "prévia usa retrato autoral do lutador")
	check(source.contains('_fighter_asset_path(selected_character, "idle")'), "combate usa animação/pose original do personagem")
	check(source.contains("achievement_catalog.size()"), "perfil usa o catálogo de metadados para o total de conquistas")
