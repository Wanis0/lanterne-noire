extends Control
## Assemble combat et interface. Tout est dessiné dans une petite image, un pixel par unité,
## puis agrandi d'un bloc. Le combat a sa propre image, deux fois moins fine : ses pixels sont deux fois plus gros.

var battle := Battle.new()
var ui := Ui.new()
var box := SubViewportContainer.new()
var view := SubViewport.new()
var monde := SubViewport.new()
var fond := TextureRect.new()
var grand := Sprite2D.new()          ## essai : héros en pixels fins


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
	battle.scale = Vector2.ONE / Actor.PX
	monde.add_child(battle)
	fond.texture = monde.get_texture()
	fond.scale = Vector2.ONE * Actor.PX
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.add_child(fond)
	if Battle.fin:
		grand.centered = false
		grand.material = battle.hero.mat
		view.add_child(grand)
	ui.battle = battle
	view.add_child(ui)
	get_window().size_changed.connect(_fit)
	get_window().min_size = Vector2i(640, 360)
	_fit()


func _process(_dt: float) -> void:
	if not Battle.fin:
		return
	var h := battle.hero
	var n: int = h.anims[h.anim].n
	grand.texture = load("res://assets/sprites/fin_%s_%s_%s.png" % [Game.weapon, Game.skin, h.anim])
	grand.hframes = n
	grand.frame = h.sprite.frame
	grand.flip_h = h.facing < 0.0
	grand.offset = Vector2(-100.0 if h.facing > 0.0 else 100.0 - 270.0, -192.0)
	grand.position = (battle.world.position + h.position).round()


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
	monde.size = Vector2i((s / Actor.PX).ceil())
	box.scale = Vector2(k, k)
	ui.size = s
	battle.full = s
	battle.view = ui.layout(s, ins)
