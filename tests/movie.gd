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
	Game.quest = 11
	Game.levels = {"atk": 66, "hp": 90, "spd": 14, "crit": 14, "rec": 10}
	seed(5)
	var m: Control = load("res://scenes/main.tscn").instantiate()
	add_child(m)
	await _wait(4.5)
	m.ui.sheet.open("invocation")
	await _wait(0.8)
	m.ui.sheet._roll("gear", 30)
	await _wait(2.2)
	m.ui.sheet.won.queue_free()
	m.ui.sheet.open("equipement")
	await _wait(0.6)
	for s: String in Data.GEAR:
		Game.wear(s, Game.best_gear(s))
	m.ui.sheet.rebuild()
	await _wait(1.0)
	Game.skins.dragon = 1
	m.ui.sheet.open("tenues")
	await _wait(0.7)
	Game.wear_skin("dragon")
	m.ui.sheet.look = "dragon"
	m.ui.sheet.rebuild()
	await _wait(1.6)
	m.ui.sheet.open("entrainement")
	for i in 5:
		await _wait(0.25)
		Game.buy("atk", 1)
	m.ui.sheet.close()
	Game.equip("guandao")
	Game.skins.braise = 1
	Game.skin = "braise"
	Game.stage = 16
	Game.best = 16
	Game.travelled.emit()
	await _wait(4.0)
	Game.equip("baton")
	Game.skins.lune = 1
	Game.skin = "lune"
	Game.stage = 22
	Game.best = 22
	Game.levels.atk = 104
	Game.travelled.emit()
	await _wait(3.0)
	Game.kills = Data.KILLS_PER_STAGE
	await _wait(5.0)
	get_tree().quit()


func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout
