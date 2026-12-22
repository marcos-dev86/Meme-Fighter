extends TestCase
## Perfil local: edição de apelido, aparência, estatísticas, conquistas e persistência.

const ProfileDataScript: GDScript = preload("res://autoload/profile_data.gd")
const TMP_PATH := "user://test_profile.cfg"
var _profile: Node

func before_each() -> void:
	_remove_tmp()
	_profile = ProfileDataScript.new()
	_profile.config_path = TMP_PATH
	_profile.data = ProfileDataScript.DEFAULTS.duplicate(true)

func after_each() -> void:
	_profile.free()
	_remove_tmp()

func test_profile_fields_accept_valid_values() -> void:
	_profile.set_value("nick", "DEV")
	_profile.set_value("avatar", "dogge")
	_profile.set_value("favorite", "gadigago")
	check_eq(_profile.get_value("nick"), "DEV", "apelido atualizado")
	check_eq(_profile.get_value("favorite"), "gadigago", "favorito atualizado")

func test_invalid_profile_keys_and_types_are_ignored() -> void:
	_profile.set_value("unknown", "value")
	_profile.set_value("diamonds", "muitos")
	check_eq(_profile.get_value("diamonds"), 0, "tipo inválido não altera diamantes")
	check_eq(_profile.get_value("unknown"), null, "chave desconhecida não é criada")

func test_achievement_unlock_is_persisted() -> void:
	_profile.unlock_achievement("first_win")
	check(_profile.is_achievement_unlocked("first_win"), "conquista desbloqueada")
	check_eq(_profile.unlocked_count(), 1, "contador de conquistas")
	var reloaded: Node = ProfileDataScript.new()
	reloaded.config_path = TMP_PATH
	reloaded.load_profile()
	check(reloaded.is_achievement_unlocked("first_win"), "desbloqueio permanece após recarregar")
	reloaded.free()

func test_stats_are_non_negative_and_persisted() -> void:
	_profile.set_stat("fights_won", 5)
	_profile.add_stat("fights_won", 2)
	_profile.set_stat("deaths", -4)
	check_eq(_profile.get_stat("fights_won"), 7, "estatística incrementada")
	check_eq(_profile.get_stat("deaths"), 0, "estatística não fica negativa")
	var reloaded: Node = ProfileDataScript.new()
	reloaded.config_path = TMP_PATH
	reloaded.load_profile()
	check_eq(reloaded.get_stat("fights_won"), 7, "estatística permanece após recarregar")
	reloaded.free()

func _remove_tmp() -> void:
	if FileAccess.file_exists(TMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP_PATH))

func test_profile_item_purchase_checks_unlock_and_balance() -> void:
	_profile.set_value("diamonds", 100)
	check_eq(_profile.purchase_profile_item("avatar", "orc", 25, true), "locked", "lutador fechado não permite comprar avatar")
	check_eq(_profile.get_value("diamonds"), 100, "saldo não muda quando o lutador está bloqueado")
	_profile.unlock_fighter("orc")
	check_eq(_profile.purchase_profile_item("avatar", "orc", 25, true), "purchased", "avatar de lutador liberado pode ser comprado")
	check(_profile.owns_profile_item("avatar", "orc"), "avatar comprado entra na coleção")
	check(_profile.equip_profile_item("avatar", "orc"), "avatar comprado pode ser equipado")
	check_eq(_profile.get_value("avatar"), "orc", "avatar equipado é persistido")
	check_eq(_profile.get_value("diamonds"), 76, "preço é debitado e conquista concede recompensa comum")
	check_eq(_profile.purchase_profile_item("avatar", "orc", 25, true), "owned", "compra duplicada é impedida")
	check_eq(_profile.get_value("diamonds"), 76, "compra duplicada não debita novamente")

func test_profile_item_purchase_rejects_insufficient_diamonds() -> void:
	_profile.set_value("diamonds", 5)
	check_eq(_profile.purchase_profile_item("background", "fx_sunset", 20), "poor", "compra respeita saldo")
	check(not _profile.owns_profile_item("background", "fx_sunset"), "item não é liberado sem pagamento")
	check_eq(_profile.get_value("diamonds"), 5, "saldo preservado após compra recusada")

func test_profile_purchase_unlocks_the_matching_achievement_once() -> void:
	_profile.set_value("diamonds", 50)
	check_eq(_profile.purchase_profile_item("background", "fx_sunset", 20), "purchased", "fundo premium comprado")
	check(_profile.is_achievement_unlocked("buy_bg"), "conquista de compra de fundo desbloqueada")
	check_eq(_profile.get_stat("bought_backgrounds"), 1, "contador de fundos comprados atualizado")
	check_eq(_profile.get_value("diamonds"), 31, "desconta 20 e credita 1 pela conquista comum")

func test_legacy_profile_colors_are_migrated_to_cosmetic_ids() -> void:
	_profile.data["background"] = "#08122B"
	_profile.data["frame"] = "#37E2FF"
	_profile._migrate_profile_values()
	check_eq(_profile.get_value("background"), "fx_aurora", "cor antiga convertida em ID de fundo")
	check_eq(_profile.get_value("frame"), "frame_neon", "cor antiga convertida em ID de moldura")
	check(_profile.owns_profile_item("background", "fx_aurora"), "fundo antigo equipado é preservado como adquirido")
	check(_profile.owns_profile_item("frame", "frame_neon"), "moldura antiga equipada é preservada como adquirida")

func test_unlocking_unknown_achievement_is_rejected() -> void:
	check(not _profile.unlock_achievement("not_a_real_achievement"), "ID inexistente não pode ser desbloqueado")
	check_eq(_profile.unlocked_count(), 0, "catálogo não recebe IDs inventados")

func test_stat_conditions_unlock_matching_achievements_and_rewards_once() -> void:
	_profile.set_stat("fights_won", 25)
	check(_profile.is_achievement_unlocked("first_win"), "primeira vitória é concedida pelo contador real")
	check(_profile.is_achievement_unlocked("wins_25"), "marco de 25 vitórias é concedido pelo contador")
	check_eq(_profile.get_value("diamonds"), 3, "recompensas das duas conquistas são creditadas")
	_profile.set_stat("fights_won", 25)
	check_eq(_profile.get_value("diamonds"), 3, "reavaliar a mesma condição não duplica recompensas")

func test_collection_conditions_and_progress_follow_the_catalog() -> void:
	_profile.record_set("islands", "misteriosa")
	check(_profile.is_achievement_unlocked("isl_misteriosa"), "visitar uma ilha libera sua conquista")
	var progress: Dictionary = _profile.get_achievement_progress("isl_all")
	check_eq(progress.get("current"), 1, "progresso de todas as ilhas acompanha o conjunto visitado")
	check_eq(progress.get("target"), 8, "meta usa a lista original de oito ilhas")
	check_eq(_profile.get_achievement_progress("isl_misteriosa").size(), 0, "condições binárias não exibem barra de progresso")

func test_fighter_unlock_updates_roster_achievement() -> void:
	_profile.unlock_fighter("orc")
	_profile.unlock_fighter("soldier")
	_profile.unlock_fighter("dogking")
	check(_profile.is_achievement_unlocked("roster_5"), "quinto lutador libera a conquista do elenco")
	check_eq(_profile.get_stat("fighters"), 5, "contador de lutadores segue os desbloqueios")

func test_legacy_owned_color_arrays_are_migrated_without_losing_items() -> void:
	_profile.data["backgrounds_owned"].append("#FF8A3C")
	_profile.data["frames_owned"].append("#4DA6FF")
	_profile.data["sets"]["backgrounds"].append("#2AB5E8")
	_profile.data["sets"]["frames"].append("#37E2FF")
	_profile._migrate_profile_values()
	check(_profile.owns_profile_item("background", "fx_sunset"), "fundo antigo segue adquirido após migrar o array")
	check(_profile.owns_profile_item("frame", "frame_pixel"), "moldura antiga segue adquirida após migrar o array")
	check(_profile.data["sets"]["backgrounds"].has("fx_ocean"), "índice de fundos converte cores antigas")
	check(_profile.data["sets"]["frames"].has("frame_neon"), "índice de molduras converte cores antigas")

func test_record_set_updates_profile_owned_collections() -> void:
	check(_profile.record_set("avatars", "npc_bento"), "registrar avatar adiciona uma entrada nova")
	check(_profile.owns_profile_item("avatar", "npc_bento"), "coleção de avatares acompanha o conjunto")
	check(_profile.record_set("backgrounds", "fx_sunset"), "registrar fundo adiciona uma entrada nova")
	check(_profile.owns_profile_item("background", "fx_sunset"), "coleção de fundos acompanha o conjunto")
	check(_profile.record_set("frames", "frame_silver"), "registrar moldura adiciona uma entrada nova")
	check(_profile.owns_profile_item("frame", "frame_silver"), "coleção de molduras acompanha o conjunto")

func test_load_profile_persists_legacy_color_migration() -> void:
	var config := ConfigFile.new()
	config.set_value("profile", "background", "#FF8A3C")
	config.set_value("profile", "backgrounds_owned", ["solid_gold", "#FF8A3C"])
	check_eq(config.save(TMP_PATH), OK, "fixture de perfil legado salvo")
	var migrated: Node = ProfileDataScript.new()
	migrated.config_path = TMP_PATH
	migrated.load_profile()
	var verify := ConfigFile.new()
	check_eq(verify.load(TMP_PATH), OK, "perfil migrado persistido no mesmo arquivo")
	check_eq(verify.get_value("profile", "background", ""), "fx_sunset", "ID do fundo migrado é salvo")
	check(verify.get_value("profile", "backgrounds_owned", []).has("fx_sunset"), "coleção migrada é salva")
	migrated.free()

func test_nickname_limit_and_favorite_unlock_rules_match_prototype() -> void:
	_profile.set_value("nick", "   NOME EXCESSIVAMENTE GRANDE   ")
	check_eq(str(_profile.get_value("nick")).length(), 14, "apelido respeita o limite de 14 caracteres do protótipo")
	_profile.set_value("favorite", "orc")
	check_eq(_profile.get_value("favorite"), "dogge", "lutador bloqueado não pode ser favorito")
	_profile.unlock_fighter("orc")
	_profile.set_value("favorite", "orc")
	check_eq(_profile.get_value("favorite"), "orc", "lutador liberado pode ser favorito")

func test_invalid_empty_nickname_does_not_overwrite_current_value() -> void:
	_profile.set_value("nick", "DEV")
	_profile.set_value("nick", "   ")
	check_eq(_profile.get_value("nick"), "DEV", "apelido vazio não substitui o nome atual")

func test_secret_achievement_conditions_use_real_profile_counters() -> void:
	_profile.set_stat("pauses", 25)
	check(_profile.is_achievement_unlocked("sec_pause"), "25 pausas registradas liberam a conquista secreta")
	_profile.set_stat("lang_changes", 4)
	check(_profile.is_achievement_unlocked("sec_polyglot"), "quatro mudanças de idioma liberam a conquista secreta")
	check_eq(_profile.get_value("diamonds"), 102, "duas conquistas secretas creditam 50 Diamond Meme cada e ativam o marco de 100 diamantes")

func test_level_and_level_max_aliases_keep_achievement_progress_consistent() -> void:
	_profile.set_stat("level", 10)
	check_eq(_profile.get_stat("level_max"), 10, "nível legado alimenta o contador usado pelas conquistas")
	check(_profile.is_achievement_unlocked("lvl_10"), "marco de nível dez é avaliado pelo valor canônico")
	_profile.set_stat("level_max", 25)
	check_eq(_profile.get_stat("level"), 25, "UI antiga e nova leem o mesmo nível")
	check(_profile.is_achievement_unlocked("lvl_25"), "marco de nível 25 é concedido")
