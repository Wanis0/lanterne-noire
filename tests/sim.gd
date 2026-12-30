extends Node
## Partie automatique accélérée : mesure le rythme et contrôle les règles.
## godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- jian 600

func check(ok: bool, what: String) -> void:
	print("%s %s" % ["ok   " if ok else "ÉCHEC", what])


func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	Game.save_enabled = false
	Game.gold = 0.0
	Game.stage = 1
	Game.levels = {"atk": 0, "hp": 0, "spd": 0}
	Game.farming = false
	Game.weapon = a[0]
	if a[0] == "jian":
		_rules()
	# troisième argument : étape de départ sans aucun niveau, pour jouer la défaite
	var lose := a.size() > 2
	if lose:
		Game.stage = int(a[2])
		Game.kills = Data.KILLS_PER_STAGE
	seed(1)
	add_child(load("res://scenes/main.tscn").instantiate())
	var b: Battle = get_child(0).battle
	var t := 0.0
	var last := Game.stage
	var falls := 0
	var down := false
	var fails := [0]
	var out := ""
	b.boss_ended.connect(func(won: bool) -> void: fails[0] += 0 if won else 1)
	while t < float(a[1]):
		await get_tree().process_frame
		t += 1.0 / 30.0
		if b.hero.dead != down:
			down = b.hero.dead
			falls += int(down)
		if lose and Game.farming and fmod(t, 15.0) < 0.034:
			b.retry_boss()
		if not lose and fmod(t, 0.5) < 0.034:
			for i in 40:
				var best := "atk"
				for id: String in Game.levels:
					if Game.room(id) > 0 and Game.cost(id) < Game.cost(best):
						best = id
				if not Game.buy(best, 1):
					break
			if Game.farming and fmod(t, 20.0) < 0.5:
				b.retry_boss()
		if Game.stage != last:
			last = Game.stage
			if last <= 5 or last % 5 == 0:
				out += " é%d=%ds" % [last, t]
	print("%s :%s | étape %d à %ds, échecs boss %d, niveaux %s" % [a[0], out, Game.stage, t, fails[0], Game.levels])
	if lose:
		check(falls > 1 and fails[0] > 0 and Game.stage == int(a[2]), "défaite : %d chutes, %d boss manqués, retour en récolte" % [falls, fails[0]])
	get_tree().quit()


func _rules() -> void:
	check(Game.fmt(999) == "999" and Game.fmt(1500) == "1,50k" and Game.fmt(2.5e6) == "2,50M" and Game.fmt(1e21) == "1,00aa", "grands nombres : %s %s" % [Game.fmt(1500), Game.fmt(1e21)])
	Game.gold = 1000.0
	var n := Game.affordable("atk")
	check(Game.cost("atk", n) <= 1000.0 and Game.cost("atk", n + 1) > 1000.0, "achat max")
	Game.buy("atk", n)
	check(Game.gold >= 0.0 and Game.levels.atk == n, "or jamais négatif")
	# aller-retour de sauvegarde, sans toucher à une vraie partie
	var had := FileAccess.get_file_as_string(Game.SAVE) if FileAccess.file_exists(Game.SAVE) else ""
	Game.save_enabled = true
	Game.stage = 7
	Game.weapon = "guandao"
	Game.save_game()
	Game.stage = 1
	Game.levels.atk = 0
	Game.weapon = "jian"
	Game.load_game()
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
	Game.save_enabled = false
	Game.gold = 0.0
	Game.stage = 1
	Game.levels = {"atk": 0, "hp": 0, "spd": 0}
	Game.weapon = "jian"
