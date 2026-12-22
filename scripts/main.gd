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
	"shadow_dragon": "DRAGÃO SOMBRIO", "troll_face": "TROLL FACE", "cara_tranquilo": "CARA TRANQUILO",
	"sahur": "TOCÃO", "sahur_god": "SAHUR GOD", "sahur_evil": "SAHUR EVIL"
}
const STAGE_COUNT := 13
const STAGE_NAMES := ["Montanhas", "Vila", "Rio Outonal", "Vulcão", "Neve", "Trevas", "Ilha Misteriosa", "Cassino", "Floresta", "Acampamento", "Praia", "Caverna", "Mar Aberto"]
const SAMPLE_ITEMS := ["w_sword", "banana", "pot_r_m", "w_shield", "mushroom", "w_hammer", "cherries", "w_dagger"]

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
var battle_pause := false
var tutorial_step := 0
var ending_step := 0
var cutscene_step := 0
var profile_tab := "info"
var achievement_filter := "all"
var profile_look_category := "fighters"
var versus_pick_side := 1
var versus_cursor := "dogge"
var versus_armed := false
var versus_locked_p1 := "dogge"
var selected_inventory := "w_sword"
var selected_skill := 0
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
	_load_achievement_catalog()
	lang = str(Settings.get_value("game", "language"))
	_sync_options_from_settings()
	get_viewport().size_changed.connect(_render)
	_render()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	var key := key_event.keycode
	if key == KEY_ESCAPE:
		if page == "battle":
			_toggle_pause(true)
		elif page == "world":
			_toggle_pause(false)
		elif page != "home":
			_go_back()
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if page != "versus" or versus_step != "characters":
		return
	var index := FIGHTERS.find(versus_cursor)
	if key in [KEY_LEFT, KEY_A]:
		index = posmod(index - 1, FIGHTERS.size())
	elif key in [KEY_RIGHT, KEY_D]:
		index = posmod(index + 1, FIGHTERS.size())
	elif key in [KEY_UP, KEY_W]:
		index = posmod(index - 5, FIGHTERS.size())
	elif key in [KEY_DOWN, KEY_S]:
		index = posmod(index + 5, FIGHTERS.size())
	elif key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		_confirm_versus_character()
		get_viewport().set_input_as_handled()
		return
	elif key == KEY_BACKSPACE and versus_pick_side == 2:
		versus_pick_side = 1
		versus_cursor = selected_character
		versus_armed = true
		_render()
		get_viewport().set_input_as_handled()
		return
	else:
		return
	versus_cursor = FIGHTERS[index]
	versus_armed = true
	_render()
	get_viewport().set_input_as_handled()

func _sync_options_from_settings() -> void:
	options_values["music"] = Settings.get_value("audio", "music")
	options_values["ambient"] = Settings.get_value("audio", "ambient")
	options_values["sfx"] = Settings.get_value("audio", "sfx")
	for key in ["autosave", "tips", "light", "reduce_fx", "fight_tutorial", "weather", "waves", "night", "cutscenes", "haptics"]:
		var setting_key := {"light": "light_mode", "reduce_fx": "reduce_fx", "fight_tutorial": "fight_tutorial", "weather": "weather", "waves": "waves", "night": "night", "cutscenes": "cutscenes"}.get(key, key)
		options_values[key] = Settings.get_value("game", setting_key)
	options_values["autosave_interval"] = Settings.get_value("game", "autosave_interval")
	options_values["combo_preset"] = Settings.get_value("game", "combo_preset")
	options_values["show_fps"] = Settings.get_value("video", "show_fps")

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
		versus_pick_side = 1
		versus_cursor = selected_character
		versus_armed = false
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
	_persist_option(key, value)
	_render()

func _persist_option(key: String, value: Variant) -> void:
	var map := {
		"music": ["audio", "music"], "ambient": ["audio", "ambient"], "sfx": ["audio", "sfx"],
		"autosave": ["game", "autosave"], "autosave_interval": ["game", "autosave_interval"],
		"tips": ["game", "tips"], "light": ["game", "light_mode"], "reduce_fx": ["game", "reduce_fx"],
		"fight_tutorial": ["game", "fight_tutorial"], "weather": ["game", "weather"],
		"waves": ["game", "waves"], "night": ["game", "night"], "cutscenes": ["game", "cutscenes"],
		"haptics": ["game", "haptics"], "combo_preset": ["game", "combo_preset"],
		"show_fps": ["video", "show_fps"]
	}
	if not map.has(key):
		return
	var target: Array = map[key]
	Settings.set_value(str(target[0]), str(target[1]), value)
	Settings.save()

func _change_language(code: String) -> void:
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
	versus_step = "difficulty" if mode == "cpu" else "characters"
	_render()

func _toggle_item(index: int) -> void:
	chosen_items[index] = not chosen_items[index]
	_render()

func _clear_items() -> void:
	chosen_items = [false, false, false, false]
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
	_sync_options_from_settings()
	var title_key := "options_title"
	match option_page:
		"sound": title_key = "opt_cat_sound"
		"game": title_key = "opt_cat_game"
		"controls": title_key = "opt_cat_controls"
		"language": title_key = "options_language"
		"cutscenes": title_key = "opt_cat_cutscenes"
	_title(parent, _t(title_key), 22)
	if option_page == "hub":
		var hub := VBoxContainer.new()
		hub.custom_minimum_size = Vector2(300, 0)
		hub.add_theme_constant_override("separation", 8)
		hub.alignment = BoxContainer.ALIGNMENT_CENTER
		parent.add_child(hub)
		for entry in [["sound", "opt_cat_sound"], ["game", "opt_cat_game"], ["controls", "opt_cat_controls"], ["language", "options_language"], ["cutscenes", "opt_cat_cutscenes"]]:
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
			_add_slider(content, _t("opt_music"), "music")
			_add_slider(content, _t("opt_ambient"), "ambient")
			_add_slider(content, _t("opt_sfx"), "sfx")
		"game":
			_add_toggle(content, _t("options_autosave"), "autosave")
			_label(content, _t("options_autosave_note"), 10, Color(0.82, 0.85, 0.92))
			var interval := _hbox(content, 7)
			_label(interval, _t("options_autosave_every"), 11, GOLD)
			for seconds in [15, 30, 60]:
				_button(interval, "%ds" % seconds, func(): _set_option_and_render("autosave_interval", seconds), "primary" if int(options_values.get("autosave_interval", 30)) == seconds else "ghost", 66, 32)
			for entry in [["opt_tips", "tips"], ["opt_light_mode", "light"], ["opt_reduce_fx", "reduce_fx"], ["opt_fight_tutorial", "fight_tutorial"], ["opt_weather_particles", "weather"], ["opt_wave_anim", "waves"], ["opt_night_dark", "night"], ["opt_short_cutscenes", "cutscenes"]]:
				_add_toggle(content, _t(entry[0]), entry[1])
			var combo := _hbox(content, 8)
			_label(combo, _t("opt_combo_fx"), 11, GOLD_LIGHT)
			var preset := int(options_values.get("combo_preset", 1))
			_button(combo, ["OFF", "1", "2", "3"][clampi(preset, 0, 3)], func(): _set_option_and_render("combo_preset", (preset + 1) % 4), "ghost", 72, 32)
			_add_toggle(content, _t("opt_perf_meter"), "show_fps")
		"controls":
			_label(content, "JOGADOR 1 · TECLADO", 12, GOLD)
			_label(content, "Movimento: A / D   ·   Pulo: W ou ESPAÇO", 11, Color.WHITE)
			_label(content, "Ataque leve: J   ·   Forte: K   ·   Especial: L", 11, Color.WHITE)
			_label(content, "Bloqueio: U   ·   Carga: I   ·   Dash: SHIFT   ·   Item: O", 11, Color.WHITE)
			_label(content, "JOGADOR 2 · TECLADO", 12, GOLD)
			_label(content, "Movimento: SETAS   ·   Pulo: ↑", 11, Color.WHITE)
			_label(content, "Ataque leve / forte / especial: NUM 1 / 2 / 3", 11, Color.WHITE)
			_label(content, "Bloqueio / carga / dash / item: NUM 4 / 5 / 6 / 7", 11, Color.WHITE)
			_label(content, "Interagir: E   ·   Pausar: ESC   ·   Desempenho: F3", 11, GOLD_LIGHT)
		"language":
			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 10)
			grid.add_theme_constant_override("v_separation", 8)
			content.add_child(grid)
			for code in LANGUAGES:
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

func _draw_fighter_select(parent: VBoxContainer) -> void:
	var title_text := _t("vs_pick_p1") if versus_pick_side == 1 else (_t("vs_pick_cpu") if versus_mode == "cpu" else _t("vs_pick_p2"))
	_title(parent, title_text, 20, BLUE if versus_pick_side == 1 else Color(1.0, 0.36, 0.30))
	var row := _hbox(parent, 12)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var preview := _make_panel(row, Color(0.025, 0.03, 0.09, 0.84), BLUE if versus_pick_side == 1 else Color(1.0, 0.36, 0.30), 10)
	preview.custom_minimum_size = Vector2(210, 0)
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
	grid.columns = 5
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)
	for id in FIGHTERS:
		var tile := Button.new()
		tile.custom_minimum_size = Vector2(96, 86)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.icon = load("res://assets/avatars/%s.png" % id) if ResourceLoader.exists("res://assets/avatars/%s.png" % id) else null
		tile.icon_max_width = 54
		tile.text = str(FIGHTER_NAMES.get(id, id.to_upper()))
		tile.clip_text = true
		tile.add_theme_font_size_override("font_size", 9)
		var active := id == versus_cursor
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 0.843, 0, 0.2) if active else Color(0.04, 0.045, 0.12, 0.82)
		sb.border_color = GOLD if active else Color(1, 1, 1, 0.18)
		sb.set_border_width_all(2 if not active else 3)
		sb.set_corner_radius_all(8)
		tile.add_theme_stylebox_override("normal", sb)
		tile.add_theme_stylebox_override("hover", sb)
		tile.add_theme_stylebox_override("pressed", sb)
		tile.pressed.connect(func(): _preview_versus_character(id))
		grid.add_child(tile)
	var slot := _make_panel(row, Color(0.025, 0.03, 0.09, 0.72), BLUE, 10)
	slot.custom_minimum_size = Vector2(160, 0)
	slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_label(slot, _t("vs_slot_p1"), 12, BLUE, true)
	var p1_preview_id := selected_character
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
		_button(actions, "← VOLTAR AO P1", func(): versus_pick_side = 1; versus_cursor = selected_character; versus_armed = true; _render(), "ghost", 190, 38)
	_button(actions, "CONFIRMAR LUTADOR", func(): _confirm_versus_character(), "primary", 250, 42)
	_label(parent, _t("vs_keyboard_hint"), 10, GOLD_LIGHT, true)

func _preview_versus_character(id: String) -> void:
	if versus_armed and versus_cursor == id:
		_confirm_versus_character()
		return
	versus_cursor = id
	versus_armed = true
	_render()

func _confirm_versus_character() -> void:
	if not versus_armed:
		versus_armed = true
		_render()
		return
	if versus_pick_side == 1:
		selected_character = versus_cursor
		versus_locked_p1 = versus_cursor
		versus_pick_side = 2
		versus_cursor = rival_character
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
	for key in ["rank_col_wins", "rank_col_losses", "rank_col_perfect", "rank_col_rate"]:
		_label(headers, _t(key), 11, GOLD, true)
	_button(panel, _t("rank_reset"), func(): _render(), "ghost", 220, 38)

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
	for tab in ["info", "ach", "look"]:
		_button(tabs, _t("profile_tab_" + tab), func(): _set_and_render("profile_tab", tab), "primary" if profile_tab == tab else "ghost", 135, 38)
	var content := _make_panel(main, Color(0.078, 0.055, 0.024, 0.80), Color(0.73, 0.51, 0.04, 0.58), 12)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	match profile_tab:
		"info": _draw_profile_info(content)
		"ach": _draw_profile_achievements(content)
		"look": _draw_profile_look(content)

func _draw_profile_badge(parent: Control, size: float) -> void:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(size, size)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = Color(str(ProfileData.get_value("background")))
	style.border_color = Color(str(ProfileData.get_value("frame")))
	style.set_border_width_all(5)
	style.set_corner_radius_all(12)
	frame.add_theme_stylebox_override("panel", style)
	parent.add_child(frame)
	var avatar := TextureRect.new()
	var id := str(ProfileData.get_value("avatar"))
	var avatar_path := "res://assets/avatars/%s.png" % id
	if ResourceLoader.exists(avatar_path): avatar.texture = load(avatar_path)
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avatar.custom_minimum_size = Vector2(size - 12, size - 12)
	frame.add_child(avatar)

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
	none_button.pressed.connect(func():
		ProfileData.set_value("favorite", "")
		_render())
	favorites.add_child(none_button)
	for id in FIGHTERS:
		var tile := Button.new()
		tile.custom_minimum_size = Vector2(72, 66)
		tile.icon = load("res://assets/avatars/%s.png" % id) if ResourceLoader.exists("res://assets/avatars/%s.png" % id) else null
		tile.icon_max_width = 36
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
	for entry in stat_data:
		var card := _make_mini_card(stats, 112, 64)
		_image(card, "res://assets/icons/%s.png" % entry[1], 23, 23)
		_label(card, _t(entry[0]), 8, Color(0.86, 0.88, 0.96), true)
		var stat_value := ProfileData.unlocked_count() if str(entry[2]) == "achievements" else ProfileData.get_stat(str(entry[2]))
		_title(card, str(stat_value), 14, GOLD)
	var since := str(ProfileData.get_value("created_at"))
	_label(body, "%s %s" % [_t("profile_since"), since], 9, Color(0.72, 0.69, 0.60))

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
	for filter_id in ["all", "done", "todo"]:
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

	for id_value in ids:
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
		card.custom_minimum_size = Vector2(330, 104)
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
	for definition in parsed.get("achievements", []):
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
	var head := _hbox(parent, 10)
	_draw_profile_badge(head, 68)
	var intro := VBoxContainer.new()
	intro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(intro)
	_title(intro, str(ProfileData.get_value("nick")), 15, Color.WHITE)
	_label(intro, _t("profile_look_hint"), 10, Color(0.80, 0.76, 0.63))
	var tabs := _hbox(parent, 6)
	for cat in ["fighters", "npcs", "backgrounds", "frames"]:
		_button(tabs, _t("profile_look_" + cat), func(): _set_and_render("profile_look_category", cat), "primary" if profile_look_category == cat else "ghost", 120, 31)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)
	if profile_look_category in ["fighters", "npcs"]:
		var directory := DirAccess.open("res://assets/avatars")
		if directory:
			var files := directory.get_files()
			files.sort()
			for filename in files:
				if filename.get_extension().to_lower() != "png": continue
				var id := filename.get_basename()
				var is_fighter := FIGHTERS.has(id)
				if profile_look_category == "fighters" and not is_fighter: continue
				if profile_look_category == "npcs" and is_fighter: continue
				var button := Button.new()
				button.custom_minimum_size = Vector2(78, 78)
				button.icon = load("res://assets/avatars/%s" % filename)
				button.icon_max_width = 45
				button.text = id.replace("npc_", "").replace("_", " ").to_upper()
				button.add_theme_font_size_override("font_size", 8)
				button.pressed.connect(func(): ProfileData.set_value("avatar", id); _render())
				grid.add_child(button)
	elif profile_look_category == "backgrounds":
		for color in ["#C79A3C", "#B33A3A", "#D9772B", "#3E9B4F", "#2A9D9D", "#3A6FC4", "#7B4FC4", "#D56AA5", "#6B6F78", "#22242B", "#0B1030", "#08122B"]:
			var button := Button.new()
			button.custom_minimum_size = Vector2(72, 58)
			button.text = "✓" if str(ProfileData.get_value("background")) == color else ""
			var style := StyleBoxFlat.new(); style.bg_color = Color(color); style.set_border_width_all(2); style.border_color = GOLD; style.set_corner_radius_all(8)
			button.add_theme_stylebox_override("normal", style); button.add_theme_stylebox_override("hover", style)
			button.pressed.connect(func(): ProfileData.set_value("background", color); _render())
			grid.add_child(button)
	else:
		for color in ["#3A2A12", "#D8DCE3", "#FFC21A", "#4DA6FF", "#37E2FF", "#FF6A1A", "#FF4D4D", "#B05CFF"]:
			var button := Button.new()
			button.custom_minimum_size = Vector2(72, 58)
			button.text = "✓" if str(ProfileData.get_value("frame")) == color else ""
			var style := StyleBoxFlat.new(); style.bg_color = Color(0.04, 0.04, 0.10); style.border_color = Color(color); style.set_border_width_all(5); style.set_corner_radius_all(8)
			button.add_theme_stylebox_override("normal", style); button.add_theme_stylebox_override("hover", style)
			button.pressed.connect(func(): ProfileData.set_value("frame", color); _render())
			grid.add_child(button)


func _show_nickname_dialog() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = _t("profile_nick_edit")
	dialog.ok_button_text = "SALVAR"
	var edit := LineEdit.new()
	edit.text = str(ProfileData.get_value("nick"))
	edit.placeholder_text = "Meme Fighter"
	edit.max_length = 18
	edit.custom_minimum_size = Vector2(320, 38)
	dialog.add_child(edit)
	dialog.confirmed.connect(func():
		var nickname := edit.text.strip_edges()
		if not nickname.is_empty():
			ProfileData.set_value("nick", nickname)
		_render())
	add_child(dialog)
	dialog.popup_centered(Vector2i(380, 150))

func _draw_controls(parent: VBoxContainer) -> void:
	var panel := _make_panel(parent, Color(0.04, 0.04, 0.09, 0.82), Color(1, 0.843, 0, 0.6), 22)
	_title(panel, _t("controls_title"), 19)
	_label(panel, _t("controls_world"), 14, Color.WHITE)
	_label(panel, _t("controls_battle"), 14, Color.WHITE)
	_label(panel, _t("controls_shield"), 14, Color.WHITE)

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
	_image(self, _fighter_asset_path(selected_character, "idle"), 220, 250).position = Vector2(size.x * 0.21, size.y * 0.43)
	_image(self, _fighter_asset_path(rival_character, "idle"), 220, 250).position = Vector2(size.x * 0.62, size.y * 0.43)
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
