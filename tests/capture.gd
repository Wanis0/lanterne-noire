extends Node
## Lance le vrai jeu, joue tout seul et prend des captures.
## godot --path . --resolution 1170x2532 res://tests/capture.tscn -- dossier étape secondes... [boss] [héros] [panneau]

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	Game.save_enabled = false
	Game.offline = {}
	Game.gold = 0.0
	Game.jade = 640.0
	Game.stage = int(a[1])
	Game.best = Game.stage
	Game.farming = false
	Game.level = 3 + Game.stage * 2
	Game.quest = mini(Game.stage, Data.QUESTS.size())
	for k: String in Game.levels:
		Game.levels[k] = (Game.stage - 1) * 5 if k in ["atk", "hp"] else mini(50, Game.stage)
	var name_ := Game.weapon
	for w: String in Data.WEAPONS:
		if a.has(w):
			Game.weapon = w
			name_ = w
	seed(3)
	Game.jade += 600.0
	Game.summon("gear", 60)
	for s: String in Data.GEAR:
		Game.wear(s, Game.best_gear(s))
	var m: Control = load("res://scenes/main.tscn").instantiate()
	add_child(m)
	if a.has("boss"):
		Game.kills = Data.KILLS_PER_STAGE
	for p: String in Drawer.TITLES:
		if a.has(p):
			m.ui.sheet.open(p)
			name_ = p
	if a.has("tirage"):
		Game.jade = 900.0
		m.ui.sheet.open("invocation")
		m.ui.sheet._roll("gear", 30)
		name_ = "tirage"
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
		RenderingServer.render_loop_enabled = true
		for i in 3:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_%s%s_%s.png" % [a[0], get_window().size.x, a[1], name_, s])
		RenderingServer.render_loop_enabled = false
	get_tree().quit()
