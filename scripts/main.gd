extends Control
## Assemble combat et interface. Tout est dessiné dans une petite image, un pixel par unité,
## puis agrandi d'un bloc : personnages, décors, effets et textes partagent la même grille.

var battle := Battle.new()
var ui := Ui.new()
var box := SubViewportContainer.new()
var view := SubViewport.new()


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/ecran.gdshader")
	box.material = m
	box.texture_filter = TEXTURE_FILTER_LINEAR
	add_child(box)
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.snap_2d_transforms_to_pixel = true
	view.snap_2d_vertices_to_pixel = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.handle_input_locally = false
	box.add_child(view)
	battle.name = "Battle"
	view.add_child(battle)
	ui.battle = battle
	view.add_child(ui)
	get_window().size_changed.connect(_fit)
	get_window().min_size = Vector2i(640, 360)
	_fit()


func _fit() -> void:
	var win := Vector2(get_window().size)
	if win.x < 1.0 or win.y < 1.0:
		return
	# portrait : 390 unités de large (iPhone 14 : 3 pixels par unité) ; paysage : 960 x 540 environ
	var k := win.x / 390.0 if win.y >= win.x else minf(win.x / 960.0, win.y / 540.0)
	k = maxf(1.0, roundf(k * 2.0) / 2.0) if win.y < win.x and k > 0.8 else maxf(0.6, k)
	var s := (win / k).ceil()
	var ins := Rect2()
	if OS.has_feature("mobile"):
		var safe := DisplayServer.get_display_safe_area()
		ins.position = (Vector2(safe.position) / k).ceil()
		ins.size = ((win - Vector2(safe.end)).max(Vector2.ZERO) / k).ceil()
	view.size = Vector2i(s)
	box.scale = Vector2(k, k)
	ui.size = s
	battle.full = s
	battle.view = ui.layout(s, ins)
