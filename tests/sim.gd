extends Node
## Partie automatique accélérée : mesure le rythme et contrôle les règles.
## godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- regles | ecran | infini 1000 | jian 240 | jian 90 30

func check(ok: bool, what: String) -> void:
	print("%s %s" % ["ok   " if ok else "ÉCHEC", what])


func _fresh() -> void:
	Game.save_enabled = false
	Game.offline = {}
	for k: String in Game.KEYS:
		Game.set(k, _start[k].duplicate(true) if _start[k] is Dictionary or _start[k] is Array else _start[k])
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
		_endless(int(a[1]), float(a[3]) if a.size() > 3 else 600.0 if a.has("renaissance") else 0.0)
		get_tree().quit()
		return
	if a[0] == "pouvoirs":
		await _powers(a)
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
	for i in 3:
		while Game.learn("%d_%d" % [i, clampi(range(5).filter(func(k: int) -> bool: return Game.can_learn("%d_%d" % [i, k])).max() if range(5).any(func(k: int) -> bool: return Game.can_learn("%d_%d" % [i, k])) else 0, 0, 4)]):
			pass
	for m: String in Game.missions() + ["all"]:
		Game.claim_mission(m)
	for m: String in Data.FEATS:
		Game.claim_feat(m)
	if fmod(t, 40.0) < 0.5:
		for id: String in Data.TRIALS:
			b.start_trial(id)
	if Game.farming and fmod(t, 20.0) < 0.5:
		b.retry_boss()


## Chaque pouvoir lancé une fois sur douze monstres, puis sur un gardien : dégâts en multiples de l'attaque.
func _powers(a: Array) -> void:
	Game.options.chiffres = false
	Game.auto = false
	Game.peak = 100
	Game.loadout = ["", "", "", "", "", ""]
	add_child(load("res://scenes/main.tscn").instantiate())
	var b: Battle = get_child(0).battle
	var ids: Array = Data.SPELLS.keys() if a.has("equipes") else Data.SKINS.keys()
	var out := {}
	for id: String in ids:
		out[id] = []
		for solo: bool in [false, true]:
			for e in b.enemies:
				e.dead = true
			b.boss = null
			b.hero.position = Vector2(0, 560)
			var l: Array[Actor] = []
			for i in 1 if solo else 12:
				var e := b._place("taureau" if solo else "loup", b.hero.position + Vector2.from_angle(TAU * i / 12.0 * 5.0) * (60.0 + 10.0 * i), 1.0, 1e7)
				l.append(e)
			if solo:
				b.boss = l[0]
				b.boss.boss = true
			b.boss_time = 99.0
			b.pause = 99.0
			b.buff.atk = 0.0
			if a.has("equipes"):
				b._release(id)
			else:
				Game.skins[id] = 1
				Game.skin = id
				b.pouvoirs.signature(id, 1.0)
			for f in 200:
				b.busy = 1.0
				b.pause = 99.0
				b.hero.hp = b.hero.hp_max
				await get_tree().process_frame
			var sum := 0.0
			for e in l:
				sum += (1e7 - e.hp) * Big.val(e.unit - 1.0)
			out[id].append(sum / 1.1)
	for id: String in ids:
		var cd: float = Data.SPELLS[id].cd if a.has("equipes") else Data.SIGNATURE_CD
		print("%-10s foule %6.1f (%5.1f/s)   gardien %5.1f (%4.1f/s)" % [id, out[id][0], out[id][0] / cd, out[id][1], out[id][1] / cd])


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
	Game.peak_rank = 4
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
	_rules_new()


## Pouvoirs, classes, talents, renaissance, tour, missions, succès.
func _rules_new() -> void:
	_fresh()
	var cl := {}
	for id: String in Data.SPELLS:
		cl[Data.SPELLS[id].cl] = cl.get(Data.SPELLS[id].cl, 0) + 1
	check(Data.SPELLS.size() == 21 and cl.size() == 7 and cl.values().all(func(n: int) -> bool: return n == 3), "21 pouvoirs, trois par classe")
	check(Data.SIGNATURES.keys() == Data.SKINS.keys(), "un pouvoir propre par personnage")
	check(not Game.equip_spell("soleil", 0) and Game.loadout[0] == "feu", "pouvoir verrouillé refusé")
	Game.peak = 100
	var a := Game.attack_l()
	check(Game.harmony() and is_equal_approx(Game.boost("atk"), 0.2), "harmonie : six classes, +20 %")
	Game.equip_spell("tornade", 1)
	check(Game.class_count("feu") == 2 and is_equal_approx(Game.attack_l() - a, Big.of(1.25 / 1.2)), "deux pouvoirs de feu : attaque +25 %")
	Game.equip_spell("feu", 3)
	check(Game.loadout == ["eau", "tornade", "lune", "feu", "lames", "ombre"], "pouvoir déjà équipé : les cases s'échangent")
	Game.equip_spell("soleil", 0)
	Game.equip_spell("etoiles", 4)
	check(Game.class_count("astre") == 3 and is_equal_approx(Game.cooldown("feu"), 6.0 * 0.8), "trois pouvoirs des astres : recharge -20 %")
	Game.drop_spell("feu")
	check(Game.loadout[3] == "" and Game.class_count("feu") == 1, "pouvoir retiré, case vide")
	# talents
	_fresh()
	check(not Game.learn("0_0"), "pas de talent sans point")
	Game.peak_level = 30
	a = Game.attack_l()
	check(not Game.learn("0_1") and Game.learn("0_0") and is_equal_approx(Game.attack_l() - a, Big.of(1.05)), "talent : ordre respecté, attaque +5 %")
	for i in 20:
		Game.learn("0_0")
	check(Game.talent("0_0") == 10 and Game.talent_points() == 19 and Game.learn("0_1"), "talent plein à 10, suivant ouvert")
	Game.forget_talents()
	check(Game.talent_points() == 29, "points rendus")
	# renaissance
	Game.stage = 60
	Game.best = 60
	Game.peak = 60
	Game.rank = 5
	Game.peak_rank = 5
	Game.levels.atk = 200
	Game.gold = 1e6
	Game.jade = 77.0
	Game.gear = {"arme_2": {"l": 3, "n": 1}}
	var b := Game.be_reborn()
	check(b == Game.braises_for(60) and Game.stage == 1 and Game.best == 1 and Game.levels.atk == 0 and Game.rank == 0 and Game.purse == Big.ZERO, "renaissance : %d braises, tout repart" % b)
	check(Game.jade == 77.0 and Game.gear.arme_2.l == 3 and Game.spell_unlocked("soleil") and Game.trained("rec"), "objets, jade et pouvoirs gardés")
	check(Game.be_reborn() == 0, "pas deux renaissances de suite")
	a = Game.attack_l()
	check(Game.buy_perk("atk") and is_equal_approx(Game.attack_l() - a, Big.of(1.5)) and Game.braises == b - 1, "braise dépensée : attaque x1,5")
	Game.braises = 100
	Game.buy_perk("elan")
	Game.buy_perk("elan")
	check(Game.start_stage() == 11, "élan : départ à l'étape 11")
	Game.best = 1
	Game.stage = 1
	var j := Game.jade
	Game.next_stage()
	check(not Game.fresh and Game.jade == j, "pas de jade pour une étape déjà connue")
	# tour
	Game.trial = "tour"
	Game.trial_level.tour = 10
	check(Game.fight_stage() == 10 + Data.TOWER and Game.can_enter("tour"), "tour : étage 10")
	var br := Game.braises
	check(Game.climb() == [105, 2] and Game.trial_level.tour == 11 and Game.braises == br + 2, "étage 10 : 105 jade et 2 braises")
	Game.trial = ""
	# missions et succès
	_fresh()
	Game.new_day()
	var l := Game.missions()
	check(l.size() == 5 and l == Game.missions(), "cinq missions, stables dans la journée")
	check(Game.claim_mission(l[0]) == 0, "mission inachevée non payée")
	for k: String in l:
		Game.count(k, Data.MISSIONS[k].n)
	var won := 0
	for k: String in l:
		won += Game.claim_mission(k) + Game.claim_mission(k)
	won += Game.claim_mission("all") + Game.claim_mission("all")
	check(won == 5 * Data.MISSION_JADE + Data.MISSIONS_ALL, "missions payées une fois : %d jade" % won)
	Game.day = "2000-01-01"
	Game.new_day()
	check(Game.today.values().max() == 0 and not Game.today_done.all, "missions remises à zéro le lendemain")
	Game.stats.kill = 1200
	check(Game.claim_feat("kill") == 50 and Game.claim_feat("kill") == 100 and Game.claim_feat("kill") == 0, "succès : deux paliers, puis attente")
	Game.feats.kill = 6
	check(Game.feat_goal("kill") == 200000, "succès sans fin : le dernier palier double")
	Game.feats.skin = 5
	check(Game.feat_goal("skin") == 0 and not Game.feat_ready("skin"), "succès fini")
	# sauvegarde des nouveautés
	var had := FileAccess.get_file_as_string(Game.SAVE) if FileAccess.file_exists(Game.SAVE) else ""
	Game.save_enabled = true
	Game.peak = 80
	Game.peak_level = 40
	Game.braises = 12
	Game.perks.or = 3
	Game.talents = {"1_0": 4}
	Game.loadout = ["soleil", "", "feu", "eau", "lune", "ombre"]
	Game.trial_level.tour = 23
	Game.save_game()
	_fresh()
	Game.load_game()
	check(Game.peak == 80 and Game.braises == 12 and Game.perks.or == 3 and Game.talents == {"1_0": 4} and Game.loadout == ["soleil", "", "feu", "eau", "lune", "ombre"] and Game.trial_level.tour == 23 and Game.feats.kill == 6 and typeof(Game.braises) == TYPE_INT, "nouveautés relues")
	var f := FileAccess.open(Game.SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"v": 3, "purse": 9.0, "stage": 30, "best": 30, "level": 25, "rank": 3, "quest": 14, "loadout": ["feu", "feu", "zzz", 4, null], "talents": {"9_9": 4, "x": 1, "0_1": 99}, "feats": {"zzz": 1}, "perks": {"atk": -4}, "time": Game.now()}))
	f.close()
	_fresh()
	Game.load_game()
	check(Game.quest == 16 and Game.peak == 30 and Game.peak_level == 25 and Game.loadout == ["feu", "", "", "", "", ""] and Game.perks.atk == 0 and Game.feats.is_empty(), "sauvegarde de la version 3 : quête décalée, valeurs folles écartées")
	Game.save_enabled = false
	DirAccess.remove_absolute(Game.SAVE)
	if had != "":
		f = FileAccess.open(Game.SAVE, FileAccess.WRITE)
		f.store_string(had)
		f.close()
	_fresh()


## Des milliers d'étapes, sans affichage : même joueur, sans équipement ni jade. Mesure le rythme et cherche les murs.
## again : renaît quand une étape résiste plus de tant de secondes ; 0 pour jamais.
func _endless(goal: int, again: float) -> void:
	var t := 0.0
	var worst := 0.0
	var since := 0.0
	var ranks := ""
	while Game.peak < goal and since < 24.0 * 3600.0:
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
		for i in 3:
			for k in [4, 3, 2, 1, 0]:
				while Game.learn("%d_%d" % [i, k]):
					pass
		# renaître quand l'étape résiste, si cela rapporte assez
		if again > 0.0 and since > again and Game.can_be_reborn() and Game.braises_for(Game.best) * 2 > Game.braises_spent():
			Game.be_reborn()
			since = 0.0
			while true:
				var l := ["elan", "xp", "or", "hp", "atk"]
				l.sort_custom(func(x: String, y: String) -> bool: return Game.perk_cost(x) < Game.perk_cost(y))
				if not Game.buy_perk(l[0]):
					break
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
			var record := Game.best > Game.peak
			Game.peak = maxi(Game.peak, Game.best)
			worst = maxf(worst, since + dt)
			since = 0.0
			if record and Game.stage in [10, 20, 30, 50, 60, 75, 100, 150, 200, 300, 500, 1000, 2000, 5000, 10000]:
				ranks += "\n  étape %d : %.1f h, niveau %d, rang %d, coup %s, plus longue attente %.0f min, %d renaissances" % [Game.stage, (t + dt) / 3600.0, Game.level, Game.rank, Big.text(hit), worst / 60.0, Game.births]
				worst = 0.0
		else:
			since += dt
		t += dt
	check(Game.peak >= goal and is_finite(Game.purse) and is_finite(Game.attack_l()), "infini : étape %d%s" % [Game.peak, ranks])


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
		await _new_panels(ui)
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


func _button(ui: Ui, t: String) -> Button:
	for b: Button in ui.sheet.body.find_children("*", "Button", true, false):     # sans les onglets
		if b.is_visible_in_tree() and b.text.begins_with(t):
			return b
	return null


## Pouvoirs, talents, renaissance, missions, tour, pouvoir propre : au doigt, dans les deux sens de l'écran.
func _new_panels(ui: Ui) -> void:
	Game.peak = 80
	Game.peak_level = 90
	Game.talents = {}
	Game.loadout = ["", "", "", "", "", ""]
	var out := 0
	for id: String in Data.SPELLS:
		ui.sheet.spell = id
		ui.sheet.open("techniques")
		await _frames(3)
		for b: Control in ui.sheet.find_children("*", "Button", true, false):
			out += int(b.is_visible_in_tree() and (b.get_global_rect().position.x < 0.0 or b.get_global_rect().end.x > ui.size.x + 0.5))
	check(out == 0, "fiches des pouvoirs dans l'écran")
	ui.sheet.spell = "tornade"
	ui.sheet.rebuild()
	await _frames(3)
	await _tap(_button(ui, "Équiper"))
	check(Game.loadout.has("tornade"), "pouvoir équipé au toucher")
	await _tap(_button(ui, "Retirer"))
	check(not Game.loadout.has("tornade"), "pouvoir retiré au toucher")
	Game.equip_spell("feu", 0)
	for id: String in ["talents", "renaissance", "missions", "royaume"]:
		ui.sheet.open(id)
		await _frames(4)
		for b: Control in ui.sheet.find_children("*", "Button", true, false):
			out += int(b.is_visible_in_tree() and (b.get_global_rect().position.x < 0.0 or b.get_global_rect().end.x > ui.size.x + 0.5))
	check(out == 0, "talents, renaissance, missions, royaume dans l'écran")
	ui.sheet.node = "0_0"
	ui.sheet.open("talents")
	await _frames(4)
	await _tap(_button(ui, "Apprendre"))
	check(Game.talent("0_0") == 1, "talent appris au toucher")
	var j := Game.jade
	Game.today[Game.missions()[0]] = 99999
	Game.today_done[Game.missions()[0]] = false
	ui.sheet.open("missions")
	await _frames(4)
	await _tap(_button(ui, "%d jade" % Data.MISSION_JADE))
	check(Game.jade == j + Data.MISSION_JADE, "mission encaissée au toucher")
	ui.sheet.open("royaume")
	await _frames(4)
	await _tap(_button(ui, "Monter"))
	await _frames(4)
	check(Game.trial == "tour" and ui.battle.boss != null and not ui.sheet.visible, "entrée dans la tour")
	ui.battle.hero.hp = 1.0
	var f: int = Game.trial_level.tour
	ui.battle.sign_cd = 0.0
	var au := Game.auto
	Game.auto = false
	await _tap(ui.own)
	check(ui.battle.sign_cd > 1.0, "pouvoir propre au toucher")
	Game.auto = au
	ui.battle.boss.hp = -1e9 if ui.battle.boss.hp < 0.0 else 0.0
	Game.levels.atk = 3000
	for i in 400:
		await _frames(1)
		if Game.trial_level.tour > f:
			break
	check(Game.trial_level.tour > f, "étage gagné : %d" % Game.trial_level.tour)
	Game.levels.hp = 0
	Game.levels.atk = 1
	for i in 6000:
		await _frames(1)
		if Game.trial == "":
			break
	check(Game.trial == "", "sortie de la tour")
	Game.best = 80
	Game.stage = 80
	Game.perks = {"atk": 0, "hp": 0, "or": 0, "xp": 0, "elan": 0}
	await _frames(30)
	ui.sheet.open("renaissance")
	await _frames(4)
	var n := Game.births
	await _tap(_button(ui, "Renaître"))
	check(Game.births == n and Game.best == 80, "la renaissance demande une confirmation")
	await _tap(_button(ui, "Toucher encore"))
	check(Game.births == n + 1 and Game.best < 80 and Game.braises > 0, "renaissance au toucher : étape %d, %d braises" % [Game.stage, Game.braises])
	Game.gold = 1000.0
	await _tap(ui.popup)
	await _frames(10)
	check(ui.popup == null, "annonce fermée au toucher")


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
