extends TestCase
## Redimensionar a janela: com stretch "expand" o conteúdo nunca fica menor que 1280x720
## e a proporção visível acompanha a da janela (sem barras pretas).

const SIZES: Dictionary = {
	"16:9": Vector2i(1920, 1080), "21:9": Vector2i(2520, 1080), "4:3": Vector2i(1024, 768), "16:10": Vector2i(1280, 800),
}

var _original_size: Vector2i
var _main: Control


func before_each() -> void:
	_original_size = tree.root.size
	_main = (load("res://Main.tscn") as PackedScene).instantiate() as Control
	tree.root.add_child(_main)


func after_each() -> void:
	tree.root.size = _original_size
	_main.queue_free()


func test_visible_area_follows_window_aspect() -> void:
	for label: String in SIZES:
		var window_size: Vector2i = SIZES[label]
		tree.root.size = window_size
		await tree.process_frame
		await tree.process_frame
		var visible: Vector2 = tree.root.get_visible_rect().size
		check(visible.x >= float(GameConstants.REFERENCE_SIZE.x) - 0.5, "%s: largura >= 1280 (%s)" % [label, str(visible)])
		check(visible.y >= float(GameConstants.REFERENCE_SIZE.y) - 0.5, "%s: altura >= 720 (%s)" % [label, str(visible)])
		check_near(visible.x / visible.y, float(window_size.x) / float(window_size.y), 0.01, "%s: proporção acompanha a janela" % label)


func test_prototype_root_fills_visible_area() -> void:
	for label: String in SIZES:
		tree.root.size = SIZES[label]
		await tree.process_frame
		await tree.process_frame
		var visible: Vector2 = tree.root.get_visible_rect().size
		check_near(_main.size.x, visible.x, 1.0, "%s: Main ocupa a largura" % label)
		check_near(_main.size.y, visible.y, 1.0, "%s: Main ocupa a altura" % label)
