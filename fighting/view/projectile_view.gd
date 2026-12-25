class_name ProjectileView
extends Node2D
## Desenha os SUPERs voando, com a arte de efeito de quem lançou.

const FRAME_TIME := 0.07
const FALLBACK := Color(1.0, 0.62, 0.15)

var sim: BattleSim
var views: Array[FighterView] = []


func _draw() -> void:
	if sim == null:
		return
	for shot in sim.projectiles.shots:
		var view := views[shot.owner_index]
		var frames := textures_for(view.sprites)
		var width := view.model.def.draw_width * view.model.def.ult_effect_ratio
		if frames.is_empty():
			draw_circle(shot.position, shot.size.y * 0.9, Color(FALLBACK, 0.55))
			draw_circle(shot.position, shot.size.y * 0.5, Color(1.0, 0.95, 0.7))
			continue
		var tex := frames[int(shot.age / FRAME_TIME) % frames.size()]
		var size := Vector2(width, width * tex.get_height() / tex.get_width())
		draw_set_transform(shot.position, 0.0, Vector2(shot.direction, 1.0))
		draw_texture_rect(tex, Rect2(-size * 0.5, size), false)
		draw_set_transform(Vector2.ZERO)


## Efeito do SUPER; na falta dele o disparo (blast) ou o orbe.
static func textures_for(sprites: FighterSprites) -> Array[Texture2D]:
	if not sprites.ult_frames.is_empty():
		return sprites.ult_frames
	if sprites.blast_effect != null:
		return [sprites.blast_effect]
	return sprites.orb_frames
