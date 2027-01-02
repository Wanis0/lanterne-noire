extends Node
## Lance le vrai jeu, joue tout seul et prend des captures.
## godot --path . --resolution 1170x2532 res://tests/capture.tscn -- dossier étape secondes... [boss] [héros] [panneau]
## [rang] : un monstre derrière le héros et un devant ; [ruban] [gardien] [nouveau] [cadeau] [niveau] [bulle] [absence] : montre cette annonce dès le départ
## [a_chat] : ce compagnon ; [amis] : l'attaque de chaque compagnon, photographiée comme un pouvoir
## [f4] : l'arme à sa quatrième forme
## [betes] : les cinq monstres du paysage ; [g_ours] : l'attaque de ce gardien, une seconde après le départ
## [pouvoirs] ou [propres] : chaque pouvoir lancé au milieu d'une foule, photographié aux secondes données après le lancer

func _ready() -> void:
	Guide.libre = true
	var a := OS.get_cmdline_user_args()
	Game.save_enabled = false
	Game.offline = {}
	Game.gold = 0.0
	Game.jade = 640.0
	Game.stage = int(a[1])
	Game.best = Game.stage
	Game.peak = maxi(Game.stage, 90 if a.has("tout") else 1)
	Game.peak_level = Game.stage * 2
	Game.braises = 14 if a.has("tout") else 0
	Game.stats.kill = 1300
	Game.today.kill = 420
	if a.has("tout"):
		Game.talents = {"0_0": 10, "0_1": 4, "1_0": 5, "2_0": 1}
		Game.loadout = ["feu", "tornade", "pilier", "lune", "soleil", "ombre"]
		Game.trial_level.tour = 27
		Game.births = 1
		Game.pseudo = "Brume Pâle"
		Game.played = 47000.0
		Game.best_hit = 13.4
		Game.skins = {"voyage": 1, "renard": 2, "jade": 3, "bambou": 4, "oni": 1, "nuit": 2}
		Game.amis = {"chat": {"l": 6, "x": 140}, "renard": {"l": 3, "x": 95}, "lanterne": {"l": 2, "x": 12}}
		Game.ami = "renard"
		Game.runes = {"echo": {"l": 4, "n": 3}, "sang": {"l": 3, "n": 9}, "orage": {"l": 2, "n": 1}, "geant": {"l": 1, "n": 0}, "meteore": {"l": 5, "n": 2}, "miroir": {"l": 1, "n": 1}}
		Game.socket = ["echo", "sang", "orage", "geant", "meteore", "miroir"]
		Game.expe = [{"d": "ruines", "s": "renard", "t": Game.now() + 4100.0}, {"d": "source", "s": "jade", "t": Game.now() - 5.0}]
		Game.fer = 84
		Game.lames = {"jian": 19}
		Game.colosse = {"week": Game.week(), "bars": 7, "record": 12}
		Game.defis.muet = 2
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
	for f in range(2, 6):
		if a.has("f%d" % f):
			Game.lames[Game.weapon] = Data.FORMES[f - 1].l
			name_ += "_f%d" % f
	for id: String in Data.SKINS:
		if a.has("t_" + id):                 # t_renard : porte cette tenue
			Game.skins[id] = 1
			Game.skin = id
			name_ += "_" + id
	for id: String in Data.COMPAGNONS:
		if a.has("a_" + id):                 # a_panda : ce compagnon
			Game.amis[id] = {"l": 1, "x": 0}
			Game.ami = id
			name_ += "_" + id
	if a.has("chibi"):
		name_ += "_chibi"
	seed(3)
	Game.jade += 600.0
	Game.summon("gear", 60)
	for s: String in Data.GEAR:
		Game.wear(s, Game.best_gear(s))
	if a.has("debut"):                       # les écrans s'ouvrent un à un ; seul ceux de cette étape sont neufs
		Guide.libre = false
		for id: String in Guide.ECRANS:
			if Guide.ouvert(id) and Guide.ECRANS[id].stage != Game.stage:
				Game.guide[id] = 2
		Game.lus["1"] = true
		name_ += "_debut"
	var m: Control = load("res://scenes/main.tscn").instantiate()
	add_child(m)
	if a.has("tout"):                        # un bestiaire et des ensembles bien entamés
		for k: String in Fiches.toutes().slice(0, 29):
			Game.observe(k, [3.0, 40.0, 900.0, 15000.0].pick_random())
		for k: String in ["montagne_0", "montagne_1", "montagne_2", "temple_0", "braises_2"]:
			Game.parures[k] = {"l": 1 + randi() % 4, "n": 3}
		Game.mis = ["montagne", "montagne", "montagne"]
	for id: String in Fiches.RARES:
		if a.has("r_" + id):                 # r_temple : ce gardien rare arrive (se place dans son paysage)
			Game.rare_t = 0.5
			name_ += "_rare"
		if a.has("p_" + id):                 # p_temple : cet ensemble à l'écran
			m.ui.sheet.parure = id
		if a.has("b_" + id):                 # b_temple : la fiche de son gardien rare
			m.ui.sheet.bete = "rare_" + id
	if not " ".join(a).contains(" f_"):
		Game.jour_force = Game.week() * 7 - 1    # un mercredi : pas de fête sur les captures ordinaires
	for k: String in Recit.SCENES:
		if a.has("s_" + k):                  # s_10 : cette scène du récit
			Game.best_hit = 300.0            # pas d'annonce par-dessus
			m.ui.raconte(k)
			m.ui.sheet.page = k
			name_ += "_scene"
	for i in Fetes.THEMES.size():            # f_jade : samedi de ce thème
		if a.has("f_" + Fetes.THEMES[i].id):
			Game.jour_force = (Game.week() - Game.week() % 4 + i) * 7 + 2
			Game.lampes = {"rouge": 2, "renard": 1}
			Game.lampe = "rouge" if a.has("porte") else ""
			Game._fete_ouvre(Game.week())
			Game.fete.n = 812
			Game.fete.pris = 3
			Game.fete.vu = not a.has("annonce")
			m.battle.lampion_t = 1.0
			name_ += "_fete"
	if a.has("boss"):
		Game.kills = Data.KILLS_PER_STAGE
	for p: String in Drawer.TITLES:
		if a.has(p):
			m.ui.sheet.open(p)
			name_ = p
	if a.has("saisie"):
		m.ui.ask_name()
		name_ = "saisie"
	if a.has("bas"):
		name_ += "_bas"
		get_tree().create_timer(0.6).timeout.connect(func() -> void: m.ui.sheet.scroll.scroll_vertical = 9999)
	if a.has("tirage"):
		Game.jade = 900.0
		m.ui.sheet.open("invocation")
		m.ui.sheet._roll("gear", 30)
		name_ = "tirage"
	for k: Array in [["ruban", "or", "Étape réussie", "Chapitre 3, étape 12", ""], ["gardien", "encre", "GARDIEN", "Panthère des neiges", ""], ["nouveau", "annonce", "Pluie de lames", "Technique débloquée", "spell_lames"]]:
		if a.has(k[0]):
			m.ui._show(k[1], k[2], k[3], k[4], 3.0)
			name_ = k[0]
	if a.has("mue"):                         # annonce d'une arme transformée
		m.ui.reward(Data.WEAPONS[Game.weapon].name, "arme_%s2" % Game.weapon, "Forme %s : %s" % [(Data.FORMES[1].name as String).to_lower(), Data.FORMES[1].desc])
	if a.has("converti"):                    # annonce d'une partie d'avant la version 7
		m.ui.reward("Le chemin s'allonge", "tour", "Ton étape 443 vaut l'étape 126")
	if a.has("monde"):                       # un monde de fini
		m.ui._monde()
		name_ = "monde"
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
	if a.has("elites"):                      # une élite de chaque sorte et un coffre
		m.battle.spawn_t = 999.0
		m.battle.elite_t = 999.0
		Game.auto = false
		for i in 5:
			var e: Actor = m.battle._place(Data.ENEMIES.keys()[i], m.battle.hero.position + Vector2.from_angle(i * TAU / 5.0 - 0.6) * Vector2(125, 150), 1.0, 9999.0)
			m.battle.crown(e, Data.ELITES.keys()[i])
			e.speed = 0.0
			e.life = 99.0
			e.modulate.a = 1.0
		m.battle.drop_chest(m.battle.hero.position + Vector2(-60, 60))
		name_ = "elites"
	if a.has("geant"):
		m.battle.start_trial("colosse")
		name_ = "geant"
	if a.has("rang"):                        # combat figé : un monstre derrière le héros, un devant
		Game.auto = false
		m.battle.spawn_t = 999.0
		for i in 2:
			var e: Actor = m.battle._place(Data.ENEMIES.keys()[i], m.battle.hero.position + Vector2([-34, 30][i], [-26, 24][i]), 1.0, 9999.0)
			e.modulate.a = 1.0
		name_ += "_rang"
	if a.has("betes"):                       # les cinq monstres du paysage, face au héros
		Game.auto = false
		m.battle.spawn_t = 999.0
		m.battle.elite_t = 999.0
		var l: Array = Data.chapter(Game.stage).mobs
		m.battle.hero.cool = 999.0
		Game.best_hit = 30.0
		for i in l.size():
			var e: Actor = m.battle._place(l[i], m.battle.hero.position + Vector2([-120, 70, -115, 62, -10][i], [-120, -70, 60, 120, 215][i]), 1.0, 1e7)
			e.speed = 0.0
			e.acte_t = 99.0
			e.modulate.a = 1.0
		name_ = "betes"
	for k: String in Data.ATTAQUES:          # g_ours : ce gardien lance son attaque au bout d'une seconde
		if a.has("g_" + k):
			Game.auto = false
			m.battle.spawn_t = 999.0
			m.battle.elite_t = 999.0
			var e: Actor = m.battle._place(k, m.battle.hero.position + Vector2(125, -10), 1.0, 1e7)
			e.boss = true
			e.acte_t = 1.0
			e.modulate.a = 1.0
			m.battle.boss = e
			m.battle.boss_max = 60.0
			m.battle.boss_time = 60.0
			Game.best_hit = 30.0
			name_ = "g_" + k
	if a.has("absence"):
		Game.save_enabled = false
		Game.vigil(20000.0)
		m.ui.sheet.open("absence")
	# Pas de dessin entre deux captures (rendu logiciel lent). À lancer avec --fixed-fps ;
	# à retirer si le jeu utilise un jour des particules GPU.
	RenderingServer.render_loop_enabled = false
	if a.has("pouvoirs") or a.has("propres") or a.has("amis"):
		await _powers(m.battle, a)
		get_tree().quit()
		return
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


func _powers(b: Battle, a: Array) -> void:
	Game.auto = false
	b.numbers.visible = false
	var wanted := a.filter(func(k: String) -> bool: return Data.SPELLS.has(k) or Data.SKINS.has(k) or Data.COMPAGNONS.has(k)) as Array
	var pets := a.has("amis")
	var own := a.has("propres")
	for id: String in Data.COMPAGNONS.keys() if pets else Data.SKINS.keys() if own else Data.SPELLS.keys():
		if not wanted.is_empty() and not wanted.has(id):
			continue
		for e in b.enemies:
			e.queue_free()
		b.enemies.clear()
		b.hero.position = Vector2(0, 560)
		b.cam = b.hero.position
		b.busy = 0.0
		b.sign_cd = 9.0
		if own:
			Game.skins[id] = 1
			Game.skin = id
			Game.changed.emit()
		for i in 6:
			b._place(b._pick(), b.hero.position + Vector2.from_angle(TAU * i / 6.0 + 0.4) * (110.0 + 12.0 * i), 1.0, 1e6)
		if pets:
			Game.amis[id] = {"l": 1, "x": 0}
			Game.call_ami(id)
		for i in 50 if pets else 20:
			b.spawn_t = 9.0
			b.hero.cool = 9.0 if pets else b.hero.cool
			b.compagnon.cool = 9.0
			await get_tree().process_frame
		if pets:
			b.compagnon.cool = 0.0
		elif own:
			b._cast(Battle.SIGN)
		else:
			b._release(id)
		var t := 0.0
		var k := 0
		for s: String in a.slice(2):
			if not s.is_valid_float():
				continue
			while t < float(s):
				b.spawn_t = 9.0
				await get_tree().process_frame
				t += get_process_delta_time()
			RenderingServer.render_loop_enabled = true
			for i in 3:
				await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/pv_%s_%d.png" % [a[0], id, k])
			RenderingServer.render_loop_enabled = false
			k += 1
		for i in 160:
			b.spawn_t = 9.0
			b.hero.hp = 1.0
			await get_tree().process_frame
