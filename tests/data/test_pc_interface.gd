extends TestCase
## Garantias da entrega PC: sprites reais de lutadores e ausência de HUDs virtuais.

const MAIN_PATH := "res://scripts/main.gd"
const SPRITES_PATH := "res://fighting/view/fighter_sprites.gd"
const FIGHTERS := [
	"dogge", "gadigago", "orc", "soldier", "dogking", "tank", "ninja", "poseidon",
	"mystic", "green_dragon", "ice_dragon", "shadow_dragon", "troll_face", "cara_tranquilo",
	"sahur", "sahur_god", "sahur_evil"
]

func test_every_playable_fighter_has_required_fight_poses() -> void:
	for fighter: String in FIGHTERS:
		for pose: String in ["idle", "portrait", "walk1", "walk2", "flash", "strong", "hurt", "ult"]:
			check(
				FileAccess.file_exists("res://assets/sprites-v2/%s/%s.png" % [fighter, pose]),
				"pose %s disponível para %s" % [pose, fighter]
			)

func test_profile_has_the_full_achievement_icon_set() -> void:
	var files := DirAccess.get_files_at("res://assets/achievements")
	var icons := 0
	for filename: String in files:
		if filename.get_extension().to_lower() in ["png", "webp", "jpg"]:
			icons += 1
	check_eq(icons, 136, "136 ícones de conquistas preservados")

func test_game_screens_do_not_create_virtual_combat_buttons() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(not source.contains("_add_virtual_controls"), "sem gerador de controles virtuais")
	check(not source.contains("TouchScreenButton"), "sem TouchScreenButton no HUD PC")
	check(not source.contains("func _draw_controls_edit"), "editor de D-pad touch não faz parte da versão PC")
	check(FileAccess.get_file_as_string(SPRITES_PATH).contains('texture(id, "idle")'), "combate usa sprite idle real do lutador")

func test_character_selection_uses_supplied_portrait_art() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(source.contains('_fighter_asset_path(versus_cursor, "portrait")'), "prévia usa retrato autoral do lutador")
	check(source.contains('battle_screen.tscn'), "o menu abre a arena de combate")
	check(FileAccess.get_file_as_string(SPRITES_PATH).contains('const ROOT := "res://assets/sprites-v2"'), "combate usa animação/pose original do personagem")
	check(source.contains("achievement_catalog.size()"), "perfil usa o catálogo de metadados para o total de conquistas")

func test_pc_menus_use_animated_focus_without_white_outline() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(source.contains('call_deferred("_focus_first_control")'), "cada tela entrega foco inicial ao teclado/controle")
	check(source.contains("func _find_focusable_control(node: Node) -> Control"), "busca de foco ignora elementos não interativos")
	check(source.contains('button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())'), "foco do teclado não desenha borda branca")
	check(source.contains('button.mouse_entered.connect(_set_button_pointer_state.bind(button, true))'), "hover do mouse ativa o feedback")
	check(source.contains('button.focus_entered.connect(_set_button_focus_state.bind(button, true))'), "foco do teclado ativa o feedback")
	check(source.contains('tween.set_loops()'), "feedback permanece animado enquanto o botão está ativo")
	check(not source.contains('icon_max_width ='), "largura dos ícones usa override de constante do tema")
	check(source.contains('tile.name = "Fighter_" + id'), "seleção permite focar o personagem em destaque")

func test_versus_selection_respects_unlock_rules_by_side_and_mode() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(source.contains("var requires_unlock := versus_pick_side == 1 or versus_mode != \"cpu\""), "P1 e modo 2 jogadores exigem lutadores liberados")
	check(source.contains("if requires_unlock and not ProfileData.is_fighter_unlocked(fighter_id)"), "lutadores bloqueados são filtrados conforme a regra do protótipo")
	check(source.contains("_prepare_versus_cursor()"), "cursor migra para o primeiro lutador permitido ao trocar de jogador")

func test_versus_offers_every_playable_fighter_and_no_story_boss() -> void:
	var menu: Control = (load(MAIN_PATH) as GDScript).new()
	var bosses: Array[StringName] = [&"green_dragon", &"ice_dragon", &"shadow_dragon", &"sea_beast"]
	for mode: String in ["cpu", "2p"]:
		menu.set("versus_mode", mode)
		for side: int in [1, 2]:
			menu.set("versus_pick_side", side)
			var offered: Array = menu.call("_versus_pickable_fighters")
			check_eq(offered.size(), CombatLibrary.FIGHTER_IDS.size() - bosses.size(), "%s lado %d: jogáveis" % [mode, side])
			for id: StringName in CombatLibrary.FIGHTER_IDS:
				check_eq(offered.has(String(id)), not id in bosses, "%s lado %d: %s" % [mode, side, id])
				check(FighterSprites.texture(id, "idle") != null, "%s tem sprite" % id)
	menu.free()

func test_pc_pause_and_language_actions_record_real_achievement_events() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(source.contains('ProfileData.add_stat("pauses", 1)'), "pausar uma luta conta para a conquista correspondente")
	check(source.contains('ProfileData.add_stat("lang_changes", 1)'), "mudar idioma conta para a conquista secreta correspondente")

func test_profile_info_surfaces_unlocked_original_achievement_icons() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(source.contains("func _draw_profile_highlights(parent: Control) -> void"), "perfil tem seção de conquistas em destaque")
	check(source.contains('"res://assets/achievements/%s.png" % id'), "destaques carregam ícones originais por ID")
	check(source.contains('_set_and_render("profile_tab", "ach")'), "destaque abre a coleção completa de conquistas")

func test_pc_options_expose_master_audio_and_video_settings() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(source.contains('["video", "opt_cat_video"]'), "hub de opções inclui categoria de vídeo")
	check(source.contains('_add_slider(content, _t("opt_master"), "master")'), "volume master aparece nos controles de áudio")
	check(source.contains('_add_toggle(content, _t("opt_fullscreen"), "fullscreen")'), "tela cheia pode ser configurada")
	check(source.contains('_add_toggle(content, _t("opt_vsync"), "vsync")'), "V-Sync pode ser configurado")
	check(source.contains('if key in ["fullscreen", "vsync"]:'), "opções de vídeo são aplicadas imediatamente")

func test_new_profile_and_video_labels_exist_in_all_supported_languages() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n.json"))
	check(parsed is Dictionary, "arquivo de traduções continua em JSON válido")
	if not parsed is Dictionary:
		return
	var tables: Dictionary = parsed.get("strings", {})
	var keys := ["opt_cat_video", "opt_master", "opt_fullscreen", "opt_vsync", "opt_video_note", "profile_achievement_highlights", "profile_achievement_all", "profile_achievement_empty"]
	for language: String in ["pt", "en", "es", "fr", "ja"]:
		var table: Dictionary = tables.get(language, {})
		for key: String in keys:
			check(not str(table.get(key, "")).is_empty(), "%s está traduzida em %s" % [key, language])
