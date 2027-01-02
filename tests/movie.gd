extends Node
## Démo filmée : godot --path . --fixed-fps 30 --resolution 780x1688 --write-movie sortie.avi res://tests/movie.tscn [-- amis]

func _ready() -> void:
	Guide.libre = true
	Game.save_enabled = false
	Game.offline = {}
	Game.gold = 40000.0
	Game.jade = 900.0
	Game.stage = 14
	Game.best = 14
	Game.farming = false
	Game.level = 24
	Game.quest = 21
	Game.peak = 62
	Game.peak_level = 90
	Game.births = 1
	Game.skins = {"voyage": 1, "duelliste": 2, "long": 1, "bambou": 3, "selene": 1}
	Game.skin = "duelliste"
	Game.teams = [["feu", "tornade", "pilier", "lune", "soleil", "foudre"], ["ombre", "cranes", "mains", "lune", "soleil", "feu"], ["feu", "eau", "foudre", "lune", "lames", "bambou"]]
	Game.levels = {"atk": 66, "hp": 90, "spd": 14, "crit": 14, "rec": 10}
	seed(5)
	var m: Control = load("res://scenes/main.tscn").instantiate()
	add_child(m)
	var ui: Ui = m.ui
	var b: Battle = ui.battle
	Game.auto = true
	Game.farming = true
	b.elite_t = 999.0
	b.chest_t = 999.0
	if OS.get_cmdline_user_args().has("amis"):                 # les compagnons, l'un après l'autre
		ui.sheet.friend = "chat"
		Game.amis = {}
		await _wait(1.0)
		ui.sheet.open("compagnons")
		await _wait(1.6)
		Game.adopt("chat")
		ui.reward("Nouveau compagnon", "ami_chat", Data.COMPAGNONS.chat.name)
		ui.sheet.rebuild()
		await _wait(1.8)
		ui.popup.queue_free()
		ui.popup = null
		ui.sheet.close()
		for id: String in Data.COMPAGNONS:
			Game.amis[id] = {"l": 1, "x": 57}
			Game.call_ami(id)
			ui.announce(Data.COMPAGNONS[id].name, Data.COMPAGNONS[id].act)
			if id == "grue":
				b.hero.hp *= 0.5
			await _wait(4.2)
		for id: String in ["dragon", "panda"]:
			ui.sheet.friend = id
			ui.sheet.open("compagnons")
			await _wait(3.6)
		get_tree().quit()
		return
	await _wait(2.0)
	for t: String in Data.ELITES:                              # une élite de chaque sorte
		var e := b._place(b._pick(), b.hero.position + Vector2(-120 if t in ["blinde", "dore"] else 120, 30), 1.0, 25.0)
		b.crown(e, t)
		await _wait(2.6)
	b.drop_chest(b.hero.position + Vector2(70, 80))
	await _wait(1.8)
	b.open_chest(true)
	await _wait(2.4)
	Game.runes = {"echo": {"l": 5, "n": 9}, "meteore": {"l": 4, "n": 0}, "orage": {"l": 3, "n": 0}, "sang": {"l": 1, "n": 0}}
	for i in 4:
		ui.sheet.stone = ["echo", "meteore", "orage", "sang"][i]
		ui.sheet.hole = i
		ui.sheet.open("runes")
		await _wait(0.6)
		Game.set_rune(ui.sheet.stone, i)
		ui.sheet.rebuild()
		await _wait(0.6)
	ui.sheet.close()
	await _wait(5.0)
	ui.sheet.trip = "source"
	ui.sheet.open("expeditions")
	await _wait(1.6)
	Game.send("source", "bambou")
	ui.sheet.rebuild()
	await _wait(1.4)
	Game.expe[0].t = Game.now() - 1.0
	ui.sheet.rebuild()
	await _wait(1.0)
	var got := Game.welcome(0)
	ui.reward("Retour d'expédition", got[0], got[1])
	await _wait(1.8)
	ui.popup.queue_free()
	ui.popup = null
	Game.use_team(0)
	ui.sheet.open("techniques")
	await _wait(1.0)
	Game.use_team(1)
	ui.sheet.rebuild()
	await _wait(1.0)
	Game.team_boss = 1
	Game.use_team(0)
	ui.sheet.rebuild()
	await _wait(1.0)
	ui.sheet.open("colosse")
	await _wait(1.8)
	ui.sheet.close()
	while b.boss != null:
		await _wait(0.1)
	b.start_trial("colosse")
	await _wait(12.0)
	b.boss_time = 0.05
	await _wait(2.6)
	ui.sheet.open("defis")
	await _wait(2.0)
	ui.sheet.open("reglages")
	await _wait(0.1)
	ui.sheet.read_copy(Game.to_code())
	await _wait(0.1)
	ui.sheet.scroll.scroll_vertical = 330
	await _wait(2.2)
	get_tree().quit()


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout
