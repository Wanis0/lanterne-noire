extends Node
## Même programme avec les monstres chibi ou d'origine : --write-movie x.avi res://tests/versions.tscn -- [chibi]

func _ready() -> void:
	Guide.libre = true
	Game.save_enabled = false
	Game.offline = {}
	Game.options.chibi = OS.get_cmdline_user_args().has("chibi")
	Game.level = 30
	Game.best_hit = 90.0
	Game.quest = 9
	for e: Array in [[9, "voyage", 0.62], [14, "jade", 0.62], [17, "renard", 0.62], [25, "lune", 0.5]]:
		Game.stage = e[0]
		Game.best = maxi(Game.best, e[0])
		Game.skins[e[1]] = 1
		Game.skin = e[1]
		Game.kills = 0
		var n := int((e[0] - 1) * 5 * e[2])
		Game.levels.merge({"atk": n, "hp": n + 60, "spd": 3, "crit": 5, "rec": 9}, true)
		seed(7)
		var m: Control = load("res://scenes/main.tscn").instantiate()
		add_child(m)
		if e[0] == 25:
			Game.kills = Data.KILLS_PER_STAGE
		await get_tree().create_timer(5.0).timeout
		m.queue_free()
		await get_tree().process_frame
	get_tree().quit()
