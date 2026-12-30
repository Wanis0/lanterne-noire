extends Control
## Assemble combat et interface, et choisit l'agrandissement.

var battle := Battle.new()
var ui := Ui.new()


func _ready() -> void:
	battle.name = "Battle"
	add_child(battle)
	ui.battle = battle
	add_child(ui)
	get_window().size_changed.connect(_fit)
	get_window().min_size = Vector2i(640, 360)
	_fit()


func _fit() -> void:
	var win := Vector2(get_window().size)
	if win.x < 1.0 or win.y < 1.0:
		return
	# portrait : 390 unités de large (iPhone 14 : 3 pixels par unité) ; paysage : 960 x 540
	var k := win.x / 390.0 if win.y >= win.x else maxf(0.6, minf(win.x / 960.0, win.y / 540.0))
	get_window().content_scale_factor = k
	var s := win / k
	var ins := Rect2()
	if OS.has_feature("mobile"):
		var safe := DisplayServer.get_display_safe_area()
		ins.position = Vector2(safe.position) / k
		ins.size = (win - Vector2(safe.end)).max(Vector2.ZERO) / k
	size = s
	battle.full = s
	# taille d'un pixel de sprite à l'écran, au demi-pixel près
	battle.zoom = maxf(1.0, roundf(minf(win.x / 460.0, win.y / 460.0) * 2.0) / 2.0) / k
	battle.view = ui.layout(s, ins)
