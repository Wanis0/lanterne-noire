extends Node
## Partie automatique accélérée : mesure le rythme et contrôle les règles.
## godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- regles | ecran | surprises | betes | paysages | bestiaire | mondes | fete | recit | guide | absence [ÉTAPE] | infini 400 | jours 60 14 (minutes par jour, jours) | cadence 1.5 | jian 240 | jian 90 30

func check(ok: bool, what: String) -> void:
	print("%s %s" % ["ok   " if ok else "ÉCHEC", what])


func _fresh() -> void:
	Game.save_enabled = false
	Game.offline = {}
	for k: String in Game.KEYS:
		Game.set(k, _start[k].duplicate(true) if _start[k] is Dictionary or _start[k] is Array else _start[k])
	Game.trial = ""
	Game._compte_etoiles()               # une vraie partie a pu être lue au lancement


var _start := {}


func _ready() -> void:
	Guide.libre = true
	var a := Array(OS.get_cmdline_user_args())
	var chibi := a.has("chibi")           # monstres en gros pixels, plus petits
	a.erase("chibi")
	var g: Node = load("res://scripts/game.gd").new()      # état neuf, sans lire la sauvegarde
	for k: String in Game.KEYS:
		_start[k] = g.get(k)
	g.free()
	Game.jour_force = 21000 - 21003 % 7 + 2    # un mercredi : pas de fête, sauf dans son propre essai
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
	if a[0] == "jours":
		Guide.libre = a.has("libre")       # « libre » à la fin : tout ouvert dès le départ
		a.erase("libre")
		if a.size() > 3 and a[3] != "-":   # reprend une partie écrite par un autre test
			var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[3]))
			d.time = Game.now()
			Game.restore(d)
			print("reprise : étape %s, débloqué jusqu'à %d, %s, niveau %d, tour %d, force %.2f" % [Game.etale, Game.acquis, Game.levels, Game.level, Game.trial_level.tour, Game.pace()])
		_days(float(a[1]), int(a[2]))
		if a.size() > 4:
			var f := FileAccess.open(a[4], FileAccess.WRITE)
			f.store_string(JSON.stringify(Game._state()))
			f.close()
		get_tree().quit()
		return
	if a[0] == "cadence":
		await _cadence(float(a[1]))
		get_tree().quit()
		return
	if a[0] == "absence":
		await _away(int(a[1]) if a.size() > 1 else 31)
		get_tree().quit()
		return
	if a[0] == "mondes":
		await _mondes()
		get_tree().quit()
		return
	if a[0] == "bestiaire":
		await _bestiaire()
		get_tree().quit()
		return
	if a[0] == "fete":
		await _fete()
		get_tree().quit()
		return
	if a[0] == "guide":
		await _guide()
		get_tree().quit()
		return
	if a[0] == "recit":
		await _recit()
		get_tree().quit()
		return
	if a[0] == "surprises":
		await _surprises()
		get_tree().quit()
		return
	if a[0] == "betes":
		await _betes()
		get_tree().quit()
		return
	if a[0] == "paysages":
		await _paysages()
		get_tree().quit()
		return
	if a[0] == "ecran":
		await _screen()
		get_tree().quit()
		return
	if a[0] == "suite":                  # suite FICHIER SECONDES : une partie écrite par « jours », jouée en vrai
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[1]))
		d.time = Game.now()
		Game.restore(d)
		print("reprise à l'étape %d, force %.2f" % [Game.best, Game.pace()])
		a = [Game.weapon, a[2]]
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
	print("%s :%s | étape %d à %ds, niveau %d, rang %d, tenue %s, coup %s, arme %d, quête %d, boss manqués %d, épreuves gagnées %d, %s" % [a[0], out, Game.stage, t, Game.level, Game.rank, Game.skin, Big.text(Game.best_hit), Game.lame_level(Game.weapon), Game.quest, fails[0], trials[0], Game.levels])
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
	_spend()
	if Game.expe.is_empty() and not Game.expe_free().is_empty():
		Game.send("source", Game.expe_free()[0])
	if fmod(t, 40.0) < 0.5:
		for id: String in Data.TRIALS:
			b.start_trial(id)
	if Game.farming and fmod(t, 20.0) < 0.5:
		b.retry_boss()


## Tout ce qu'un joueur appliqué réclame et dépense, hors entraînement.
func _spend() -> void:
	Game.claim_quest()
	Game.rank_up()
	while Guide.ouvert("heros") and Game.can_hone(Game.weapon):
		Game.hone(Game.weapon)
	for id: String in Data.SKINS:
		if Guide.ouvert("tenues") and Game.skin_ready(id):
			Game.take_skin(id)
	for id: String in Data.COMPAGNONS:
		if Guide.ouvert("compagnons") and Game.ami_ready(id):
			Game.adopt(id)
	if Guide.ouvert("invocation") and Game.jade >= 100.0:
		Game.summon("gear" if Game.stats.draw_gear <= Game.stats.draw_skill * 2 else "skill", 10)
		Game.fuse_all()
		for s: String in Data.GEAR:
			Game.wear(s, Game.best_gear(s))
		for k: String in Game.gear:
			Game.forge(k)
		for k: String in Game.skills:
			Game.train_skill(k)
	for i in 3 if Guide.ouvert("talents") else 0:
		while Game.learn("%d_%d" % [i, clampi(range(5).filter(func(k: int) -> bool: return Game.can_learn("%d_%d" % [i, k])).max() if range(5).any(func(k: int) -> bool: return Game.can_learn("%d_%d" % [i, k])) else 0, 0, 4)]):
			pass
	for id: String in Game.runes:
		Game.carve(id)
		if not Game.socket.has(id) and Game.socket.has(""):
			Game.set_rune(id, Game.socket.find(""))
	if not Guide.ouvert("missions"):
		return
	for m: String in Game.missions() + ["all"]:
		Game.claim_mission(m)
	for m: String in Data.FEATS:
		Game.claim_feat(m)


## Des journées entières sans afficher le combat : trois séances par jour, « minutes » en tout, et l'absence entre elles.
## La cadence des combats vient de « cadence » ; le reste est le vrai code du jeu.
func _days(minutes: float, days: int) -> void:
	var on := 0.0                        # secondes jouées
	var stuck := 0.0
	var fights := 0.0
	var seen_ := {}
	var line := ""
	var waits := 0.0
	for d in days:
		Game.day = ""
		Game.new_day()
		Game.claim_day()
		for id: String in Data.TRIALS:
			for i in Data.TRIES:
				Game.trial = id
				if Game.boss_fight() > 0.0:
					Game.win_trial()
				Game.trial = ""
		Game.add_jade(120.0)               # deux expéditions à la source
		for part in 3:
			var left := minutes * 20.0
			while left > 0.0:
				if fmod(on, 15.0) < 5.0:
					Game._invest()
					_spend()
					_tower()
				var rate := minf(6.5, 2.8 * pow(Game.pace(), 0.55))
				Game._slay(rate * 5.0)
				Game.today.kill += int(rate * 5.0)
				Game.kills += int(rate * 5.0)
				Game.count("cast", 3)
				if fmod(on, 25.0) < 5.0:
					Game.count("elite")
					Game.count("sign")
					Game.jade += Data.ELITE_JADE
					Game.gift("fer", Data.FER.elite)
					Game.gift("or", 9.0)
					if Game.rune_open(0) and randf() < Data.ELITE_RUNE:
						Game.gift("rune", 1.0)
				if fmod(on, 90.0) < 5.0:
					Game.open_chest(true)
				on += 5.0
				left -= 5.0
				stuck += 5.0
				fights -= 5.0
				if Game.kills >= Data.KILLS_PER_STAGE and fights <= 0.0:
					var f := Game.boss_fight()
					if f > 0.0:
						Game._slay(12.0)
						Game.count("boss")
						Game.gift("fer", Data.FER.boss)
						on += f + 2.0
						left -= f + 2.0
						Game._advance()
						waits = maxf(waits, stuck)
						stuck = 0.0
					else:
						fights = 30.0
				_mark(seen_, d, on)
				if Game.can_be_reborn() and stuck > 900.0 and Game.braises_for(Game.best) * 2 > Game.braises_spent():
					line += " [renaissance à %d, +%d]" % [Game.best, Game.braises_for(Game.best)]
					Game.be_reborn()
					stuck = 0.0
				while true:
					var l := ["elan", "xp", "or", "hp", "atk"]
					l.sort_custom(func(x: String, y: String) -> bool: return Game.perk_cost(x) < Game.perk_cost(y))
					if not Game.buy_perk(l[0]):
						break
			var was := Game.best
			var force := Game.pace()
			Game.vigil((24.0 * 3600.0 - minutes * 60.0) / 3.0)
			_mark(seen_, d + 1, on)
			line += " %d>%d" % [was, Game.best]
			if part == 2 or d == 0:
				print("jour %2d.%d : étape %d (record %d), niveau %d, rang %d, arme %d, pouvoirs %d, persos %d, tour %d, attente max %d min, force %.2f |%s" % [d + 1, part + 1, Game.best, Game.peak, Game.level, Game.rank, Game.lame_level(Game.weapon), Game.known().size(), Game.skins.size(), Game.trial_level.tour, waits / 60.0, force, line])
				waits = 0.0
				line = ""
	print(seen_)


func _tower() -> void:
	for i in 5:
		Game.trial = "tour"
		if Game.boss_fight() > 0.0:
			Game.climb()
		Game.trial = ""


func _mark(s: Dictionary, d: int, on: float) -> void:
	for e: int in [2, 4, 7, 11, 16, 21, 31, 41, 61, 81, 100, 125, 150, 200, 300, 500]:
		if Game.peak >= e and not s.has(e):
			s[e] = "%d min" % (on / 60.0) if on < 7200.0 else "j%d (%.1f h)" % [d + 1, on / 3600.0]


## Vrai combat à force donnée (vies de monstre ôtées par seconde, voir Game.pace) : monstres vaincus par seconde.
## Sert à caler le joueur simulé de « jours ».
func _cadence(force: float) -> void:
	Game.peak = 30
	Game.stage = 30
	Game.best = 30
	Game.farming = true
	Game.levels.spd = 15
	Game.levels.crit = 30
	Game.levels.hp = 900
	Game.levels.atk = 1
	while Game.pace() < force:
		Game.levels.atk += 1
	add_child(load("res://scenes/main.tscn").instantiate())
	await _frames(240)
	var k: int = Game.stats.kill
	var p := Game.purse
	await _frames(1350)
	var n := int(Game.stats.kill) - k
	print("force %.2f : %.2f monstres par seconde, or de %.2f monstres par seconde" % [Game.pace(), n / 45.0, Big.val(Big.add(Game.purse, Big.ZERO) - Game.foe_gold_l()) / 45.0])


func _until(f: Callable, n: int) -> bool:
	for i in n:
		if f.call():
			return true
		await get_tree().process_frame
	return f.call()


## Une partie d'étape « s » bien menée, laissée seule plus ou moins longtemps, puis reprise en vrai.
func _away(s: int) -> void:
	for h: float in [0.25, 1.0, 8.0, 24.0]:
		_fresh()
		Game.stage = s
		Game.best = s
		Game.peak = s
		Game.level = maxi(1, int(s * 0.7))
		Game.peak_level = Game.level
		Game.rank = Game.level / 10
		for id: String in ["atk", "hp"]:
			Game.levels[id] = int(s * 4.5)
		Game.levels.spd = mini(50, s * 2)
		Game.levels.crit = mini(100, s * 2)
		Game.levels.rec = mini(60, s * 2)
		Game.gold = 500.0
		Game.today.kill = 7
		var t := Time.get_ticks_msec()
		Game.vigil(h * 3600.0)
		var o := Game.offline
		print("%5.2f h : étape %d à %d, niveau %d à %d, rang +%d, attaque +%d, vie +%d, or trouvé %s, jade +%d, arrêté %s, calcul %d ms" % [h, o.stage[0], o.stage[1], o.level[0], o.level[1], o.rank[1] - o.rank[0], o.atk, o.hp, Big.text(o.gold), o.jade, o.stuck, Time.get_ticks_msec() - t])
		check(Game.best >= s and Game.gold >= 500.0 and Game.today.kill == 7 and Game.today.buy == 0 and Game.stats.kill > 0, "absence rejouée, or et missions du joueur intacts")
	Game.farming = false
	var m: Control = load("res://scenes/main.tscn").instantiate()
	add_child(m)
	var at := Game.best
	var lost := []
	m.battle.boss_ended.connect(func(won: bool) -> void:
		if not won:
			lost.append(Game.stage))
	await _until(func() -> bool: return Game.best >= at + 1 or not lost.is_empty(), 6000)
	print("reprise en vrai : étape %d à %d, gardiens manqués %s" % [at, Game.best, lost])
	# téléphone en veille, jeu resté ouvert
	m.ui.sheet.open("equipement")
	m.battle.start_trial("tour")
	await _frames(10)
	Game.seen = Game.now() - 7200.0
	await _frames(5)
	check(m.ui.sheet.current == "absence" and Game.trial == "" and absf(Game.offline.time - 7200.0) < 5.0, "retour de veille : bilan affiché, combat repris à l'étape %d" % Game.stage)
	await _frames(4)
	await _tap(m.ui.sheet.extra.get_child(0))
	check(m.ui.sheet.current == "" and Game.offline.is_empty(), "bilan refermé")
	Game.options.veille = false
	at = Game.best
	Game.seen = Game.now() - 7200.0
	await _frames(5)
	check(Game.best == at and Big.val(Game.offline.gold) > 0.0, "option coupée : de l'or, mais pas d'étape")


## Élites, coffres, runes et colosse dans un vrai combat.
## Le geste de chaque monstre et l'attaque de chaque gardien, joués face au héros.
func _betes() -> void:
	Game.peak = 100
	Game.stage = 10
	Game.auto = false
	Game.levels.hp = 45
	Game.loadout = ["", "", "", "", "", ""]
	add_child(load("res://scenes/main.tscn").instantiate())
	var b: Battle = get_child(0).battle
	for k: String in Data.ENEMIES:
		for s: String in ["fin_%s_walk", "fin_%s_attack", "%s_walk", "%s_attack"]:
			if not ResourceLoader.exists("res://assets/sprites/%s.png" % (s % k)):
				check(false, "planche %s" % (s % k))
	var vides := Data.CHAPTERS.filter(func(c: Dictionary) -> bool: return (c.mobs + c.boss).any(func(k: String) -> bool: return not Data.ENEMIES.has(k) or not Fins.T.has(k)))
	check(vides.is_empty(), "monstres de chaque paysage connus")
	var gardiens := {}
	for i in range(1, 51):
		gardiens[Data.guardian(i * Data.GUARD_EVERY)] = 1
	check(gardiens.keys().all(func(k: String) -> bool: return Data.ATTAQUES.has(k)) and gardiens.size() == Data.ATTAQUES.size(), "les %d gardiens se relaient, chacun son attaque" % gardiens.size())
	for boss: bool in [false, true]:
		for k: String in Data.ATTAQUES if boss else Data.ENEMIES:
			if not boss and not Data.ENEMIES[k].has("acte"):
				continue
			for e in b.enemies:
				e.dead = true
			b.boss = null
			b.betes.tirs.clear()
			b.betes.cri.s = ""
			b.hero.position = Vector2(0, 560)
			b.hero.hp = 1.0
			var e := b._place(k, b.hero.position + Vector2(95 if boss else 130, 30), 1.0, 1e8)
			e.acte_t = 0.4
			if boss:
				e.boss = true
				b.boss = e
				b.boss_time = 99.0
			var acte: String = Data.ENEMIES[k].get("acte", "")
			var vu := false
			var mal := false
			for i in 260:
				b.spawn_t = 9.0
				b.pause = 9.0
				b.boss_time = 99.0
				b.busy = 1.0 if acte != "double" else 0.0
				await get_tree().process_frame
				vu = vu or (b.betes.cri.s == Data.ATTAQUES[k].name if boss else e.elan_t > 0.0 or not b.betes.tirs.is_empty() or e.pierre > 0.0 or e.geste > 0.0 or b.betes.venin > 0)
				mal = mal or b.hero.hp < 0.999
				if acte == "double" and i == 20:
					e.hp = 1e-9
				if acte == "double" and b.alive().filter(func(m: Actor) -> bool: return m.copie).size() == 2:
					vu = true
				if (acte == "double" or b.hero.hp < 0.5) and vu:
					break
			check(vu and (mal or acte in ["double", "pierre"]), "%s : %s" % [Data.ENEMIES[k].name, Data.ATTAQUES[k].name if boss else acte])


func _surprises() -> void:
	Game.peak = 100
	Game.stage = 10
	Game.best = 10
	Game.farming = true
	Game.levels.atk = 60
	Game.levels.hp = 90
	add_child(load("res://scenes/main.tscn").instantiate())
	var b: Battle = get_child(0).battle
	b.elite_t = 9999.0
	b.chest_t = 9999.0
	await _frames(60)
	for t: String in Data.ELITES:
		var e := b._place("loup", b.hero.position + Vector2(90, 20), 1.0, 1.0)
		b.crown(e, t)
		var n: int = Game.stats.elite
		var ok: bool = await _until(func() -> bool: return int(Game.stats.elite) > n, 1500)
		check(ok, "élite %s vaincue" % Data.ELITES[t].name)
	var e := b._place("loup", b.hero.position + Vector2(900, 0), 1.0, 1e9)
	b.crown(e, "dore")
	e.life = 1.0
	var n: int = Game.stats.elite
	await _until(func() -> bool: return not is_instance_valid(e) or e.dead, 120)
	check(int(Game.stats.elite) == n, "monstre doré enfui, rien gagné")
	var got := []
	b.chest_opened.connect(func(g: Array, touched: bool) -> void: got.append([g, touched]))
	b.drop_chest(b.hero.position + Vector2(60, 40))
	check(not b.tap(Vector2(-500, 0)) and b.tap(b.world.position + b.chest.position) and not b.tap(b.world.position + b.chest.position) and got.size() == 1 and got[0][1], "coffre ouvert au doigt, une fois : %s" % got[0][0][1])
	await _until(func() -> bool: return not is_instance_valid(b.chest), 200)
	b.drop_chest(b.hero.position)
	await _until(func() -> bool: return got.size() == 2, 400)
	check(got.size() == 2 and not got[1][1], "coffre ouvert tout seul")
	# chaque compagnon suit le héros et attaque ; la grue soigne
	Game.auto = false
	for id: String in Data.COMPAGNONS:
		Game.amis[id] = {"l": 1, "x": 0}
		Game.call_ami(id)
		await _frames(8)
		var c: Ami = b.compagnon
		c.cool = 999.0
		for o in b.alive():
			b._kill(o, false)
		b.spawn_t = 999.0
		b.hero.cool = 999.0
		b.hero.hp = b.hero.hp_max
		var target := b._place("loup", b.hero.position + Vector2(95, 10), 1.0, 1e9)
		target.speed = 0.0
		target.hp_max = target.hp
		c.cool = 0.0
		var hit: bool = await _until(func() -> bool:
			b.hero.cool = 999.0
			b.spawn_t = 999.0
			return target.hp < target.hp_max, 240)
		var close: bool = await _until(func() -> bool:
			c.cool = 999.0
			b.hero.cool = 999.0
			return c.prey == null and c.position.distance_to(b.hero.position) < 70.0, 120)
		check(hit and close and c.visible, "%s : touche sa cible et revient" % Data.COMPAGNONS[id].name)
		target.hp = 0.0
		b._kill(target, false)
	Game.call_ami("grue")
	await _frames(4)
	b.hero.hp = b.hero.hp_max * 0.3
	b.compagnon.cool = 0.0
	await _frames(3)
	check(b.hero.hp > b.hero.hp_max * 0.37, "la grue soigne")
	Game.call_ami("")
	await _frames(3)
	check(not b.compagnon.visible, "compagnon renvoyé : il disparaît")
	Game.auto = true
	b.hero.cool = 0.0
	b.spawn_t = 0.0
	# chaque rune tourne sans erreur ; phénix sauve d'un coup mortel
	for i in 2:
		for k in 6:
			var id: String = Data.RUNES.keys()[i * 6 + k]
			Game.runes[id] = {"l": 10, "n": 0}
			Game.set_rune(id, k)
		await _frames(900)
	Game.set_rune("phenix", 0)
	Game.stage = 60                      # la récupération ne couvre plus les coups
	b.rune_t.phenix = 0.0
	b._place("loup", b.hero.position, 1.0, 1e12)
	Game.drop_rune("miroir")
	await _until(func() -> bool:
		b.hero.hp = 1e-9
		return b.rune_t.phenix > 0.0, 900)
	check(b.rune_t.phenix > 0.0 and not b.hero.dead, "rune du phénix")
	Game.stage = 10
	# colosse
	var out := []
	b.colosse_ended.connect(func(r: Dictionary) -> void: out.append(r))
	Game.levels.hp = 400
	Game.levels.atk = 200
	Game.team_boss = 2
	await _until(func() -> bool: return b.respawn <= 0.0 and b.boss == null, 300)
	b.start_trial("colosse")
	await _until(func() -> bool: return b.boss != null, 60)
	check(b.boss != null and b.boss.colosse and Game.active_team() == 2 and b.boss_max == Data.COLOSSE_TIME, "colosse : %s, une minute, équipe III" % Data.ENEMIES[b.boss.kind].name)
	await _until(func() -> bool: return not out.is_empty(), 2400)
	check(out.size() == 1 and out[0].bars > 0 and Game.trial == "" and Game.active_team() == 0 and b.boss == null, "colosse : %d barres, %s" % [out[0].bars, out[0]])
	# le défi du silence retient les pouvoirs
	Game.defi = "muet"
	await _frames(60)
	n = Game.stats.cast + Game.stats.sign
	await _frames(600)
	check(Game.stats.cast + Game.stats.sign == n, "silence : aucun pouvoir lancé")


## Chaque pouvoir lancé une fois sur douze monstres, puis sur un gardien : dégâts en multiples de l'attaque.
func _powers(a: Array) -> void:
	Game.options.chiffres = false
	Game.auto = false
	Game.peak = 240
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
	check(Game.best >= 6 and Game.levels.spd >= 5 and Game.weapon == "baton" and Game.gold >= 50.0 and Game.skins == {"voyage": 1}, "ancienne sauvegarde reprise")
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
	Game.fiches = {}                     # les étoiles du bestiaire s'ajoutent aux mêmes bonus
	Game.etoiles = 0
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
	# compagnons : condition, effet, amitié, friandise
	check(not Game.adopt("chat") and not Game.adopt("grue") and Game.ami == "", "compagnon refusé sans la condition")
	Game.peak = 5
	Game.stats.elite = 15
	Game.jade = 850.0
	atk = Game.attack_l()
	var cr := Game.crit_chance()
	check(Game.adopt("grue") and Game.jade == 50.0 and Game.adopt("renard") and is_equal_approx(Game.attack_l() - atk, Big.of(1.42 / 1.12)) and is_equal_approx(Game.boost("rec"), 0.004), "compagnons adoptés : attaque +30 %, la grue garde 20 %")
	check(Game.adopt("chat") and not Game.adopt("chat") and Game.ami == "chat" and is_equal_approx(Game.crit_chance() - cr, 0.05), "chat adopté : critique +5 %")
	var up := []
	Game.bonded.connect(func(id: String) -> void: up.append(id))
	Game.bond(59)
	check(Game.ami_level("chat") == 1, "amitié : pas encore")
	Game.bond(122)
	check(Game.amis.chat == {"l": 3, "x": 1} and up == ["chat"], "amitié : deux niveaux d'un coup, le reste gardé")
	check(not Game.treat_ami("chat"), "friandise trop chère")
	Game.jade = 180.0
	check(Game.treat_ami("chat") and Game.jade == 0.0 and Game.amis.chat.l == 4 and is_equal_approx(Game.ami_value("chat", "crit"), 0.065), "friandise payée une fois")
	Game.bond(10_000_000)
	check(Game.amis.chat == {"l": Data.AMI_MAX, "x": 0}, "amitié : s'arrête au niveau %d" % Data.AMI_MAX)
	Game.call_ami("dragon")
	check(Game.ami == "chat", "compagnon inconnu non appelé")
	Game.call_ami("")
	Game.bond(500)
	check(Game.ami == "" and Game.amis.renard.x == 0 and is_equal_approx(Game.boost("crit"), 0.195 * 0.2), "compagnon renvoyé : il garde 20 %")
	var held: Dictionary = Game.amis.duplicate(true)
	Game.ami = "renard"
	Game.save_game()
	var code := Game.to_code()
	Game.amis = {}
	Game.ami = ""
	var read := Game.from_code(code)
	read.amis["zzz"] = {"l": 4}
	read.amis["panda"] = 7
	read.amis["grue"] = {"l": 9999.0, "x": -3}
	Game.restore(read)
	check(Game.amis.size() == held.size() and Game.amis.chat == held.chat and Game.amis.grue == {"l": Data.AMI_MAX, "x": 0} and Game.ami == "renard", "compagnons relus, valeurs folles écartées")
	Game.amis = {}
	Game.ami = ""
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
	var manque := []
	for w: String in Data.WEAPONS:
		for id: String in Data.SKINS:
			for a_: String in Battle.HERO_ANIMS:
				if not ResourceLoader.exists("res://assets/sprites/corps_%s_%s.png" % [id, a_]) or Poses.MAINS[id][a_].size() != Battle.HERO_ANIMS[a_]:
					manque.append([id, a_])
		for f_ in range(1, 6):
			for a_: String in Battle.HERO_ANIMS:
				if not ResourceLoader.exists("res://assets/sprites/lame_%s%d_%s.png" % [w, f_, a_]):
					manque.append([w, f_, a_])
			if not ResourceLoader.exists("res://assets/ui/arme_%s%d.png" % [w, f_]):
				manque.append([w, f_])
		if not (Planches.T.has(Data.WEAPONS[w].get("fx", "coup_" + w)) and Son.BRUITS.has("coup_" + w)):
			manque.append(w)
	check(manque.is_empty() and Data.WEAPONS.size() == 8 and Data.SKINS.size() == 27, "chaque personnage a ses gestes avec chaque arme %s" % [manque.slice(0, 5)])
	check(Data.SIGNATURES.keys() == Data.SKINS.keys(), "un pouvoir propre par personnage")
	_forge()
	_convertit()
	check(not Game.equip_spell("soleil", 0) and Game.loadout[0] == "feu", "pouvoir verrouillé refusé")
	Game.peak = 240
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
	Game.stage = 100
	Game.best = 100
	Game.peak = 100
	Game.rank = 5
	Game.peak_rank = 5
	Game.levels.atk = 200
	Game.gold = 1e6
	Game.jade = 77.0
	Game.gear = {"arme_2": {"l": 3, "n": 1}}
	var b := Game.be_reborn()
	check(b == Game.braises_for(100) and Game.stage == 1 and Game.best == 1 and Game.levels.atk == 0 and Game.rank == 0 and Game.purse == Big.ZERO, "renaissance : %d braises, tout repart" % b)
	check(Game.jade == 77.0 and Game.gear.arme_2.l == 3 and Game.spell_unlocked("blizzard") == false and Game.spell_unlocked("orage") and Game.trained("rec"), "objets, jade et pouvoirs gardés")
	check(Game.be_reborn() == 0, "pas deux renaissances de suite")
	a = Game.attack_l()
	check(Game.buy_perk("atk") and is_equal_approx(Game.attack_l() - a, Big.of(1.5)) and Game.braises == b - 1, "braise dépensée : attaque x1,5")
	Game.braises = 100
	Game.buy_perk("elan")
	Game.buy_perk("elan")
	check(Game.start_stage() == 21, "élan : départ à l'étape 21")
	Game.best = 1
	Game.stage = 1
	var j := Game.jade
	Game.next_stage()
	check(not Game.fresh and Game.jade == j, "pas de jade pour une étape déjà connue")
	# tour
	Game.trial = "tour"
	Game.trial_level.tour = 10
	check(Game.fight_stage() == 20 + Data.TOWER and Game.can_enter("tour"), "tour : étage 10")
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
	Game.feats.skin = 6
	check(Game.feat_goal("skin") == 0 and not Game.feat_ready("skin"), "succès fini")
	# sauvegarde des nouveautés
	var had := FileAccess.get_file_as_string(Game.SAVE) if FileAccess.file_exists(Game.SAVE) else ""
	Game.save_enabled = true
	Game.peak = 240
	Game.peak_level = 40
	Game.braises = 12
	Game.perks.or = 3
	Game.talents = {"1_0": 4}
	Game.loadout = ["soleil", "", "feu", "eau", "lune", "ombre"]
	Game.trial_level.tour = 23
	Game.save_game()
	_fresh()
	Game.load_game()
	check(Game.peak == 240 and Game.braises == 12 and Game.perks.or == 3 and Game.talents == {"1_0": 4} and Game.loadout == ["soleil", "", "feu", "eau", "lune", "ombre"] and Game.trial_level.tour == 23 and Game.feats.kill == 6 and typeof(Game.braises) == TYPE_INT, "nouveautés relues")
	var f := FileAccess.open(Game.SAVE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"v": 3, "purse": 9.0, "stage": 30, "best": 30, "level": 25, "rank": 3, "quest": 14, "loadout": ["feu", "feu", "zzz", 4, null], "talents": {"9_9": 4, "x": 1, "0_1": 99}, "feats": {"zzz": 1}, "perks": {"atk": -4}, "time": Game.now()}))
	f.close()
	_fresh()
	Game.load_game()
	check(not Game.socket.is_empty() and Game.spell_unlocked("dagues") and not Game.spell_unlocked("ronces") and Game.trained("rec"), "conversion : débloqué à l'ancienne étape 30, débloqué aujourd'hui")
	check(Game.quest == 18 and Game.teams[2] == Game.teams[0] and Game.acquis == 66 and Game.etale[0] == 30 and Game.peak == Game.best and Game.peak_level == 25 and Game.loadout == ["feu", "", "", "", "", ""] and Game.perks.atk == 0 and Game.feats.is_empty(), "sauvegarde de la version 3 : quête décalée, valeurs folles écartées")
	Game.save_enabled = false
	DirAccess.remove_absolute(Game.SAVE)
	if had != "":
		f = FileAccess.open(Game.SAVE, FileAccess.WRITE)
		f.store_string(had)
		f.close()
	_fresh()
	_rules_more()


## Expéditions, runes, élites, équipes, colosse, défis, copie de la partie.
func _rules_more() -> void:
	# équipes
	Game.peak = 240
	Game.use_team(1)
	Game.equip_spell("soleil", 0)
	check(Game.loadout[0] == "soleil" and Game.teams[0][0] == "feu", "équipes indépendantes")
	Game.team_boss = 0
	Game.guard = true
	check(Game.loadout[0] == "feu", "équipe des gardiens appelée devant un gardien")
	Game.guard = false
	check(Game.loadout[0] == "soleil", "équipe d'origine rendue")
	# runes
	_fresh()
	Game.gift("rune", 1.0)
	check(Game.runes.size() == 1 and not Game.set_rune(Game.runes.keys()[0], 0), "rune trouvée, place encore fermée")
	Game.peak = 28
	Game.runes = {"echo": {"l": 1, "n": 2}, "sang": {"l": 3, "n": 0}}
	check(Game.set_rune("echo", 0) and not Game.set_rune("sang", 2) and Game.set_rune("sang", 1) and is_equal_approx(Game.rune("echo"), 0.1) and Game.rune("orage") == 0.0, "runes posées, effets actifs")
	Game.set_rune("sang", 0)
	check(Game.socket.slice(0, 2) == ["sang", "echo"], "rune déjà posée : les places s'échangent")
	check(Game.carve("echo") and Game.runes.echo == {"l": 2, "n": 0} and not Game.carve("echo"), "rune gravée une fois")
	check(Data.RUNES.keys().all(func(id: String) -> bool: return not Game.rune_text(id, 1).contains("%s") and Game.rune_text(id, 1) != Game.rune_text(id, 10)), "douze runes décrites : %s" % Game.rune_text("sang", 1))
	# expéditions
	_fresh()
	check(not Game.send("source", "voyage"), "celui qu'on joue ne part pas")
	Game.skins = {"voyage": 1, "bambou": 1, "jade": 11, "renard": 1}
	check(Game.expe_slots() == 2 and Game.send("source", "jade") and not Game.send("source", "jade") and not Game.send("stele", "bambou") and Game.send("marche", "bambou") and not Game.send("source", "renard"), "deux départs, un par personnage")
	Game.wear_skin("jade")
	check(Game.skin == "voyage" and Game.welcome(0).is_empty(), "absent injouable, retour non payé avant l'heure")
	Game.expe[0].t = Game.now() - 1.0
	var j := Game.jade
	var got := Game.welcome(0)
	check(got.size() == 2 and Game.jade == j + 180.0 and Game.expe.size() == 1 and not Game.away("jade"), "retour payé une fois : %s (niveau 11, à l'aise)" % got[1])
	Game.recall(0)
	check(Game.expe.is_empty(), "rappel sans butin")
	# colosse
	_fresh()
	Game.new_day()
	check(Game.week() > 2900 and int(Game.colosse.week) == Game.week(), "semaine %d" % Game.week())
	Game.trial = "colosse"
	Game.bars = 11
	check(Game.fight_stage() == 120, "barre 12 : gardien de l'étape 120")
	var r := Game.end_colosse()
	check(r.jade == 110 and r.rune == 2 and r.braise == 2 and r.best and Game.trial == "" and Game.braises == 2, "colosse : 110 jade, 2 runes, 2 braises")
	Game.bars = 9
	check(Game.end_colosse().jade == 0 and Game.colosse.record == 11, "barres déjà brisées non repayées")
	Game.colosse.week -= 1
	Game.new_day()
	check(Game.colosse.bars == 0 and Game.colosse.record == 11, "nouvelle semaine, record gardé")
	# défis
	_fresh()
	Game.stage = 100
	Game.best = 100
	Game.peak = 100
	check(Game.start_defi("muet") == 0, "défi fermé avant la première renaissance")
	Game.births = 1
	Game.perks.elan = 4
	Game.skins.oni = 1
	var a := Game.attack_l()
	check(Game.start_defi("muet") > 0 and Game.stage == 1 and Game.class_count("feu") == 0 and not Game.usable("feu"), "défi du silence : aucun pouvoir")
	check(Game.start_defi("nu") == 0, "un défi à la fois")
	Game.best = 99
	Game.stage = 99
	Game.next_stage()
	check(Game.defi == "" and Game.defis.muet == 1 and Game.won_defi == "muet" and Game.defi_goal("muet") == 120 and is_equal_approx(Game.attack_l() - a, Big.of(1.4)), "défi réussi : attaque x1,4 pour toujours")
	Game.defi = "verre"
	a = Game.hp_l()
	Game.defi = ""
	check(is_equal_approx(Game.hp_l() - a, 1.0), "peau de verre : vie divisée par dix")
	Game.defi = "classe"
	check(Game.usable("feu") and not Game.usable("eau"), "voie unique : la classe du premier pouvoir")
	Game.defi = ""
	# pseudo
	check(not Game.rename("   ") and not Game.rename("漢字") and Game.rename(" Brume Pâle ") and Game.pseudo == "Brume Pâle", "pseudo nettoyé")
	var fits := true
	for x: String in Data.NAME_A:
		for y: String in Data.NAME_B:
			var z := "%s %s" % [x, y]
			fits = fits and (z.length() > Data.NAME_MAX or (Game.clean_name(z) == z and Style.width(z, "cerne") <= 96.0))
	check(fits, "pseudos au hasard écrits en entier")
	Game.played = 5000.0
	# copie de la partie
	Game.gold = 777.0
	Game.runes = {"echo": {"l": 2, "n": 1}}
	Game.socket[0] = "echo"
	Game.skins.bambou = 2
	Game.expe = [{"d": "source", "s": "bambou", "t": Game.now() + 500.0}]
	var code := Game.to_code()
	check(Game.from_code(code.left(40) + ("x" if code[40] != "x" else "y") + code.substr(41)).is_empty() and Game.from_code("bonjour").is_empty() and Game.from_code("").is_empty() and Game.from_code("LN1.AAAA." + "AAAA".md5_text().left(8)).is_empty(), "codes abîmés refusés")
	var d := Game.from_code(" " + code.insert(50, "\n") + "\n")
	var had := FileAccess.get_file_as_string(Game.SAVE) if FileAccess.file_exists(Game.SAVE) else ""
	_fresh()
	Game.save_enabled = true
	Game.jade = 5.0
	Game.gear = {"arme_3": {"l": 1, "n": 0}}
	Game.replace_with(d)
	check(is_equal_approx(Game.gold, 777.0) and Game.peak == 100 and Game.gear.is_empty() and Game.runes.echo.l == 2 and Game.socket[0] == "echo" and Game.away("bambou") and Game.defis.muet == 1 and Game.pseudo == "Brume Pâle" and Game.played == 5000.0 and Game.offline.is_empty(), "code de %d caractères relu en entier" % code.length())
	Game.take_back()
	check(Game.jade == 5.0 and Game.gear.has("arme_3") and Game.runes.is_empty() and not Game.has_before(), "partie d'avant la copie reprise")
	Game.save_enabled = false
	DirAccess.remove_absolute(Game.SAVE)
	if had != "":
		var f := FileAccess.open(Game.SAVE, FileAccess.WRITE)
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
		var dps := Game.pace()
		var rate := minf(2.2, dps * 2.0)
		var kills := Data.KILLS_PER_STAGE
		var dt := kills / maxf(rate, 0.05) + 6.0
		Game.earn(Game.foe_gold_l() + Big.of(kills))
		Game.add_xp(Game.foe_xp() * kills)
		var fight := Game.boss_fight()
		if fight > 0.0:
			dt += fight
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
	Game.rare_t = 1e9                    # aucun gardien rare pendant la visite des écrans
	for r: Vector2i in [Vector2i(1170, 2532), Vector2i(1920, 1080)]:
		get_window().size = r
		await _frames(4)
		var ok := 0
		ui.sheet.vus = {}
		for i in Drawer.SECTIONS.size():     # chaque section, puis chacun de ses onglets, au doigt
			await _tap(ui.nav.get_child(i))
			for id: String in Drawer.SECTIONS[i].tabs:
				await _tap(ui.sheet.tabs.get_child(Drawer.SECTIONS[i].tabs.find(id)))
				await _frames(2)
				var titre := 12.0 + Style.width(Drawer.SECTIONS[i].name, "moyen_or") + Style.width(Drawer.ROLES[id], "texte")
				ok += int(ui.sheet.current == id and ui.sheet.visible and titre <= ui.sheet.titre.size.x and _outside(ui) == 0 and not ui.sheet.get_global_rect().intersects(ui.banner.get_global_rect()))
			await _tap(ui.nav.get_child(i))
			ok += int(ui.sheet.current == "")
			await _tap(ui.nav.get_child(i))
			ok += int(ui.sheet.current == Drawer.SECTIONS[i].tabs[-1])
		var total := 0
		for d: Dictionary in Drawer.SECTIONS:
			total += d.tabs.size() + 2
		check(ok == total and total == 23 + 10, "%s : %d gestes sur %d, chaque écran à sa place, chaque section se referme et se rouvre où on l'a laissée" % [r, ok, total])
		ui.sheet.close()
		await _menu(ui)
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


## Pseudo tapé au clavier, puis profil.
func _name_panel(ui: Ui) -> void:
	ui.sheet.close()
	Game.pseudo = ""
	await _frames(4)
	await _tap(ui.portrait)
	check(ui.sheet.current == "profil" and _outside(ui) == 0, "le portrait ouvre le profil")
	await _tap(_button(ui, "Choisir"))
	var f: LineEdit = ui.popup.find_child("Saisie", true, false) if ui.popup else null
	check(f != null and f.has_focus() and f.get_global_rect().end.y < ui.size.y * 0.55, "saisie ouverte, au-dessus du clavier du téléphone")
	for c in "  Éloïse漢 du Lac bleu":
		var e := InputEventKey.new()
		e.unicode = c.unicode_at(0)
		e.pressed = true
		get_window().push_input(e)
		await _frames(1)
	check(f.text == "Éloïse du La", "clavier : lettres inconnues et excès écartés (%s)" % f.text)
	var e := InputEventKey.new()
	e.keycode = KEY_ENTER
	e.pressed = true
	get_window().push_input(e)
	await _frames(4)
	check(Game.pseudo == "Éloïse du La" and ui.popup == null, "pseudo gardé avec Entrée")
	await _tap(_button(ui, "Modifier"))
	for b: Button in ui.popup.find_children("*", "Button", true, false):
		if b.text == "Au hasard":
			await _tap(b)
			break
	for b: Button in ui.popup.find_children("*", "Button", true, false):
		if b.text == "Annuler":
			await _tap(b)
			break
	check(Game.pseudo == "Éloïse du La" and ui.popup == null, "annuler ne change rien")


## La flèche du guide mène à la section, à l'onglet, puis au bouton. À droite, seulement ce qui est à prendre.
func _menu(ui: Ui) -> void:
	var avant := [Game.quest, Game.day_taken, Game.fete.duplicate(), Game.braises, Game.jour_force]
	var ok := 0
	var vus := 0
	for i in Data.QUESTS.size():
		var p: String = Data.QUESTS[i].panel
		Game.quest = i
		if p == "" or Game.quest_done():
			continue
		vus += 1
		var s := Drawer.section(p)
		ui.battle.boss = null                # pas de flèche pendant un gardien
		Game.kills = 0
		ui.sheet.close()
		await _frames(2)
		var un: bool = ui._cible() == ui.nav.get_child(s)
		ui.sheet.open(Drawer.SECTIONS[s].tabs[0 if Drawer.SECTIONS[s].tabs[0] != p else 1])
		await _frames(2)
		var o := ui._cible()
		var deux: bool = o != null and o.get_meta("ecran", "") == p
		if o:
			await _tap(o)
		ok += int(un and deux and ui.sheet.current == p)
	check(ok == vus and vus > 8, "la flèche mène à la section puis à l'onglet : %d missions sur %d" % [ok, vus])
	ui.sheet.close()
	Game.quest = avant[0]
	Game.jour_force = 21000 - (21000 + 3) % 7          # un lundi
	Game.day_taken = false
	ui.dirty = true
	await _frames(20)
	var cadeau: bool = ui.side.get_child(0).visible
	Game.day_taken = true
	ui.dirty = true
	await _frames(20)
	check(cadeau and not ui.side.get_child(0).visible and not ui.side.get_child(-1).visible, "à droite : le cadeau du jour s'en va une fois pris, pas de Fête en semaine")
	Game.day_taken = avant[1]
	Game.jour_force = avant[4]
	ui.dirty = true


func _outside(ui: Ui) -> int:
	var n := 0
	for b: Control in ui.sheet.find_children("*", "Button", true, false):
		n += int(b.is_visible_in_tree() and (b.get_global_rect().position.x < 0.0 or b.get_global_rect().end.x > ui.size.x + 0.5))
	return n


## Équipes, runes, expéditions, colosse, défis, copie : au doigt.
func _more_panels(ui: Ui) -> void:
	var out := 0
	Game.peak = 240
	Game.skins = {"voyage": 1, "bambou": 3, "jade": 1}
	Game.skin = "voyage"
	Game.expe = []
	Game.runes = {"echo": {"l": 1, "n": 5}}
	Game.socket = ["", "", "", "", "", ""]
	Game.runes = {"echo": {"l": 1, "n": 0}, "sang": {"l": 1, "n": 0}, "epine": {"l": 1, "n": 0}, "hate": {"l": 1, "n": 0}, "aube": {"l": 1, "n": 0}, "geant": {"l": 1, "n": 0}}
	Game.socket = Game.runes.keys()
	ui.sheet.open("profil")
	await _frames(4)
	out += _outside(ui) + int(ui.sheet.body.size.x > ui.sheet.scroll.size.x + 0.5)
	Game.runes = {"echo": {"l": 1, "n": 5}}
	Game.socket = ["", "", "", "", "", ""]
	for id: String in ["runes", "expeditions", "colosse", "defis", "reglages"]:
		ui.sheet.open(id)
		await _frames(4)
		out += _outside(ui)
	for id: String in Data.RUNES:
		ui.sheet.stone = id
		ui.sheet.open("runes")
		await _frames(2)
		out += _outside(ui)
	check(out == 0, "nouveaux panneaux dans l'écran")
	await _name_panel(ui)
	ui.sheet.open("techniques")
	await _frames(4)
	await _tap(ui.sheet.extra.get_child(1))
	check(Game.team == 1, "équipe II au toucher")
	await _tap(ui.sheet.extra.get_child(0))
	ui.sheet.stone = "echo"
	ui.sheet.hole = 0
	ui.sheet.open("runes")
	await _frames(4)
	await _tap(_button(ui, "Poser"))
	await _tap(_button(ui, "Graver"))
	check(Game.socket[0] == "echo" and Game.runes.echo.l == 2, "rune posée et gravée au toucher")
	ui.sheet.trip = "marche"
	ui.sheet.envoy = "bambou"
	ui.sheet.open("expeditions")
	await _frames(4)
	ui.sheet.scroll.scroll_vertical = 999
	await _frames(2)
	await _tap(_button(ui, "Envoyer"))
	check(Game.expe.size() == 1 and Game.expe[0].s == "bambou", "expédition envoyée au toucher")
	Game.expe[0].t = Game.now() - 1.0
	ui.sheet.open("expeditions")
	await _frames(4)
	await _tap(_button(ui, "Recevoir"))
	check(Game.expe.is_empty() and ui.popup != null, "retour encaissé au toucher")
	await _tap(ui.popup)
	Game.best = 110
	Game.stage = 110
	Game.births = 1
	Game.defi = ""
	if ui.battle.boss:                   # un gardien en plein combat fermerait les défis
		ui.battle.flee()
	Game.kills = 0
	Game.farming = false
	ui.sheet.open("defis")
	await _frames(4)
	await _tap(_button(ui, "Relever"))
	check(Game.defi == "" and _button(ui, "Confirmer") != null, "le défi demande une confirmation")
	await _tap(_button(ui, "Confirmer"))
	check(Game.defi == "classe" and Game.stage == 1, "défi relevé au toucher")
	await _tap(ui.popup)
	Game.quit_defi()
	var code := Game.to_code()
	ui.sheet.open("reglages")
	await _frames(4)
	ui.sheet.read_copy("n'importe quoi")
	await _frames(4)
	check(_button(ui, "Remplacer") == null, "code faux : rien à confirmer")
	ui.sheet.read_copy(code)
	await _frames(4)
	check(_button(ui, "Remplacer") != null and _outside(ui) == 0, "code valable : confirmation demandée")
	ui.sheet.close()
	await _until(func() -> bool: return ui.battle.boss == null and ui.battle.respawn <= 0.0, 600)
	ui.battle.drop_chest(ui.battle.hero.position + Vector2(50, 60))
	var p: Vector2 = (ui.battle.world.position + ui.battle.chest.position + Vector2(0, -16)) * (get_child(0).box as Control).scale.x
	var n: int = Game.stats.coffre
	await _press(p)
	check(int(Game.stats.coffre) == n + 1, "coffre ouvert d'un vrai toucher")


func _button(ui: Ui, t: String) -> Button:
	for b: Button in ui.sheet.body.find_children("*", "Button", true, false):     # sans les onglets
		if b.is_visible_in_tree() and b.text.begins_with(t):
			return b
	return null


## Pouvoirs, talents, renaissance, missions, tour, pouvoir propre : au doigt, dans les deux sens de l'écran.
func _new_panels(ui: Ui) -> void:
	Game.peak = 240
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
	Game.amis = {}
	Game.ami = ""
	for id: String in Data.COMPAGNONS:
		if id == "panda":
			Game.amis = {"chat": {"l": 2, "x": 7}, "lanterne": {"l": 1, "x": 0}, "panda": {"l": 30, "x": 0}, "dragon": {"l": 12, "x": 400}}
		ui.sheet.friend = id
		ui.sheet.open("compagnons")
		await _frames(3)
		for b: Control in ui.sheet.find_children("*", "Button", true, false):
			out += int(b.is_visible_in_tree() and (b.get_global_rect().position.x < 0.0 or b.get_global_rect().end.x > ui.size.x + 0.5))
	check(out == 0, "fiches des compagnons dans l'écran")
	Game.amis = {}
	ui.sheet.friend = "chat"
	ui.sheet.open("compagnons")
	await _frames(3)
	await _tap(_button(ui, "Adopter"))
	check(Game.ami == "chat" and ui.popup != null, "compagnon adopté au toucher")
	await _tap(ui.popup)
	await _tap(_button(ui, "Renvoyer"))
	check(Game.ami == "" and Game.amis.has("chat"), "compagnon renvoyé au toucher")
	# chaque changement de forme, par le vrai bouton : l'annonce doit avoir son image
	var muees := 0
	for w: String in Data.WEAPONS:
		for f in range(1, Data.FORMES.size()):
			Game.lames[w] = int(Data.FORMES[f].l) - 1
			Game.fer = 9999
			ui.sheet.blade = w
			ui.sheet.open("heros")
			await _frames(4)
			await _tap(_button(ui, "Améliorer"))
			await _frames(3)
			muees += int(Game.forme(w) == f + 1 and ui.popup != null and ui.popup.get_meta("image", null) != null)
			if ui.popup:
				await _tap(ui.popup)
	check(muees == Data.WEAPONS.size() * 4, "armes transformées au toucher, image comprise : %d sur %d" % [muees, Data.WEAPONS.size() * 4])
	Game.lames = {}
	Game.fer = 0
	for id: String in ["talents", "renaissance", "missions", "royaume"]:
		ui.sheet.open(id)
		await _frames(4)
		for b: Control in ui.sheet.find_children("*", "Button", true, false):
			out += int(b.is_visible_in_tree() and (b.get_global_rect().position.x < 0.0 or b.get_global_rect().end.x > ui.size.x + 0.5))
	check(out == 0, "talents, renaissance, missions, royaume dans l'écran")
	var ici := [Game.stage, Game.best]
	Game.best = 9990
	ui.sheet.open("carte")
	await _frames(4)
	for b: Control in ui.sheet.find_children("*", "Button", true, false):
		out += int(b.is_visible_in_tree() and (b.get_global_rect().position.x < 0.0 or b.get_global_rect().end.x > ui.size.x + 0.5))
	check(out == 0, "carte dans l'écran, même à l'étape 9990")
	Game.stage = ici[0]
	Game.best = ici[1]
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
	if ui.battle.boss:                   # la tour n'ouvre pas pendant un combat de gardien
		ui.battle.flee()
		Game.farming = false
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
	Game.best = 110
	Game.stage = 110
	Game.perks = {"atk": 0, "hp": 0, "or": 0, "xp": 0, "elan": 0}
	await _frames(30)
	ui.sheet.open("renaissance")
	await _frames(4)
	var n := Game.births
	await _tap(_button(ui, "Renaître"))
	check(Game.births == n and Game.best == 110, "la renaissance demande une confirmation")
	await _tap(_button(ui, "Toucher encore"))
	check(Game.births == n + 1 and Game.best < 110 and Game.braises > 0, "renaissance au toucher : étape %d, %d braises" % [Game.stage, Game.braises])
	await _tap(ui.popup)
	await _more_panels(ui)
	Game.gold = 1000.0
	if ui.popup:
		await _tap(ui.popup)
	await _frames(10)
	check(ui.popup == null, "annonce fermée au toucher")


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _tap(c: Control) -> void:
	await _press(c.get_global_rect().get_center() * (get_child(0).box as Control).scale.x)


func _press(p: Vector2) -> void:
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = p
		e.global_position = p
		get_window().push_input(e)
		await _frames(1)
	await _frames(3)


## La forge : prix, formes, dons, et l'assemblage du corps et de l'arme.
## Une partie d'avant la version 7 : rien ne se reverrouille, l'étape tombe là où le joueur tient encore, une seule fois.
func _convertit() -> void:
	# étape des déblocages avant la version 7
	var avant := {"feu": 1, "foudre": 2, "lune": 3, "eau": 5, "lames": 7, "ombre": 9, "feuilles": 11, "tornade": 13, "boule": 16, "vague": 19, "etoiles": 22, "mains": 25, "dagues": 28, "ronces": 32, "pilier": 36, "orage": 40, "blizzard": 45, "soleil": 50, "cranes": 56, "faux": 62, "lotus": 70}
	var perdus := []
	for s in range(1, 260):
		Game.acquis = 0
		for a: Array in Data.ANCIEN:
			if s >= a[0]:
				Game.acquis = a[1]
		for id: String in avant:
			if s >= avant[id] and not Game.spell_unlocked(id):
				perdus.append([s, id])
		var r := [10, 15, 25, 40, 60, 90]
		for i in 6:
			if s >= r[i] and not Game.rune_open(i):
				perdus.append([s, i])
	check(perdus.is_empty(), "conversion : aucun pouvoir ni place de rune perdu %s" % [perdus])
	_fresh()
	var d: Dictionary = Game._state()
	d.v = 6
	d.stage = 443
	d.best = 443
	d.peak = 443
	d.purse = 90.0
	d.level = 259
	d.rank = 25
	d.levels = {"atk": 2000, "hp": 2000, "spd": 50, "crit": 100, "rec": 60}
	d.trial_level = {"or": 300, "jade": 300, "tour": 800}
	d.jade = 321.0
	Game.restore(d)
	var at := Game.best
	check(Game.etale == [443, at] and at > 50 and at < 443 and Game.boss_fight() > 0.0 and Game.jade == 321.0 and Game.level == 259, "conversion : étape 443 devient %d, le gardien y est battable" % at)
	check(Game.trial_level.tour * 2 + Data.TOWER <= at + 2 and Game.levels.atk < 2000 and Game.reach() == 301, "conversion : tour et entraînement à la même mesure")
	d = Game._state()
	Game.etale = []
	_fresh()
	Game.restore(d)
	check(Game.etale.is_empty() and Game.best == at and Game.acquis == 301, "conversion faite une seule fois")
	Game.etale = []
	_fresh()


func _forge() -> void:
	_fresh()
	var base := Game.attack_l()
	check(Game.forme("jian") == 1 and not Game.hone("jian") and Game.attack_l() == base, "sans fer, pas d'amélioration")
	Game.fer = 5
	check(not Game.hone("jian") and Game.fer == 0 and Game.lame_level("jian") == 2 and Game.attack_l() > base, "premier niveau : 5 fers")
	var total := 0
	for l in range(1, Data.LAME_MAX):
		total += Game.lame_cost(l)
	check(total > 3000 and total < 5000, "prix d'une arme complète : %d" % total)
	Game.lames.jian = 9
	Game.fer = 9999
	var v := Game.attack_speed()
	check(Game.hone("jian") and Game.forme("jian") == 2 and Game.attack_speed() > v, "niveau 10 : deuxième forme et son don")
	Game.lames.jian = 50
	check(not Game.hone("jian") and Game.forme("jian") == 5, "le niveau 50 est le dernier")
	var tenue := Game.attack_l()
	Game.weapon = "baton"
	check(Game.attack_l() < tenue and Game.attack_l() > base and Game.forme("baton") == 1, "l'arme laissée de côté aide encore un peu")
	check(Game.gift("fer", 3.0) == "Fer stellaire +3", "le fer se gagne comme le reste")
	Game.lames = {"jian": 50, "baton": 20}
	var d: Dictionary = Game._state()
	d.lames = {"jian": 999, "baton": 20, "cuillere": 4}
	d.fer = -5
	_fresh()
	Game._restart(d)
	check(Game.lames == {"jian": 50, "baton": 20} and Game.fer == 0, "forge relue et bornée")
	var faux := []
	for id: String in ["voyage", "moine", "opera"]:
		for f in range(1, 6):
			var i := Allure.planche("lance", f, id, "attack").get_image()
			if i.get_size() != Vector2i(6 * 270, 214) or i.get_used_rect().size.y < 90:
				faux.append([id, f])
	check(faux.is_empty(), "corps et armes assemblés")
	_fresh()


## Une longue marche dans chaque paysage : éléments présents, au même endroit au retour, jamais dans la lave, jamais trop nombreux.
func _paysages() -> void:
	Game.peak = 100
	Game.best = 100
	Game.auto = false
	Game.levels.hp = 400
	add_child(load("res://scenes/main.tscn").instantiate())
	var b: Battle = get_child(0).battle
	await _frames(3)
	for i in Data.CHAPTERS.size():
		var g: String = Data.CHAPTERS[i].ground
		Game.travel(1 + Data.STAGES_PER_CHAPTER * i)
		var l: Dictionary = Paysage.ELEMENTS[g]
		check(Paysage.TEMPS.has(g) and l.keys().all(func(n: String) -> bool: return ResourceLoader.exists("res://assets/decor/p_%s.png" % n)) and l.values().any(func(d: Dictionary) -> bool: return d.has("bord")), "%s : images présentes" % g)
		var vus := {}
		var trop := 0
		var chaud := 0
		var places := []
		for p: Vector2 in [Vector2(0, 560), Vector2(900, 300), Vector2(1900, 900), Vector2(0, 560)]:
			b.hero.position = p
			b.cam = p
			for k in 3:
				b.spawn_t = 9.0
				await get_tree().process_frame
			var ici := {}
			for k: Vector2i in b.paysage.poses:
				var e: Paysage.Element = b.paysage.poses[k]
				if e == null:
					continue
				vus[e.image.texture.resource_path] = 1
				chaud += int(not e.loin and b.paysage._chaud(e.position))
				ici[k] = [e.position, e.image.texture, e.image.flip_h]
			trop = maxi(trop, ici.size())
			places.append(ici)
		check(vus.size() == l.size() and trop > 5 and trop < 40 and chaud == 0, "%s : %d éléments différents, %d à la fois au plus" % [g, vus.size(), trop])
		var communs: Array = places[0].keys().filter(func(k: Vector2i) -> bool: return places[3].has(k))
		check(communs.size() > 5 and communs.all(func(k: Vector2i) -> bool: return places[0][k] == places[3][k]), "%s : le même endroit au retour" % g)
	check(b.actors.get_children().filter(func(n: Node) -> bool: return n is Paysage.Element and not n.is_queued_for_deletion()).size() == b.paysage.poses.values().filter(func(e: Variant) -> bool: return e != null).size(), "rien d'oublié sur le terrain")


## Un terrain vide, le héros au repos, à l'étape s avec les reliques du record p.
func _calme(b: Battle, s: int, p: int) -> void:
	Game.peak = p
	Game.best = maxi(s, p)
	Game.travel(s)
	for e in b.alive():
		b._kill(e, false)
	b.elite_t = 9999.0
	b.chest_t = 9999.0
	b.pause = 9999.0                      # personne n'arrive
	b.hero.cool = 9999.0
	b.hero.hp = b.hero.hp_max
	b.hero.dead = false                  # un seul coup de si loin tue : il se relève tout de suite
	b.respawn = 0.0
	b.mondes.manteau_t = 0.0
	b.mondes.foudre_t = 9999.0
	await _frames(3)


func _mannequin(b: Battle, d: Vector2, hp := 1e9) -> Actor:
	var e := b._place("loup", b.hero.position + d, 1.0, hp)
	e.speed = 0.0
	e.cool = 9999.0
	e.acte_t = 9999.0
	return e


func _mondes() -> void:
	# --- tables et calculs
	var n := Data.MONDES.size()
	check(Data.monde(1).id == "vivants" and Data.monde(100).id == "vivants" and Data.monde(101).id == "automne" and Data.monde(600).id == "encre" and Data.monde(601).id == "vivants" and Data.monde_name(6) == "Monde des vivants 2", "un monde toutes les %d étapes, puis on recommence" % Data.WORLD)
	for p: Array in [[1, 0, 0], [100, 0, 0], [101, 1, 0], [600, 1, 0], [601, 1, 1], [701, 2, 1]]:
		Game.peak = p[0]
		check(Game.relic_level(0) == p[1] and Game.relic_level(n - 1) == p[2], "record %d : reliques %s" % [p[0], range(n).map(func(i: int) -> int: return Game.relic_level(i))])
	Game.stage = 150
	check(Game.regle("automne") and not Game.regle("hiver"), "premier tour : une règle")
	Game.stage = 750
	check(Game.regle("automne") and Game.regle("hiver") and not Game.regle("orage"), "deuxième tour : deux règles")
	Game.trial = "tour"
	check(not Data.MONDES.any(func(d: Dictionary) -> bool: return Game.regle(d.id)), "aucune règle dans la tour")
	Game.trial = ""
	for i in n:
		var d: Dictionary = Data.MONDES[i]
		check(ResourceLoader.exists("res://assets/ui/relique_%s.png" % d.id) and ResourceLoader.exists("res://assets/ui/relique_%s_g.png" % d.id) and (not d.has("grains") or ResourceLoader.exists("res://assets/decor/grain_%s.png" % d.grains[2])) and not Game.relic_text(i, 50).contains("%s") and (not d.has("borne") or is_equal_approx(Game.relic_value(i, 50), d.borne)), "%s : images, et %s" % [d.name, Game.relic_text(i, 50)])
	# --- en combat
	Game.auto = false
	Game.levels.hp = 400
	Game.levels.atk = 1500
	Game.peak = 1
	add_child(load("res://scenes/main.tscn").instantiate())
	var m: Control = get_child(0)
	var b: Battle = m.battle
	await _calme(b, 50, 50)
	check(Game.kills_need() == 25, "sans bottes, 25 ennemis")
	await _calme(b, 50, 101)
	check(Game.kills_need() == 15, "bottes du pèlerin : 15 sur une étape connue")
	await _calme(b, 101, 101)
	check(Game.kills_need() == 25, "et 25 sur la dernière")
	check(b.under.material == b.paysage.sol_mat and b.paysage.sol_mat.get_shader_parameter("feuillage") == 1.0, "le décor prend les couleurs de l'automne")
	b._kill(_mannequin(b, Vector2(30, 0)), true)
	var moins: bool = await _until(func() -> bool: return b.hero.hp < b.hero.hp_max, 60)
	check(moins and b.hero.hp > b.hero.hp_max * 0.95, "automne : l'explosion blesse un peu (vie %.3f)" % (b.hero.hp / b.hero.hp_max))
	b.hero.hp = 0.01 * b.hero.hp_max
	b.mondes.entame(b.hero.position, 50.0, 0.5)
	check(b.hero.hp > 0.0, "une règle n'achève jamais le héros")
	await _calme(b, 150, 201)
	var e := _mannequin(b, Vector2(200, 0))
	b._kill(_mannequin(b, Vector2(230, 0)), true)
	var touche: bool = await _until(func() -> bool: return e.hp < e.hp_max, 30)
	check(touche, "graine de braise : l'ennemi vaincu blesse son voisin")
	await _calme(b, 201, 201)
	e = _mannequin(b, Vector2(200, 0))
	b.pending.clear()
	Game.levels.atk = 2000
	b.hurt(e, 1.0, Color.WHITE, Vector2.ZERO)
	var intact := e.hp == e.hp_max and not e.coque
	b.hurt(e, 1.0, Color.WHITE, Vector2.ZERO)
	check(intact and e.hp < e.hp_max, "hiver : la coque avale le premier coup, pas le deuxième")
	await _calme(b, 50, 301)
	e = _mannequin(b, Vector2(40, 0))
	check(not e.coque and b.under.material == null, "retour au premier monde : ni coque ni couleurs")
	b.blesse(e, 1.0)
	intact = b.hero.hp == b.hero.hp_max
	b.blesse(e, 1.0)
	check(intact and b.hero.hp < b.hero.hp_max, "manteau de givre : un coup annulé, pas le suivant")
	await _calme(b, 301, 301)
	b.mondes.foudre_t = 0.01
	var vu: bool = await _until(func() -> bool: return not b.mondes.impacts.is_empty(), 30)
	var fini: bool = await _until(func() -> bool: return b.mondes.impacts.is_empty() and b.mondes.foudre_t > 0.0, 60)
	check(vu and fini, "orage : la foudre prévient, puis tombe")
	await _calme(b, 350, 401)
	b.mondes.foudre_t = 9999.0
	e = _mannequin(b, Vector2(200, 0))
	var pv := e.hp
	b.mondes.critique(e.position)
	var libre: bool = await _until(func() -> bool: return e.hp < pv, 20)
	pv = e.hp
	b.mondes.critique(e.position)
	await _frames(12)
	check(libre and e.hp == pv, "tambour : un critique appelle la foudre, puis se repose")
	await _calme(b, 401, 401)
	e = _mannequin(b, Vector2(40, 0))
	e.hp = 0.5 * e.hp_max
	pv = e.hp
	b.mondes.manteau_t = 99.0
	b.blesse(e, 1.0)
	check(e.hp > pv, "lune de sang : le monstre se soigne")
	await _calme(b, 50, 501)
	b.hero.hp = 0.5 * b.hero.hp_max
	pv = b.hero.hp
	b._kill(_mannequin(b, Vector2(300, 0)), true)
	check(is_equal_approx(b.hero.hp, pv + 0.02 * b.hero.hp_max), "coupe écarlate : 2 % de vie par ennemi")
	await _calme(b, 501, 501)
	for i in 30:
		b._kill(_mannequin(b, Vector2(300 + i, 0)), true)
	await _frames(25)
	var ombres := b.alive().filter(func(o: Actor) -> bool: return o.copie).size()
	var gagne: int = Game.stats.kill
	for o in b.alive():
		b._kill(o, true)
	await _frames(25)
	check(ombres > 3 and ombres < 18 and int(Game.stats.kill) == gagne and b.alive().is_empty(), "encre : %d sur 30 se relèvent, une fois, sans rien rapporter" % ombres)
	await _calme(b, 50, 601)
	e = _mannequin(b, Vector2(300, 0))
	var lames := b.over.get_child_count()
	for i in 6:
		b.mondes.coup(Vector2.RIGHT)
	await _frames(8)
	check(b.mondes.coups == 0 and b.over.get_child_count() > lames, "pinceau : une ombre au sixième coup")
	# --- passer de monde en monde
	for w in n:
		await _calme(b, (w + 1) * Data.WORLD, (w + 1) * Data.WORLD)
		var j: float = Game.jade
		Game.next_stage()
		b._load_ground()
		b.boss_ended.emit(true)
		await _frames(3)
		check(is_equal_approx(Game.jade - j, Data.RECORD_JADE + Data.MONDE_JADE) and is_instance_valid(m.ui.popup) and m.ui.popup.get_meta("image") != null and Game.relic_level(w) == 1, "%s fini : relique montrée, jade reçu" % Data.MONDES[w].name)
	# --- un vrai combat dans chaque monde du deuxième tour
	if is_instance_valid(m.ui.popup):
		m.ui.popup.queue_free()
	Game.auto = true
	for w in range(n, n * 2):
		await _calme(b, w * Data.WORLD + 5, w * Data.WORLD + 9)
		while Game.attack_l() < Game.foe_hp_l():      # juste à la hauteur
			Game.levels.atk += 20
		while Game.hp_l() < Game.foe_atk_l() + 1.3:
			Game.levels.hp += 20
		b.hero.cool = 0.0
		b.pause = 0.0
		b.mondes.foudre_t = 1.0
		var k: int = Game.stats.kill
		await _frames(300)
		check(int(Game.stats.kill) > k + 4, "%s : %d vaincus en 10 s (force %.1f contre %.1f)" % [Data.monde_name(w), int(Game.stats.kill) - k, Game.attack_l(), Game.foe_hp_l()])


func _fete() -> void:
	var lundi: int = 20000 - 20003 % 7
	# --- calendrier
	Game.peak = 30
	var on := ""
	for i in 7:
		Game.jour_force = lundi + i
		on += str(int(Game.fete_on())) + str(Game.jour())
	check(on == "00010203041516", "fête le samedi et le dimanche seulement")
	Game.jour_force = lundi + 5
	var r := Game.fete_reste()
	check(r > 86400.0 and r <= 2.0 * 86400.0, "samedi : fin dans %.1f h" % (r / 3600.0))
	Game.jour_force = lundi
	check(Game.fete_reste() > 4.0 * 86400.0 and Game.fete_reste() <= 5.0 * 86400.0, "lundi : dans cinq jours")
	var ids := []
	for w in 4:
		Game.jour_force = lundi + 5 + w * 7
		ids.append(Fetes.theme(Game.week()).id)
		check(Game.fete_regle(ids[-1]) and not Game.fete_regle(ids[-1] + "x"), "règle du week-end : %s" % ids[-1])
	check(ids.size() == 4 and ids.all(func(i: String) -> bool: return ids.count(i) == 1), "quatre thèmes à la suite")
	check(Fetes.THEMES.all(func(t: Dictionary) -> bool: return ResourceLoader.exists("res://assets/ui/lampe_%s.png" % t.id) and Fetes.texte(t.id, 1).contains("30 %")), "quatre lanternes dessinées")
	check(Fetes.THEMES.all(func(t: Dictionary) -> bool: return Style.width(t.regle, "gras") + 82.0 < 384.0), "chaque règle tient sur sa plaque")
	Game.peak = 9
	check(not Game.fete_on(), "pas de fête avant l'étape 10")
	Game.peak = 30
	# --- lampions et paliers
	Game.jour_force = lundi + 2
	Game.ramasse(99.0)
	check(Game.fete.n == 0, "en semaine, aucun lampion")
	Game.jour_force = lundi + 5 + 7 * posmod(-((lundi + 3) / 7), 4)        # un week-end « rouge »
	var vus := [0]
	Game.palier.connect(func() -> void: vus[0] += 1)
	Game.new_day()
	check(int(Game.fete.week) == Game.week() and not Game.fete.vu, "la fête s'ouvre d'elle-même")
	for i in 1250:
		Game.ramasse(Fetes.PAR_ENNEMI)
	check(absf(Game.fete.n - 50.0) < 0.01, "1250 ennemis : 50 lampions")
	Game.ramasse(1.0)
	check(vus[0] == 1 and Game.fete_prets() == 1, "premier palier annoncé une fois")
	var j: float = Game.jade
	var c := Game.claim_fete()
	check(c[0] == "jade" and Game.jade == j + 100.0 and Game.fete_prets() == 0 and Game.claim_fete().is_empty(), "cadeau reçu une seule fois")
	Game.ramasse(949.5)
	check(Game.fete_prets() == 5, "mille lampions : cinq cadeaux à prendre")
	var or_ := Game.gold_l()
	while Game.fete_prets() > 0:
		c = Game.claim_fete()
	check(c[0] == "lampe" and Game.lampes == {"rouge": 1} and Game.lampe == "rouge" and Game.gold_l() > or_ + 0.05, "le sixième : la lanterne rouge, portée, or +30 %")
	Game.lampe = ""
	check(Game.gold_l() > or_ + 0.05, "rangée, elle compte encore")
	Game.ramasse(2500.0)
	check(Fetes.franchis(2499.0) == 9 and Fetes.franchis(2500.0) == 10 and Fetes.franchis(3500.0) == 12 and Game.fete_prets() == 6, "après le dernier palier, un cadeau tous les 500")
	# --- cadeaux oubliés, semaine suivante
	j = Game.jade
	Game.jour_force += 7
	Game.new_day()
	check(Game.fete.n == 0.0 and Game.fete.pris == 0 and Game.jade >= j + 360.0 and not Game.parures.is_empty(), "cadeaux oubliés donnés à la fête suivante")
	Game.lampes.rouge = 5
	Game.fete = {"week": int(Game.fete.week) - 1, "n": 1000.0, "pris": 5, "vu": true}
	j = Game.jade
	c = Game.claim_fete()
	check(Game.lampes.rouge == 5 and Game.jade == j + 300.0, "lanterne au niveau 5 : du jade à la place")
	# --- absences
	Game.stage = 30
	Game.best = 30
	Game.levels.atk = 300
	Game.levels.hp = 300
	for e: Array in [[lundi + 2, 0.0, 0.0], [lundi + 6, 1.0, 1.0]]:
		Game.jour_force = e[0]
		Game.fete = {"week": -1, "n": 0.0, "pris": 0, "vu": false}
		var k: int = Game.stats.kill
		Game.vigil(7200.0)
		var attendu: float = (Game.stats.kill - k) * Fetes.PAR_ENNEMI
		var h: float = fmod(Game._heure_locale(), 86400.0)
		check((Game.fete.n == 0.0) if e[1] == 0.0 else absf(Game.fete.n - attendu) < 0.1 and attendu > 5.0, "absence %s : %.0f lampions" % ["en semaine" if e[1] == 0.0 else "du dimanche", Game.fete.n])
		check(h >= 0.0 and not Game.absent, "l'absence finie, les règles reviennent")
	# absence de vendredi soir à samedi : seules les heures du samedi comptent
	Game.jour_force = lundi + 5
	Game.fete = {"week": -1, "n": 0.0, "pris": 0, "vu": false}
	var h2: float = fmod(Game._heure_locale(), 86400.0)
	Game._lampions_absence(h2 + 3600.0, 10000)
	check(absf(Game.fete.n - 400.0 * h2 / (h2 + 3600.0)) < 1.0, "parti vendredi, revenu samedi : au prorata (%.0f)" % Game.fete.n)
	Game.jour_force = lundi + 7
	Game.fete = {"week": -1, "n": 0.0, "pris": 0, "vu": false}
	h2 = fmod(Game._heure_locale(), 86400.0)
	Game._lampions_absence(h2 + 3600.0, 10000)
	check(absf(Game.fete.n - 400.0 * 3600.0 / (h2 + 3600.0)) < 1.0 and int(Game.fete.week) == Game.week() - 1, "parti dimanche, revenu lundi : comptés pour la fête finie (%.0f)" % Game.fete.n)
	# --- sauvegarde
	Game.jour_force = lundi + 2
	Game.fete = {"week": Game.week() - 1, "n": 320.6, "pris": 1, "vu": true}
	Game.lampes = {"rouge": 3, "jade": 1}
	Game.lampe = "jade"
	var d: Dictionary = JSON.parse_string(JSON.stringify(Game._state()))
	d.time = Game.now()
	d.lampes.intruse = 4
	d.lampes.etoile = 99
	Game._restart(d)
	check(Game.fete.n == 320 and Game.fete.pris == 1 and Game.fete.vu and Game.fete_prets() == 2 and Game.lampes == {"rouge": 3, "jade": 1, "etoile": 5} and Game.lampe == "jade", "sauvegarde relue, intrus écartés")
	d.lampe = "renard"
	d.fete = {"n": -5, "pris": 900, "week": "x"}
	Game._restart(d)
	check(Game.lampe == "" and Game.fete.pris == 0, "valeurs folles ramenées dans le jeu")
	# --- en combat
	_fresh()
	Game.lampes = {}
	Game.auto = false
	Game.levels.atk = 1500
	Game.levels.hp = 1500
	Game.lus = {"1": true}
	var rouge := lundi + 5 + 7 * posmod(-((lundi + 3) / 7), 4)
	Game.jour_force = rouge
	Game.stage = 31
	Game.best = 31
	Game.peak = 31
	add_child(load("res://scenes/main.tscn").instantiate())
	var m: Control = get_child(0)
	var b: Battle = m.battle
	var annonce: bool = await _until(func() -> bool: return Game.fete.vu, 300)
	check(annonce and m.ui.shows.any(func(s: Dictionary) -> bool: return s.a == "Fête des lampions"), "la fête est annoncée à l'ouverture")
	await _calme(b, 31, 100)
	check(b.paysage.lampions.visible and (m.ui.side.get_child(-1) as Control).visible, "lampions dans le ciel, bouton Fête")
	b.lampion_t = 0.01
	b.pause = 0.0
	await _until(func() -> bool: return is_instance_valid(b.lampion), 30)
	await _frames(30)
	var n: float = Game.fete.n
	var p: Vector2 = b.world.position + b.lampion.position
	check(Rect2(Vector2.ZERO, b.full).has_point(p), "un lampion volant traverse l'écran")
	check(b.tap(p) and Game.fete.n == n + 10.0 and not b.tap(p), "touché : dix lampions, une seule fois")
	await _frames(20)
	check(not is_instance_valid(b.lampion), "il disparaît")
	b.lance_lampion()
	n = Game.fete.n
	b.pause = 99.0
	await _until(func() -> bool: return not is_instance_valid(b.lampion), 30 * 16)
	check(is_equal_approx(Game.fete.n, n + 4.0), "laissé filer : quatre lampions")
	Game.trial = "or"
	check(not Game.fete_regle("rouge"), "pas de règle dans les épreuves")
	Game.trial = ""
	for t: String in ["jade", "etoile"]:
		var i: int = Fetes.THEMES.find_custom(func(x: Dictionary) -> bool: return x.id == t)
		Game.jour_force = rouge + 7 * i
		await _calme(b, 31, 100)
		if t == "jade":
			Game.rare_t = 500.0
			b.pause = 999.0
			await _frames(60)
			check(absf(500.0 - Game.rare_t - 6.0) < 0.4, "grande chasse : l'attente passe trois fois plus vite")
		else:
			Game.fiches = {}
			b._kill(_mannequin(b, Vector2(60, 0)), true)
			check(Game.fiches.values() == [2.0], "pluie d'étoiles : compte double")
	Game.lampes = {"jade": 1}
	Game.lampe = "jade"
	await _frames(3)
	check((b.pet.material as ShaderMaterial).get_shader_parameter("rare") == 0.85 and b.halo_c == Fetes.lampe("jade").color, "la petite lanterne change de couleur")
	Game.lampe = ""
	await _frames(3)
	check((b.pet.material as ShaderMaterial).get_shader_parameter("rare") == 0.0, "et reprend la sienne")
	# --- l'écran, au doigt
	Game.fete = {"week": Game.week(), "n": 1100.0, "pris": 5, "vu": true}
	Game.lampes = {}
	Game.changed.emit()
	for taille: Vector2i in [Vector2i(1170, 2532), Vector2i(1920, 1080)]:
		get_window().size = taille
		await _frames(4)
		var ui: Ui = m.ui
		ui.sheet.close()
		await _frames(8)
		await _tap(ui.side.get_child(-1))
		check(ui.sheet.current == "fete", "%s : le bouton ouvre la fête" % taille)
		var hors := 0
		for x: Control in ui.sheet.find_children("*", "Control", true, false):
			hors += int(x.is_visible_in_tree() and x.get_global_rect().end.x > ui.size.x + 0.5)
		check(hors == 0, "rien ne dépasse")
		if Game.lampes.is_empty():
			await _tap(_button(ui, "Recevoir"))
			check(Game.lampes == {"etoile": 1} and ui.popup != null and ui.popup.get_meta("image") != null, "lanterne reçue au toucher, image comprise")
			await _tap(ui.popup)
			ui.sheet.scroll.scroll_vertical = 999
			await _frames(3)
			await _tap(_button(ui, "Ranger"))
			check(Game.lampe == "", "rangée au toucher")


## Le début de partie : rien d'ouvert trop tôt, rien de bloqué, chaque écran présenté une fois.
func _guide() -> void:
	Guide.libre = false
	var permis := Style.font("texte")
	var faux := []
	for id: String in Guide.ECRANS:
		for t: String in Guide.ECRANS[id].get("dit", []):
			if Ui._lignes(t, 374.0 - 80.0).size() > 2:
				faux.append([id, "long"])
			for c: String in t:
				if c != " " and (not permis.has_char(c.unicode_at(0)) or c in ";…→«»—"):
					faux.append([id, c])
	check(faux.is_empty(), "présentations : deux lignes au plus, toutes les lettres existent %s" % [faux])
	var tous := []
	for d: Dictionary in Drawer.SECTIONS:
		tous.append_array(d.tabs)
	check(tous.all(func(id: String) -> bool: return Guide.ECRANS.has(id)) and Guide.ECRANS.size() == tous.size() + 1, "les %d écrans ont leur étape" % tous.size())
	check(tous.filter(Guide.ouvert) == ["entrainement", "quetes"], "partie neuve : deux écrans")
	var bloque := []
	for i in Data.QUESTS.size():             # même à l'étape 1, une mission ouvre l'écran où elle envoie
		Game.quest = i
		if Data.QUESTS[i].panel not in ["", "defis"] and not Guide.ouvert(Data.QUESTS[i].panel):
			bloque.append(i)
	check(bloque.is_empty(), "aucune mission n'envoie vers un écran fermé")
	Game.quest = 0
	Game.peak = 90
	check(tous.filter(func(id: String) -> bool: return not Guide.ouvert(id)) == ["defis"], "étape 90 : tout sauf les défis")
	Game.births = 1
	Game.peak = 12
	check(Guide.ouvert("defis") and Guide.ouvert("renaissance") and not Guide.ouvert("runes"), "défis après une renaissance")
	_fresh()
	# --- en jeu
	get_window().size = Vector2i(1170, 2532)
	Game.levels.atk = 1500
	Game.levels.hp = 1500
	Game.lus["1"] = true
	Game.lus["10"] = true
	Game.lus["20"] = true
	Game.lus["30"] = true
	add_child(load("res://scenes/main.tscn").instantiate())
	var m: Control = get_child(0)
	var ui: Ui = m.ui
	var b: Battle = m.battle
	await _calme(b, 1, 1)
	ui.dirty = true
	await _frames(20)
	await _tap(ui.nav.get_child(1))
	check(ui.sheet.current == "" and ui.note.s.contains("étape 2"), "Arsenal fermé : il dit quand il s'ouvre")
	check(not ui.top.get_child(1).visible and not ui.left_btn.visible and ui.side.get_children().all(func(c: Control) -> bool: return not c.visible), "ni sceaux, ni carte, ni boutons à droite")
	await _tap(ui.nav.get_child(0))
	check(ui.sheet.current == "entrainement" and ui.sheet.tabs.get_child_count() == 2, "Héros : un écran, et le prochain")
	await _tap(ui.sheet.tabs.get_child(1))
	check(ui.sheet.current == "entrainement" and ui.sheet.avis.contains("Pouvoirs"), "l'onglet fermé se présente sans s'ouvrir")
	ui.sheet.close()
	# étape par étape
	var dits := []
	var ratés := []
	for s in range(2, 36):
		await _calme(b, 1, s)
		Game.kills = 0
		Game.changed.emit()
		await _frames(14)
		while true:
			var la: bool = await _until(func() -> bool: return ui.boite.visible and ui.scene.get("k", "") == "guide", 40)
			if not la:
				break
			await _frames(3)
			var id: String = ui.scene.va
			dits.append([s, id])
			var r := ui.boite.get_global_rect()
			if r.intersects(ui.quest.get_global_rect()) or r.intersects(ui.nav.get_global_rect()):
				ratés.append([id, "place"])
			if id == "":
				ui._fin_scene()
				continue
			if Drawer.section(id) < 0 or not Guide.neuf(id) or not Guide.section_neuve(Drawer.section(id)):
				ratés.append([id, "marque"])
			await _tap(ui._va())
			await _frames(3)
			if ui.sheet.current != id or Guide.neuf(id) or _outside(ui) > 0:
				ratés.append([id, "aller", ui.sheet.current])
			ui.sheet.close()
			await _frames(2)
	var attendus := Guide.ECRANS.keys().filter(func(id: String) -> bool: return Guide.ECRANS[id].has("dit") and Guide.ECRANS[id].stage in range(2, 36))
	check(dits.size() == attendus.size() and dits.all(func(d: Array) -> bool: return d[1] == "" or Guide.ECRANS[d[1]].stage == d[0]), "chacun présenté une fois, à son étape : %d sur %d" % [dits.size(), attendus.size()])
	check(ratés.is_empty(), "marque Neuf, puis « Y aller » mène au bon écran %s" % [ratés])
	check(Guide.neuf("equipement") and Guide.neuf("recit"), "les écrans ouverts sans un mot gardent leur marque")
	await _tap(ui.nav.get_child(1))
	check(ui.sheet.current == "equipement" and not Guide.neuf("equipement"), "toucher la section mène d'abord à l'écran neuf")
	ui.sheet.close()
	Game.best = 1
	check(Guide.ouvert("colosse"), "renaître ne referme rien")
	# --- sauvegardes
	var d: Dictionary = JSON.parse_string(JSON.stringify(Game._state()))
	d.guide["intrus"] = 1
	Game._restart(d.duplicate(true))
	check(Guide.neuf("recit") and not Guide.neuf("equipement") and not Game.guide.has("intrus"), "marques gardées, intrus écarté")
	d.erase("guide")
	d.peak = 46
	d.best = 46
	Game._restart(d.duplicate(true))
	check(Guide.nouveaux().is_empty() and not Guide.neuf("recit") and Guide.ouvert("colosse"), "partie d'avant : tout est déjà connu, aucune annonce")
	# une longue absence au début : une phrase, pas quinze
	Game.guide = {"entrainement": 2, "quetes": 2}
	await _calme(b, 1, 34)
	Game.changed.emit()
	await _until(func() -> bool: return ui.boite.visible, 60)
	check(ui.scene.get("k", "") == "guide" and ui.scene.va == "" and ui.scene.l.size() == 1 and ui.a_dire.is_empty(), "après un grand bond, une seule phrase")
	ui._fin_scene()
	for taille: Vector2i in [Vector2i(1170, 2532), Vector2i(1920, 1080)]:
		get_window().size = taille
		await _frames(4)
		Game.peak = 1
		Game.best = 1
		Game.quest = 0
		ui.sheet.vus = {}
		ui.dirty = true
		await _frames(14)
		var hors := 0
		for p: int in [1, 2, 6, 17, 35]:
			Game.peak = p
			for i in Drawer.SECTIONS.size():
				ui.sheet.close()
				if Guide.section_ouverte(i):
					ui.sheet.va(i)
					await _frames(3)
					hors += _outside(ui) + int(ui.sheet.current == "")
		check(hors == 0, "%s : les sections à moitié ouvertes tiennent dans l'écran" % taille)
		ui.sheet.close()


func _recit() -> void:
	# --- textes
	var permis := FileAccess.get_file_as_string("res://tools/police.py")
	var f := Style.font("texte")
	var faux := []
	var longues := []
	for k: String in Recit.SCENES:
		var d: Array = Recit.SCENES[k]
		for l: Array in d[1] + [["", d[0]]]:
			if l[0] not in ["L", "O", ""] and not Recit.TETES.has(l[0]):
				faux.append([k, l[0]])
			for c: String in l[1]:
				if c != " " and (not f.has_char(c.unicode_at(0)) or c in ";…→«»—"):
					faux.append([k, c])
			if Ui._lignes(l[1], 374.0 - 80.0).size() > 3:
				longues.append(k)
	check(permis != "" and faux.is_empty(), "37 scènes, toutes les lettres existent %s" % [faux])
	check(longues.is_empty(), "trois lignes au plus par réplique %s" % [longues])
	check(Recit.SCENES.size() == 37, "onze scènes, puis cinq par monde, et le retour")
	# ceux qui parlent sont bien les gardiens de l'étape
	check(Recit.SCENES.keys().all(func(k: String) -> bool: return k in ["1", "retour"] or Recit.SCENES[k][1].any(func(l: Array) -> bool: return l[0] == Data.guardian(int(k)))), "chaque gardien parle à sa propre étape")
	# --- ouverture
	check(Recit.ouvertes() == ["1"] and Recit.a_lire() == ["1"], "partie neuve : une scène")
	Game.peak = 11
	check(Recit.ouvertes() == ["1", "10"], "gardien de l'étape 10 vaincu : la suivante")
	Game.peak = 601
	check(Recit.ouvertes().size() == 36, "étape 601 : tout, sauf le retour")
	Game.births = 1
	check(Recit.ouvertes().size() == 37, "et le retour, après une renaissance")
	_fresh()
	# --- en jeu
	get_window().size = Vector2i(1170, 2532)
	Game.levels.atk = 1500
	Game.levels.hp = 1500
	add_child(load("res://scenes/main.tscn").instantiate())
	var m: Control = get_child(0)
	var ui: Ui = m.ui
	var b: Battle = m.battle
	await _until(func() -> bool: return ui.boite.visible, 300)      # l'annonce du premier grand coup passe d'abord
	await _frames(6)
	check(ui.boite.is_visible_in_tree() and ui.scene.k == "1", "la première scène s'ouvre au départ")
	var tues: int = Game.stats.kill
	await _calme(b, 1, 1)                # ni gardien ni annonce pendant qu'on lit
	ui.raconte("1")
	await _until(func() -> bool: return ui.shows.is_empty() and ui.boite.visible, 300)
	ui.raconte("1")
	await _tap(ui.boite)
	check(ui.scene.i == 0 and ui.scene.t > 1.1, "un toucher finit d'écrire la réplique")
	for i in 3:
		await _tap(ui.boite)
		await _tap(ui.boite)
	await _tap(ui.boite)
	check(ui.scene.is_empty() and not ui.boite.visible and Game.lus.has("1"), "lue jusqu'au bout au doigt")
	b.pause = 0.0
	await _until(func() -> bool: return Game.stats.kill > tues, 200)
	check(Game.stats.kill > tues, "le combat continue derrière")
	# sans personne : elle défile seule et reste à lire
	await _calme(b, 10, 11)
	await _until(func() -> bool: return ui.boite.visible, 300)
	check(not ui.scene.is_empty() and ui.scene.k == "10", "le gardien de l'étape 10 parle")
	ui.sheet.open("carte")
	await _frames(4)
	var t: float = ui.scene.t
	await _frames(20)
	check(not ui.boite.visible and ui.scene.t == t, "un panneau ouvert la met en attente")
	ui.sheet.close()
	var seule: bool = await _until(func() -> bool: return ui.scene.is_empty(), 30 * 50)
	check(seule and not Game.lus.has("10") and Recit.a_lire() == ["10"], "sans un toucher, elle défile et reste à lire")
	Game.births = 1
	Game.peak = 41
	Game.best = 1
	await _until(func() -> bool: return ui.boite.visible, 300)
	check(ui.scene.get("k", "") == "retour", "la renaissance a sa scène")
	await _tap(ui.boite.get_child(0))
	check(ui.scene.is_empty() and Game.lus.has("retour"), "Passer la ferme")
	await _frames(10)
	check(ui.scene.is_empty(), "les autres attendent dans le Récit")
	for taille: Vector2i in [Vector2i(1170, 2532), Vector2i(1920, 1080)]:
		get_window().size = taille
		await _frames(4)
		ui.raconte("600")
		await _frames(6)
		var r := ui.boite.get_global_rect()
		check(Rect2(Vector2.ZERO, ui.size).encloses(r) and not r.intersects(ui.quest.get_global_rect()) and not r.intersects(ui.nav.get_global_rect()), "%s : le dialogue a sa place" % taille)
		ui._fin_scene()
		ui.sheet.page = ""
		ui.sheet.open("recit")
		await _frames(4)
		var bouton := _button(ui, "Un taureau sans chair") if taille.x > taille.y else _button(ui, "Le fleuve est vide")
		check((bouton == null) == (taille.x > taille.y), "l'étape 50 reste cachée" if bouton == null else "la scène du dragon est là")
		if bouton:
			await _tap(bouton)
			check(Game.lus.has("30") and ui.sheet.page == "30" and ui.sheet.body.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text.contains("autre rive")), "dépliée et lue au toucher")
		var hors := 0
		for x: Control in ui.sheet.find_children("*", "Control", true, false):
			hors += int(x.is_visible_in_tree() and x.get_global_rect().end.x > ui.size.x + 0.5)
		check(hors == 0, "rien ne dépasse")
	# --- sauvegarde
	var s: Dictionary = JSON.parse_string(JSON.stringify(Game._state()))
	s.time = Game.now()
	s.lus["999"] = true
	Game._restart(s)
	check(Game.lus.has("30") and not Game.lus.has("999"), "lectures gardées")


func _bestiaire() -> void:
	# --- tables
	var toutes := Fiches.toutes()
	check(toutes.size() == 37 and toutes.all(func(k: String) -> bool: return toutes.count(k) == 1 and Fiches.note(k).length() > 30 and Fiches.lieux(k) != "" and ResourceLoader.exists("res://assets/sprites/fin_%s_walk.png" % Fiches.espece(k)) and ResourceLoader.exists("res://assets/sprites/%s_walk.png" % Fiches.espece(k))), "37 fiches, une par créature, toutes dessinées")
	check(range(1, 101).all(func(s: int) -> bool: return Data.guardian(s) in toutes) and Data.COLOSSES.all(func(k: String) -> bool: return k in toutes), "tout gardien a sa fiche")
	check(Fiches.RARES.keys().all(func(id: String) -> bool: return range(3).all(func(i: int) -> bool: return ResourceLoader.exists("res://assets/ui/parure_%s_%s.png" % [id, Fiches.PIECES[i][0]]) and ResourceLoader.exists("res://assets/ui/parure_%s_%s_g.png" % [id, Fiches.PIECES[i][0]])) and not Game.don_text(id, 10).contains("%s")), "quinze pièces dessinées")
	# --- étoiles
	var atk := Game.attack_l()
	var j: float = Game.jade
	var vu := []
	Game.etoile.connect(func(k: String, n: int) -> void: vu.append([k, n]))
	Game.observe("loup", 24.0)
	check(Game.etoiles == 0 and vu.is_empty(), "24 loups : pas encore d'étoile")
	Game.observe("loup")
	check(Game.etoiles == 1 and vu == [["loup", 1]] and Game.jade == j + 20.0 and is_equal_approx(Game.attack_l() - atk, Big.of(1.01)), "25 loups : une étoile, 20 jade, attaque +1 %")
	Game.observe("loup", 800.0)
	check(Game.etoiles == 3 and Game.jade == j + 120.0, "deux étoiles d'un coup, toutes payées")
	Game.observe("ours")
	check(Game.etoiles == 4, "un gardien : une étoile dès le premier")
	# --- pièces
	Game.rare = "montagne"
	Game.stage = 50
	var got := Game.rare_falls()
	check(got.size() == 1 and Game.rare == "" and Game.rare_t >= Fiches.RARE_ATTENTE[0] and Game.stats.rare == 1, "premier monde : une pièce, et le suivant est prévu")
	for s: int in [150, 250]:
		Game.rare = "montagne"
		Game.stage = s
		got = Game.rare_falls()
		check(got.size() == mini(3, 1 + Data.monde_of(s)), "étape %d : %d pièces" % [s, got.size()])
	check(Game.parure_rang("montagne") == 1 and Game.parure_count("montagne") == 3 and Game.parure("montagne") == 0.4, "les pièces qui manquent d'abord, portées aussitôt : ensemble complet")
	var hp := Game.hp_l()
	Game.put_parure("montagne", 0)
	check(Game.parure("montagne") == 0.0 and Game.hp_l() == hp, "deux pièces : le bonus de vie reste, le pouvoir s'en va")
	Game.put_parure("montagne", 1)
	check(Game.hp_l() < hp and Game.mis == ["", "", "montagne"], "une pièce : plus de bonus")
	Game.put_parure("temple", 0)
	check(Game.mis[0] == "", "on ne porte pas ce qu'on n'a pas")
	Game.parures.montagne_2 = {"l": 1, "n": 2}
	check(Game.can_parure("montagne", 2) and Game.raise_parure("montagne", 2) and Game.parure_level("montagne", 2) == 2 and not Game.can_parure("montagne", 2), "deux exemplaires : niveau 2")
	# --- sauvegarde
	var d: Dictionary = JSON.parse_string(JSON.stringify(Game._state()))
	d.time = Game.now()
	d.fiches.intrus = 5
	d.parures.montagne_9 = {"l": 1, "n": 1}
	var e := Game.etoiles
	Game._restart(d)
	check(Game.etoiles == e and Game.parure_level("montagne", 2) == 2 and Game.mis[2] == "montagne" and not Game.fiches.has("intrus") and not Game.parures.has("montagne_9"), "sauvegarde relue, intrus écartés")
	d.erase("fiches")
	d.erase("parures")
	d.erase("mis")
	d.stats.kill = 30000
	d.stats.boss = 90
	d.stage = 90
	d.best = 90
	d.peak = 90
	d.jade = 7
	Game._restart(d)
	check(Game.fiches.loup == 1200.0 and Game.fiches.golem == 1200.0 and Game.fiches.taureau >= 1.0 and not Game.fiches.has("cendres") and Game.etoiles > 60 and Game.jade == 7.0, "partie d'avant : fiches retrouvées (%d étoiles), sans jade" % Game.etoiles)
	var n: float = Game.fiches.golem
	Game.vigil(7200.0)
	check(Game.fiches.golem > n + 20.0, "l'absence compte aussi")
	# --- en combat
	_fresh()
	Game.parures = {}
	Game.mis = ["", "", ""]
	Game.fiches = {}
	Game.etoiles = 0
	Game.auto = false
	Game.levels.atk = 1500
	Game.levels.hp = 1500
	add_child(load("res://scenes/main.tscn").instantiate())
	var m: Control = get_child(0)
	var b: Battle = m.battle
	await _calme(b, 11, 30)
	Game.rare_t = 0.01
	b.pause = 0.0
	await _frames(20)
	check(b.boss == null and Game.rare == "", "avant l'étape 12, aucun gardien rare")
	for g: String in Fiches.RARES:
		await _calme(b, 15 + 20 * Fiches.RARES.keys().find(g), 100)
		var s: int = Game.stage
		Game.kills = 7
		Game.rare_t = 0.01
		b.pause = 0.0
		var la: bool = await _until(func() -> bool: return b.boss != null, 20)
		check(la and Game.rare == g and b.boss.kind == Fiches.RARES[g].kind and is_equal_approx(b.boss_max, Fiches.RARE_TIME), "%s apparaît dans son paysage" % Fiches.RARES[g].name)
		b.hero.cool = 0.0
		var tombe: bool = await _until(func() -> bool: return b.boss == null, 900)
		await _frames(3)
		check(tombe and Game.fiches.get("rare_" + g, 0.0) == 1.0 and range(3).any(func(i: int) -> bool: return Game.parure_level(g, i) == 1) and Game.stage == s and Game.kills == 7 and is_instance_valid(m.ui.popup) and m.ui.popup.get_meta("image") != null, "vaincu : une pièce, l'étape reprend où elle en était")
	await _calme(b, 15, 100)
	var f: bool = Game.farming
	Game.rare_t = 0.01
	b.pause = 0.0
	await _until(func() -> bool: return b.boss != null, 20)
	b.flee()
	await _frames(2)
	check(b.boss == null and Game.rare == "" and Game.farming == f and Game.rare_t > 100.0, "laissé filer : rien de perdu")
	Game.rare_t = 0.01
	await _until(func() -> bool: return b.boss != null, 60)
	Game.travel(30)
	await _frames(2)
	check(b.boss == null and Game.rare == "", "parti pendant le combat : plus de gardien rare")
	# --- pouvoirs des ensembles
	for g: String in Fiches.RARES:
		for i in 3:
			Game.parures["%s_%d" % [g, i]] = {"l": 1, "n": 0}
	var porte := func(g: String) -> void: Game.mis = [g, g, g]
	await _calme(b, 15, 100)
	Game.levels.hp = 0
	while Game.hp_l() < Game.foe_atk_l() + 1.6:
		Game.levels.hp += 5
	await _frames(2)
	var coup := func() -> float:
		var l := b._place("loup", b.hero.position + Vector2(40, 0), 1.0, 1.0)
		var t := 0.0
		for i in 40:
			b.hero.hp = 0.4 * b.hero.hp_max
			b.blesse(l, 1.0)
			t += 0.4 * b.hero.hp_max - b.hero.hp
		b._kill(l, false)
		return t
	porte.call("")
	var nu: float = coup.call()
	Game.mis = ["", "montagne", ""]
	Game.mis = ["montagne", "montagne", "montagne"]
	b.hero.unit = Game.hp_l()
	var hp2 := Game.hp_l()
	var dur: float = coup.call()
	var juste := nu * 0.6
	check(dur < juste * 1.1 and dur > 0.0 and hp2 > 0.0, "peau d'or : %.2f fois les dégâts" % (dur / nu))
	porte.call("bambous")
	for i in 12:
		b._kill(_mannequin(b, Vector2(300, 0)), true)
	check(b.frenesie.n == 10, "frénésie : dix d'affilée au plus")
	await _frames(140)
	check(b.frenesie.n == 0, "puis elle retombe")
	porte.call("temple")
	var prets := 0
	for i in 300:
		b.cooldowns.feu = 0.0
		b._cast("feu")
		b.casting = ""
		prets += int(b.cooldowns.feu < 1.0)
	check(prets > 20 and prets < 80, "sursis : %d pouvoirs prêts sur 300" % prets)
	porte.call("tombeau")
	await _calme(b, 15, 100)
	var w := _mannequin(b, Vector2(200, 0))
	var pv := w.hp
	w.hp = 1e9
	b.soldat_t = 0.0
	Game.levels.atk = 3000
	var frappe: bool = await _until(func() -> bool: return not is_instance_valid(w) or w.hp < pv, 40)
	check(frappe, "garde d'argile : le soldat frappe")
	porte.call("braises")
	await _calme(b, 15, 100)
	w = _mannequin(b, Vector2(30, 0), 1e30)
	b._strike(w)
	check(w.brule == 3.0, "sang brûlant : le coup d'arme enflamme")
	Game.defi = "nu"
	check(Game.parure("braises") == 0.0 and Game._parures("atk") == 0.0, "le défi sans équipement retire aussi les ensembles")
	Game.defi = ""
	# --- écrans
	for p: String in ["bestiaire", "ensembles"]:
		m.ui.sheet.open(p)
		await _frames(4)
		check(_outside(m.ui) == 0, "%s : rien ne dépasse" % p)
	for k: String in toutes:
		m.ui.sheet.bete = k
		m.ui.sheet.open("bestiaire")
		await _frames(1)
	m.ui.sheet.close()
	Game.best = 95
	check(m.ui.sheet._etape_de("montagne") == 20 and m.ui.sheet._etape_de("braises") == 95, "aller l'affronter mène à la plus haute étape du paysage")
