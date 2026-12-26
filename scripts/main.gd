extends Control

const GOLD := Color(1.0, 0.843, 0.0)
const GOLD_LIGHT := Color(1.0, 0.914, 0.659)
const PANEL := Color(0.025, 0.031, 0.094, 0.88)
const PANEL_SOFT := Color(0.035, 0.04, 0.11, 0.76)
const SCENE_SCRIMS := {
	"lava": Color(20.0 / 255.0, 4.0 / 255.0, 2.0 / 255.0),
	"ice": Color(4.0 / 255.0, 8.0 / 255.0, 26.0 / 255.0),
	"shadow": Color(8.0 / 255.0, 2.0 / 255.0, 16.0 / 255.0),
	"tree": Color(22.0 / 255.0, 10.0 / 255.0, 6.0 / 255.0),
	"sunset": Color(8.0 / 255.0, 6.0 / 255.0, 30.0 / 255.0),
	"trio": Color(24.0 / 255.0, 2.0 / 255.0, 2.0 / 255.0),
	"battle": Color(4.0 / 255.0, 14.0 / 255.0, 30.0 / 255.0),
	"city": Color(3.0 / 255.0, 3.0 / 255.0, 14.0 / 255.0),
	"casino": Color(8.0 / 255.0, 4.0 / 255.0, 20.0 / 255.0),
	"cave": Color(4.0 / 255.0, 2.0 / 255.0, 12.0 / 255.0),
	"forest": Color(6.0 / 255.0, 3.0 / 255.0, 18.0 / 255.0),
	"duel": Color(10.0 / 255.0, 20.0 / 255.0, 34.0 / 255.0),
	"sea": Color(2.0 / 255.0, 16.0 / 255.0, 34.0 / 255.0)
}
const BLUE := Color(0.42, 0.59, 1.0)
const GREEN := Color(0.30, 0.86, 0.46)
const LANGUAGES := ["pt", "en", "es", "fr", "ja"]
const LANGUAGE_LABELS := {
	"pt": "Português (BR)", "en": "English", "es": "Español", "fr": "Français", "ja": "日本語"
}
const SCREEN_SCENES := {
	"home": "sunset", "play": "battle", "options": "ice", "status": "cave",
	"progress": "sea", "versus": "duel", "slots": "tree", "missions": "city",
	"skills": "lava", "tower": "trio", "inventory": "shadow", "profile": "trio",
	"tutorial": "battle", "controls": "ice", "exit": "sunset", "ranking": "duel",
	"cutscene": "battle"
}
const FIGHTERS := [
	"dogge", "gadigago", "orc", "soldier", "dogking", "tank", "ninja", "poseidon",
	"mystic", "green_dragon", "ice_dragon", "shadow_dragon", "troll_face", "cara_tranquilo",
	"sahur", "sahur_god", "sahur_evil"
]
const ProfileBackgroundEffectScript: Script = preload("res://scripts/profile_background_effect.gd")
const ProfileFrameEffectScript: Script = preload("res://scripts/profile_frame_effect.gd")
const FIGHTER_NAMES := {
	"dogge": "DOGGE", "gadigago": "GADIGAGO", "orc": "ORC", "soldier": "SOLDADO",
	"dogking": "REI DOS CÃES", "tank": "TANK", "ninja": "SOMBRA", "poseidon": "KUROSHIO",
	"mystic": "ENCAPUZADO", "green_dragon": "DRAGÃO DA FLORESTA", "ice_dragon": "DRAGÃO DO GELO",
	"shadow_dragon": "DRAGÃO SOMBRIO", "troll_face": "TROLL FACE", "cara_tranquilo": "CARA TRANQUILO",
	"sahur": "TOCÃO", "sahur_god": "SAHUR GOD", "sahur_evil": "SAHUR EVIL"
}
## A pedido do autor, para testar: no Versus todos os jogáveis ficam liberados.
## Campanha, Torre e loja continuam cobrando os desbloqueios. Volte para false antes de publicar.
const VERSUS_ALL_FIGHTERS := true
## Chefes do modo história: não são jogáveis no Versus.
const STORY_BOSSES: Array[String] = ["green_dragon", "ice_dragon", "shadow_dragon", "sea_beast"]
const VERSUS_COLUMNS := 7
const VERSUS_DIRECTION_KEYS: Array[Key] = [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_A, KEY_D, KEY_W, KEY_S]
const STAGE_COUNT := 13
const STAGE_NAMES := ["Montanhas", "Vila", "Rio Outonal", "Vulcão", "Neve", "Trevas", "Ilha Misteriosa", "Cassino", "Floresta", "Acampamento", "Praia", "Caverna", "Mar Aberto"]
const BATTLE_SCENE: PackedScene = preload("res://screens/battle/battle_screen.tscn")
const SAMPLE_ITEMS := ["w_sword", "banana", "pot_r_m", "w_shield", "mushroom", "w_hammer", "cherries", "w_dagger"]
const PROFILE_AVATAR_PRICES := {
	"dogge": 0, "gadigago": 0, "orc": 25, "soldier": 25, "dogking": 30, "tank": 25,
	"ninja": 30, "mystic": 30, "green_dragon": 30, "ice_dragon": 30, "shadow_dragon": 35,
	"troll_face": 25, "cara_tranquilo": 25, "sahur": 25, "sahur_god": 40, "sahur_evil": 40,
	"poseidon": 40, "npc_bento": 8, "npc_marina": 8, "npc_croupier": 12,
	"npc_maximilian": 8, "npc_iracema": 8, "npc_zeca": 8, "npc_barqueiro": 8,
	"npc_mercador_gelo": 8, "npc_iara": 8, "npc_brasa": 10, "npc_rocha": 10,
	"npc_guardiao_pedra": 10, "npc_npc_padrao": 8, "npc_garoto_sombrio": 10,
	"npc_turista": 8, "npc_toinho": 8, "npc_mercador_noturno": 8, "npc_cantora_chuva": 8,
	"npc_pipoca": 8, "npc_mestre_guilda": 10, "npc_eremita": 10, "npc_madame_dourada": 12,
	"npc_silvana": 12, "npc_tico": 12, "npc_moai": 20, "npc_footman": 12,
	"npc_tank_dog": 12, "npc_espinho": 12, "npc_violeta": 12, "npc_gemada": 12,
	"npc_polen": 12, "npc_penumbra": 12, "npc_azulao": 15, "npc_vermelhao": 15,
	"npc_rei_dourado": 25, "npc_corvao": 15, "npc_gato_arco_iris": 20,
	"npc_gato_bocao": 20, "npc_shiba_manso": 15, "npc_bebe_risonho": 20, "npc_seis_sete": 20
}
const PROFILE_BACKGROUNDS := [
	{"id": "solid_gold", "color": "#C79A3C", "colors": ["#C79A3C"], "price": 0, "kind": "solid"},
	{"id": "solid_red", "color": "#B33A3A", "colors": ["#B33A3A"], "price": 0, "kind": "solid"},
	{"id": "solid_orange", "color": "#D9772B", "colors": ["#D9772B"], "price": 0, "kind": "solid"},
	{"id": "solid_green", "color": "#3E9B4F", "colors": ["#3E9B4F"], "price": 0, "kind": "solid"},
	{"id": "solid_teal", "color": "#2A9D9D", "colors": ["#2A9D9D"], "price": 0, "kind": "solid"},
	{"id": "solid_blue", "color": "#3A6FC4", "colors": ["#3A6FC4"], "price": 0, "kind": "solid"},
	{"id": "solid_violet", "color": "#7B4FC4", "colors": ["#7B4FC4"], "price": 0, "kind": "solid"},
	{"id": "solid_pink", "color": "#D56AA5", "colors": ["#D56AA5"], "price": 0, "kind": "solid"},
	{"id": "solid_gray", "color": "#6B6F78", "colors": ["#6B6F78"], "price": 0, "kind": "solid"},
	{"id": "solid_dark", "color": "#22242B", "colors": ["#22242B"], "price": 0, "kind": "solid"},
	{"id": "fx_sunset", "color": "#FF8A3C", "colors": ["#FF8A3C", "#C2306B", "#3B1C6B"], "price": 20, "kind": "gradient"},
	{"id": "fx_ocean", "color": "#2AB5E8", "colors": ["#2AB5E8", "#1B5FA8", "#0B2A5C"], "price": 20, "kind": "gradient"},
	{"id": "fx_stars", "color": "#0B1030", "colors": ["#0B1030", "#FFFFFF", "#FFE08A"], "price": 35, "kind": "stars"},
	{"id": "fx_matrix", "color": "#04130A", "colors": ["#04130A", "#37E26B", "#B6FFCB"], "price": 35, "kind": "rain"},
	{"id": "fx_aurora", "color": "#08122B", "colors": ["#08122B", "#35E0A1", "#7B5CFF"], "price": 60, "kind": "aurora"},
	{"id": "fx_pulse", "color": "#2A0A1A", "colors": ["#2A0A1A", "#FF4D6D", "#FFB3C1"], "price": 60, "kind": "pulse"},
	{"id": "fx_rainbow", "color": "#762C9D", "colors": ["#FF4D4D", "#FFC21A", "#45D34A", "#3A9BFF", "#B05CFF"], "price": 100, "kind": "rainbow"}
]
const PROFILE_FRAMES := [
	{"id": "frame_default", "color": "#3A2A12", "colors": ["#3A2A12"], "price": 0, "kind": "plain"},
	{"id": "frame_silver", "color": "#D8DCE3", "colors": ["#D8DCE3"], "price": 10, "kind": "solid"},
	{"id": "frame_gold", "color": "#FFC21A", "colors": ["#FFC21A"], "price": 20, "kind": "solid"},
	{"id": "frame_double", "color": "#FFC21A", "colors": ["#FFC21A", "#3A2A12"], "price": 35, "kind": "double"},
	{"id": "frame_pixel", "color": "#4DA6FF", "colors": ["#4DA6FF", "#1B3F73"], "price": 35, "kind": "pixel"},
	{"id": "frame_neon", "color": "#37E2FF", "colors": ["#37E2FF"], "price": 60, "kind": "glow"},
	{"id": "frame_fire", "color": "#FF6A1A", "colors": ["#FF6A1A"], "price": 60, "kind": "glow"},
	{"id": "frame_rainbow", "color": "#FF4D4D", "colors": ["#FF4D4D", "#FFC21A", "#45D34A", "#3A9BFF", "#B05CFF"], "price": 100, "kind": "rainbow"}
]

var i18n: Dictionary = {}
var achievement_catalog: Dictionary = {}
var lang := "pt"
var page := "home"
var navigation_stack: Array[String] = []
var option_page := "hub"
var status_page := "hub"
var versus_step := "mode"
var versus_mode := "cpu"
var training_mode := false
var selected_character := "dogge"
var rival_character := "gadigago"
var selected_stage := 1
var selected_slot := 0
var slot_created := [false, false, false]
var slot_names := ["", "", ""]
var extra_slots := 0
var new_world_mode := false
var new_world_name := "Meu Mundo"
var world_pause := false
## Luta pedida pela tela atual (nula: Versus com as escolhas atuais) e a tela em andamento.
var pending_setup: BattleSetup = null
var battle_screen: BattleScreen = null
var versus_offer: Array[StringName] = []
var versus_picks: Array[StringName] = []
var versus_rerolled := false
var tutorial_step := 0
var ending_step := 0
var cutscene_step := 0
var profile_tab := "info"
var achievement_filter := "all"
var profile_look_category := "fighters"
var profile_look_pick: Dictionary = {}
var profile_look_message := ""
var versus_pick_side := 1
var versus_cursor := "dogge"
var versus_armed := false
var versus_locked_p1 := "dogge"
var selected_inventory := "w_sword"
var selected_skill := 0
var options_values := {
	"master": 1.0, "music": 0.8, "ambient": 0.7, "sfx": 0.9,
	"fullscreen": false, "vsync": true,
	"autosave": true, "tips": true, "light": false, "reduce_fx": false,
	"fight_tutorial": true, "weather": true, "waves": true, "night": true,
	"cutscenes": false, "haptics": true
}
var world_actions := ["INVENTÁRIO", "MISSÕES", "STATUS", "OPÇÕES"]

func _ready() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n.json"))
	if parsed is Dictionary:
		i18n = parsed.get("strings", {})
	_load_achievement_catalog()
	lang = str(Settings.get_value("game", "language"))
	_sync_options_from_settings()
	get_viewport().size_changed.connect(_render)
	_render()

## Na escolha do lutador as setas são lidas antes do foco dos botões,
## senão elas movem só o foco e o personagem escolhido não muda.
func _input(event: InputEvent) -> void:
	if page == "versus" and versus_step == "characters" and event is InputEventKey:
		if (event as InputEventKey).keycode in VERSUS_DIRECTION_KEYS:
			_unhandled_input(event)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	var key := key_event.keycode
	if key == KEY_ESCAPE:
		if page == "battle":
			return # A própria tela de luta cuida da pausa.
		elif page == "world":
			_toggle_pause()
		elif page != "home":
			_go_back()
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if page != "versus" or versus_step != "characters":
		return
	var pickable := _versus_pickable_fighters()
	if pickable.is_empty():
		return
	var index := pickable.find(versus_cursor)
	if index < 0:
		index = 0
	if key in [KEY_LEFT, KEY_A]:
		index = posmod(index - 1, pickable.size())
	elif key in [KEY_RIGHT, KEY_D]:
		index = posmod(index + 1, pickable.size())
	elif key in [KEY_UP, KEY_W]:
		index = posmod(index - VERSUS_COLUMNS, pickable.size())
	elif key in [KEY_DOWN, KEY_S]:
		index = posmod(index + VERSUS_COLUMNS, pickable.size())
	elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		_confirm_versus_character()
		get_viewport().set_input_as_handled()
		return
	elif key == KEY_BACKSPACE and versus_pick_side == 2:
		versus_pick_side = 1
		versus_cursor = versus_locked_p1
		versus_armed = true
		_render()
		get_viewport().set_input_as_handled()
		return
	else:
		return
	versus_cursor = pickable[index]
	versus_armed = true
	_render()
	get_viewport().set_input_as_handled()

func _sync_options_from_settings() -> void:
	options_values["master"] = Settings.get_value("audio", "master")
	options_values["music"] = Settings.get_value("audio", "music")
	options_values["ambient"] = Settings.get_value("audio", "ambient")
	options_values["sfx"] = Settings.get_value("audio", "sfx")
	for key: String in ["autosave", "tips", "light", "reduce_fx", "fight_tutorial", "weather", "waves", "night", "cutscenes", "haptics"]:
		var setting_key := {"light": "light_mode", "reduce_fx": "reduce_fx", "fight_tutorial": "fight_tutorial", "weather": "weather", "waves": "waves", "night": "night", "cutscenes": "cutscenes"}.get(key, key)
		options_values[key] = Settings.get_value("game", setting_key)
	options_values["autosave_interval"] = Settings.get_value("game", "autosave_interval")
	options_values["combo_preset"] = Settings.get_value("game", "combo_preset")
	options_values["fullscreen"] = Settings.get_value("video", "fullscreen")
	options_values["vsync"] = Settings.get_value("video", "vsync")
	options_values["show_fps"] = Settings.get_value("video", "show_fps")

func _t(key: String, replacements: Dictionary = {}) -> String:
	var table: Dictionary = i18n.get(lang, {})
	var fallback: Dictionary = i18n.get("pt", {})
	var value := str(table.get(key, fallback.get(key, key)))
	for k: String in replacements.keys():
		value = value.replace("{" + str(k) + "}", str(replacements[k]))
	return value

func _render() -> void:
	# A luta continua viva quando a janela muda de tamanho.
	if page == "battle" and battle_screen != null and battle_screen.get_parent() == self:
		return
	battle_screen = null
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	if page == "world":
		_draw_world()
		call_deferred("_focus_first_control")
		return
	if page == "battle":
		_open_battle()
		return
	if page == "ending":
		_draw_ending()
		call_deferred("_focus_first_control")
		return
	if page == "cutscene":
		_draw_cutscene()
		call_deferred("_focus_first_control")
		return

	var scene := str(SCREEN_SCENES.get(page, "sunset"))
	var rail := page in ["home", "play", "options", "progress", "status", "exit"]
	var dim := not rail
	_draw_background(scene, dim)
	var content := _make_content(rail)
	match page:
		"home": _draw_home(content)
		"play": _draw_play(content)
		"options": _draw_options(content)
		"slots": _draw_slots(content)
		"versus": _draw_versus(content)
		"ranking": _draw_ranking(content)
		"profile": _draw_profile(content)
		"controls": _draw_controls(content)
		"inventory": _draw_inventory(content)
		"missions": _draw_missions(content)
		"progress": _draw_progress(content)
		"status": _draw_status(content)
		"skills": _draw_skills(content)
		"tower": _draw_tower(content)
		"tutorial": _draw_tutorial(content)
		"exit": _draw_exit(content)
	_add_back_button()
	call_deferred("_focus_first_control")

func _focus_first_control() -> void:
	# Todas as telas ficam utilizáveis só com teclado/controle, sem exigir clique inicial.
	if page == "versus" and versus_step == "characters":
		var fighter_button := find_child("Fighter_" + versus_cursor, true, false) as Button
		if fighter_button != null and not fighter_button.disabled:
			fighter_button.grab_focus()
			return
	var first := _find_focusable_control(self)
	if first != null:
		first.grab_focus()

func _find_focusable_control(node: Node) -> Control:
	for child: Node in node.get_children():
		if child is Control:
			var candidate := child as Control
			if candidate.focus_mode != Control.FOCUS_NONE:
				if candidate is BaseButton and (candidate as BaseButton).disabled:
					pass
				else:
					return candidate
		var nested := _find_focusable_control(child)
		if nested != null:
			return nested
	return null

func _draw_background(scene: String, dim: bool) -> void:
	var bg := TextureRect.new()
	bg.texture = load("res://assets/scenes/scene_%s.webp" % scene)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var scrim_color: Color = SCENE_SCRIMS.get(scene, Color(0.025, 0.018, 0.11))
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([
		Color(scrim_color, 0.72),
		Color(scrim_color, 0.38),
		Color(scrim_color, 0.0)
	])
	gradient.offsets = PackedFloat32Array([0.0, 0.58, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill_from = Vector2(0.0, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 1280
	tex.height = 720
	var scrim := TextureRect.new()
	scrim.texture = tex
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.stretch_mode = TextureRect.STRETCH_SCALE
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)
	if dim:
		var overlay := ColorRect.new()
		overlay.color = Color(scrim_color, 0.58)
		overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(overlay)

func _make_content(rail: bool) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.anchor_left = 0.022 if rail else 0.045
	box.anchor_right = 0.52 if rail else 0.955
	box.anchor_top = 0.014
	box.anchor_bottom = 0.90
	box.add_theme_constant_override("separation", 12)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(box)
	return box

func _make_panel(parent: Control, background: Color = PANEL, border: Color = Color(1, 0.843, 0, 0.52), padding: int = 14) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(13)
	style.set_content_margin(SIDE_LEFT, padding)
	style.set_content_margin(SIDE_RIGHT, padding)
	style.set_content_margin(SIDE_TOP, padding)
	style.set_content_margin(SIDE_BOTTOM, padding)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(box)
	return box

func _title(parent: Control, text: String, size: int = 21, color: Color = GOLD) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	label.add_theme_constant_override("outline_size", 1)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _label(parent: Control, text: String, size: int = 14, color: Color = Color.WHITE, centered: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(label)
	return label

func _button(parent: Control, text: String, callback: Callable, variant: String = "primary", width: float = 260.0, height: float = 48.0) -> Button:
	var face := Color(1.0, 0.80, 0.235)
	var shade := Color(0.725, 0.51, 0.04)
	var ink := Color(0.29, 0.18, 0.0)
	if variant == "ghost":
		face = Color(1.0, 0.91, 0.66)
		shade = Color(0.78, 0.60, 0.24)
		ink = Color(0.35, 0.24, 0.06)
	elif variant == "danger":
		face = Color(1.0, 0.54, 0.40)
		shade = Color(0.76, 0.26, 0.10)
		ink = Color(0.29, 0.07, 0.0)
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, height)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", ink)
	b.add_theme_color_override("font_hover_color", ink)
	b.add_theme_color_override("font_pressed_color", ink)
	b.add_theme_color_override("font_disabled_color", Color(ink, 0.45))
	b.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.18))
	b.add_theme_constant_override("outline_size", 1)
	var normal := _button_style(face, shade)
	var hover := _button_style(face.lightened(0.07), shade)
	var pressed := _button_style(face.darkened(0.05), shade.darkened(0.1))
	var disabled := _button_style(Color(face, 0.42), Color(shade, 0.42))
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	_setup_button_feedback(b)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func _button_style(face: Color, shade: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = face
	sb.border_color = Color(0.04, 0.035, 0.03, 0.88)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	sb.shadow_color = shade
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 4)
	sb.set_content_margin(SIDE_LEFT, 30)
	sb.set_content_margin(SIDE_RIGHT, 30)
	sb.set_content_margin(SIDE_TOP, 14)
	sb.set_content_margin(SIDE_BOTTOM, 14)
	return sb

func _setup_button_feedback(button: Button) -> void:
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.set_meta("mf_pointer_inside", false)
	button.set_meta("mf_keyboard_focused", false)
	button.set_meta("mf_feedback_active", false)
	button.mouse_entered.connect(_set_button_pointer_state.bind(button, true))
	button.mouse_exited.connect(_set_button_pointer_state.bind(button, false))
	button.focus_entered.connect(_set_button_focus_state.bind(button, true))
	button.focus_exited.connect(_set_button_focus_state.bind(button, false))

func _set_button_pointer_state(button: Button, is_inside: bool) -> void:
	if not is_instance_valid(button):
		return
	button.set_meta("mf_pointer_inside", is_inside)
	_refresh_button_feedback(button)

func _set_button_focus_state(button: Button, has_focus: bool) -> void:
	if not is_instance_valid(button):
		return
	button.set_meta("mf_keyboard_focused", has_focus)
	_refresh_button_feedback(button)

func _refresh_button_feedback(button: Button) -> void:
	var is_active := bool(button.get_meta("mf_pointer_inside", false)) or bool(button.get_meta("mf_keyboard_focused", false))
	var was_active := bool(button.get_meta("mf_feedback_active", false))
	if is_active == was_active:
		return
	button.set_meta("mf_feedback_active", is_active)

	var loop_tween := (button.get_meta("mf_feedback_tween") if button.has_meta("mf_feedback_tween") else null) as Tween
	if loop_tween != null and loop_tween.is_running():
		loop_tween.kill()
	button.remove_meta("mf_feedback_tween")

	var settle_tween := (button.get_meta("mf_feedback_settle_tween") if button.has_meta("mf_feedback_settle_tween") else null) as Tween
	if settle_tween != null and settle_tween.is_running():
		settle_tween.kill()
	button.remove_meta("mf_feedback_settle_tween")

	# offset_transform só move o desenho: o container continua dono da posição do botão.
	# (Guardar "position" antes do layout assentar jogava o botão focado para fora da tela.)
	button.offset_transform_enabled = true
	button.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	if is_active:
		var tween := button.create_tween()
		tween.set_loops()
		tween.set_parallel(true)
		tween.tween_property(button, "offset_transform_position", Vector2(0.0, -7.0), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(button, "offset_transform_scale", Vector2(1.045, 1.045), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.set_parallel(false)
		tween.tween_property(button, "offset_transform_position", Vector2(0.0, -10.0), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.set_parallel(true)
		tween.tween_property(button, "offset_transform_scale", Vector2(1.06, 1.06), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.set_parallel(false)
		tween.tween_property(button, "offset_transform_position", Vector2(0.0, -7.0), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.set_parallel(true)
		tween.tween_property(button, "offset_transform_scale", Vector2(1.045, 1.045), 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		button.set_meta("mf_feedback_tween", tween)
	else:
		var tween := button.create_tween()
		tween.set_parallel(true)
		tween.tween_property(button, "offset_transform_position", Vector2.ZERO, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(button, "offset_transform_scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		button.set_meta("mf_feedback_settle_tween", tween)

func _hbox(parent: Control, gap: int = 10) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", gap)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(row)
	return row

func _scroll(parent: Control, height: float = 390.0) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, height)
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(sc)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 7)
	sc.add_child(body)
	return body

func _image(parent: Control, path: String, width: float, height: float, rounded: bool = false) -> TextureRect:
	var image := TextureRect.new()
	if ResourceLoader.exists(path):
		image.texture = load(path)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = Vector2(width, height)
	image.size = Vector2(width, height)
	image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(image)
	return image

func _progress(parent: Control, label_text: String, value: float, color: Color = GREEN, suffix: String = "") -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	parent.add_child(row)
	var top := _hbox(row, 8)
	_label(top, label_text, 12, Color.WHITE)
	_label(top, "%d%%%s" % [roundi(value * 100.0), suffix], 12, GOLD, true)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = clampf(value, 0, 1) * 100.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 9)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(1, 1, 1, 0.12)
	bg.set_corner_radius_all(5)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	row.add_child(bar)

func _add_back_button() -> void:
	if page == "home" or page == "world" or page == "battle":
		return
	var back := Button.new()
	back.text = _t("back")
	back.custom_minimum_size = Vector2(148, 42)
	back.position = Vector2(24, get_viewport_rect().size.y - 66)
	back.z_index = 30
	back.add_theme_font_size_override("font_size", 14)
	back.add_theme_color_override("font_color", GOLD)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.04, 0.07, 0.60)
	style.border_color = Color(1.0, 0.843, 0.0, 0.70)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin(SIDE_LEFT, 18)
	style.set_content_margin(SIDE_RIGHT, 18)
	back.add_theme_stylebox_override("normal", style)
	back.add_theme_stylebox_override("hover", style)
	back.add_theme_stylebox_override("pressed", style)
	_setup_button_feedback(back)
	back.pressed.connect(_go_back)
	add_child(back)

func _go_back() -> void:
	if page == "options" and option_page != "hub":
		option_page = "hub"
	elif page == "status" and status_page != "hub":
		status_page = "hub"
	elif page == "versus" and versus_step != "mode":
		if versus_step == "difficulty":
			versus_step = "mode"
		elif versus_step == "characters":
			versus_step = "difficulty" if versus_mode == "cpu" and not training_mode else "mode"
		elif versus_step == "stage":
			versus_step = "characters"
		else:
			versus_step = "stage"
	elif page == "slots" and new_world_mode:
		new_world_mode = false
	elif not navigation_stack.is_empty():
		page = navigation_stack.pop_back()
		world_pause = false
	else:
		page = "home"
	_render()

func _goto(target: String) -> void:
	if target == "home":
		navigation_stack.clear()
	elif page != target:
		navigation_stack.append(page)
	page = target
	world_pause = false
	if target == "options": option_page = "hub"
	if target == "status": status_page = "hub"
	if target == "versus":
		versus_step = "characters" if training_mode else "mode"
		versus_pick_side = 1
		versus_cursor = selected_character
		versus_armed = false
		_prepare_versus_cursor()
	if target == "tutorial": tutorial_step = 0
	if target == "ending": ending_step = 0
	_render()

func _set_and_render(field: String, value: Variant) -> void:
	set(field, value)
	_render()

func _set_fields(values: Dictionary, destination: String = "") -> void:
	for field: String in values.keys():
		set(str(field), values[field])
	if destination.is_empty():
		_render()
	else:
		_goto(destination)

func _set_option_and_render(key: String, value: Variant) -> void:
	options_values[key] = value
	_persist_option(key, value)
	_render()

func _persist_option(key: String, value: Variant) -> void:
	var map := {
		"master": ["audio", "master"], "music": ["audio", "music"], "ambient": ["audio", "ambient"], "sfx": ["audio", "sfx"],
		"autosave": ["game", "autosave"], "autosave_interval": ["game", "autosave_interval"],
		"tips": ["game", "tips"], "light": ["game", "light_mode"], "reduce_fx": ["game", "reduce_fx"],
		"fight_tutorial": ["game", "fight_tutorial"], "weather": ["game", "weather"],
		"waves": ["game", "waves"], "night": ["game", "night"], "cutscenes": ["game", "cutscenes"],
		"haptics": ["game", "haptics"], "combo_preset": ["game", "combo_preset"],
		"fullscreen": ["video", "fullscreen"], "vsync": ["video", "vsync"], "show_fps": ["video", "show_fps"]
	}
	if not map.has(key):
		return
	var target: Array = map[key]
	Settings.set_value(str(target[0]), str(target[1]), value)
	Settings.save()
	if key in ["fullscreen", "vsync"]:
		Settings.apply_video()

func _change_language(code: String) -> void:
	if code != lang:
		ProfileData.add_stat("lang_changes", 1)
	lang = code
	Settings.set_value("game", "language", code)
	Settings.save()
	_render()

func _toggle_option(key: String) -> void:
	options_values[key] = not bool(options_values.get(key, false))
	_persist_option(key, options_values[key])
	if key == "show_fps":
		PerfOverlay.set_overlay_visible(bool(options_values[key]))
	_render()

func _delete_slot(index: int) -> void:
	if index < slot_created.size():
		slot_created[index] = false
		slot_names[index] = ""
	_render()

func _new_slot(index: int) -> void:
	selected_slot = index
	new_world_mode = true
	_render()

func _unlock_extra_slot() -> void:
	if slot_created.size() < 4:
		slot_created.append(false)
		slot_names.append("")
	extra_slots = 1
	_render()

func _select_fighter(id: String, first: bool) -> void:
	if first:
		selected_character = id
	else:
		rival_character = id
	_render()

func _choose_versus_mode(mode: String) -> void:
	versus_mode = mode
	versus_pick_side = 1
	versus_cursor = selected_character
	versus_armed = false
	_prepare_versus_cursor()
	versus_step = "difficulty" if mode == "cpu" else "characters"
	_render()

func _prepare_versus_cursor() -> void:
	var available := _versus_pickable_fighters()
	if available.is_empty():
		return
	if not available.has(versus_cursor):
		versus_cursor = available[0]

func _toggle_item(id: StringName) -> void:
	if versus_picks.has(id):
		versus_picks.erase(id)
	elif versus_picks.size() < ItemTable.PICK_COUNT:
		versus_picks.append(id)
	_render()

func _draw_item_offer() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	versus_offer = BattleItems.draw_offer(rng)
	versus_picks.clear()

func _reroll_items() -> void:
	versus_rerolled = true
	_draw_item_offer()
	_render()

func _open_item_step() -> void:
	versus_rerolled = false
	_draw_item_offer()
	_set_and_render("versus_step", "items")

func _tutorial_previous() -> void:
	tutorial_step = max(0, tutorial_step - 1)
	_render()

func _tutorial_next() -> void:
	if tutorial_step >= 9:
		_goto("world")
	else:
		tutorial_step += 1
		_render()

func _toggle_pause() -> void:
	world_pause = not world_pause
	_render()

func _pause_resume() -> void:
	world_pause = false
	_render()

func _advance_ending() -> void:
	if ending_step >= 4:
		_goto("home")
	else:
		ending_step += 1
		_render()

func _advance_cutscene() -> void:
	if cutscene_step >= 3:
		_goto("home")
	else:
		cutscene_step += 1
		_render()

func _draw_home(parent: VBoxContainer) -> void:
	_image(parent, "res://assets/images/game-logo-gold.png", 176, 176)
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 13)
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(actions)
	_button(actions, _t("home_play"), func(): _goto("play"))
	_button(actions, _t("home_profile"), func(): _goto("profile"), "ghost")
	_button(actions, _t("home_options"), func(): _goto("options"))

func _draw_play(parent: VBoxContainer) -> void:
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 11)
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(actions)
	_button(actions, _t("play_versus"), func(): _set_fields({"training_mode": false}, "versus"))
	_button(actions, _t("play_story"), func(): _set_fields({"new_world_mode": false}, "slots"))
	_button(actions, _t("play_training"), func(): _set_fields({"training_mode": true, "versus_mode": "cpu", "versus_step": "characters"}, "versus"), "ghost")
	_button(actions, _t("tut_button"), func(): _goto("tutorial"), "ghost")

func _draw_options(parent: VBoxContainer) -> void:
	_sync_options_from_settings()
	var title_key := "options_title"
	match option_page:
		"sound": title_key = "opt_cat_sound"
		"game": title_key = "opt_cat_game"
		"controls": title_key = "opt_cat_controls"
		"language": title_key = "options_language"
		"video": title_key = "opt_cat_video"
		"cutscenes": title_key = "opt_cat_cutscenes"
	_title(parent, _t(title_key), 22)
	if option_page == "hub":
		var hub := VBoxContainer.new()
		hub.custom_minimum_size = Vector2(300, 0)
		hub.add_theme_constant_override("separation", 8)
		hub.alignment = BoxContainer.ALIGNMENT_CENTER
		parent.add_child(hub)
		for entry: Array in [["sound", "opt_cat_sound"], ["video", "opt_cat_video"], ["game", "opt_cat_game"], ["controls", "opt_cat_controls"], ["language", "options_language"], ["cutscenes", "opt_cat_cutscenes"]]:
			var page_id: String = entry[0]
			_button(hub, _t(entry[1]), func(): _set_and_render("option_page", page_id), "ghost", 280, 42)
		return

	var panel := _make_panel(parent, Color(0.025, 0.031, 0.094, 0.82), Color(1, 0.843, 0, 0.38), 16)
	panel.custom_minimum_size = Vector2(0, 360)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	var content := VBoxContainer.new()
	content.custom_minimum_size.x = 360
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 11)
	scroll.add_child(content)
	match option_page:
		"sound":
			_label(content, "AJUSTE OS NÍVEIS DE ÁUDIO", 11, GOLD_LIGHT)
			_add_slider(content, _t("opt_master"), "master")
			_add_slider(content, _t("opt_music"), "music")
			_add_slider(content, _t("opt_ambient"), "ambient")
			_add_slider(content, _t("opt_sfx"), "sfx")
		"game":
			_add_toggle(content, _t("options_autosave"), "autosave")
			_label(content, _t("options_autosave_note"), 10, Color(0.82, 0.85, 0.92))
			var interval := _hbox(content, 7)
			_label(interval, _t("options_autosave_every"), 11, GOLD)
			for seconds: int in [15, 30, 60]:
				_button(interval, "%ds" % seconds, func(): _set_option_and_render("autosave_interval", seconds), "primary" if int(options_values.get("autosave_interval", 30)) == seconds else "ghost", 66, 32)
			for entry: Array in [["opt_tips", "tips"], ["opt_light_mode", "light"], ["opt_reduce_fx", "reduce_fx"], ["opt_fight_tutorial", "fight_tutorial"], ["opt_weather_particles", "weather"], ["opt_wave_anim", "waves"], ["opt_night_dark", "night"], ["opt_short_cutscenes", "cutscenes"]]:
				_add_toggle(content, _t(entry[0]), entry[1])
			var combo := _hbox(content, 8)
			_label(combo, _t("opt_combo_fx"), 11, GOLD_LIGHT)
			var preset := int(options_values.get("combo_preset", ComboManager.DEFAULT_PRESET))
			var preset_name := _t("combo_preset_%d" % preset) if preset > ComboManager.OFF else "OFF"
			_button(combo, preset_name, func(): _set_option_and_render("combo_preset", ComboManager.next_preset(preset)), "ghost", 250, 32)
		"video":
			_label(content, _t("opt_video_note"), 10, Color(0.82, 0.85, 0.92))
			_add_toggle(content, _t("opt_fullscreen"), "fullscreen")
			_add_toggle(content, _t("opt_vsync"), "vsync")
			_add_toggle(content, _t("opt_perf_meter"), "show_fps")
		"controls":
			_draw_key_map(content)
		"language":
			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 10)
			grid.add_theme_constant_override("v_separation", 8)
			content.add_child(grid)
			for code: String in LANGUAGES:
				var label: String = str(LANGUAGE_LABELS.get(code, code)) + ("  ✓" if code == lang else "")
				_button(grid, label, func(): _change_language(code), "primary" if code == lang else "ghost", 165, 42)
		"cutscenes":
			_label(content, _t("cutscenes_note"), 11, Color(0.88, 0.9, 1.0))
			for idx in range(4):
				_button(content, ["INTRODUÇÃO", "O RIVAL", "CHEFE", "FINAL"][idx], func(): _open_cutscene(idx), "ghost", 270, 38)
	var footer := _hbox(parent, 8)
	_button(footer, "← " + _t("back"), func(): _set_and_render("option_page", "hub"), "ghost", 180, 36)

func _add_slider(parent: Control, label_text: String, key: String) -> void:
	_label(parent, label_text, 13, GOLD)
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 1
	slider.step = 0.05
	slider.value = float(options_values.get(key, 0.75))
	slider.custom_minimum_size = Vector2(300, 24)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(value: float):
		options_values[key] = value
		_persist_option(key, value))
	parent.add_child(slider)

func _add_toggle(parent: Control, label_text: String, key: String) -> void:
	var row := _hbox(parent, 8)
	_label(row, label_text, 12, Color.WHITE)
	var state := bool(options_values.get(key, false))
	_button(row, _t("opt_on") if state else _t("opt_off"), func(): _toggle_option(key), "primary" if state else "ghost", 112, 34)

func _open_cutscene(index: int) -> void:
	cutscene_step = index
	_goto("cutscene")

func _create_world() -> void:
	slot_created[selected_slot] = true
	slot_names[selected_slot] = new_world_name if not new_world_name.is_empty() else "Meu Mundo"
	ProfileData.add_stat("worlds", 1)
	ProfileData.add_stat("worlds_created", 1)
	new_world_mode = false
	_goto("tutorial")

func _draw_slots(parent: VBoxContainer) -> void:
	if new_world_mode:
		_draw_new_world(parent)
		return
	_title(parent, _t("slots_title"), 21)
	_label(parent, _t("slots_diamonds", {"n": 0}), 13, GOLD_LIGHT, true)
	var panel := _make_panel(parent, PANEL_SOFT, Color(1, 0.843, 0, 0.4), 10)
	var cards := _hbox(panel, 10)
	for idx in range(3 + extra_slots):
		var card := _make_mini_card(cards, 190, 270)
		_label(card, "%s %d" % [_t("slots_slot"), idx + 1], 13, GOLD, true)
		if idx < slot_created.size() and slot_created[idx]:
			_label(card, slot_names[idx], 16, Color.WHITE, true)
			_label(card, _t("difficulty_medium"), 11, GOLD_LIGHT, true)
			_label(card, "%s: 00:00" % _t("slots_played"), 10, Color(0.8, 0.83, 0.9), true)
			_button(card, _t("slots_play"), func(): _set_fields({"selected_slot": idx}, "world"), "primary", 155, 38)
			_button(card, _t("slots_delete"), func(): _delete_slot(idx), "danger", 155, 35)
		else:
			_label(card, _t("slots_empty"), 13, Color(0.8, 0.83, 0.9), true)
			_button(card, _t("slots_new"), func(): _new_slot(idx), "primary", 155, 42)
	if extra_slots == 0:
		var buy := _make_mini_card(cards, 180, 270)
		_label(buy, _t("slots_buy_title"), 13, GOLD, true)
		_label(buy, _t("slots_buy_hint"), 11, Color(0.8, 0.83, 0.9), true)
		_button(buy, _t("slots_buy_button", {"price": 100}), func(): _unlock_extra_slot(), "ghost", 150, 42)

func _draw_new_world(parent: VBoxContainer) -> void:
	_title(parent, _t("slots_new_title"), 21)
	var box := _make_panel(parent, PANEL, GOLD, 14)
	_label(box, _t("slots_world_name"), 13, GOLD)
	var edit := LineEdit.new()
	edit.text = new_world_name
	edit.placeholder_text = _t("slots_name_placeholder")
	edit.max_length = 18
	edit.custom_minimum_size = Vector2(280, 40)
	edit.text_changed.connect(func(value: String): new_world_name = value)
	box.add_child(edit)
	_label(box, _t("slots_character"), 13, GOLD)
	var characters := _hbox(box, 8)
	for id: String in ["dogge", "gadigago", "ninja", "green_dragon"]:
		var wrap := VBoxContainer.new()
		wrap.add_theme_constant_override("separation", 4)
		characters.add_child(wrap)
		_image(wrap, "res://assets/avatars/%s.png" % id, 58, 58)
		_button(wrap, FIGHTER_NAMES[id], func(): _select_fighter(id, true), "primary" if selected_character == id else "ghost", 125, 33)
	_label(box, _t("difficulty_title"), 13, GOLD)
	var diffs := _hbox(box, 8)
	for d: String in ["easy", "medium", "hard", "hardcore"]:
		_button(diffs, _t("difficulty_" + d), func(): _set_option_and_render("difficulty", d), "ghost", 130, 35)
	_button(box, _t("slots_create"), func(): _create_world(), "primary", 250, 46)

func _make_mini_card(parent: Control, width: float, height: float) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(width, height)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.025, 0.03, 0.09, 0.84)
	sb.border_color = Color(1, 0.843, 0, 0.42)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin(SIDE_LEFT, 8)
	sb.set_content_margin(SIDE_RIGHT, 8)
	sb.set_content_margin(SIDE_TOP, 10)
	sb.set_content_margin(SIDE_BOTTOM, 10)
	panel.add_theme_stylebox_override("panel", sb)
	parent.add_child(panel)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	return col

func _draw_versus(parent: VBoxContainer) -> void:
	match versus_step:
		"mode":
			var column := VBoxContainer.new()
			column.alignment = BoxContainer.ALIGNMENT_CENTER
			column.add_theme_constant_override("separation", 13)
			parent.add_child(column)
			_button(column, _t("versus_mode_cpu"), func(): _choose_versus_mode("cpu"))
			_button(column, _t("versus_mode_2p"), func(): _choose_versus_mode("2p"))
			_button(column, _t("rank_menu"), func(): _goto("ranking"), "ghost")
		"difficulty":
			_title(parent, _t("difficulty_title"))
			var choices := _hbox(parent, 8)
			for difficulty: String in ["beginner", "easy", "medium", "hard", "hardcore"]:
				_button(choices, _t("difficulty_" + difficulty), func(): _set_option_and_render("difficulty", difficulty), "primary" if options_values.get("difficulty", "medium") == difficulty else "ghost", 145, 42)
			_button(parent, _t("versus_next_diff"), func(): _set_and_render("versus_step", "characters"))
		"characters":
			_draw_fighter_select(parent)
		"stage":
			_title(parent, _t("versus_choose_stage"), 19)
			var sc := ScrollContainer.new()
			sc.custom_minimum_size = Vector2(0, 335)
			sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
			parent.add_child(sc)
			var grid := GridContainer.new()
			grid.columns = 4
			grid.add_theme_constant_override("h_separation", 9)
			grid.add_theme_constant_override("v_separation", 9)
			sc.add_child(grid)
			for idx in range(1, STAGE_COUNT + 1):
				var cell := _make_mini_card(grid, 175, 115)
				_image(cell, "res://assets/legacy-art/stages/stage%d.webp" % idx, 155, 76)
				_button(cell, _t("stage_name_%d" % idx) if _has_key("stage_name_%d" % idx) else STAGE_NAMES[idx - 1], func(): _set_and_render("selected_stage", idx), "primary" if idx == selected_stage else "ghost", 155, 31)
			_button(parent, _t("versus_next"), func(): _open_item_step())
		"items":
			_draw_versus_items(parent)

func _draw_versus_items(parent: VBoxContainer) -> void:
	if versus_offer.is_empty():
		_draw_item_offer()
	_title(parent, _t("versus_items_title"), 19)
	_label(parent, _t("versus_items_note"), 11, Color(0.82, 0.86, 1.0), true)
	var row := _hbox(parent, 10)
	for id: StringName in versus_offer:
		var card := _make_mini_card(row, 170, 120)
		_image(card, ItemTable.icon_path(id), 48, 48)
		_button(card, ItemTable.display_name(id, lang), func(): _toggle_item(id), "primary" if versus_picks.has(id) else "ghost", 160, 34)
	var actions := _hbox(parent, 12)
	if not versus_rerolled:
		_button(actions, _t("versus_items_reroll"), func(): _reroll_items(), "ghost", 190, 38)
	_button(actions, _t("versus_items_none"), func(): _start_versus(false), "ghost", 190, 38)
	_button(actions, _t("versus_start"), func(): _start_versus(true), "primary", 190, 42)

func _draw_fighter_select(parent: VBoxContainer) -> void:
	var title_text := _t("vs_pick_p1") if versus_pick_side == 1 else (_t("vs_pick_cpu") if versus_mode == "cpu" else _t("vs_pick_p2"))
	_title(parent, title_text, 20, BLUE if versus_pick_side == 1 else Color(1.0, 0.36, 0.30))
	var row := _hbox(parent, 12)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var preview := _make_panel(row, Color(0.025, 0.03, 0.09, 0.84), BLUE if versus_pick_side == 1 else Color(1.0, 0.36, 0.30), 10)
	preview.custom_minimum_size = Vector2(210, 0)
	# Painéis laterais estreitos deixam a grade inteira visível.
	(preview.get_parent() as Control).size_flags_horizontal = Control.SIZE_FILL
	preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_label(preview, "P1" if versus_pick_side == 1 else ("CPU" if versus_mode == "cpu" else "P2"), 12, BLUE if versus_pick_side == 1 else Color(1.0, 0.45, 0.38), true)
	_image(preview, _fighter_asset_path(versus_cursor, "portrait"), 150, 190)
	_title(preview, str(FIGHTER_NAMES.get(versus_cursor, versus_cursor.to_upper())), 15, GOLD_LIGHT)
	_label(preview, _t("vs_select_instructions"), 10, Color(0.82, 0.85, 0.94), true)
	var center := VBoxContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.add_theme_constant_override("separation", 6)
	row.add_child(center)
	_image(center, "res://assets/images/game-logo-gold.png", 76, 76)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = VERSUS_COLUMNS
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	# Folga para o destaque animado do quadro não ser cortado na borda.
	var padding := MarginContainer.new()
	padding.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: String in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		padding.add_theme_constant_override(side, 8)
	scroll.add_child(padding)
	padding.add_child(grid)
	for id: String in _versus_pickable_fighters():
		var tile := Button.new()
		tile.name = "Fighter_" + id
		tile.custom_minimum_size = Vector2(96, 86)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.focus_mode = Control.FOCUS_ALL
		var avatar := "res://assets/avatars/%s.png" % id
		tile.icon = load(avatar if ResourceLoader.exists(avatar) else _fighter_asset_path(id, "portrait"))
		tile.add_theme_constant_override("icon_max_width", 54)
		tile.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tile.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		tile.expand_icon = true
		tile.text = str(FIGHTER_NAMES.get(id, id.to_upper()))
		tile.clip_text = true
		tile.add_theme_font_size_override("font_size", 9)
		var active: bool = id == versus_cursor
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 0.843, 0, 0.2) if active else Color(0.04, 0.045, 0.12, 0.82)
		sb.border_color = GOLD if active else Color(1, 1, 1, 0.18)
		sb.set_border_width_all(2 if not active else 3)
		sb.set_corner_radius_all(8)
		tile.add_theme_stylebox_override("normal", sb)
		tile.add_theme_stylebox_override("hover", sb)
		tile.add_theme_stylebox_override("pressed", sb)
		_setup_button_feedback(tile)
		tile.pressed.connect(func(): _preview_versus_character(id))
		grid.add_child(tile)
	var slot := _make_panel(row, Color(0.025, 0.03, 0.09, 0.72), BLUE, 10)
	slot.custom_minimum_size = Vector2(160, 0)
	(slot.get_parent() as Control).size_flags_horizontal = Control.SIZE_FILL
	slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_label(slot, _t("vs_slot_p1"), 12, BLUE, true)
	var p1_preview_id := selected_character if versus_pick_side == 1 else versus_locked_p1
	if versus_pick_side == 1 and versus_armed:
		p1_preview_id = versus_cursor
	_image(slot, _fighter_asset_path(p1_preview_id, "portrait"), 112, 146)
	_title(slot, str(FIGHTER_NAMES.get(p1_preview_id, p1_preview_id.to_upper())), 12, Color.WHITE)
	if versus_pick_side == 2:
		_label(slot, _t("vs_slot_confirmed"), 10, GREEN, true)
	else:
		_label(slot, _t("vs_slot_waiting"), 10, Color(0.8, 0.84, 0.92), true)
	var actions := _hbox(parent, 10)
	if versus_pick_side == 2:
		_button(actions, "← VOLTAR AO P1", func(): versus_pick_side = 1; versus_cursor = versus_locked_p1; versus_armed = true; _render(), "ghost", 190, 38)
	_button(actions, "CONFIRMAR LUTADOR", func(): _confirm_versus_character(), "primary", 250, 42)
	_label(parent, _t("vs_keyboard_hint"), 10, GOLD_LIGHT, true)

func _versus_pickable_fighters() -> Array[String]:
	var result: Array[String] = []
	var requires_unlock := versus_pick_side == 1 or versus_mode != "cpu"
	requires_unlock = requires_unlock and not VERSUS_ALL_FIGHTERS
	for fighter_id: String in FIGHTERS:
		if fighter_id in STORY_BOSSES:
			continue
		if requires_unlock and not ProfileData.is_fighter_unlocked(fighter_id):
			continue
		result.append(fighter_id)
	return result

func _preview_versus_character(id: String) -> void:
	if not _versus_pickable_fighters().has(id):
		return
	if versus_armed and versus_cursor == id:
		_confirm_versus_character()
		return
	versus_cursor = id
	versus_armed = true
	_render()

func _confirm_versus_character() -> void:
	var pickable := _versus_pickable_fighters()
	if not pickable.has(versus_cursor):
		if pickable.is_empty():
			return
		versus_cursor = pickable[0]
		versus_armed = true
		_render()
		return
	if not versus_armed:
		versus_armed = true
		_render()
		return
	if versus_pick_side == 1:
		# Um lutador bloqueado vale só para o Versus; a campanha mantém o anterior.
		if ProfileData.is_fighter_unlocked(versus_cursor):
			selected_character = versus_cursor
		versus_locked_p1 = versus_cursor
		versus_pick_side = 2
		versus_cursor = rival_character
		_prepare_versus_cursor()
		versus_armed = false
	else:
		rival_character = versus_cursor
		versus_step = "stage"
		versus_pick_side = 1
		versus_armed = false
	_render()

func _fighter_asset_path(fighter_id: String, pose: String) -> String:
	var sprite_path := "res://assets/sprites-v2/%s/%s.png" % [fighter_id, pose]
	if ResourceLoader.exists(sprite_path):
		return sprite_path
	var avatar_path := "res://assets/avatars/%s.png" % fighter_id
	if ResourceLoader.exists(avatar_path):
		return avatar_path
	return "res://assets/images/game-logo-gold.png"

func _has_key(key: String) -> bool:
	var p: Dictionary = i18n.get("pt", {})
	return p.has(key)

func _draw_ranking(parent: VBoxContainer) -> void:
	_title(parent, _t("rank_title"), 21)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.4), 12)
	var row := _hbox(panel, 10)
	_label(row, _t("rank_matches", {"n": 0}), 12, GOLD_LIGHT)
	_label(row, _t("rank_best_streak", {"n": 0}), 12, GOLD_LIGHT)
	_label(panel, _t("rank_empty"), 14, Color(0.9, 0.91, 1.0), true)
	var headers := _hbox(panel, 8)
	for key: String in ["rank_col_wins", "rank_col_losses", "rank_col_perfect", "rank_col_rate"]:
		_label(headers, _t(key), 11, GOLD, true)
	_button(panel, _t("rank_reset"), func(): _render(), "ghost", 220, 38)


func _draw_inventory(parent: VBoxContainer) -> void:
	_title(parent, _t("inventory_title"), 21)
	_label(parent, _t("prototype_preview"), 10, GOLD_LIGHT, true)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.4), 10)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	panel.add_child(grid)
	for item_id: String in SAMPLE_ITEMS:
		var card := _make_mini_card(grid, 118, 106)
		var image_path := "res://assets/items/%s.png" % item_id
		if not ResourceLoader.exists(image_path):
			image_path = "res://assets/icons/%s.png" % item_id
		_image(card, image_path, 42, 42)
		_button(card, item_id.to_upper(), func(): _set_and_render("selected_inventory", item_id), "primary" if selected_inventory == item_id else "ghost", 104, 30)
	var detail := _make_panel(parent, PANEL_SOFT, BLUE, 8)
	_label(detail, selected_inventory.to_upper(), 13, GOLD, true)
	_label(detail, _t("prototype_pending"), 10, Color(0.82, 0.85, 0.92), true)


func _draw_missions(parent: VBoxContainer) -> void:
	_title(parent, _t("missions_title"), 21)
	var rival := _hbox(parent, 10)
	_image(rival, _fighter_asset_path("gadigago", "portrait"), 48, 56)
	_button(rival, _t("rival_challenge_button"), func(): _start_rival(), "primary", 260, 42)
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	scroll.custom_minimum_size = Vector2(0, 340)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 9)
	grid.add_theme_constant_override("v_separation", 9)
	scroll.add_child(grid)
	var beaten: Array = (ProfileData.get_value("sets") as Dictionary).get("bosses", [])
	for boss: Dictionary in BossTable.BOSSES:
		var id := str(boss["id"])
		var cell := _make_mini_card(grid, 172, 138)
		_image(cell, _fighter_asset_path(str(boss["fighter"]), "portrait"), 64, 72)
		_label(cell, ("✔ " if beaten.has(id) else "") + str(boss["name"]), 10, GOLD_LIGHT, true)
		_button(cell, _t("boss_challenge"), func(): _start_boss(id), "ghost", 156, 30)


func _draw_progress(parent: VBoxContainer) -> void:
	_title(parent, _t("progress_title"), 21)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.4), 10)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	panel.add_child(grid)
	var rows: Array[Array] = [
		["stat_level", "level"], ["stat_fights_won", "fights_won"],
		["stat_bosses", "bosses"], ["stat_islands", "islands"],
		["stat_fighters", "fighters"], ["stat_worlds", "worlds"],
		["stat_deaths", "deaths"], ["stat_revives", "revives"]
	]
	for entry: Array in rows:
		var card := _make_mini_card(grid, 116, 68)
		_label(card, _t(str(entry[0])), 9, Color(0.86, 0.88, 0.96), true)
		_title(card, str(ProfileData.get_stat(str(entry[1]))), 16, GOLD)
	_label(parent, _t("prototype_pending"), 10, Color(0.82, 0.85, 0.92), true)


func _draw_status(parent: VBoxContainer) -> void:
	_title(parent, _t("status_title"), 21)
	var tabs := _hbox(parent, 6)
	var active_page: String = "character" if status_page == "hub" else status_page
	var tab_data: Array[Array] = [
		["character", "status_character"], ["skills", "status_skills"],
		["power", "status_power"], ["look", "status_visual"]
	]
	for entry: Array in tab_data:
		var tab_id: String = str(entry[0])
		_button(tabs, _t(str(entry[1])), func(): _set_and_render("status_page", tab_id), "primary" if active_page == tab_id else "ghost", 128, 34)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.4), 12)
	match active_page:
		"character":
			_image(panel, _fighter_asset_path(selected_character, "portrait"), 96, 112)
			_title(panel, str(FIGHTER_NAMES.get(selected_character, selected_character.to_upper())), 15)
			_label(panel, "%s: %d" % [_t("stat_level"), ProfileData.get_stat("level")], 11, GOLD_LIGHT, true)
			_label(panel, _t("prototype_pending"), 10, Color(0.82, 0.85, 0.92), true)
		"skills":
			_label(panel, _t("skills_title"), 14, GOLD, true)
			_label(panel, _t("prototype_pending"), 10, Color(0.82, 0.85, 0.92), true)
			_button(panel, _t("skills_title"), func(): _goto("skills"), "ghost", 220, 34)
		"power":
			_label(panel, _t("power_title"), 14, GOLD, true)
			_label(panel, _t("power_subtitle"), 10, Color(0.88, 0.90, 0.96), true)
			_label(panel, _t("prototype_pending"), 10, Color(0.82, 0.85, 0.92), true)
		"look":
			_draw_profile_badge(panel, 96)
			_label(panel, _t("prototype_pending"), 10, Color(0.82, 0.85, 0.92), true)
			_button(panel, _t("profile_tab_look"), func(): _set_fields({"profile_tab": "look"}, "profile"), "ghost", 220, 34)
		_:
			_label(panel, _t("prototype_pending"), 10, Color(0.82, 0.85, 0.92), true)


func _draw_skills(parent: VBoxContainer) -> void:
	_title(parent, _t("skills_title"), 21)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.4), 14)
	_image(panel, "res://assets/icons/ab_soco_certeiro.png", 56, 56)
	_label(panel, _t("prototype_pending"), 11, Color(0.88, 0.90, 0.96), true)
	_button(panel, _t("status_title"), func(): _set_fields({"status_page": "skills"}, "status"), "ghost", 220, 36)


func _draw_tower(parent: VBoxContainer) -> void:
	_title(parent, _t("tower_title"), 21)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.4), 14)
	_label(panel, _t("tower_desc"), 11, Color(0.88, 0.90, 0.96), true)
	_title(panel, "%s: %d" % [_t("tower_best"), ProfileData.get_stat("tower_best")], 15, GOLD)
	if ProfileData.get_stat("tower_best") <= 0:
		_label(panel, _t("tower_no_runs"), 10, Color(0.82, 0.85, 0.92), true)
	_button(panel, "%s 1" % _t("tower_start"), func(): _start_tower(1), "primary", 280, 44)
	var checkpoint := ProfileData.get_stat("tower_best") / 10 * 10 + 1
	if checkpoint > 1:
		_button(panel, "%s %d" % [_t("tower_checkpoint"), checkpoint], func(): _start_tower(checkpoint), "ghost", 280, 40)


func _draw_profile(parent: VBoxContainer) -> void:
	var shell := _hbox(parent, 10)
	shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var side := _make_panel(shell, Color(0.078, 0.055, 0.024, 0.86), Color(0.73, 0.51, 0.04, 0.72), 12)
	side.custom_minimum_size = Vector2(176, 0)
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_draw_profile_badge(side, 104)
	_title(side, str(ProfileData.get_value("nick")), 16, Color.WHITE)
	_button(side, "✎ " + _t("profile_nick_edit"), func(): _show_nickname_dialog(), "ghost", 148, 34)
	var currency := _hbox(side, 6)
	_image(currency, "res://assets/icons/gem.png", 22, 22)
	_title(currency, str(ProfileData.get_value("diamonds")), 17, Color(0.55, 0.91, 1.0))
	_label(side, _t("profile_diamond_name"), 10, GOLD_LIGHT, true)
	_image(side, "res://assets/icons/trophy.png", 28, 28)
	_label(side, _t("ach_count", {"done": ProfileData.unlocked_count(), "total": achievement_catalog.size()}), 10, GOLD_LIGHT, true)
	var main := VBoxContainer.new()
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 8)
	shell.add_child(main)
	var tabs := _hbox(main, 6)
	for tab: String in ["info", "ach", "look"]:
		_button(tabs, _t("profile_tab_" + tab), func(): _set_and_render("profile_tab", tab), "primary" if profile_tab == tab else "ghost", 135, 38)
	var content := _make_panel(main, Color(0.078, 0.055, 0.024, 0.80), Color(0.73, 0.51, 0.04, 0.58), 12)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	match profile_tab:
		"info": _draw_profile_info(content)
		"ach": _draw_profile_achievements(content)
		"look": _draw_profile_look(content)

func _draw_profile_badge(parent: Control, size: float, avatar_override: String = "", background_override: String = "", frame_override: String = "") -> void:
	var frame_id := frame_override if not frame_override.is_empty() else str(ProfileData.get_value("frame"))
	var background_id := background_override if not background_override.is_empty() else str(ProfileData.get_value("background"))
	var avatar_id := avatar_override if not avatar_override.is_empty() else str(ProfileData.get_value("avatar"))
	var frame_def := _profile_find_definition(PROFILE_FRAMES, frame_id)
	var style := StyleBoxFlat.new()
	style.bg_color = _profile_background_color(background_id)
	style.border_color = Color(str(frame_def.get("color", "#3A2A12")))
	style.set_border_width_all(5 if str(frame_def.get("kind", "plain")) == "plain" else 6)
	style.set_corner_radius_all(0 if str(frame_def.get("kind", "plain")) == "pixel" else 12)
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(size, size)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.add_theme_stylebox_override("panel", style)
	parent.add_child(frame)
	var content := Control.new()
	content.custom_minimum_size = Vector2(size - 14, size - 14)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(content)
	var background_def := _profile_find_definition(PROFILE_BACKGROUNDS, background_id)
	var effect := Control.new()
	effect.set_script(ProfileBackgroundEffectScript)
	effect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(effect)
	var effect_colors: Array[Color] = []
	for color_value: Variant in background_def.get("colors", [background_def.get("color", "#C79A3C")]):
		effect_colors.append(Color(str(color_value)))
	effect.call("configure", str(background_def.get("kind", "solid")), effect_colors)
	var avatar := TextureRect.new()
	var avatar_path := "res://assets/avatars/%s.png" % avatar_id
	if ResourceLoader.exists(avatar_path):
		avatar.texture = load(avatar_path)
	avatar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(avatar)
	var frame_kind := str(frame_def.get("kind", "plain"))
	var frame_colors: Array = frame_def.get("colors", [frame_def.get("color", "#3A2A12")])
	if frame_kind in ["glow", "rainbow"]:
		var frame_effect := Control.new()
		frame_effect.set_script(ProfileFrameEffectScript)
		frame_effect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame_effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(frame_effect)
		var palette: Array[Color] = []
		for color_value: Variant in frame_colors:
			palette.append(Color(str(color_value)))
		frame_effect.call("configure", frame_kind, palette)
	if frame_kind in ["double", "pixel"] and frame_colors.size() > 1:
		var inner_frame := Panel.new()
		inner_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inner_frame.offset_left = 6
		inner_frame.offset_top = 6
		inner_frame.offset_right = -6
		inner_frame.offset_bottom = -6
		var inner_style := StyleBoxFlat.new()
		inner_style.bg_color = Color(0, 0, 0, 0)
		inner_style.border_color = Color(str(frame_colors[1]))
		inner_style.set_border_width_all(2)
		inner_style.set_corner_radius_all(0 if frame_kind == "pixel" else 8)
		inner_frame.add_theme_stylebox_override("panel", inner_style)
		inner_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(inner_frame)

func _profile_background_color(id: String) -> Color:
	var definition := _profile_find_definition(PROFILE_BACKGROUNDS, id)
	return Color(str(definition.get("color", "#C79A3C")))

func _profile_find_definition(definitions: Array, id: String) -> Dictionary:
	for definition: Variant in definitions:
		if definition is Dictionary and str(definition.get("id", "")) == id:
			return definition as Dictionary
	return {}

func _profile_avatar_price(id: String) -> int:
	return int(PROFILE_AVATAR_PRICES.get(id, 8))

func _profile_item_price(kind: String, id: String) -> int:
	if kind == "avatar":
		return _profile_avatar_price(id)
	var definition := _profile_find_definition(PROFILE_BACKGROUNDS if kind == "background" else PROFILE_FRAMES, id)
	return int(definition.get("price", 0))

func _profile_item_equipped(kind: String, id: String) -> bool:
	var field := "avatar" if kind == "avatar" else "background" if kind == "background" else "frame"
	return str(ProfileData.get_value(field)) == id

func _profile_item_name(id: String) -> String:
	if FIGHTER_NAMES.has(id):
		return str(FIGHTER_NAMES[id])
	return id.replace("npc_", "").replace("fx_", "").replace("solid_", "").replace("frame_", "").replace("_", " ").to_upper()

func _profile_pick(kind: String, id: String) -> void:
	profile_look_pick = {"kind": kind, "id": id}
	profile_look_message = ""
	_render()

func _profile_set_category(category: String) -> void:
	profile_look_category = category
	profile_look_pick.clear()
	profile_look_message = ""
	_render()

func _profile_commit_pick() -> void:
	if profile_look_pick.is_empty():
		return
	var kind := str(profile_look_pick.get("kind", ""))
	var id := str(profile_look_pick.get("id", ""))
	if kind == "avatar" and FIGHTERS.has(id) and not ProfileData.is_fighter_unlocked(id):
		profile_look_message = _t("look_locked_fighter")
		_render()
		return
	if ProfileData.owns_profile_item(kind, id):
		ProfileData.equip_profile_item(kind, id)
		profile_look_message = _t("look_equipped")
	else:
		var result := ProfileData.purchase_profile_item(kind, id, _profile_item_price(kind, id), kind == "avatar" and FIGHTERS.has(id))
		match result:
			"purchased":
				ProfileData.equip_profile_item(kind, id)
				profile_look_message = _t("look_bought")
			"poor": profile_look_message = _t("look_poor")
			"locked": profile_look_message = _t("look_locked_fighter")
			"owned":
				ProfileData.equip_profile_item(kind, id)
				profile_look_message = _t("look_equipped")
			_: profile_look_message = _t("look_pick_hint")
	_render()

func _draw_profile_info(parent: Control) -> void:
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	scroll.add_child(body)
	_label(body, _t("profile_favorite"), 13, GOLD)
	_label(body, _t("profile_favorite_hint"), 10, Color(0.80, 0.76, 0.63))
	var favorites := GridContainer.new()
	favorites.columns = 6
	favorites.add_theme_constant_override("h_separation", 6)
	favorites.add_theme_constant_override("v_separation", 6)
	body.add_child(favorites)
	var none_button := Button.new()
	none_button.text = _t("profile_favorite_none")
	none_button.custom_minimum_size = Vector2(72, 66)
	none_button.add_theme_font_size_override("font_size", 9)
	var none_style := StyleBoxFlat.new()
	none_style.bg_color = Color(1, 0.80, 0.18, 0.18) if str(ProfileData.get_value("favorite")).is_empty() else Color(1, 1, 1, 0.05)
	none_style.border_color = GOLD if str(ProfileData.get_value("favorite")).is_empty() else Color(1, 1, 1, 0.12)
	none_style.set_border_width_all(2)
	none_style.set_corner_radius_all(7)
	none_button.add_theme_stylebox_override("normal", none_style)
	none_button.add_theme_stylebox_override("hover", none_style)
	_setup_button_feedback(none_button)
	none_button.pressed.connect(func():
		ProfileData.set_value("favorite", "")
		_render())
	favorites.add_child(none_button)
	for id: String in FIGHTERS:
		if not ProfileData.is_fighter_unlocked(id):
			continue
		var tile := Button.new()
		tile.custom_minimum_size = Vector2(72, 66)
		tile.icon = load("res://assets/avatars/%s.png" % id) if ResourceLoader.exists("res://assets/avatars/%s.png" % id) else null
		tile.add_theme_constant_override("icon_max_width", 36)
		tile.text = str(FIGHTER_NAMES.get(id, id.to_upper()))
		tile.add_theme_font_size_override("font_size", 8)
		var fav_style := StyleBoxFlat.new()
		fav_style.bg_color = Color(1, 0.80, 0.18, 0.18) if ProfileData.get_value("favorite") == id else Color(1, 1, 1, 0.05)
		fav_style.border_color = GOLD if ProfileData.get_value("favorite") == id else Color(1, 1, 1, 0.12)
		fav_style.set_border_width_all(2)
		fav_style.set_corner_radius_all(7)
		tile.add_theme_stylebox_override("normal", fav_style)
		tile.add_theme_stylebox_override("hover", fav_style)
		tile.add_theme_stylebox_override("pressed", fav_style)
		_setup_button_feedback(tile)
		tile.pressed.connect(func():
			ProfileData.set_value("favorite", id)
			_render())
		favorites.add_child(tile)
	var stats_head := _hbox(body, 8)
	_label(stats_head, _t("profile_stats"), 13, GOLD)
	var stats := GridContainer.new()
	stats.columns = 4
	stats.add_theme_constant_override("h_separation", 8)
	stats.add_theme_constant_override("v_separation", 7)
	body.add_child(stats)
	var stat_data := [
		["stat_achievements", "trophy", "achievements"], ["stat_level", "star", "level"], ["stat_fights_won", "fist", "fights_won"],
		["stat_versus_wins", "swords", "versus_wins"], ["stat_tower", "tower", "tower_best"], ["stat_bosses", "skull", "bosses"],
		["stat_islands", "map", "islands"], ["stat_fighters", "dog", "fighters"], ["stat_cosmetics", "sparkle", "cosmetics"],
		["stat_worlds", "tree", "worlds"], ["stat_deaths", "heart", "deaths"], ["stat_revives", "sun", "revives"],
		["stat_diamonds", "gem", "diamonds_earned"]
	]
	for entry: Array in stat_data:
		var card := _make_mini_card(stats, 112, 64)
		_image(card, "res://assets/icons/%s.png" % entry[1], 23, 23)
		_label(card, _t(entry[0]), 8, Color(0.86, 0.88, 0.96), true)
		var stat_value := ProfileData.unlocked_count() if str(entry[2]) == "achievements" else ProfileData.get_stat(str(entry[2]))
		_title(card, str(stat_value), 14, GOLD)
	_draw_profile_highlights(body)
	var since := str(ProfileData.get_value("created_at"))
	_label(body, "%s %s" % [_t("profile_since"), since], 9, Color(0.72, 0.69, 0.60))


func _draw_profile_highlights(parent: Control) -> void:
	var header := _hbox(parent, 8)
	_label(header, _t("profile_achievement_highlights"), 13, GOLD)
	_button(header, _t("profile_achievement_all"), func(): _set_and_render("profile_tab", "ach"), "ghost", 145, 30)
	var rank := {"common": 0, "uncommon": 1, "rare": 2, "epic": 3, "legendary": 4}
	var unlocked_ids: Array[String] = []
	for id_value: String in achievement_catalog.keys():
		var id := str(id_value)
		if ProfileData.is_achievement_unlocked(id):
			unlocked_ids.append(id)
	unlocked_ids.sort_custom(func(a: String, b: String) -> bool:
		var rarity_a := int(rank.get(str(achievement_catalog[a].get("rarity", "common")), 0))
		var rarity_b := int(rank.get(str(achievement_catalog[b].get("rarity", "common")), 0))
		return rarity_a > rarity_b if rarity_a != rarity_b else a < b
	)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	parent.add_child(grid)
	if unlocked_ids.is_empty():
		var empty := _label(grid, _t("profile_achievement_empty"), 10, Color(0.80, 0.82, 0.90))
		empty.custom_minimum_size = Vector2(0, 36)
		return
	for index in range(mini(4, unlocked_ids.size())):
		var id := unlocked_ids[index]
		var definition: Dictionary = achievement_catalog[id]
		var rarity := str(definition.get("rarity", "common"))
		var tile := Button.new()
		tile.custom_minimum_size = Vector2(150, 64)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.text = _achievement_title(definition) + "\n" + _rarity_label(rarity)
		tile.tooltip_text = _achievement_description(definition)
		tile.add_theme_constant_override("icon_max_width", 36)
		var icon_path := "res://assets/achievements/%s.png" % id
		if ResourceLoader.exists(icon_path):
			tile.icon = load(icon_path)
		tile.add_theme_font_size_override("font_size", 8)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.045, 0.05, 0.12, 0.94)
		style.border_color = _achievement_rarity_color(rarity)
		style.set_border_width_all(2)
		style.set_corner_radius_all(8)
		tile.add_theme_stylebox_override("normal", style)
		tile.add_theme_stylebox_override("hover", style)
		tile.add_theme_stylebox_override("pressed", style)
		_setup_button_feedback(tile)
		tile.pressed.connect(func(): _set_and_render("profile_tab", "ach"))
		grid.add_child(tile)

func _draw_profile_achievements(parent: Control) -> void:
	var total := achievement_catalog.size()
	var done := ProfileData.unlocked_count()
	_label(parent, _t("ach_count", {"done": done, "total": total}), 15, GOLD, true)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = maxf(1.0, float(total))
	bar.value = done
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 9)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(1, 1, 1, 0.12)
	bg.set_corner_radius_all(5)
	var fill := StyleBoxFlat.new()
	fill.bg_color = GOLD
	fill.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	parent.add_child(bar)

	var filters := _hbox(parent, 6)
	for filter_id: String in ["all", "done", "todo"]:
		_button(filters, _t("ach_filter_" + filter_id), func(): _set_and_render("achievement_filter", filter_id), "primary" if achievement_filter == filter_id else "ghost", 110, 31)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 300)
	parent.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 9)
	grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(grid)

	var ids: Array = achievement_catalog.keys()
	ids.sort_custom(func(a: String, b: String) -> bool:
		var unlocked_a := ProfileData.is_achievement_unlocked(a)
		var unlocked_b := ProfileData.is_achievement_unlocked(b)
		if unlocked_a != unlocked_b:
			return unlocked_a
		var rank := {"common": 0, "uncommon": 1, "rare": 2, "epic": 3, "legendary": 4, "secret": 5}
		var def_a: Dictionary = achievement_catalog[a]
		var def_b: Dictionary = achievement_catalog[b]
		var rarity_a := int(rank.get(str(def_a.get("rarity", "common")), 0))
		var rarity_b := int(rank.get(str(def_b.get("rarity", "common")), 0))
		return rarity_a < rarity_b if rarity_a != rarity_b else str(a) < str(b)
	)

	for id_value: Variant in ids:
		var id := str(id_value)
		var definition: Dictionary = achievement_catalog[id]
		var unlocked := ProfileData.is_achievement_unlocked(id)
		if achievement_filter == "done" and not unlocked:
			continue
		if achievement_filter == "todo" and unlocked:
			continue
		var secret := bool(definition.get("secret", false)) and not unlocked
		var rarity := str(definition.get("rarity", "common"))
		var rarity_color := _achievement_rarity_color(rarity)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(330, 116)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.tooltip_text = _t("ach_secret_hint") if secret else _achievement_description(definition)
		var card_style := StyleBoxFlat.new()
		card_style.bg_color = Color(0.045, 0.05, 0.12, 0.94) if unlocked else Color(0.025, 0.029, 0.075, 0.88)
		card_style.border_color = rarity_color if unlocked else Color(rarity_color, 0.38)
		card_style.set_border_width_all(2 if unlocked else 1)
		card_style.set_corner_radius_all(9)
		card_style.set_content_margin(SIDE_LEFT, 8)
		card_style.set_content_margin(SIDE_RIGHT, 8)
		card_style.set_content_margin(SIDE_TOP, 7)
		card_style.set_content_margin(SIDE_BOTTOM, 7)
		card.add_theme_stylebox_override("panel", card_style)
		grid.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_child(row)
		if secret:
			var secret_mark := _title(row, "?", 30, Color(0.70, 0.72, 0.78))
			secret_mark.custom_minimum_size = Vector2(48, 52)
		else:
			var icon_path := "res://assets/achievements/%s.png" % id
			var icon := _image(row, icon_path, 48, 48)
			icon.modulate = Color.WHITE if unlocked else Color(0.48, 0.50, 0.56)

		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.add_theme_constant_override("separation", 2)
		row.add_child(details)
		var title_text := _t("ach_secret_title") if secret else _achievement_title(definition)
		_label(details, title_text, 10, Color.WHITE if unlocked else Color(0.78, 0.80, 0.86), true)
		if not secret:
			_label(details, _achievement_description(definition), 8, Color(0.82, 0.84, 0.91))
			if not unlocked:
				var progress: Dictionary = ProfileData.get_achievement_progress(id)
				if not progress.is_empty():
					var progress_row := _hbox(details, 5)
					var progress_bar := ProgressBar.new()
					progress_bar.min_value = 0
					progress_bar.max_value = maxi(1, int(progress.get("target", 1)))
					progress_bar.value = int(progress.get("current", 0))
					progress_bar.show_percentage = false
					progress_bar.custom_minimum_size = Vector2(110, 6)
					var progress_bg := StyleBoxFlat.new()
					progress_bg.bg_color = Color(1, 1, 1, 0.12)
					progress_bg.set_corner_radius_all(3)
					var progress_fill := StyleBoxFlat.new()
					progress_fill.bg_color = rarity_color
					progress_fill.set_corner_radius_all(3)
					progress_bar.add_theme_stylebox_override("background", progress_bg)
					progress_bar.add_theme_stylebox_override("fill", progress_fill)
					progress_row.add_child(progress_bar)
					_label(progress_row, "%d/%d" % [int(progress.get("current", 0)), int(progress.get("target", 1))], 8, Color(0.82, 0.84, 0.91), true)
		var status_text := "%s  ·  +%d 💎" % [_rarity_label(rarity), _achievement_reward(rarity)]
		status_text += "  ·  " + (_t("ach_status_unlocked") if unlocked else _t("ach_status_locked"))
		_label(details, status_text, 8, GREEN if unlocked else rarity_color, true)

func _load_achievement_catalog() -> void:
	achievement_catalog.clear()
	var file := FileAccess.open("res://data/achievements.json", FileAccess.READ)
	if file == null:
		push_error("Não foi possível abrir data/achievements.json")
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("data/achievements.json não contém um objeto JSON válido")
		return
	for definition: Variant in parsed.get("achievements", []):
		if definition is Dictionary and definition.has("id"):
			achievement_catalog[str(definition["id"])] = definition

func _achievement_title(definition: Dictionary) -> String:
	var title: Dictionary = definition.get("title", {})
	var fallback_language := "en" if lang in ["es", "fr", "ja"] else "pt"
	return str(title.get(lang, title.get(fallback_language, title.get("pt", definition.get("id", "CONQUISTA")))))

func _achievement_description(definition: Dictionary) -> String:
	var description: Dictionary = definition.get("description", {})
	var fallback_language := "en" if lang in ["es", "fr", "ja"] else "pt"
	return str(description.get(lang, description.get(fallback_language, description.get("pt", ""))))

func _achievement_rarity_color(rarity: String) -> Color:
	return {
		"common": Color("#b8c4d2"),
		"uncommon": Color("#62d18a"),
		"rare": Color("#5da9ff"),
		"epic": Color("#c17cff"),
		"legendary": Color("#ffd34e"),
		"secret": Color("#ff8066")
	}.get(rarity, Color("#b8c4d2"))

func _rarity_label(rarity: String) -> String:
	var labels := {
		"pt": {"common": "COMUM", "uncommon": "INCOMUM", "rare": "RARA", "epic": "ÉPICA", "legendary": "LENDÁRIA", "secret": "SECRETA"},
		"en": {"common": "COMMON", "uncommon": "UNCOMMON", "rare": "RARE", "epic": "EPIC", "legendary": "LEGENDARY", "secret": "SECRET"},
		"es": {"common": "COMÚN", "uncommon": "POCO COMÚN", "rare": "RARO", "epic": "ÉPICO", "legendary": "LEGENDARIO", "secret": "SECRETO"},
		"fr": {"common": "COMMUN", "uncommon": "INHABITUEL", "rare": "RARE", "epic": "ÉPIQUE", "legendary": "LÉGENDAIRE", "secret": "SECRET"},
		"ja": {"common": "一般", "uncommon": "珍しい", "rare": "レア", "epic": "エピック", "legendary": "伝説", "secret": "シークレット"}
	}
	var lang_labels: Dictionary = labels.get(lang, labels["pt"])
	return str(lang_labels.get(rarity, rarity.to_upper()))

func _achievement_reward(rarity: String) -> int:
	return int({"common": 1, "uncommon": 2, "rare": 5, "epic": 10, "legendary": 25, "secret": 50}.get(rarity, 1))

func _draw_profile_look(parent: Control) -> void:
	var kind := str(profile_look_pick.get("kind", ""))
	var id := str(profile_look_pick.get("id", ""))
	var preview_avatar := id if kind == "avatar" else str(ProfileData.get_value("avatar"))
	var preview_background := id if kind == "background" else str(ProfileData.get_value("background"))
	var preview_frame := id if kind == "frame" else str(ProfileData.get_value("frame"))
	var head := _hbox(parent, 10)
	_draw_profile_badge(head, 68, preview_avatar, preview_background, preview_frame)
	var intro := VBoxContainer.new()
	intro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro.add_theme_constant_override("separation", 3)
	head.add_child(intro)
	_title(intro, str(ProfileData.get_value("nick")), 15, Color.WHITE)
	_label(intro, "💎 %d" % int(ProfileData.get_value("diamonds")), 13, Color(0.55, 0.91, 1.0))
	var hint := profile_look_message if not profile_look_message.is_empty() else (_profile_item_name(id) if not id.is_empty() else _t("profile_look_hint"))
	_label(intro, hint, 9, GOLD_LIGHT)
	var action_label := _t("look_pick_hint")
	var action_disabled := true
	if not id.is_empty():
		if _profile_item_equipped(kind, id):
			action_label = _t("look_equipped")
		elif ProfileData.owns_profile_item(kind, id):
			action_label = _t("look_equip")
			action_disabled = false
		elif kind == "avatar" and FIGHTERS.has(id) and not ProfileData.is_fighter_unlocked(id):
			action_label = _t("look_locked_fighter")
		else:
			action_label = "%s · %d 💎" % [_t("look_buy"), _profile_item_price(kind, id)]
			action_disabled = false
	var action := _button(head, action_label, func(): _profile_commit_pick(), "primary", 174, 42)
	action.disabled = action_disabled

	var tabs := _hbox(parent, 6)
	for cat: String in ["fighters", "npcs", "backgrounds", "frames"]:
		_button(tabs, _t("profile_look_" + cat), func(): _profile_set_category(cat), "primary" if profile_look_category == cat else "ghost", 120, 31)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 7
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	scroll.add_child(grid)
	if profile_look_category in ["fighters", "npcs"]:
		var directory := DirAccess.open("res://assets/avatars")
		if directory:
			var files := directory.get_files()
			files.sort()
			for filename: String in files:
				if filename.get_extension().to_lower() != "png":
					continue
				var avatar_id := filename.get_basename()
				var is_fighter := FIGHTERS.has(avatar_id)
				if profile_look_category == "fighters" and not is_fighter:
					continue
				if profile_look_category == "npcs" and is_fighter:
					continue
				_add_profile_look_tile(grid, "avatar", avatar_id, "res://assets/avatars/%s" % filename, _profile_avatar_price(avatar_id), is_fighter and not ProfileData.is_fighter_unlocked(avatar_id))
	elif profile_look_category == "backgrounds":
		for definition: Dictionary in PROFILE_BACKGROUNDS:
			_add_profile_look_tile(grid, "background", str(definition.id), "", int(definition.price), false, Color(str(definition.color)))
	else:
		for definition: Dictionary in PROFILE_FRAMES:
			_add_profile_look_tile(grid, "frame", str(definition.id), "", int(definition.price), false, Color("#111522"), Color(str(definition.color)))

func _add_profile_look_tile(parent: Control, kind: String, id: String, image_path: String, price: int, locked: bool, swatch: Color = Color("#111522"), frame_color: Color = GOLD) -> void:
	var owned := ProfileData.owns_profile_item(kind, id)
	var equipped := _profile_item_equipped(kind, id)
	var selected := str(profile_look_pick.get("kind", "")) == kind and str(profile_look_pick.get("id", "")) == id
	var button := Button.new()
	button.custom_minimum_size = Vector2(84, 82)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 8)
	button.text = _profile_item_name(id) + "\n" + ("✓" if equipped else "🔒" if locked else "GRÁTIS" if owned else "%d 💎" % price)
	button.tooltip_text = _profile_item_name(id)
	if not image_path.is_empty() and ResourceLoader.exists(image_path):
		button.icon = load(image_path)
		button.add_theme_constant_override("icon_max_width", 42)
	var normal := StyleBoxFlat.new()
	if selected or equipped:
		normal.bg_color = Color(1.0, 0.80, 0.18, 0.18)
	else:
		normal.bg_color = swatch if kind == "background" else Color("#111522")
	if selected or equipped:
		normal.border_color = GOLD
	elif kind == "frame":
		normal.border_color = frame_color
	else:
		normal.border_color = Color(1, 1, 1, 0.18)
	normal.set_border_width_all(2 if selected or equipped else 1)
	normal.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", normal)
	_setup_button_feedback(button)
	if locked:
		button.modulate = Color(0.62, 0.62, 0.68)
	button.pressed.connect(func(): _profile_pick(kind, id))
	parent.add_child(button)


func _show_nickname_dialog() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = _t("profile_nick_edit")
	dialog.ok_button_text = "SALVAR"
	var edit := LineEdit.new()
	edit.text = str(ProfileData.get_value("nick"))
	edit.placeholder_text = "Meme Fighter"
	edit.max_length = 14
	edit.custom_minimum_size = Vector2(320, 38)
	dialog.add_child(edit)
	dialog.confirmed.connect(func():
		var nickname := edit.text.strip_edges()
		if not nickname.is_empty():
			ProfileData.set_value("nick", nickname)
			ProfileData.set_stat("nick_set", 1)
		_render())
	add_child(dialog)
	dialog.popup_centered(Vector2i(380, 150))

func _draw_controls(parent: VBoxContainer) -> void:
	var panel := _make_panel(parent, Color(0.04, 0.04, 0.09, 0.82), Color(1, 0.843, 0, 0.6), 22)
	_title(panel, _t("controls_title"), 19)
	_label(panel, _t("controls_world"), 14, Color.WHITE)
	_draw_key_map(panel)

func _draw_key_map(parent: Control) -> void:
	for section: String in ["solo", "p1", "p2", "pad"]:
		_label(parent, _t("keys_%s_title" % section), 12, GOLD)
		_label(parent, _t("keys_%s" % section), 11, Color.WHITE)

func _draw_tutorial(parent: VBoxContainer) -> void:
	var total := 10
	var header := _hbox(parent, 6)
	_label(header, "%s · %d/%d" % [_t("tut_title"), tutorial_step + 1, total], 13, GOLD)
	_button(header, _t("tut_skip"), func(): _goto("world"), "ghost", 165, 34)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.55), 18)
	var title := _title(panel, _t("tut_%d_t" % (tutorial_step + 1)), 21)
	var body := _scroll(panel, 250)
	if tutorial_step == 2:
		for key: String in ["jump", "flash", "shield", "strong", "super", "aura", "item"]:
			var row := _hbox(body, 10)
			_label(row, key.to_upper(), 11, GOLD, true)
			_label(row, _t("tut_btn_" + key), 12, Color.WHITE)
	else:
		var text := _t("tut_%d_b" % (tutorial_step + 1))
		for line: String in text.split("\n"):
			_label(body, "• " + line, 13, Color.WHITE)
	var dots := _hbox(panel, 5)
	for idx in range(total):
		_label(dots, "●" if idx == tutorial_step else "·", 13, GOLD if idx == tutorial_step else Color(1, 1, 1, 0.35), true)
	var footer := _hbox(panel, 12)
	if tutorial_step > 0:
		_button(footer, _t("tut_prev"), func(): _tutorial_previous(), "ghost", 175, 40)
	else:
		_label(footer, "", 10)
	var next_text := _t("tut_start") if tutorial_step == total - 1 else _t("tut_next")
	_button(footer, next_text, func(): _tutorial_next(), "primary", 190, 42)

func _draw_exit(parent: VBoxContainer) -> void:
	_title(parent, _t("exit_question"), 20, Color.WHITE)
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	parent.add_child(actions)
	_button(actions, _t("exit_confirm"), func(): get_tree().quit(), "danger")
	_button(actions, _t("exit_cancel"), func(): _go_back(), "ghost")

func _draw_world() -> void:
	_draw_stage_background(2)
	_add_world_hud()
	_image(self, "res://assets/avatars/%s.png" % selected_character, 130, 130).position = Vector2(get_viewport_rect().size.x * 0.43, get_viewport_rect().size.y * 0.58)
	var pause := _button(self, "Ⅱ", func(): _toggle_pause(), "ghost", 64, 48)
	pause.position = Vector2(get_viewport_rect().size.x - 92, 20)
	if world_pause:
		_draw_pause_overlay()

func _add_world_hud() -> void:
	var size := get_viewport_rect().size
	var top := PanelContainer.new()
	top.position = Vector2(18, 16)
	top.size = Vector2(300, 120)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.015, 0.02, 0.06, 0.78)
	sb.border_color = Color(1, 0.843, 0, 0.5)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	top.add_theme_stylebox_override("panel", sb)
	add_child(top)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	top.add_child(v)
	_label(v, FIGHTER_NAMES.get(selected_character, "DOGGE"), 15, GOLD)
	_progress(v, "HP", 0.78, Color(0.95, 0.24, 0.22))
	_progress(v, "ENERGIA", 0.46, GOLD)
	var mission := PanelContainer.new()
	mission.position = Vector2(size.x * 0.37, 18)
	mission.size = Vector2(340, 64)
	var ms := StyleBoxFlat.new()
	ms.bg_color = Color(0.015, 0.02, 0.06, 0.75)
	ms.border_color = Color(1, 0.843, 0, 0.35)
	ms.set_border_width_all(1)
	ms.set_corner_radius_all(8)
	mission.add_theme_stylebox_override("panel", ms)
	add_child(mission)
	_label(mission, _t("missions_title") + "  ·  " + _t("quest_rival_offer"), 11, Color.WHITE, true)
	var coins := _label(self, "◉ 120 MC", 16, GOLD)
	coins.position = Vector2(size.x - 180, 86)

func _draw_stage_background(index: int) -> void:
	var tex_path := "res://assets/legacy-art/stages/stage%d.webp" % index
	if not ResourceLoader.exists(tex_path): tex_path = "res://assets/scenes/scene_tree.webp"
	var bg := TextureRect.new()
	bg.texture = load(tex_path)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.015, 0.035, 0.14)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

func _draw_pause_overlay() -> void:
	var size := get_viewport_rect().size
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.58)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.33
	panel.anchor_right = 0.67
	panel.anchor_top = 0.10
	panel.anchor_bottom = 0.9
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.border_color = GOLD
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.set_content_margin(SIDE_LEFT, 14)
	sb.set_content_margin(SIDE_RIGHT, 14)
	sb.set_content_margin(SIDE_TOP, 14)
	sb.set_content_margin(SIDE_BOTTOM, 14)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	_title(col, _t("pause_title"), 20)
	_button(col, _t("pause_resume"), func(): _pause_resume())
	_button(col, _t("pause_options"), func(): _goto("options"), "ghost")
	_button(col, _t("pause_inventory"), func(): _goto("inventory"), "ghost")
	_button(col, _t("pause_missions"), func(): _goto("missions"), "ghost")
	_button(col, _t("pause_save"), func(): _goto("slots"), "ghost")
	_button(col, _t("pause_save_exit"), func(): _goto("home"), "danger")

func _start_versus(with_items: bool) -> void:
	var difficulty := StringName(str(options_values.get("difficulty", "medium")))
	var setup := BattleModes.versus(StringName(versus_locked_p1), StringName(rival_character), selected_stage, training_mode or versus_mode == "cpu", difficulty)
	setup.training = training_mode
	if with_items and not versus_picks.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		setup.player_items = versus_picks.duplicate()
		setup.opponent_items = BattleItems.draw_offer(rng, ItemTable.PICK_COUNT)
	_start_battle(setup)

func _start_battle(setup: BattleSetup) -> void:
	if setup == null:
		return
	pending_setup = setup
	battle_screen = null
	_goto("battle")

func _open_battle() -> void:
	if pending_setup == null:
		var cpu := training_mode or versus_mode == "cpu"
		pending_setup = BattleModes.versus(StringName(selected_character), StringName(rival_character), selected_stage, cpu, StringName(str(options_values.get("difficulty", "medium"))))
		pending_setup.training = training_mode
	var setup := pending_setup
	var names: Array[String] = [
		str(FIGHTER_NAMES.get(String(setup.player_id), CombatLibrary.fighter(setup.player_id).display_name)),
		str(FIGHTER_NAMES.get(String(setup.opponent_id), CombatLibrary.fighter(setup.opponent_id).display_name)),
	]
	battle_screen = BATTLE_SCENE.instantiate() as BattleScreen
	battle_screen.configure(setup, _t, lang, names)
	battle_screen.paused.connect(_on_battle_paused)
	battle_screen.finished.connect(_on_battle_finished, CONNECT_DEFERRED)
	add_child(battle_screen)

func _on_battle_paused() -> void:
	ProfileData.add_stat("pauses", 1)

func _on_battle_finished(action: StringName) -> void:
	if battle_screen == null:
		return
	var setup := pending_setup
	if action == &"rematch":
		_replace_battle(setup)
		return
	if action == &"next_floor":
		var health := minf(1.0, maxf(0.35, battle_screen.player_health_ratio() + 0.35))
		var next := BattleModes.tower(setup.player_id, setup.floor_number + 1, ProfileData.get_stat("level"), ProfileData.get_stat("rival_wins"))
		next.player_hp_ratio = health
		_replace_battle(next)
		return
	var destination := "versus"
	if setup.kind == BattleSetup.TOWER:
		destination = "tower"
	elif setup.kind == BattleSetup.BOSS or setup.kind == BattleSetup.RIVAL:
		destination = "missions"
	_leave_battle(destination)

func _replace_battle(setup: BattleSetup) -> void:
	pending_setup = setup
	battle_screen = null
	_render()

## Volta sem deixar a luta no histórico do botão "voltar".
func _leave_battle(destination: String) -> void:
	pending_setup = null
	battle_screen = null
	if not navigation_stack.is_empty() and navigation_stack.back() == destination:
		navigation_stack.pop_back()
	page = destination
	if destination == "versus":
		versus_step = "characters" if training_mode else "mode"
		versus_pick_side = 1
		versus_cursor = versus_locked_p1
		versus_armed = false
		_prepare_versus_cursor()
	_render()

func _start_tower(floor_number: int) -> void:
	_start_battle(BattleModes.tower(StringName(selected_character), floor_number, ProfileData.get_stat("level"), ProfileData.get_stat("rival_wins")))

func _start_boss(boss_id: String) -> void:
	_start_battle(BattleModes.boss(StringName(selected_character), boss_id))

func _start_rival() -> void:
	_start_battle(BattleModes.rival(StringName(selected_character), ProfileData.get_stat("level"), ProfileData.get_stat("rival_wins")))

func _draw_ending() -> void:
	_draw_stage_background(1 if ending_step % 2 == 0 else 2)
	var size := get_viewport_rect().size

	for idx in range(5):
		var id: String = str(FIGHTERS[(idx + ending_step) % FIGHTERS.size()])
		var img := _image(self, "res://assets/avatars/%s.png" % id, 112, 112)
		img.position = Vector2(120 + idx * (size.x - 240) / 4.0, size.y - 185)

	var caption := _make_mini_card(self, size.x * 0.78, 80)
	caption.get_parent().position = Vector2(size.x * 0.11, 24)
	_title(caption, _t("ending_title") if _has_key("ending_title") else "MEME FIGHTER", 22)
	_label(caption, _t("ending_skip") if ending_step == 0 else _t("quest_final_victory"), 13, Color.WHITE, true)

	var next := _button(self, _t("ending_skip") if ending_step < 4 else _t("ending_back"), func(): _advance_ending(), "primary", 190, 42)
	next.position = Vector2(size.x * 0.5 - 95, size.y - 62)
func _draw_cutscene() -> void:
	_draw_background("battle", true)
	var size := get_viewport_rect().size
	var image := _image(self, "res://assets/avatars/%s.png" % ["dogge", "gadigago", "tank", "shadow_dragon"][cutscene_step % 4], 260, 260)
	image.position = Vector2(size.x * 0.39, size.y * 0.19)
	var panel := _make_mini_card(self, size.x * 0.82, 118)
	panel.get_parent().position = Vector2(size.x * 0.09, size.y - 154)
	_title(panel, ["INTRODUÇÃO", "O RIVAL", "CHEFE", "FINAL"][cutscene_step % 4], 18)
	_label(panel, _t("tut_1_b").split("\n")[0], 12, Color.WHITE, true)
	var next := _button(self, _t("tut_next"), func(): _advance_cutscene(), "ghost", 170, 38)
	next.position = Vector2(size.x - 205, 18)
