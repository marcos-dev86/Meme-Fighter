class_name EffectSprite
extends AnimatedSprite2D
## Efeito de um disparo só, a partir de uma tira de quadros quadrados em assets/effects.

const ROOT := "res://assets/effects"
const FPS := 30.0


## Tamanho é o lado do quadro na arena. Devolve null se a tira não existir.
static func spawn(parent: Node, effect: String, at: Vector2, size: float, mirrored: bool = false) -> EffectSprite:
	var path := "%s/%s.png" % [ROOT, effect]
	if not ResourceLoader.exists(path):
		return null
	var sheet := load(path) as Texture2D
	var side := sheet.get_height()
	var strip := SpriteFrames.new()
	strip.set_animation_loop(&"default", false)
	strip.set_animation_speed(&"default", FPS)
	for i in sheet.get_width() / side:
		var cell := AtlasTexture.new()
		cell.atlas = sheet
		cell.region = Rect2(i * side, 0, side, side)
		strip.add_frame(&"default", cell)
	var node := EffectSprite.new()
	node.sprite_frames = strip
	node.position = at
	node.flip_h = mirrored
	node.scale = Vector2.ONE * (size / side)
	node.animation_finished.connect(node.queue_free)
	parent.add_child(node)
	node.play(&"default")
	return node
