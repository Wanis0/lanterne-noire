extends Node
## Partie automatique accélérée : mesure le rythme et contrôle les règles.
## godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- regles | ecran | infini 1000 | jian 240 | jian 90 30

func check(ok: bool, what: String) -> void:
	print("%s %s" % ["ok   " if ok else "ÉCHEC", what])


func _fresh() -> void:
	Game.save_enabled = false
	Game.offline = {}
	for k: String in Game.KEYS:
		Game.set(k, _start[k].duplicate(true) if _start[k] is Dictionary else _start[k])
	Game.trial = ""


var _start := {}


func _ready() -> void:
	var a := Array(OS.get_cmdline_user_args())
	var chibi := a.has("chibi")           # monstres en gros pixels, plus petits
	a.erase("chibi")
	var g: Node = load("res://scripts/game.gd").new()      # état neuf, sans lire la sauvegarde
	for k: String in Game.KEYS:
		_start[k] = g.get(k)
	g.free()
	_fresh()
	Game.new_day()
	seed(1)
	if a[0] == "regles":
		_rules()
		get_tree().quit()
		return
	if a[0] == "infini":
		_endless(int(a[1]))
		get_tree().quit()
		return
	if a[0] == "ecran":
		await _screen()
		get_tree().quit()
		return
	Game.weapon = a[0]
	Game.options.chibi = chibi
	# troisième argument : étape de départ sans aucun niveau, pour jouer la défaite
	var lose := a.size() > 2
	if lose:
		Game.stage = int(a[2])
		Game.best = Game.stage
		Game.kills = Data.KILLS_PER_STAGE
	add_child(load("res://scenes/main.tscn").instantiate())
	var b: Battle = get_child(0).battle
	var t := 0.0
	var last := Game.stage
	var falls := 0
	var down := false
	var fails := [0]
	var trials := [0]
	var out := ""
	b.boss_ended.connect(func(won: bool) -> void: fails[0] += 0 if won else 1)
	b.trial_ended.connect(func(won: bool, _r: String) -> void: trials[0] += int(won))
	while t < float(a[1]):
		await get_tree().process_frame
		t += get_process_delta_time()
		if b.hero.dead != down:
			down = b.hero.dead
			falls += int(down)
		if lose and Game.farming and fmod(t, 15.0) < 0.034:
			b.retry_boss()
		if not lose and fmod(t, 0.5) < 0.034:
			_play(b, t)
		if Game.stage != last:
			last = Game.stage
			if last <= 6 or last % 5 == 1:
				out += " é%d=%ds" % [last, t]
	print("%s :%s | étape %d à %ds, niveau %d, rang %d, tenue %s, coup %s, quête %d, boss manqués %d, épreuves gagnées %d, %s" % [a[0], out, Game.stage, t, Game.level, Game.rank, Game.skin, Big.text(Game.best_hit), Game.quest, fails[0], trials[0], Game.levels])
	if lose:
		check(falls > 1 and fails[0] > 0 and Game.stage == int(a[2]), "défaite : %d chutes, %d boss manqués, retour en répétition" % [falls, fails[0]])
	get_tree().quit()


## Un joueur appliqué : achète, réclame, invoque, équipe, tente les percées et les épreuves.
func _play(b: Battle, t: float) -> void:
	for i in 40:
		var best := "atk"
		for id: String in Game.levels:
			if Game.room(id) > 0 and Game.cost_l(id) < Game.cost_l(best):
				best = id
		if not Game.buy(best, 1):
			break
	Game.claim_quest()
	Game.rank_up()
	for id: String in Data.SKINS:
		if Game.skin_ready(id):
			Game.take_skin(id)
	if Game.jade >= 100.0:
		Game.summon("gear" if Game.stats.draw_gear <= Game.stats.draw_skill * 2 else "skill", 10)
		Game.fuse_all()
		for s: String in Data.GEAR:
			Game.wear(s, Game.best_gear(s))
		for k: String in Game.gear:
			Game.forge(k)
		for k: String in Game.skills:
			Game.train_skill(k)
	if fmod(t, 40.0) < 0.5:
		for id: String in Data.TRIALS:
			b.start_trial(id)
	if Game.farming and fmod(t, 20.0) < 0.5:
		b.retry_boss()


## Fichiers, réglages et enchaînement des musiques.
func _sound() -> void:
	var mute := ""
	for k: String in Son.BRUITS:
		if Son.sons[k] == null or Son.sons[k].get_length() < 0.05:
			mute += k + " "
	check(mute == "", "bruitages chargés" + mute)
	var tunes: Array = Data.CHAPTERS.map(func(c: Dictionary) -> String: return c.ground) + ["gardien"]
	check(tunes.all(func(k: String) -> bool: return ResourceLoader.exists("res://assets/musique/%s.ogg" % k)), "une musique par paysage, une pour les gardiens")
	Son.musique("montagne")
	Son.musique("gardien")
	for i in 100:
		Son._process(0.05)
	check(Son.pistes.gardien.volume_db > -0.1 and Son.pistes.montagne.stream_paused and Son.pistes.gardien.stream.loop, "fondu d'une musique à l'autre")
	Game.options.musique = 0
	Son.regle()
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Musique")) and not AudioServer.is_bus_mute(AudioServer.get_bus_index("Bruits")), "musique coupée sans toucher aux bruitages")
	Game.options.musique = 2
	Son.regle()


func _rules() -> void:
	_sound()
	# chaque lettre employée par le jeu existe dans chaque police
	var miss := ""
	for n: String in ["texte", "gras", "cerne", "moyen", "moyen_or", "grand", "grand_or", "grand_feu", "geant_or", "geant_feu"]:
		for file: String in ["data", "ui", "sheet", "battle"]:
			var quoted := false
			for l in FileAccess.get_file_as_string("res://scripts/%s.gd" % file).split("\n"):
				if l.strip_edges().begins_with("#") or "##" in l:
					continue
				for i in l.length():
					if l[i] == "\"":
						quoted = not quoted
					elif quoted and l.unicode_at(i) > 127 and not Style.font(n).has_char(l.unicode_at(i)) and not (n + l[i]) in miss:
						miss += n + l[i] + " "
	check(miss == "", "lettres accentuées dans les polices " + miss)
	check(Game.fmt(999) == "999" and Game.fmt(1500) == "1,50A" and Game.fmt(2.5e6) == "2,50B" and Game.fmt(999999) == "1,00B" and Big.text(78.0) == "1,00Z" and Big.text(81.0) == "1,00AA" and Big.text(6000.0) == "1,00BXX", "lettres : %s %s %s" % [Game.fmt(1500), Big.text(81.0), Big.text(6000.0)])
	check(absf(Big.val(Big.add(3.0, 3.0)) - 2000.0) < 1e-6 and absf(Big.val(Big.sub(3.0, 2.0)) - 900.0) < 1e-6 and Big.sub(2.0, 2.0) == Big.ZERO and Big.add(5000.0, 2.0) == 5000.0, "additions sans plafond")
	Game.gold = 1000.0
	var n := Game.affordable("atk")
	check(Game.can_pay(Game.cost_l("atk", n)) and not Game.can_pay(Game.cost_l("atk", n + 1)), "achat max")
	Game.buy("atk", n)
	check(Game.gold >= 0.0 and Game.levels.atk == n, "or jamais négatif")
	# aller-retour de sauvegarde, sans toucher à une vraie partie
	var had := FileAccess.get_file_as_string(Game.SAVE) if FileAccess.file_exists(Game.SAVE) else ""
	Game.save_enabled = true
	Game.purse = 4321.5
	Game.skins.renard = 3
	Game.skin = "renard"
	Game.stage = 7
	Game.weapon = "guandao"
	Game.save_game()
	Game.stage = 1
	Game.levels.atk = 0
	Game.weapon = "jian"
	Game.purse = Big.ZERO
	Game.skins = {"voyage": 1}
	Game.skin = "voyage"
	Game.load_game()
	check(Game.purse == 4321.5 and Game.skins.renard == 3 and Game.skin == "renard", "or immense et tenues relus")
	check(Game.stage == 7 and Game.levels.atk == n and Game.weapon == "guandao", "sauvegarde relue")
	var f := FileAccess.open(Game.SAVE, FileAccess.WRITE)
	f.store_string("{abîmé")
	f.close()
	Game.load_game()
	check(Game.stage == 7, "sauvegarde abîmée ignorée sans plantage")
	if had == "":
		DirAccess.remove_absolute(Game.SAVE)
	else:
		f = FileAccess.open(Game.SAVE, FileAccess.WRITE)
		f.store_string(had)
		f.close()
	# anciennes parties (version 1) : lues sans perte
	Game.offline = {}
	_fresh()
	f = FileAccess.open(Game.SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"v": 1, "gold": 50.0, "stage": 6, "farming": false, "weapon": "baton", "levels": {"atk": 3, "hp": 4, "spd": 5}, "time": Game.now() - 3600.0}))
	f.close()
	Game.load_game()
	check(Game.stage == 6 and Game.best == 6 and Game.levels.spd == 5 and Game.levels.crit == 0 and Game.weapon == "baton" and is_equal_approx(Game.gold, 50.0) and Game.skins == {"voyage": 1}, "ancienne sauvegarde reprise")
	check(Game.offline.get("gold", 0.0) > 1.0 and absf(Game.offline.time - 3600.0) < 5.0, "gains d'absence : %s en une heure" % Big.text(Game.offline.get("gold", 0.0)))
	DirAccess.remove_absolute(Game.SAVE)
	if had != "":
		f = FileAccess.open(Game.SAVE, FileAccess.WRITE)
		f.store_string(had)
		f.close()
	_fresh()
	# invocations, fusion, renfort
	check(Game.summon("gear", 30).is_empty() and Game.jade == 100.0, "pas d'invocation sans jade")
	Game.jade = 30000.0
	var got := []
	for i in 100:
		Game.stats.draw_gear = 0             # reste au premier niveau d'invocation
		got += Game.summon("gear", 30)
	var common := got.filter(func(k: String) -> bool: return k.ends_with("_0")).size() / 3000.0
	check(got.size() == 3000 and Game.jade == 0.0 and absf(common - Game.odds(1)[0]) < 0.04, "invocation : %.1f %% de communs, jade débité" % (common * 100.0))
	var before := 0.0
	for k: String in Game.gear:
		before += (Game.gear[k].n + 1) * pow(5.0, int(k[-1]))
	Game.fuse_all()
	var after := 0.0
	for k: String in Game.gear:
		after += (Game.gear[k].n + 1) * pow(5.0, int(k[-1]))
	check(is_equal_approx(before, after) and not Game.can_fuse(), "fusion : cinq pour une, rien ne se perd")
	var atk := Game.attack_l()
	Game.wear("arme", Game.best_gear("arme"))
	check(Game.attack_l() > atk, "arme portée : attaque %s -> %s" % [Big.text(atk), Big.text(Game.attack_l())])
	# tenues : condition, prix, effet
	check(not Game.take_skin("braise") and not Game.take_skin("renard"), "tenue refusée sans la condition")
	Game.rank = 4
	Game.jade = 650.0
	atk = Game.attack_l()
	check(Game.take_skin("braise") and is_equal_approx(Game.attack_l() - atk, Big.of(1.6)) and Game.jade == 650.0, "tenue gagnée : attaque x1,6")
	check(Game.take_skin("renard") and Game.jade == 50.0 and is_equal_approx(Game.attack_l() - atk, Big.of(1.12)), "tenue payée ; l'autre garde 20 %")
	Game.jade = 100.0
	check(Game.raise_skin("renard") and Game.jade == 0.0 and not Game.raise_skin("renard") and is_equal_approx(Game.boost("spd"), 0.22), "broderie payée une fois")
	Game.rank = 0
	# percée, présence, bénédiction, quête
	check(not Game.rank_up(), "percée refusée trop tôt")
	Game.level = 10
	Game.gold = 1500.0
	check(Game.rank_up() and Game.purse == Big.ZERO and Game.rank == 1, "percée payée une fois")
	Game.new_day()
	check(Game.claim_day() == 60 and Game.claim_day() == 0, "présence : un seul cadeau par jour")
	check(Game.bless("b_atk") and not Game.bless("b_atk"), "bénédiction : recharge respectée")
	check(Game.claim_quest() == 0, "quête inachevée non payée")
	Game.quest_kills = 15
	check(Game.claim_quest() == 30 and Game.quest == 1, "quête payée une fois")
	Game.travel(99)
	check(Game.stage == Game.best, "pas de voyage au-delà de l'étape atteinte")


## Des milliers d'étapes, sans affichage : même joueur, sans équipement ni jade. Mesure le rythme et cherche les murs.
func _endless(goal: int) -> void:
	var t := 0.0
	var worst := 0.0
	var since := 0.0
	var ranks := ""
	while Game.stage < goal and since < 24.0 * 3600.0:
		# achats : toujours le moins cher
		for i in 400:
			var c := "atk" if Game.levels.atk <= Game.levels.hp else "hp"
			for id: String in ["spd", "crit", "rec"]:
				if Game.room(id) > 0 and Game.cost_l(id) < Game.cost_l(c):
					c = id
			if not Game.buy(c, 1):
				break
		while Game.rank_up():
			pass
		var hit := Game.attack_l() + Big.of(1.0 + Game.crit_chance() * (Game.crit_power() - 1.0))
		var dps := Big.val(minf(9.0, hit - Game.foe_hp_l())) * (Game.attack_speed() + 2.2)
		var rate := minf(2.2, dps * 2.0)
		var hurt := Big.val(minf(9.0, Game.foe_atk_l() - Game.hp_l()))
		var kills := Data.KILLS_PER_STAGE
		var dt := kills / maxf(rate, 0.05) + 6.0
		Game.earn(Game.foe_gold_l() + Big.of(kills))
		Game.add_xp(Game.foe_xp() * kills)
		var need := Data.GIANT_HP if Game.stage % 5 else 24.0
		if dps * 28.0 > need and hurt * 1.9 - Game.recovery() < 1.0 / minf(28.0, need / dps):
			dt += need / dps
			Game.earn(Game.foe_gold_l() + Big.of(12.0))
			Game.add_xp(Game.foe_xp() * 10.0)
			Game.stage += 1
			Game.best = Game.stage
			worst = maxf(worst, since + dt)
			since = 0.0
			if Game.stage in [10, 20, 30, 50, 75, 100, 200, 300, 500, 1000, 2000, 5000, 10000]:
				ranks += "\n  étape %d : %.1f h, niveau %d, rang %d, coup %s, plus longue attente %.0f min" % [Game.stage, (t + dt) / 3600.0, Game.level, Game.rank, Big.text(hit), worst / 60.0]
				worst = 0.0
		else:
			since += dt
		t += dt
	check(Game.stage >= goal and is_finite(Game.purse) and is_finite(Game.attack_l()), "infini : étape %d%s" % [Game.stage, ranks])


## Vrais appuis à l'écran, en portrait puis en paysage.
func _screen() -> void:
	var m: Control = load("res://scenes/main.tscn").instantiate()
	add_child(m)
	var ui: Ui = m.ui
	for r: Vector2i in [Vector2i(1170, 2532), Vector2i(1920, 1080)]:
		get_window().size = r
		await _frames(4)
		var ok := 0
		for i in Ui.NAV.size():
			await _tap(ui.nav.get_child(i))
			ok += int(ui.sheet.current == Ui.NAV[i] and ui.sheet.visible)
		check(ok == Ui.NAV.size(), "%s : %d panneaux sur %d ouverts" % [r, ok, Ui.NAV.size()])
		ui.sheet.open("entrainement")
		await _frames(4)
		Game.gold = 1000.0
		await _frames(20)
		var before: int = Game.levels.atk
		await _tap(ui.sheet.body.get_child(0).get_child(0).get_child(2))
		check(Game.levels.atk > before, "achat au toucher")
		var out := 0
		for b: Control in ui.sheet.find_children("*", "Button", true, false):
			var q := b.get_global_rect()
			out += int(b.is_visible_in_tree() and (q.position.x < 0.0 or q.end.x > ui.size.x + 0.5))
		check(out == 0, "aucun bouton hors de l'écran")
		ui.sheet.open("tenues")
		for id: String in Data.SKINS:
			ui.sheet.look = id
			ui.sheet.rebuild()
			await _frames(3)
			for b: Control in ui.sheet.find_children("*", "Button", true, false):
				out += int(b.is_visible_in_tree() and b.get_global_rect().end.x > ui.size.x + 0.5)
		check(out == 0, "fiches des personnages dans l'écran")
		ui.sheet.close()
		await _frames(4)
		var auto := Game.auto
		await _tap(ui.auto)
		check(Game.auto != auto, "bouton AUTO")
		var b: Battle = ui.battle
		check(b.actors.y_sort_enabled and b.hero.get_parent() == b.actors and b.enemies.all(func(e: Actor) -> bool: return e.get_parent() == b.actors), "héros et monstres rangés par profondeur")
		await _tap(ui.right_btn)
		check(Game.farming, "bascule Répéter")
		Game.farming = false
		Game.quest = 0
		Game.quest_kills = 15
		await _tap(ui.quest)
		check(Game.quest == 1, "récompense de quête au toucher")
		await _tap(ui.left_btn)
		check(ui.sheet.current == "carte", "ouverture de la carte")
		ui.sheet.close()
		await _tap(ui.top.get_node("Menu"))
		check(ui.sheet.current == "reglages", "ouverture des réglages")
		ui.sheet.close()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _tap(c: Control) -> void:
	var p: Vector2 = c.get_global_rect().get_center() * (get_child(0).box as Control).scale.x
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = p
		e.global_position = p
		get_window().push_input(e)
		await _frames(1)
	await _frames(3)
