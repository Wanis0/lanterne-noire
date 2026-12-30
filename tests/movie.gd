extends Node
## Démo filmée : godot --path . --fixed-fps 30 --resolution 780x1688 --write-movie sortie.avi res://tests/movie.tscn

func _ready() -> void:
	Game.save_enabled = false
	Game.gold = 300.0
	Game.stage = 4
	Game.farming = false
	Game.levels = {"atk": 9, "hp": 14, "spd": 6}
	Game.weapon = "jian"
	seed(5)
	add_child(load("res://scenes/main.tscn").instantiate())
	for w: String in ["baton", "guandao", "jian"]:
		await get_tree().create_timer(3.6).timeout
		Game.equip(w)
		for id: String in Game.levels:
			Game.buy(id, 2)
	Game.kills = Data.KILLS_PER_STAGE
	await get_tree().create_timer(4.2).timeout
	get_tree().quit()
