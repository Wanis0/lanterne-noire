extends Node
## Lance le vrai jeu, joue tout seul et prend des captures.
## godot --path . --resolution 1170x2532 res://tests/capture.tscn -- dossier étape secondes... [boss] [héros] [panneau]
## [rang] : un monstre derrière le héros et un devant ; [ruban] [gardien] [nouveau] [cadeau] [niveau] [bulle] [absence] : montre cette annonce dès le départ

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
	Game.options.chibi = a.has("chibi")
	for w: String in Data.WEAPONS:
		if a.has(w):
			Game.weapon = w
			name_ = w
	for id: String in Data.SKINS:
		if a.has("t_" + id):                 # t_renard : porte cette tenue
			Game.skins[id] = 1
			Game.skin = id
			name_ += "_" + id
	if a.has("chibi"):
		name_ += "_chibi"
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
	for k: Array in [["ruban", "or", "Étape réussie", "Chapitre 3, étape 12", ""], ["gardien", "encre", "GARDIEN", "Panthère des neiges", ""], ["nouveau", "annonce", "Pluie de lames", "Technique débloquée", "spell_lames"]]:
		if a.has(k[0]):
			m.ui._show(k[1], k[2], k[3], k[4], 3.0)
			name_ = k[0]
	if a.has("cadeau"):
		m.ui.reward("Cadeau du jour", "jade", "60 jade")
		name_ = "cadeau"
	if a.has("niveau"):
		m.ui.announce("Niveau 30", "La lanterne brille plus fort")
		m.battle.celebrate()
		name_ = "niveau"
	if a.has("bulle"):
		Game.quest = 1
		Game.levels.atk = 1
		name_ = "bulle"
	if a.has("rang"):                        # combat figé : un monstre derrière le héros, un devant
		Game.auto = false
		m.battle.spawn_t = 999.0
		for i in 2:
			var e: Actor = m.battle._place(Data.ENEMIES.keys()[i], m.battle.hero.position + Vector2([-34, 30][i], [-26, 24][i]), 1.0, 9999.0)
			e.modulate.a = 1.0
		name_ += "_rang"
	if a.has("absence"):
		Game.offline = {"time": 20000.0, "gold": 5.1, "xp": 840.0}
		m.ui.sheet.open("absence")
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
