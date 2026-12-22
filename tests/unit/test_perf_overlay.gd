extends TestCase
## PerfOverlay: formatação e economia de processamento quando oculto.

const OverlayScript: GDScript = preload("res://autoload/perf_overlay.gd")


func test_format_stats() -> void:
	var text: String = OverlayScript.format_stats(59.6, 16.7, 21.2, 142, 38.5)
	check(text.contains("FPS 60"), "FPS arredondado: %s" % text)
	check(text.contains("16.7 ms"), "tempo médio")
	check(text.contains("pior 21.2"), "pior quadro")
	check(text.contains("nós 142"), "contagem de nós")
	check(text.contains("38.5 MB"), "memória")


func test_hidden_overlay_does_not_process() -> void:
	var overlay: CanvasLayer = autoload_node("PerfOverlay") as CanvasLayer
	check(overlay != null, "autoload PerfOverlay carregado")
	var was_visible: bool = overlay.visible
	overlay.set_overlay_visible(false)
	check(not overlay.visible and not overlay.is_processing(), "oculto não processa")
	overlay.set_overlay_visible(true)
	check(overlay.visible and overlay.is_processing(), "visível processa")
	overlay.set_overlay_visible(was_visible)
