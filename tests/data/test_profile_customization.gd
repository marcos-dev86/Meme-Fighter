extends TestCase
## Personalização do perfil deve manter preço, bloqueios e arte do projeto original.

const MAIN_PATH := "res://scripts/main.gd"
const AVATAR_DIR := "res://assets/avatars"

func test_profile_shop_uses_original_avatar_assets_and_price_catalog() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(source.contains("PROFILE_AVATAR_PRICES"), "catálogo de preços de avatar está integrado")
	check(source.contains("_profile_avatar_price(avatar_id)"), "preços são usados nos cartões de avatar")
	check(source.contains("ProfileData.is_fighter_unlocked(id)"), "avatar de lutador exige desbloqueio do lutador")
	check(DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(AVATAR_DIR)), "diretório de avatares autorais existe")

func test_profile_shop_includes_background_effects_and_frame_variants() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	for id: String in ["fx_sunset", "fx_ocean", "fx_stars", "fx_matrix", "fx_aurora", "fx_pulse", "fx_rainbow"]:
		check(source.contains('"id": "%s"' % id), "fundo original %s está no catálogo" % id)
	for id: String in ["frame_default", "frame_silver", "frame_gold", "frame_double", "frame_pixel", "frame_neon", "frame_fire", "frame_rainbow"]:
		check(source.contains('"id": "%s"' % id), "moldura %s está no catálogo" % id)

func test_profile_look_does_not_equip_unpurchased_items_directly() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(source.contains("ProfileData.purchase_profile_item(kind, id"), "compras passam pela validação do ProfileData")
	check(source.contains("ProfileData.equip_profile_item(kind, id)"), "equipar valida propriedade do item")
	check(not source.contains('ProfileData.set_value("avatar", id)'), "tela não equipa avatar sem validar compra")
	check(not source.contains('ProfileData.set_value("background", color)'), "tela não equipa fundo sem validar compra")
	check(not source.contains('ProfileData.set_value("frame", color)'), "tela não equipa moldura sem validar compra")

func test_achievement_catalog_has_a_condition_for_every_original_id() -> void:
	var file := FileAccess.open("res://data/achievements.json", FileAccess.READ)
	check(file != null, "catálogo de conquistas pode ser aberto")
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	check(parsed is Dictionary, "catálogo de conquistas é JSON válido")
	if not parsed is Dictionary:
		return
	var definitions: Array = parsed.get("achievements", [])
	check_eq(definitions.size(), 136, "catálogo mantém as 136 conquistas do protótipo")
	for definition: Variant in definitions:
		check(definition is Dictionary and definition.get("condition", {}) is Dictionary, "cada conquista tem condição declarativa")
		if definition is Dictionary:
			var condition: Dictionary = definition.get("condition", {})
			check(condition.get("type", "") in ["stat", "count", "has", "all"], "condição usa um operador suportado")

func test_profile_background_effect_uses_original_effect_kinds() -> void:
	var source := FileAccess.get_file_as_string("res://scripts/profile_background_effect.gd")
	for effect: String in ["gradient", "stars", "rain", "aurora", "pulse", "rainbow"]:
		check(source.contains('"%s"' % effect), "efeito original %s foi portado para o perfil" % effect)

func test_profile_frame_effects_cover_glow_and_rainbow_frames() -> void:
	var source := FileAccess.get_file_as_string("res://scripts/profile_frame_effect.gd")
	check(source.contains('effect_kind == "glow"'), "molduras neon/fogo têm brilho pulsante")
	check(source.contains('effect_kind == "rainbow"'), "moldura arco-íris tem ciclo de cores")
	check(source.contains("_sample_palette"), "ciclo de cores usa a paleta original do protótipo")
	var main_source := FileAccess.get_file_as_string("res://scripts/main.gd")
	check(main_source.contains("ProfileFrameEffectScript"), "badge do perfil instancia o renderizador de molduras")

func test_profile_nickname_field_uses_original_character_limit() -> void:
	var source := FileAccess.get_file_as_string(MAIN_PATH)
	check(source.contains("edit.max_length = 14"), "campo de apelido respeita o limite original de 14 caracteres")
	var profile_source := FileAccess.get_file_as_string("res://autoload/profile_data.gd")
	check(profile_source.contains("const NICK_MAX := 14"), "persistência também aplica o limite de apelido")
