extends Control
## Assemble combat et interface, et choisit un agrandissement entier.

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
	# iPhone 14 : 1170 px / 3 = 390 ; PC : 640 x 360 agrandi x2, x3...
	var k := maxf(1.0, roundf(win.x / 390.0)) if win.y >= win.x else maxf(1.0, floorf(minf(win.x / 640.0, win.y / 360.0)))
	get_window().content_scale_factor = k
	var s := win / k
	var ins := Rect2()
	if OS.has_feature("mobile"):
		var safe := DisplayServer.get_display_safe_area()
		ins.position = Vector2(safe.position) / k
		ins.size = (win - Vector2(safe.end)).max(Vector2.ZERO) / k
	size = s
	battle.view = ui.layout(s, ins)
	# un pixel de sprite = un nombre entier de pixels d'écran
	var px := maxf(1.0, floorf(minf(battle.view.size.x * k / 450.0, battle.view.size.y * k / 430.0)))
	battle.zoom = px * 1.5 / k
