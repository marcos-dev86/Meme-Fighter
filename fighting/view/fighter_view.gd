class_name FighterView
extends Node2D
## Desenha um lutador a partir do estado da simulação. A origem do nó é o ponto entre os pés.
## O quadro é escolhido pelo tempo da luta, então hit-stop congela e o golpe fica alinhado à hitbox.

const SHADER: Shader = preload("res://fighting/view/shaders/fighter.gdshader")
const STATUS_TINTS: Dictionary[StringName, Color] = {
	&"burn": Color(1.0, 0.55, 0.15), &"freeze": Color(0.45, 0.75, 1.0),
	&"poison": Color(0.55, 1.0, 0.35), &"stun": Color(1.0, 0.95, 0.35),
}

var model: FighterModel
var sprites: FighterSprites
var reduce := false
var light := false
## &"" durante a luta; &"intro" ou &"victory" fora dela.
var mood: StringName = &""

var _pose := Node2D.new()
var _sprite := AnimatedSprite2D.new()
var _overlay := Node2D.new()
var _material := ShaderMaterial.new()
var _clock := 0.0
var _motion := FighterMotion.new()
var _mood_clock := 0.0


func setup(fighter: FighterModel) -> void:
	model = fighter
	sprites = FighterSprites.load_for(fighter.def.id)
	_material.shader = SHADER
	_sprite.sprite_frames = sprites.frames
	_sprite.material = _material
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_pose)
	_pose.add_child(_sprite)
	add_child(_overlay)
	_overlay.draw.connect(_draw_overlay)
	sync(0.0, 0.0)


func set_mood(next: StringName) -> void:
	if mood != next:
		mood = next
		_mood_clock = 0.0


## Altura de referência em pixels da arena.
func reference_height() -> float:
	return model.height()


## delta é o da luta (0 no hit-stop); real_delta move os pulsos puramente visuais.
func sync(delta: float, real_delta: float) -> void:
	_clock += real_delta
	_mood_clock += delta
	position = model.feet()
	_motion.track(model, delta)
	var animation := _animation()
	var frame := _motion.frame(animation, model, sprites, _mood_clock)
	if _sprite.animation != animation:
		_sprite.animation = animation
	_sprite.frame = frame
	var scale_factor := reference_height() / sprites.frame_height
	_sprite.scale = Vector2(scale_factor, scale_factor)
	_sprite.flip_h = model.facing < 0
	_sprite.position = Vector2(0, -reference_height() * 0.5)
	var anchor := sprites.anchor(animation, frame)
	_sprite.offset = Vector2(anchor if _sprite.flip_h else -anchor, sprites.lift(animation, frame))
	_apply_pose(animation)
	_apply_colors()
	queue_redraw()
	_overlay.queue_redraw()


func _animation() -> StringName:
	if model.is_ko:
		return &"ko"
	if mood == &"victory":
		return &"victory"
	if mood == &"intro":
		return &"intro"
	if model.attack != null:
		if model.attack.def.id != &"ultimate":
			return model.attack.def.id
		if model.attack.phase == AttackState.STARTUP:
			return &"cast"
		return &"release" if model.attack.phase == AttackState.ACTIVE else &"recover"
	if model.dash_time > 0.0:
		return &"dash"
	if _motion.is_jumping(model) and model.state in [&"idle", &"walk"] and sprites.frame_count(FighterMotion.JUMP) > 0:
		return FighterMotion.JUMP
	match model.state:
		&"walk":
			return &"walk" if model.grounded else &"idle"
		&"shield":
			return &"guard"
		&"charge":
			return &"charge"
		&"hurt":
			return &"hurt"
	return &"idle"


## Recuo ao apanhar e a pose de concentração do SUPER (só aparência).
func _apply_pose(animation: StringName) -> void:
	var scale_to := Vector2.ONE
	var shift := Vector2.ZERO
	if not reduce and animation == &"cast" and model.attack != null:
		var k := JuiceEase.out_cubic(model.attack.time / maxf(0.01, model.attack.def.startup)) * (0.6 if light else 1.0)
		match model.def.charge_style:
			&"crouch":
				scale_to = Vector2(1.0 + 0.07 * k, 1.0 - 0.10 * k)
			&"rise":
				scale_to = Vector2(1.0 + 0.03 * k, 1.0 + 0.05 * k)
				shift.y = -16.0 * k
			&"expand":
				scale_to = Vector2(1.0 + 0.10 * k, 1.0 + 0.10 * k)
			&"shake":
				scale_to = Vector2(1.0 + 0.03 * k, 1.0 - 0.03 * k)
				shift.x = sin(_clock * 110.0) * 3.5 * k
	# Quem ainda não tem os quadros do gancho: o corpo agacha e sobe.
	if not reduce and animation == &"strong" and model.attack != null and not sprites.extended.has(animation):
		if model.attack.phase == AttackState.STARTUP:
			scale_to = Vector2(1.06, 0.9)
		elif model.attack.phase == AttackState.ACTIVE:
			scale_to = Vector2(0.95, 1.09)
			shift.y = -10.0
	if not reduce and model.react_time > 0.0:
		var r := model.react_time / CombatConfig.HIT_REACT_TIME
		shift.x += model.react_direction * model.react_power * 14.0 * r
		scale_to.x *= 1.0 + 0.04 * model.react_power * r
		scale_to.y *= 1.0 - 0.055 * model.react_power * r
	_pose.scale = scale_to
	_pose.position = shift


func _apply_colors() -> void:
	var flash := 0.0
	if model.hit_flash > 0.0:
		var fraction := model.hit_flash / CombatConfig.HIT_FLASH_TIME
		flash = model.hit_flash_power * (1.0 if fraction > 0.5 else fraction * 2.0)
		flash *= 0.4 if reduce else 0.65
	var tint := 0.0
	var tint_color := Color(1, 0.25, 0.2)
	var active := model.status.active_kinds()
	if not active.is_empty():
		tint = 0.45
		tint_color = STATUS_TINTS[active[int(_clock / 0.35) % active.size()]]
	if model.state == &"hurt" and flash <= 0.0 and not model.is_ko:
		tint = 0.55 if int(_clock / 0.06) % 2 == 0 or reduce else 0.25
		tint_color = Color(1, 0.25, 0.2)
	if model.invulnerable > 0.0 and not reduce:
		flash = maxf(flash, 0.25 + 0.2 * sin(_clock * 24.0))
	_material.set_shader_parameter(&"flash", flash)
	_material.set_shader_parameter(&"flash_color", Color.WHITE)
	_material.set_shader_parameter(&"tint", tint)
	_material.set_shader_parameter(&"tint_color", tint_color)


## Sombra no chão, atrás do sprite.
func _draw() -> void:
	if model == null:
		return
	var air := maxf(0.0, model.ground_y - model.position.y)
	var t := clampf(air / 260.0, 0.0, 1.0)
	var width := model.def.draw_width * 0.8 * lerpf(0.95, 0.5, t)
	var height := maxf(8.0, model.def.draw_width * 0.8 * 0.16) * lerpf(1.0, 0.6, t)
	draw_set_transform(Vector2(0, air - 2.0), 0.0, Vector2(1.0, height / maxf(1.0, width)))
	draw_circle(Vector2.ZERO, width * 0.5, Color(0, 0, 0, lerpf(0.4, 0.14, t)))
	draw_set_transform(Vector2.ZERO)


## Escudo, efeitos do SUPER e estrelas de atordoamento, na frente do sprite.
func _draw_overlay() -> void:
	var h := reference_height()
	var w := model.def.draw_width
	var side := float(model.facing)
	if model.shielding:
		var color := Color(0.35, 0.8, 1.0) if model.would_block() else Color(1.0, 0.45, 0.35)
		var pulse := 0.0 if reduce else sin(_clock * 8.0) * 0.06
		_overlay.draw_set_transform(Vector2(0, -h * 0.5), 0.0, Vector2(w * 0.5, h * 0.55))
		_overlay.draw_circle(Vector2.ZERO, 1.0, Color(color, 0.16 + pulse))
		_overlay.draw_arc(Vector2.ZERO, 1.0, 0.0, TAU, 48, Color(color, 0.8), 0.025)
		_overlay.draw_set_transform(Vector2.ZERO)
	if model.attack != null and model.attack.def.id == &"strong" and model.attack.phase == AttackState.ACTIVE:
		_draw_uppercut_trail(w, h, side)
	if model.attack != null and model.attack.def.id == &"ultimate" and not model.is_ko:
		_draw_super_effects(w, h, side)
	if model.status.has(&"stun"):
		for i in 3:
			var angle := _clock * 4.0 + TAU * i / 3.0
			var at := Vector2(cos(angle) * w * 0.22, -h - 6.0 + sin(angle) * 9.0)
			_star(at, 9.0, Color(1.0, 0.9, 0.25))


## Rastro em arco, de baixo para cima, na frente de quem dá o gancho.
func _draw_uppercut_trail(w: float, h: float, side: float) -> void:
	var center := Vector2(side * w * 0.12, -h * 0.62)
	var from := 0.9 if side > 0.0 else PI - 0.9
	var to := -1.3 if side > 0.0 else PI + 1.3
	_overlay.draw_arc(center, h * 0.42, from, to, 24, Color(1.0, 0.75, 0.25, 0.35), 16.0, true)
	_overlay.draw_arc(center, h * 0.44, from, to, 24, Color(1.0, 0.97, 0.8, 0.85), 4.0, true)


## O orbe cresce na mão enquanto concentra; o disparo em si é o projétil (ProjectileView).
func _draw_super_effects(w: float, h: float, side: float) -> void:
	if model.attack.phase != AttackState.STARTUP or sprites.orb_frames.is_empty():
		return
	var grow := clampf(model.attack.time / maxf(0.01, model.attack.def.startup), 0.0, 1.0)
	var size := w * (0.15 + 0.35 * grow)
	_texture(_cycle(sprites.orb_frames), Vector2(side * w * 0.34, -h * 0.5), size, side < 0.0, 0.9)


func _cycle(textures: Array[Texture2D]) -> Texture2D:
	return textures[int(_clock / FighterMotion.CHARGE_FRAME_TIME) % textures.size()]


func _texture(tex: Texture2D, at: Vector2, width: float, flip: bool, alpha: float) -> void:
	var size := Vector2(width, width * tex.get_height() / tex.get_width())
	_overlay.draw_set_transform(at, 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	_overlay.draw_texture_rect(tex, Rect2(-size * 0.5, size), false, Color(1, 1, 1, alpha))
	_overlay.draw_set_transform(Vector2.ZERO)


func _star(at: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		var angle := -PI / 2.0 + TAU * i / 10.0
		points.append(at + Vector2(cos(angle), sin(angle)) * (radius if i % 2 == 0 else radius * 0.45))
	_overlay.draw_colored_polygon(points, color)
