extends Node
## Démo filmée : godot --path . --fixed-fps 30 --resolution 780x1688 --write-movie sortie.avi res://tests/movie.tscn

func _ready() -> void:
	Game.save_enabled = false
	Game.offline = {}
	Game.gold = 40000.0
	Game.jade = 900.0
	Game.stage = 14
	Game.best = 14
	Game.farming = false
	Game.level = 24
	Game.quest = 16
	Game.peak = 62
	Game.peak_level = 90
	Game.loadout = ["feu", "foudre", "lune", "", "", ""]
	Game.trial_level.tour = 9
	Game.levels = {"atk": 66, "hp": 90, "spd": 14, "crit": 14, "rec": 10}
	seed(5)
	var m: Control = load("res://scenes/main.tscn").instantiate()
	add_child(m)
	var ui: Ui = m.ui
	Game.auto = true
	await _wait(5.0)
	for id: String in ["tornade", "pilier", "soleil"]:          # trois du feu et des astres : deux bonus
		ui.sheet.spell = id
		ui.sheet.place = 3 + ["tornade", "pilier", "soleil"].find(id)
		ui.sheet.open("techniques")
		await _wait(0.7)
		Game.equip_spell(id, ui.sheet.place)
		ui.sheet.rebuild()
		await _wait(0.8)
	ui.sheet.close()
	await _wait(5.0)
	ui.sheet.open("talents")
	for id: String in ["0_0", "0_0", "0_0", "0_1", "0_1", "0_1", "0_2", "1_0", "1_0", "1_0", "1_1"]:
		ui.sheet.node = id
		Game.learn(id)
		ui.sheet.rebuild()
		await _wait(0.25)
	await _wait(0.7)
	ui.sheet.close()
	for l: Array in [["duelliste", "jian"], ["long", "guandao"], ["pretresse", "baton"], ["selene", "jian"]]:
		Game.skins[l[0]] = 1
		Game.skin = l[0]
		Game.equip(l[1])
		ui.battle.sign_cd = 0.8
		await _wait(3.6)
	Game.kills = 0
	Game.today.kill = 500
	ui.sheet.open("missions")
	await _wait(1.8)
	ui.sheet.open("royaume")
	await _wait(1.0)
	ui.battle.start_trial("tour")
	ui.sheet.close()
	await _wait(8.0)
	ui.battle.hero.hp = 0.001
	Game.levels.hp = 0
	while Game.trial != "" or ui.battle.boss != null:
		await _wait(0.1)
	Game.best = 62
	Game.braises = 0
	await _wait(1.5)
	ui.sheet.open("renaissance")
	await _wait(1.8)
	var n := Game.be_reborn()
	ui.sheet.close()
	ui.battle.celebrate()
	ui.reward("Renaissance", "braise", "%d braises" % n)
	await _wait(2.5)
	get_tree().quit()


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout
