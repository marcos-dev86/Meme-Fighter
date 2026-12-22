extends TestCase
## Configuração do project.godot que a arquitetura exige.


func test_display_settings() -> void:
	check_eq(ProjectSettings.get_setting("display/window/size/viewport_width"), 1280, "largura de referência")
	check_eq(ProjectSettings.get_setting("display/window/size/viewport_height"), 720, "altura de referência")
	check_eq(ProjectSettings.get_setting("display/window/stretch/mode"), "canvas_items", "stretch mode")
	check_eq(ProjectSettings.get_setting("display/window/stretch/aspect"), "expand", "stretch aspect")


func test_renderer_is_compatibility() -> void:
	check_eq(ProjectSettings.get_setting("rendering/renderer/rendering_method"), "gl_compatibility", "renderer desktop")
	check_eq(ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile"), "gl_compatibility", "renderer mobile")


func test_autoloads_registered() -> void:
	for autoload_name: String in ["Settings", "AudioBus", "SceneRouter", "PerfOverlay"]:
		check(ProjectSettings.has_setting("autoload/" + autoload_name), "autoload registrado: %s" % autoload_name)
		check(tree.root.has_node(autoload_name), "autoload instanciado: %s" % autoload_name)


func test_main_scene_exists() -> void:
	var main_scene: String = ProjectSettings.get_setting("application/run/main_scene", "") as String
	check(ResourceLoader.exists(main_scene), "cena principal existe: %s" % main_scene)


func test_typed_gdscript_is_enforced() -> void:
	check_eq(ProjectSettings.get_setting("debug/gdscript/warnings/untyped_declaration"), 2, "declaração sem tipo é erro")
