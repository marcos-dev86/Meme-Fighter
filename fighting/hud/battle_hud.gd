class_name BattleHud
extends Control
## Barras, retratos, itens, relógio, placar de rounds e a vinheta de pouca vida.

const MARGIN := 30.0
const TOP := 20.0
const PORTRAIT := 60.0
const BAR_WIDTH := 300.0
const LOW_HEALTH := 0.2
const HEALTH_GOOD := Color("#4cd964")
const HEALTH_MID := Color("#ffd23c")
const HEALTH_LOW := Color("#ff4141")
const ENERGY := Color("#3aa5ff")
const ENERGY_FULL := Color("#ff9a28")
const STATUS_COLORS: Dictionary[StringName, Color] = {
	&"burn": Color("#ff8a2a"), &"freeze": Color("#7ec8ff"), &"poison": Color("#8cff5a"), &"stun": Color("#ffe640"),
}

var sim: BattleSim
var sprites: Array[FighterSprites] = []
var names: Array[String] = ["", ""]
var item_keys: Array[String] = ["E", "E"]
var round_label := "ROUND"
var reduce := false
var light := false
## Treino: os últimos golpes do jogador (mais novo primeiro).
var training_log: Array[String] = []
var _clock := 0.0
## Barra "fantasma" que desce devagar atrás da vida, para ler o tamanho do golpe.
var _ghost: Array[float] = [1.0, 1.0]
var _vignette: GradientTexture2D
## Os ícones precisam de uma referência viva: sem ela a textura é liberada e sai um quadrado branco.
var _icons: Dictionary[StringName, Texture2D] = {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gradient.colors = PackedColorArray([Color(0.9, 0.0, 0.0, 0.0), Color(0.9, 0.0, 0.0, 0.0), Color(0.9, 0.0, 0.0, 1.0)])
	_vignette = GradientTexture2D.new()
	_vignette.gradient = gradient
	_vignette.fill = GradientTexture2D.FILL_RADIAL
	_vignette.fill_from = Vector2(0.5, 0.5)
	_vignette.fill_to = Vector2(1.0, 1.0)
	_vignette.width = 320
	_vignette.height = 180


func step(delta: float) -> void:
	_clock += delta
	for side in 2:
		var ratio := _health_ratio(side)
		_ghost[side] = ratio if ratio >= _ghost[side] else move_toward(_ghost[side], ratio, delta * 0.55)
	queue_redraw()


func _draw() -> void:
	if sim == null or sim.fighters.is_empty():
		return
	_draw_vignette()
	for side in 2:
		_draw_side(side)
	_draw_center()
	for index in training_log.size():
		HudText.draw(self, training_log[index], Vector2(MARGIN, 690.0 - index * 20.0), 15, Color(1, 1, 1, 1.0 - index * 0.16), -1)


func _health_ratio(side: int) -> float:
	var fighter := sim.fighters[side]
	return clampf(fighter.health / maxf(1.0, fighter.max_health), 0.0, 1.0)


func _draw_vignette() -> void:
	var fighter := sim.fighters[0]
	var ratio := _health_ratio(0)
	if fighter.is_ko or ratio > LOW_HEALTH or sim.phase != BattleSim.FIGHT:
		return
	var severity := 1.0 - ratio / LOW_HEALTH
	var alpha := 0.12 + 0.08 * severity
	if not reduce:
		alpha = (0.16 + 0.3 * severity) * (0.55 + 0.45 * (0.5 + 0.5 * sin(_clock * 6.0)))
	if light:
		alpha *= 0.7
	draw_texture_rect(_vignette, Rect2(Vector2.ZERO, CombatConfig.ARENA_SIZE), false, Color(1, 1, 1, alpha))


## Lado 1 é o espelho do lado 0.
func _draw_side(side: int) -> void:
	var fighter := sim.fighters[side]
	var mirrored := side == 1
	var frame := Rect2(MARGIN, TOP, PORTRAIT, PORTRAIT)
	_box(frame, Color(0.02, 0.03, 0.08, 0.82), mirrored)
	var face := _face(side)
	if face != null:
		var size := Vector2(face.get_size())
		var fit := minf((PORTRAIT - 6.0) / size.x, (PORTRAIT - 6.0) / size.y)
		var area := Rect2(frame.get_center() - size * fit * 0.5, size * fit)
		draw_texture_rect(face, _mirror(area, mirrored), false)
	_frame_line(frame, HudText.GOLD, mirrored)

	var x := MARGIN + PORTRAIT + 10.0
	var title_x := 1280.0 - x if mirrored else x
	HudText.draw(self, names[side], Vector2(title_x, TOP + 9.0), 18, HudText.GOLD, 1 if mirrored else -1)

	var ratio := _health_ratio(side)
	var health := Rect2(x, TOP + 22.0, BAR_WIDTH, 16.0)
	_box(health, Color(0.02, 0.02, 0.05, 0.85), mirrored)
	_box(Rect2(health.position, Vector2(health.size.x * _ghost[side], health.size.y)), Color(1.0, 0.95, 0.85, 0.7), mirrored)
	var color := HEALTH_GOOD if ratio > 0.5 else (HEALTH_MID if ratio > 0.25 else HEALTH_LOW)
	_box(Rect2(health.position, Vector2(health.size.x * ratio, health.size.y)), color, mirrored)
	if sim.setup.boss_fight and mirrored and fighter.def.has_phases:
		_box(Rect2(x + BAR_WIDTH * CombatConfig.PHASE2_HEALTH_RATIO - 1.0, health.position.y - 3.0, 3.0, 22.0), Color.WHITE, mirrored)
	_frame_line(health, Color(1, 0.85, 0.3, 0.6), mirrored)

	var energy := Rect2(x, TOP + 43.0, BAR_WIDTH - 20.0, 9.0)
	var charge := clampf(fighter.energy / CombatConfig.MAX_ENERGY, 0.0, 1.0)
	_box(energy, Color(0.02, 0.02, 0.05, 0.85), mirrored)
	var fill := ENERGY
	if fighter.is_energy_full():
		fill = ENERGY_FULL
		var pulse := 0.0 if reduce else 0.5 + 0.5 * sin(_clock * 8.0)
		_box(energy.grow(2.0 + pulse * 2.0), Color(1.0, 0.6, 0.2, 0.25 + 0.3 * pulse), mirrored)
	_box(Rect2(energy.position, Vector2(energy.size.x * charge, energy.size.y)), fill, mirrored)

	var cursor := x
	for kind in fighter.status.active_kinds():
		var badge := Rect2(cursor, TOP + 58.0, 40.0, 16.0)
		_box(badge, STATUS_COLORS[kind], mirrored)
		var label_x := _mirror(badge, mirrored).get_center().x
		HudText.draw(self, String(kind).left(4).to_upper(), Vector2(label_x, badge.get_center().y), 10, Color.WHITE)
		cursor += 44.0
	_draw_items(side)

	for index in sim.setup.rounds_to_win:
		var center := Vector2(x + BAR_WIDTH - 8.0 - index * 20.0, TOP + 64.0)
		if mirrored:
			center.x = 1280.0 - center.x
		draw_circle(center, 7.0, Color(0, 0, 0, 0.7))
		draw_circle(center, 5.0, HudText.GOLD if index < fighter.rounds_won else Color(0.3, 0.3, 0.35))


func _draw_items(side: int) -> void:
	var slots := sim.items[side].slots
	if slots[0] == &"" and slots[1] == &"":
		return
	var mirrored := side == 1
	for index in slots.size():
		var area := Rect2(MARGIN + index * 42.0, TOP + PORTRAIT + 22.0, 36.0, 36.0)
		_box(area, Color(0.02, 0.03, 0.08, 0.75), mirrored)
		_frame_line(area, Color(1, 0.85, 0.3, 0.5), mirrored)
		if slots[index] == &"":
			continue
		var icon := _icon(slots[index])
		if icon != null:
			var size := Vector2(icon.get_size())
			var fit := 30.0 / maxf(size.x, size.y)
			draw_texture_rect(icon, Rect2(_mirror(area, mirrored).get_center() - size * fit * 0.5, size * fit), false)
	if sim.brains[side] == null:
		var hint := Vector2(MARGIN + 92.0, TOP + PORTRAIT + 40.0)
		if mirrored:
			hint.x = 1280.0 - hint.x
		HudText.draw(self, item_keys[side], hint, 14, Color.WHITE)


func _icon(id: StringName) -> Texture2D:
	if not _icons.has(id):
		var path := ItemTable.icon_path(id)
		_icons[id] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _icons[id]


func _draw_center() -> void:
	HudText.draw(self, "%s %d" % [round_label, maxi(1, sim.round_number)], Vector2(640, TOP + 6.0), 15, Color.WHITE)
	var seconds := ceili(sim.time_left)
	var color := HEALTH_LOW if seconds <= 10 else HudText.GOLD
	HudText.draw(self, str(seconds), Vector2(640, TOP + 36.0), 34, color)
	if not sim.setup.title.is_empty():
		HudText.draw(self, sim.setup.title, Vector2(640, TOP + 66.0), 14, Color(1.0, 0.9, 0.6))


## O Orc muda de cara conforme apanha.
func _face(side: int) -> Texture2D:
	var set_of := sprites[side]
	if set_of.faces.is_empty():
		return set_of.portrait
	var lost := 1.0 - _health_ratio(side)
	return set_of.faces[clampi(int(lost * set_of.faces.size()), 0, set_of.faces.size() - 1)]


func _mirror(area: Rect2, mirrored: bool) -> Rect2:
	if not mirrored:
		return area
	return Rect2(Vector2(1280.0 - area.position.x - area.size.x, area.position.y), area.size)


func _box(area: Rect2, color: Color, mirrored: bool) -> void:
	draw_rect(_mirror(area, mirrored), color)


func _frame_line(area: Rect2, color: Color, mirrored: bool) -> void:
	draw_rect(_mirror(area, mirrored), color, false, 2.0)
