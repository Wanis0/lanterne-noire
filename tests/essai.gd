extends Node
## Même combat pour comparer deux rendus du héros : godot ... --write-movie x.avi res://tests/essai.tscn -- [fin]

func _ready() -> void:
	Game.save_enabled = false
	Game.offline = {}
	Game.stage = 9
	Game.best = 9
	Game.level = 21
	Game.quest = 9
	Game.best_hit = 5.0
	Game.skins.jade = 1
	Game.skin = "jade"
	Game.levels = {"atk": 40, "hp": 60, "spd": 9, "crit": 9, "rec": 9}
	Battle.fin = OS.get_cmdline_user_args().has("fin")
	seed(5)
	add_child(load("res://scenes/main.tscn").instantiate())
	for w: String in ["jian", "baton", "guandao"]:
		Game.equip(w)
		await get_tree().create_timer(4.5).timeout
	get_tree().quit()
