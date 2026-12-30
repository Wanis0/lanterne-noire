extends Node
## Lance le vrai jeu, joue tout seul et prend des captures.
## godot --path . --resolution 1170x2532 res://tests/capture.tscn -- dossier étape secondes...

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	Game.save_enabled = false
	Game.gold = 0.0
	Game.stage = int(a[1])
	Game.farming = false
	for k: String in Game.levels:
		Game.levels[k] = (Game.stage - 1) * 4 if k != "spd" else mini(50, Game.stage)
	for w: String in Data.WEAPONS:
		if a.has(w):
			Game.weapon = w
	seed(3)
	var m: Control = load("res://scenes/main.tscn").instantiate()
	add_child(m)
	if a.has("boss"):
		Game.kills = Data.KILLS_PER_STAGE
	# Pas de dessin entre deux captures (rendu logiciel lent). À lancer avec --fixed-fps ;
	# à retirer si le jeu utilise un jour des particules GPU.
	RenderingServer.render_loop_enabled = false
	var t := 0.0
	for s in a.slice(2):
		if not s.is_valid_float():
			continue
		while t < float(s):
			await get_tree().process_frame
			t += get_process_delta_time()
			for id: String in Game.levels:
				Game.buy(id, 1)
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_%s%s_%s.png" % [a[0], get_window().size.x, a[1], Game.weapon, s])
		RenderingServer.render_loop_enabled = false
	get_tree().quit()
