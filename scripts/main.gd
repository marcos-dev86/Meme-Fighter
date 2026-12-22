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
const FIGHTER_NAMES := {
	"dogge": "DOGGE", "gadigago": "GADIGAGO", "orc": "ORC", "soldier": "SOLDADO",
	"dogking": "REI DOS CÃES", "tank": "TANK", "ninja": "SOMBRA", "poseidon": "KUROSHIO",
	"mystic": "ENCAPUZADO", "green_dragon": "DRAGÃO DA FLORESTA", "ice_dragon": "DRAGÃO DO GELO",
	"shadow_dragon": "DRAGÃO SOMBRIO", "troll_face": "CARETA", "cara_tranquilo": "MESTRE SOSSEGO",
	"sahur": "TOCÃO", "sahur_god": "TOCÃO DIVINO", "sahur_evil": "TOCÃO SOMBRIO"
}
const STAGE_COUNT := 13
const STAGE_NAMES := ["Montanhas", "Vila", "Rio Outonal", "Vulcão", "Neve", "Trevas", "Ilha Misteriosa", "Cassino", "Floresta", "Acampamento", "Praia", "Caverna", "Mar Aberto"]
const SAMPLE_ITEMS := ["w_sword", "banana", "pot_r_m", "w_shield", "mushroom", "w_hammer", "cherries", "w_dagger"]
const ACTIONS := ["FLASH", "◈", "SUPER", "FORTE", "AURA", "ITEM", "PULO"]

var i18n: Dictionary = {}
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
var battle_pause := false
var tutorial_step := 0
var ending_step := 0
var cutscene_step := 0
var profile_tab := "info"
var achievement_filter := "all"
var selected_inventory := "w_sword"
var selected_skill := 0
var selected_control := "PULO"
var control_scale := 1.0
var control_hidden := false
var chosen_items := [true, true, false, false]
var options_values := {
	"music": 0.8, "ambient": 0.7, "sfx": 0.9,
	"autosave": true, "tips": true, "light": false, "reduce_fx": false,
	"fight_tutorial": true, "weather": true, "waves": true, "night": true,
	"cutscenes": false, "haptics": true
}
var world_actions := ["INVENTÁRIO", "MISSÕES", "STATUS", "OPÇÕES"]

func _ready() -> void:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/i18n.json"))
	if parsed is Dictionary:
		i18n = parsed.get("strings", {})
	get_viewport().size_changed.connect(_render)
	_render()

func _t(key: String, replacements: Dictionary = {}) -> String:
	var table: Dictionary = i18n.get(lang, {})
	var fallback: Dictionary = i18n.get("pt", {})
	var value := str(table.get(key, fallback.get(key, key)))
	for k in replacements.keys():
		value = value.replace("{" + str(k) + "}", str(replacements[k]))
	return value

func _render() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	if page == "world":
		_draw_world()
		return
	if page == "battle":
		_draw_battle()
		return
	if page == "ending":
		_draw_ending()
		return
	if page == "cutscene":
		_draw_cutscene()
		return
	if page == "controls_edit":
		_draw_controls_edit()
		return

	var scene := str(SCREEN_SCENES.get(page, "sunset"))
	var rail := page in ["home", "play", "progress", "status", "exit"]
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
	b.add_theme_stylebox_override("focus", _button_style(face, shade))
	b.add_theme_stylebox_override("disabled", disabled)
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
	back.add_theme_stylebox_override("focus", style)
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
		battle_pause = false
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
	battle_pause = false
	if target == "options": option_page = "hub"
	if target == "status": status_page = "hub"
	if target == "versus":
		versus_step = "characters" if training_mode else "mode"
	if target == "tutorial": tutorial_step = 0
	if target == "ending": ending_step = 0
	_render()

func _set_and_render(field: String, value: Variant) -> void:
	set(field, value)
	_render()

func _set_fields(values: Dictionary, destination: String = "") -> void:
	for field in values.keys():
		set(str(field), values[field])
	if destination.is_empty():
		_render()
	else:
		_goto(destination)

func _set_option_and_render(key: String, value: Variant) -> void:
	options_values[key] = value
	_render()

func _change_language(code: String) -> void:
	lang = code
	_render()

func _toggle_option(key: String) -> void:
	options_values[key] = not bool(options_values.get(key, false))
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
	versus_step = "difficulty" if mode == "cpu" else "characters"
	_render()

func _toggle_item(index: int) -> void:
	chosen_items[index] = not chosen_items[index]
	_render()

func _clear_items() -> void:
	chosen_items = [false, false, false, false]
	_render()

func _adjust_control_scale(delta: float) -> void:
	control_scale = clampf(control_scale + delta, 0.6, 1.5)
	_render()

func _toggle_control_hidden() -> void:
	control_hidden = not control_hidden
	_render()

func _reset_controls_editor() -> void:
	control_scale = 1.0
	control_hidden = false
	selected_control = "PULO"
	_render()

func _tutorial_previous() -> void:
	tutorial_step = max(0, tutorial_step - 1)
	_render()

func _tutorial_next() -> void:
	if tutorial_step >= 9:
		_goto("world")
	else:
		tutorial_step += 1
		_render()

func _toggle_pause(is_battle: bool) -> void:
	if is_battle:
		battle_pause = not battle_pause
	else:
		world_pause = not world_pause
	_render()

func _pause_resume(is_battle: bool) -> void:
	if is_battle:
		battle_pause = false
	else:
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
	var title_key := "options_title"
	match option_page:
		"sound": title_key = "opt_cat_sound"
		"game": title_key = "opt_cat_game"
		"controls": title_key = "opt_cat_controls"
		"language": title_key = "options_language"
		"cutscenes": title_key = "opt_cat_cutscenes"
	_title(parent, _t("options_title"), 24)
	var layout := _hbox(parent, 16)
	var navigation := _make_panel(layout, PANEL_SOFT, Color(1, 0.843, 0, 0.35), 12)
	navigation.custom_minimum_size = Vector2(225, 0)
	_title(navigation, "CATEGORIAS", 14, GOLD_LIGHT)
	var categories := [
		["sound", "opt_cat_sound"], ["game", "opt_cat_game"],
		["controls", "opt_cat_controls"], ["language", "options_language"],
		["cutscenes", "opt_cat_cutscenes"]
	]
	for entry in categories:
		var category_id: String = entry[0]
		_button(navigation, _t(entry[1]), func(): _set_and_render("option_page", category_id), "primary" if option_page == category_id else "ghost", 195, 44)
	var content := _make_panel(layout, PANEL, Color(1, 0.843, 0, 0.42), 18)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_title(content, _t(title_key), 20)
	match option_page:
		"sound":
			_label(content, "AJUSTE OS NÍVEIS DE ÁUDIO", 12, GOLD_LIGHT)
			_add_slider(content, _t("opt_music"), "music")
			_add_slider(content, _t("opt_ambient"), "ambient")
			_add_slider(content, _t("opt_sfx"), "sfx")
		"game":
			_add_toggle(content, _t("options_autosave"), "autosave")
			_label(content, _t("options_autosave_note"), 11, Color(0.82, 0.85, 0.92))
			var interval := _hbox(content, 8)
			_label(interval, _t("options_autosave_every"), 12, GOLD)
			_button(interval, "15s", func(): options_values["autosave_interval"] = 15, "ghost", 82, 35)
			_button(interval, "30s", func(): options_values["autosave_interval"] = 30, "ghost", 82, 35)
			for entry in [["opt_tips", "tips"], ["opt_light_mode", "light"], ["opt_reduce_fx", "reduce_fx"], ["opt_fight_tutorial", "fight_tutorial"], ["opt_weather_particles", "weather"], ["opt_wave_anim", "waves"], ["opt_night_dark", "night"], ["opt_short_cutscenes", "cutscenes"]]:
				_add_toggle(content, _t(entry[0]), entry[1])
		"controls":
			_label(content, "CONFIGURAÇÃO PARA TECLADO E CONTROLE", 12, GOLD_LIGHT)
			_button(content, _t("options_edit_controls"), func(): _goto("controls_edit"), "ghost", 290, 42)
			_button(content, _t("controls_title"), func(): _goto("controls"), "ghost", 290, 42)
			_add_toggle(content, _t("opt_haptics"), "haptics")
			_label(content, _t("opt_haptics_note"), 11, Color(0.82, 0.85, 0.92))
		"language":
			_label(content, _t("options_language"), 13, GOLD_LIGHT)
			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 12)
			grid.add_theme_constant_override("v_separation", 10)
			content.add_child(grid)
			for code in LANGUAGES:
				var label: String = str(LANGUAGE_LABELS.get(code, code)) + ("  ✓" if code == lang else "")
				_button(grid, label, func(): _change_language(code), "primary" if code == lang else "ghost", 230, 46)
		"cutscenes":
			_label(content, _t("cutscenes_note"), 12, Color(0.88, 0.9, 1.0))
			for idx in range(4):
				_button(content, ["INTRODUÇÃO", "O RIVAL", "CHEFE", "FINAL"][idx], func(): _open_cutscene(idx), "ghost", 250, 40)

func _add_slider(parent: Control, label_text: String, key: String) -> void:
	_label(parent, label_text, 13, GOLD)
	var slider := HSlider.new()
	slider.min_value = 0
	slider.max_value = 1
	slider.step = 0.05
	slider.value = float(options_values.get(key, 0.75))
	slider.custom_minimum_size = Vector2(300, 24)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(value: float): options_values[key] = value)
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
	for id in ["dogge", "gadigago", "ninja", "green_dragon"]:
		var wrap := VBoxContainer.new()
		wrap.add_theme_constant_override("separation", 4)
		characters.add_child(wrap)
		_image(wrap, "res://assets/avatars/%s.png" % id, 58, 58)
		_button(wrap, FIGHTER_NAMES[id], func(): _select_fighter(id, true), "primary" if selected_character == id else "ghost", 125, 33)
	_label(box, _t("difficulty_title"), 13, GOLD)
	var diffs := _hbox(box, 8)
	for d in ["easy", "medium", "hard", "hardcore"]:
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
			for difficulty in ["easy", "medium", "hard", "hardcore"]:
				_button(choices, _t("difficulty_" + difficulty), func(): _set_option_and_render("difficulty", difficulty), "primary" if options_values.get("difficulty", "medium") == difficulty else "ghost", 145, 42)
			_button(parent, _t("versus_next_diff"), func(): _set_and_render("versus_step", "characters"))
		"characters":
			_title(parent, _t("versus_choose_fighters"), 22)
			var selections := _hbox(parent, 16)
			var first_panel := _make_panel(selections, PANEL, Color(0.35, 0.65, 1.0, 0.65), 12)
			var second_panel := _make_panel(selections, PANEL, Color(1.0, 0.45, 0.35, 0.65), 12)
			first_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			second_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_label(first_panel, _t("versus_player1"), 14, Color(0.55, 0.75, 1.0), true)
			_image(first_panel, "res://assets/avatars/%s.png" % selected_character, 100, 100)
			_title(first_panel, FIGHTER_NAMES.get(selected_character, selected_character.to_upper()), 15, Color.WHITE)
			_character_grid(first_panel, selected_character, true)
			_label(second_panel, _t("versus_player2"), 14, Color(1.0, 0.60, 0.48), true)
			_image(second_panel, "res://assets/avatars/%s.png" % rival_character, 100, 100)
			_title(second_panel, FIGHTER_NAMES.get(rival_character, rival_character.to_upper()), 15, Color.WHITE)
			_character_grid(second_panel, rival_character, false)
			_button(parent, _t("versus_next"), func(): _set_and_render("versus_step", "stage"))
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
				_image(cell, "res://assets/stages/stage%d.webp" % idx, 155, 76)
				_button(cell, _t("stage_name_%d" % idx) if _has_key("stage_name_%d" % idx) else STAGE_NAMES[idx - 1], func(): _set_and_render("selected_stage", idx), "primary" if idx == selected_stage else "ghost", 155, 31)
			_button(parent, _t("versus_next"), func(): _set_and_render("versus_step", "items"))
		"items":
			_title(parent, _t("versus_items_title"), 19)
			_label(parent, _t("versus_items_note"), 11, Color(0.82, 0.86, 1.0), true)
			var grid := GridContainer.new()
			grid.columns = 4
			grid.add_theme_constant_override("h_separation", 10)
			parent.add_child(grid)
			for idx in range(SAMPLE_ITEMS.size()):
				var row := _make_mini_card(grid, 135, 108)
				var item: String = str(SAMPLE_ITEMS[idx])
				var icon_path := "res://assets/items/%s.png" % item
				if not ResourceLoader.exists(icon_path): icon_path = "res://assets/icons/%s.png" % item
				_image(row, icon_path, 48, 48)
				_button(row, item.to_upper(), func(): _toggle_item(idx % chosen_items.size()), "primary" if chosen_items[idx % chosen_items.size()] else "ghost", 118, 30)
			var actions := _hbox(parent, 12)
			_button(actions, _t("versus_items_none"), func(): _clear_items(), "ghost", 190, 38)
			_button(actions, _t("versus_start"), func(): _goto("battle"), "primary", 190, 42)

func _character_grid(parent: Control, active: String, is_first: bool) -> GridContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 270)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)
	for id in FIGHTERS:
		var tile := Button.new()
		tile.custom_minimum_size = Vector2(145, 58)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.icon = load("res://assets/avatars/%s.png" % id)
		tile.icon_max_width = 38
		tile.text = str(FIGHTER_NAMES.get(id, id.to_upper()))
		tile.clip_text = true
		tile.add_theme_font_size_override("font_size", 10)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 0.843, 0, 0.20) if id == active else Color(0.04, 0.045, 0.12, 0.7)
		sb.border_color = GOLD if id == active else Color(1, 1, 1, 0.18)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(8)
		tile.add_theme_stylebox_override("normal", sb)
		tile.add_theme_stylebox_override("hover", sb)
		tile.add_theme_stylebox_override("pressed", sb)
		tile.pressed.connect(func():
			if is_first: selected_character = id
			else: rival_character = id
			_render())
		grid.add_child(tile)
	return grid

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
	for key in ["rank_col_wins", "rank_col_losses", "rank_col_perfect", "rank_col_rate"]:
		_label(headers, _t(key), 11, GOLD, true)
	_button(panel, _t("rank_reset"), func(): _render(), "ghost", 220, 38)

func _draw_profile(parent: VBoxContainer) -> void:
	_title(parent, _t("profile_tab_info"), 22)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.42), 14)
	var body := _hbox(panel, 18)
	var side := _make_panel(body, PANEL_SOFT, Color(1, 0.843, 0, 0.30), 12)
	side.custom_minimum_size = Vector2(205, 0)
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_image(side, "res://assets/avatars/dogge.png", 112, 112)
	_title(side, "MEME FIGHTER", 16, Color.WHITE)
	_label(side, "JOGADOR", 11, GOLD_LIGHT, true)
	_button(side, _t("profile_nick_edit"), func(): _show_nickname_dialog(), "ghost", 175, 36)
	var currency := _hbox(side, 8)
	_image(currency, "res://assets/icons/gem.png", 24, 24)
	_label(currency, "0", 15, GOLD, true)
	_image(side, "res://assets/icons/trophy.png", 30, 30)
	_label(side, "%d CONQUISTAS" % _get_achievement_files().size(), 11, GOLD_LIGHT, true)
	var main := VBoxContainer.new()
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 9)
	body.add_child(main)
	var tabs := _hbox(main, 7)
	for tab in ["info", "ach", "look"]:
		_button(tabs, _t("profile_tab_" + tab), func(): _set_and_render("profile_tab", tab), "primary" if profile_tab == tab else "ghost", 150, 39)
	var content := _make_panel(main, Color(0.025, 0.03, 0.09, 0.66), Color(1, 1, 1, 0.14), 12)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if profile_tab == "info":
		_label(content, _t("profile_favorite"), 13, GOLD)
		var favorites := _hbox(content, 8)
		for id in ["dogge", "gadigago", "ninja", "dogking", "tank"]:
			var favorite := _make_mini_card(favorites, 78, 76)
			_image(favorite, "res://assets/avatars/%s.png" % id, 46, 46)
			_label(favorite, str(FIGHTER_NAMES.get(id, id.to_upper())), 9, Color.WHITE, true)
		_label(content, _t("profile_stats"), 13, GOLD)
		var stats := GridContainer.new()
		stats.columns = 4
		stats.add_theme_constant_override("h_separation", 9)
		stats.add_theme_constant_override("v_separation", 8)
		content.add_child(stats)
		var stat_data := [
			["stat_achievements", "trophy"], ["stat_level", "star"], ["stat_fights_won", "fist"],
			["stat_versus_wins", "swords"], ["stat_tower", "tower"], ["stat_bosses", "skull"],
			["stat_islands", "map"], ["stat_fighters", "dog"], ["stat_cosmetics", "sparkle"],
			["stat_worlds", "tree"], ["stat_deaths", "heart"], ["stat_revives", "sun"]
		]
		for entry in stat_data:
			var card := _make_mini_card(stats, 135, 68)
			var stat_icon := "res://assets/icons/%s.png" % entry[1]
			_image(card, stat_icon, 26, 26)
			_label(card, _t(entry[0]), 9, Color(0.86, 0.88, 0.96), true)
			_title(card, "0", 15, GOLD)
	elif profile_tab == "ach":
		var achievements := _get_achievement_files()
		_label(content, "%d CONQUISTAS DISPONÍVEIS" % achievements.size(), 13, GOLD, true)
		_label(content, "As imagens originais das conquistas estão vinculadas abaixo. O progresso será conectado ao sistema de save.", 10, Color(0.78, 0.82, 0.92), true)
		var filters := _hbox(content, 6)
		for filter_id in ["all", "done", "todo"]:
			_button(filters, _t("ach_filter_" + filter_id), func(): _set_and_render("achievement_filter", filter_id), "primary" if achievement_filter == filter_id else "ghost", 105, 32)
		if achievement_filter == "done":
			_label(content, "O progresso das conquistas ainda não está conectado ao salvamento.", 12, Color(0.82, 0.85, 0.92), true)
		else:
			var scroll := ScrollContainer.new()
			scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
			scroll.custom_minimum_size = Vector2(0, 345)
			content.add_child(scroll)
			var grid := GridContainer.new()
			grid.columns = 7
			grid.add_theme_constant_override("h_separation", 8)
			grid.add_theme_constant_override("v_separation", 8)
			grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			scroll.add_child(grid)
			for file_name in achievements:
				var achievement_id := file_name.get_basename()
				var tile := _make_mini_card(grid, 105, 94)
				tile.tooltip_text = achievement_id.replace("_", " ").capitalize()
				_image(tile, "res://assets/achievements/%s" % file_name, 48, 48)
				_label(tile, achievement_id.replace("_", " ").to_upper(), 8, Color(0.88, 0.9, 1.0), true)
	else:
		_label(content, _t("profile_tab_look"), 13, GOLD)
		var looks_scroll := ScrollContainer.new()
		looks_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		content.add_child(looks_scroll)
		var looks := GridContainer.new()
		looks.columns = 7
		looks.add_theme_constant_override("h_separation", 8)
		looks.add_theme_constant_override("v_separation", 8)
		looks_scroll.add_child(looks)
		for id in FIGHTERS:
			var tile := Button.new()
			tile.custom_minimum_size = Vector2(92, 76)
			tile.icon = load("res://assets/avatars/%s.png" % id)
			tile.icon_max_width = 44
			tile.text = str(FIGHTER_NAMES.get(id, id.to_upper()))
			tile.add_theme_font_size_override("font_size", 9)
			tile.pressed.connect(func(): _select_fighter(id, true))
			looks.add_child(tile)

func _get_achievement_files() -> Array[String]:
	var files: Array[String] = []
	var directory := DirAccess.open("res://assets/achievements")
	if directory == null:
		return files
	for file_name in directory.get_files():
		if file_name.get_extension().to_lower() in ["png", "webp", "jpg"]:
			files.append(file_name)
	files.sort()
	return files

func _show_nickname_dialog() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = _t("profile_nick_edit")
	dialog.dialog_text = ""
	var edit := LineEdit.new()
	edit.placeholder_text = "Meme Fighter"
	dialog.add_child(edit)
	add_child(dialog)
	dialog.popup_centered(Vector2i(360, 150))

func _draw_controls(parent: VBoxContainer) -> void:
	var panel := _make_panel(parent, Color(0.04, 0.04, 0.09, 0.82), Color(1, 0.843, 0, 0.6), 22)
	_title(panel, _t("controls_title"), 19)
	_label(panel, _t("controls_world"), 14, Color.WHITE)
	_label(panel, _t("controls_battle"), 14, Color.WHITE)
	_label(panel, _t("controls_shield"), 14, Color.WHITE)

func _draw_controls_edit() -> void:
	_draw_background("battle", true)
	var header := _title(self, _t("controls_edit_title"), 18)
	header.position = Vector2(28, 18)
	var preview := PanelContainer.new()
	preview.anchor_left = 0.03
	preview.anchor_right = 0.68
	preview.anchor_top = 0.12
	preview.anchor_bottom = 0.86
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.03, 0.08, 0.75)
	sb.border_color = Color(1, 1, 1, 0.12)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(14)
	preview.add_theme_stylebox_override("panel", sb)
	add_child(preview)
	var view := Control.new()
	preview.add_child(view)
	var dpad := [ ["▲", Vector2(100, 255)], ["◀", Vector2(45, 310)], ["▶", Vector2(155, 310)], ["▼", Vector2(100, 365)] ]
	for data in dpad:
		_add_editor_key(view, data[0], data[1], 58)
	var positions := [Vector2(470, 330), Vector2(405, 275), Vector2(520, 270), Vector2(465, 210), Vector2(540, 190), Vector2(385, 200), Vector2(465, 390)]
	for idx in range(ACTIONS.size()):
		_add_editor_key(view, ACTIONS[idx], positions[idx], 58)
	var panel := _make_editor_panel()
	_title(panel, _t("controls_edit_title"), 17)
	_label(panel, _t("controls_edit_hint"), 11, Color(0.85, 0.88, 0.97))
	_label(panel, _t("controls_edit_selected") if _has_key("controls_edit_selected") else "Selecionado: " + selected_control, 12, GOLD)
	var control_names := _hbox(panel, 8)
	_button(control_names, "−", func(): _adjust_control_scale(-0.1), "ghost", 55, 38)
	_label(control_names, "%.1fx" % control_scale, 12, Color.WHITE, true)
	_button(control_names, "+", func(): _adjust_control_scale(0.1), "ghost", 55, 38)
	_button(panel, _t("controls_edit_remove") if not control_hidden else _t("controls_edit_restore"), func(): _toggle_control_hidden(), "ghost", 220, 36)
	_button(panel, _t("controls_edit_reset"), func(): _reset_controls_editor(), "ghost", 220, 36)
	_button(panel, _t("controls_edit_done"), func(): _go_back(), "primary", 220, 42)
	_add_back_button()

func _make_editor_panel() -> VBoxContainer:
	var p := PanelContainer.new()
	p.anchor_left = 0.72
	p.anchor_right = 0.97
	p.anchor_top = 0.16
	p.anchor_bottom = 0.84
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.border_color = Color(1, 0.843, 0, 0.5)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.set_content_margin(SIDE_LEFT, 12)
	sb.set_content_margin(SIDE_RIGHT, 12)
	sb.set_content_margin(SIDE_TOP, 12)
	sb.set_content_margin(SIDE_BOTTOM, 12)
	p.add_theme_stylebox_override("panel", sb)
	add_child(p)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 9)
	p.add_child(v)
	return v

func _add_editor_key(parent: Control, text: String, pos: Vector2, size: float) -> void:
	var b := Button.new()
	b.text = text
	var actual_size := size * control_scale
	b.custom_minimum_size = Vector2(actual_size, actual_size)
	b.position = pos + Vector2(size - actual_size, size - actual_size) * 0.5
	b.size = Vector2(actual_size, actual_size)
	b.visible = not (control_hidden and selected_control == text)
	b.add_theme_font_size_override("font_size", 13)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.09, 0.16, 0.85)
	sb.border_color = GOLD if selected_control == text else Color(1, 1, 1, 0.5)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	b.add_theme_stylebox_override("normal", sb)
	b.pressed.connect(func(): _set_and_render("selected_control", text))
	parent.add_child(b)

func _draw_inventory(parent: VBoxContainer) -> void:
	_title(parent, _t("inventory_title"), 20)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.45), 10)
	var bag := _hbox(panel, 10)
	_image(bag, "res://assets/icons/backpack.png", 50, 50)
	var bagtext := VBoxContainer.new()
	bagtext.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bag.add_child(bagtext)
	_label(bagtext, _t("bag_title"), 13, GOLD)
	_label(bagtext, "%s 4/12 · %s 2.4/10 kg" % [_t("bag_slots"), _t("bag_weight")], 11, Color(0.84, 0.87, 0.95))
	var armor := _hbox(panel, 8)
	_label(armor, _t("armor_title"), 12, GOLD)
	_label(armor, _t("armor_none"), 11, Color(0.85, 0.87, 0.95))
	_label(panel, _t("equip_title"), 12, GOLD)
	var equip := _hbox(panel, 8)
	for item in ["w_sword", "w_shield"]:
		var tile := _make_mini_card(equip, 92, 78)
		_image(tile, "res://assets/items/%s.png" % item, 46, 38)
		_label(tile, item.to_upper(), 9, Color.WHITE, true)
	_label(panel, _t("inventory_empty"), 10, Color(0.78, 0.81, 0.9), true)
	var grid := GridContainer.new()
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	panel.add_child(grid)
	for item in SAMPLE_ITEMS:
		var tile := Button.new()
		tile.custom_minimum_size = Vector2(60, 58)
		tile.icon = load("res://assets/items/%s.png" % item) if ResourceLoader.exists("res://assets/items/%s.png" % item) else null
		tile.expand_icon = true
		tile.pressed.connect(func(): _set_and_render("selected_inventory", item))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 0.843, 0, 0.16) if selected_inventory == item else Color(0.15, 0.15, 0.20, 0.9)
		sb.border_color = GOLD if selected_inventory == item else Color(1, 1, 1, 0.2)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(6)
		tile.add_theme_stylebox_override("normal", sb)
		grid.add_child(tile)
	_label(panel, selected_inventory.to_upper(), 12, GOLD, true)
	_button(panel, _t("inventory_use"), func(): _render(), "primary", 180, 38)

func _draw_missions(parent: VBoxContainer) -> void:
	_title(parent, _t("missions_title"), 20)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.42), 12)
	var head := _hbox(panel, 12)
	_label(head, "%s: 0/11" % _t("missions_progress"), 12, GOLD_LIGHT)
	_button(head, _t("progress_title"), func(): _goto("progress"), "ghost", 160, 34)
	var list := _scroll(panel, 350)
	var chapters := ["A PRAÇA", "AS ILHAS", "O MAR"]
	for chapter_idx in range(chapters.size()):
		_label(list, chapters[chapter_idx], 12, GOLD)
		for item_idx in range(4):
			var row := _hbox(list, 10)
			_label(row, "🔒", 15, GOLD, true)
			_label(row, _t("missions_locked") if item_idx > 0 else _t("quest_rival_offer"), 12, Color(0.9, 0.91, 1.0))

func _draw_progress(parent: VBoxContainer) -> void:
	_title(parent, _t("progress_title"), 20)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.4), 12)
	_label(panel, "0%", 25, GOLD, true)
	_progress(panel, _t("progress_title"), 0.0, GOLD)
	var keys := ["missions", "secret", "bosses", "tower", "skills", "map", "npcs", "chests", "islands", "buildings", "level", "points", "shop", "casino", "cosmetics", "choices", "ending", "monsters"]
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 7)
	panel.add_child(grid)
	for k in keys:
		_progress(grid, _t("progress_" + k), 0.0, Color(0.3, 0.62, 1.0))

func _draw_status(parent: VBoxContainer) -> void:
	if status_page == "hub":
		_title(parent, _t("status_title"), 22)
		var actions := VBoxContainer.new()
		actions.alignment = BoxContainer.ALIGNMENT_CENTER
		actions.add_theme_constant_override("separation", 10)
		parent.add_child(actions)
		for entry in [["status_character", "character"], ["status_skills", "skills"], ["status_power", "power"], ["status_visual", "visual"]]:
			_button(actions, _t(entry[0]), func(): _set_and_render("status_page", entry[1]))
		return
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.42), 14)
	match status_page:
		"character":
			_image(panel, "res://assets/avatars/%s.png" % selected_character, 105, 105)
			_title(panel, FIGHTER_NAMES.get(selected_character, "DOGGE"), 17)
			_label(panel, _t("status_character"), 13, Color.WHITE, true)
			_label(panel, _t("profile_favorite_hint"), 11, Color(0.84, 0.87, 0.95), true)
		"skills":
			_title(panel, _t("skills_title"), 18)
			_button(panel, _t("skills_learn"), func(): _goto("skills"), "primary", 210, 40)
		"power":
			_draw_power_rows(panel)
		"visual":
			_title(panel, _t("profile_tab_look"), 18)
			for id in ["dogge", "gadigago", "ninja", "dogking"]:
				_image(panel, "res://assets/avatars/%s.png" % id, 52, 52)

func _draw_power_rows(parent: Control) -> void:
	_title(parent, _t("power_title"), 18, BLUE)
	_label(parent, _t("power_subtitle"), 11, Color(0.78, 0.82, 0.93))
	_progress(parent, _t("stat_health"), 0.25, BLUE)
	_progress(parent, _t("stat_aura"), 0.25, BLUE)
	_progress(parent, _t("stat_speed"), 0.25, BLUE)
	_progress(parent, _t("stat_force"), 0.25, BLUE)
	_button(parent, _t("skills_learn"), func(): _render(), "ghost", 190, 36)

func _draw_skills(parent: VBoxContainer) -> void:
	_title(parent, _t("skills_title"), 20)
	var panel := _make_panel(parent, PANEL, Color(0.43, 0.59, 1.0, 0.55), 10)
	var body := _hbox(panel, 12)
	var tree := VBoxContainer.new()
	tree.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(tree)
	for branch in range(5):
		var col := _hbox(tree, 5)
		_label(col, "RAMO %d" % (branch + 1), 10, GOLD, true)
		for node in range(5):
			var index := branch * 5 + node
			_button(col, "◇", func(): _set_and_render("selected_skill", index), "ghost" if selected_skill != index else "primary", 32, 34)
	var finals := _hbox(tree, 6)
	for node in range(4):
		_button(finals, "★", func(): _set_and_render("selected_skill", 25 + node), "primary" if selected_skill == 25 + node else "ghost", 42, 34)
	var detail := _make_mini_card(body, 210, 245)
	_title(detail, "HABILIDADE %02d" % (selected_skill + 1), 13, GOLD)
	_label(detail, _t("skills_requires"), 11, Color.WHITE, true)
	_label(detail, "%d %s" % [1 + (selected_skill % 3), _t("upgrade_points_abbr")], 11, GOLD, true)
	_button(detail, _t("skills_learn"), func(): _render(), "primary", 175, 36)
	_button(detail, _t("skills_respec"), func(): _set_and_render("selected_skill", 0), "ghost", 175, 34)

func _draw_tower(parent: VBoxContainer) -> void:
	_title(parent, _t("tower_title"), 21)
	_label(parent, _t("tower_desc"), 11, Color(0.88, 0.9, 0.97), true)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.4), 14)
	var cols := _hbox(panel, 24)
	var left := VBoxContainer.new()
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_theme_constant_override("separation", 10)
	cols.add_child(left)
	_title(left, "%s: 0" % _t("tower_best"), 17, GREEN)
	_label(left, _t("tower_need_world"), 11, Color(0.86, 0.88, 0.95), true)
	_button(left, "%s 1" % _t("tower_start"), func(): _goto("battle"), "primary", 230, 42)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(270, 0)
	right.add_theme_constant_override("separation", 7)
	cols.add_child(right)
	_title(right, _t("tower_ranking"), 15)
	_label(right, _t("tower_no_runs"), 12, Color(0.85, 0.88, 0.94), true)

func _draw_tutorial(parent: VBoxContainer) -> void:
	var total := 10
	var header := _hbox(parent, 6)
	_label(header, "%s · %d/%d" % [_t("tut_title"), tutorial_step + 1, total], 13, GOLD)
	_button(header, _t("tut_skip"), func(): _goto("world"), "ghost", 165, 34)
	var panel := _make_panel(parent, PANEL, Color(1, 0.843, 0, 0.55), 18)
	var title := _title(panel, _t("tut_%d_t" % (tutorial_step + 1)), 21)
	var body := _scroll(panel, 250)
	if tutorial_step == 2:
		for key in ["jump", "flash", "shield", "strong", "super", "aura", "item"]:
			var row := _hbox(body, 10)
			_label(row, key.to_upper(), 11, GOLD, true)
			_label(row, _t("tut_btn_" + key), 12, Color.WHITE)
	else:
		var text := _t("tut_%d_b" % (tutorial_step + 1))
		for line in text.split("\n"):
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
	_add_virtual_controls()
	var pause := _button(self, "Ⅱ", func(): _toggle_pause(false), "ghost", 64, 48)
	pause.position = Vector2(get_viewport_rect().size.x - 92, 20)
	if world_pause:
		_draw_pause_overlay(false)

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
	var tex_path := "res://assets/stages/stage%d.webp" % index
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

func _add_virtual_controls() -> void:
	var size := get_viewport_rect().size
	var positions := [["▲", Vector2(60, size.y - 166)], ["◀", Vector2(10, size.y - 116)], ["▶", Vector2(110, size.y - 116)], ["▼", Vector2(60, size.y - 66)]]
	for data in positions:
		var b := _button(self, data[0], func(): pass, "ghost", 54, 48)
		b.position = data[1]
	var right_positions := [Vector2(size.x - 270, size.y - 140), Vector2(size.x - 210, size.y - 185), Vector2(size.x - 145, size.y - 145), Vector2(size.x - 205, size.y - 80)]
	for idx in range(4):
		var b := _button(self, ["FLASH", "ESCUDO", "FORTE", "PULO"][idx], func(): pass, "ghost", 78, 58)
		b.position = right_positions[idx]

func _draw_pause_overlay(from_battle: bool) -> void:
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
	_button(col, _t("pause_resume"), func(): _pause_resume(from_battle))
	_button(col, _t("pause_options"), func(): _goto("options"), "ghost")
	_button(col, _t("pause_inventory"), func(): _goto("inventory"), "ghost")
	_button(col, _t("pause_missions"), func(): _goto("missions"), "ghost")
	_button(col, _t("pause_save"), func(): _goto("slots"), "ghost")
	_button(col, _t("pause_save_exit"), func(): _goto("home"), "danger")

func _draw_battle() -> void:
	_draw_stage_background(selected_stage)
	var size := get_viewport_rect().size
	var top := PanelContainer.new()
	top.anchor_left = 0.07
	top.anchor_right = 0.93
	top.anchor_top = 0.025
	top.anchor_bottom = 0.22
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.015, 0.02, 0.06, 0.82)
	sb.border_color = Color(1, 0.843, 0, 0.42)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	top.add_theme_stylebox_override("panel", sb)
	add_child(top)
	var row := _hbox(top, 22)
	_battle_side(row, selected_character, "JOGADOR 1", 0.72)
	var center := VBoxContainer.new()
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.custom_minimum_size = Vector2(150, 0)
	row.add_child(center)
	_title(center, _t("battle_round") + " 1", 17)
	_label(center, "VS", 18, GOLD, true)
	_battle_side(row, rival_character, "CPU" if versus_mode == "cpu" else "JOGADOR 2", 0.66)
	_image(self, "res://assets/avatars/%s.png" % selected_character, 165, 165).position = Vector2(size.x * 0.24, size.y * 0.49)
	_image(self, "res://assets/avatars/%s.png" % rival_character, 165, 165).position = Vector2(size.x * 0.64, size.y * 0.49)
	var pause := _button(self, "Ⅱ", func(): _toggle_pause(true), "ghost", 60, 44)
	pause.position = Vector2(size.x - 82, 20)
	if battle_pause:
		_draw_pause_overlay(true)

func _battle_side(parent: Control, fighter: String, title: String, health: float) -> void:
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 4)
	parent.add_child(side)
	_label(side, title + " · " + FIGHTER_NAMES.get(fighter, fighter.to_upper()), 13, GOLD, true)
	_progress(side, "HP", health, Color(0.93, 0.20, 0.18))
	_progress(side, "ENERGIA", 0.45, GOLD)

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
