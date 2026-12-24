class_name ArenaView
extends Node2D
## Cenário da luta cobrindo os 1280x720, com folga para a câmera não mostrar as bordas.

const BLEED := 80.0
## Sobra em volta do chão para o tremor da câmera não mostrar as bordas.
const OVERSCAN := 1.035
const PIVOT := Vector2(640, 600)

var _stage: Texture2D


func setup(stage: int) -> void:
	for path: String in ["res://assets/legacy-art/stages/stage%d.webp" % stage, "res://assets/stages/stage%d.webp" % stage, "res://assets/scenes/scene_tree.webp"]:
		if ResourceLoader.exists(path):
			_stage = load(path) as Texture2D
			break
	queue_redraw()


func _draw() -> void:
	var area := Rect2(Vector2.ZERO, CombatConfig.ARENA_SIZE).grow(BLEED)
	draw_rect(area, Color(0.03, 0.05, 0.1))
	if _stage == null:
		return
	# Cobre a área mantendo a proporção, ancorado embaixo para o chão bater com os pés.
	var size := Vector2(_stage.get_size())
	var scale := maxf(CombatConfig.ARENA_SIZE.x / size.x, CombatConfig.ARENA_SIZE.y / size.y)
	var drawn := size * scale
	var corner := Vector2((CombatConfig.ARENA_SIZE.x - drawn.x) * 0.5, CombatConfig.ARENA_SIZE.y - drawn.y)
	draw_texture_rect(_stage, Rect2(PIVOT + (corner - PIVOT) * OVERSCAN, drawn * OVERSCAN), false)
	draw_rect(area, Color(0.01, 0.015, 0.035, 0.14))
