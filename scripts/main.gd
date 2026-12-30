extends Control
## Assemble combat et interface. Tout est dessiné dans une petite image, un pixel par unité,
## puis agrandi d'un bloc. Le combat a sa propre image, deux fois moins fine si les monstres sont en gros pixels.
## Le héros, lui, est posé par-dessus en pixels fins.

var battle := Battle.new()
var ui := Ui.new()
var box := SubViewportContainer.new()
var view := SubViewport.new()
var monde := SubViewport.new()
var fond := TextureRect.new()
var fins := false
var grand := Sprite2D.new()          ## héros en pixels fins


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
	monde.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	monde.snap_2d_transforms_to_pixel = true
	monde.snap_2d_vertices_to_pixel = true
	monde.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.add_child(monde)
	battle.name = "Battle"
	monde.add_child(battle)
	fond.texture = monde.get_texture()
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.add_child(fond)
	grand.centered = false
	grand.material = battle.hero.mat
	view.add_child(grand)
	view.add_child(battle.numbers)
	ui.battle = battle
	view.add_child(ui)
	get_window().size_changed.connect(_fit)
	get_window().min_size = Vector2i(640, 360)
	_fit()


func _process(_dt: float) -> void:
	if fins == Game.options.chibi:
		_fit()
	var o := battle.hero.sprite
	grand.texture = o.texture
	grand.hframes = o.hframes
	grand.frame = o.frame
	grand.flip_h = o.flip_h
	grand.offset = o.offset
	grand.position = (battle.world.position + battle.hero.position).round()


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
	# des monstres en pixels fins demandent un combat dessiné à la finesse de l'interface
	fins = not Game.options.chibi
	var px := 1.0 if fins else Actor.PX
	battle.scale = Vector2.ONE / px
	fond.scale = Vector2.ONE * px
	monde.size = Vector2i((s / px).ceil())
	box.scale = Vector2(k, k)
	ui.size = s
	battle.full = s
	battle.view = ui.layout(s, ins)
