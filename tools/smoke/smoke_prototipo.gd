extends SceneTree
# Teste de fumaça do protótipo: abre cada página, conta nós e mede o tempo de reconstrução.
const PAGES := ["home","play","options","status","progress","versus","slots","missions","skills","tower","inventory","profile","tutorial","controls","exit","ranking","cutscene","world","battle","ending"]
func _initialize() -> void:
	var main: Control = load("res://Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var total_ms := 0.0
	for p in PAGES:
		main.page = p
		var t0 := Time.get_ticks_usec()
		main._render()
		var dt := (Time.get_ticks_usec() - t0) / 1000.0
		await process_frame
		total_ms += dt
		print("PAGE %-10s nodes=%4d render=%.1f ms" % [p, _count(main), dt])
	for opt in ["audio","game","controls","language","cutscenes"]:
		main.page = "options"; main.option_page = opt; main._render(); await process_frame
		print("OPT  %-10s nodes=%4d" % [opt, _count(main)])
	for st in ["character","skills","power","look"]:
		main.page = "status"; main.status_page = st; main._render(); await process_frame
		print("STAT %-10s nodes=%4d" % [st, _count(main)])
	for step in ["mode","difficulty","characters","stage","items"]:
		main.page = "versus"; main.versus_step = step; main._render(); await process_frame
		print("VS   %-10s nodes=%4d" % [step, _count(main)])
	for l in ["en","es","fr","ja"]:
		main._change_language(l); await process_frame
	print("TOTAL render ms (20 pages) = %.1f" % total_ms)
	print("SMOKE_DONE")
	quit(0)
func _count(n: Node) -> int:
	var c := 1
	for ch in n.get_children(): c += _count(ch)
	return c
