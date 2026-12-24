class_name FighterBody
extends RefCounted
## Corpo de um lutador na arena: posição, gravidade, limites e hurtbox.
## "x" é a borda esquerda da largura de desenho e "y" é o topo, como em Fighter.ts.

var def: FighterDef
var position := Vector2.ZERO
var ground_y := 0.0
var velocity_y := 0.0
var grounded := true
var facing := 1
var idle_aspect := 1.0
## Brilho branco e recuo ao apanhar. Só aparência: não mexem em posição nem hitbox.
var hit_flash := 0.0
var hit_flash_power := 1.0
var react_time := 0.0
var react_power := 0.0
var react_direction := 1


func height() -> float:
	return def.draw_width / idle_aspect


func center_x() -> float:
	return position.x + def.draw_width * 0.5


func center() -> Vector2:
	return Vector2(center_x(), position.y + height() * 0.5)


## Ponto entre os pés (onde o sprite é ancorado).
func feet() -> Vector2:
	return Vector2(center_x(), position.y + height())


func hurtbox() -> Rect2:
	return Rect2(
		position.x + def.draw_width * CombatConfig.HURTBOX_OFFSET_RATIO, position.y,
		def.draw_width * CombatConfig.HURTBOX_WIDTH_RATIO, height())


func clamp_to_arena() -> void:
	position.x = clampf(position.x, CombatConfig.BOUND_LEFT, CombatConfig.BOUND_RIGHT - def.draw_width)


func place(spawn_x: float, feet_y: float, look: int) -> void:
	ground_y = feet_y - height()
	position = Vector2(spawn_x, ground_y)
	facing = look
	grounded = true
	velocity_y = 0.0


func react(power: float, direction: int) -> void:
	react_power = power
	react_direction = direction
	react_time = CombatConfig.HIT_REACT_TIME


## Só os tempos visuais (usado no hit-stop e no fim do round).
func tick_visuals(delta: float) -> void:
	hit_flash = maxf(0.0, hit_flash - delta)
	react_time = maxf(0.0, react_time - delta)


## Fora da luta (fim de round) o corpo ainda cai até o chão.
func settle(delta: float) -> void:
	_apply_gravity(delta * 60.0)


func _apply_gravity(frame_scale: float) -> void:
	if grounded and velocity_y == 0.0:
		return
	velocity_y += CombatConfig.GRAVITY * frame_scale
	position.y += velocity_y * frame_scale
	if position.y >= ground_y:
		position.y = ground_y
		velocity_y = 0.0
		grounded = true
