class_name Style
## Briques d'interface : encre sombre, filets d'or, texte clair.

const GOLD := Color("ffcf7a")
const PALE := Color("f6eedd")
const DIM := Color("a89c8c")
const INK := Color("120c10")


static func font(title := false) -> Font:
	return load("res://assets/fonts/NotoSans-%s.ttf" % ("BoldItalic" if title else "SemiBold"))


static func flat(bg: Color, edge := Color.TRANSPARENT, w := 1, r := 5, pad := Vector2(8, 5)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(w if edge.a > 0.0 else 0)
	s.set_corner_radius_all(r)
	s.content_margin_left = pad.x
	s.content_margin_right = pad.x
	s.content_margin_top = pad.y
	s.content_margin_bottom = pad.y
	return s


static func label(t: String, z := 12, c := PALE, title := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font(title))
	l.add_theme_font_size_override("font_size", z)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.05, 0.85))
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_constant_override("line_spacing", -2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func image(n: String, s: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/ui/%s.png" % n)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(s, s)
	t.size = Vector2(s, s)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## kind : "or" (action), "sombre" (choix), "actif" (choix retenu).
static func dress(b: Button, kind: String) -> void:
	var c := {"or": [Color("b8641c"), Color("ffcf7a")], "actif": [Color("7a4418"), Color("ffcf7a")], "sombre": [Color("2a2226"), Color("6a5848")]}
	var p: Array = c[kind]
	b.add_theme_stylebox_override("normal", flat(p[0], p[1]))
	b.add_theme_stylebox_override("hover", flat(p[0].lightened(0.08), p[1]))
	b.add_theme_stylebox_override("pressed", flat(p[0].darkened(0.3), p[1]))
	b.add_theme_stylebox_override("disabled", flat(Color("2a2428"), Color("4a4144")))


static func button(t: String, f: Callable, kind := "or", z := 12) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", z)
	b.add_theme_constant_override("line_spacing", -3)
	for s: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(s, Color("fff6de"))
	b.add_theme_color_override("font_disabled_color", Color("877c78"))
	b.custom_minimum_size.y = 32
	dress(b, kind)
	b.pressed.connect(f)
	return b


## Zone tactile sans habillage, avec un léger rebond.
static func touch(size: Vector2, f: Callable) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = size
	b.size = size
	b.pivot_offset = size / 2
	for s: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b.button_down.connect(func() -> void: b.scale = Vector2.ONE * 0.92)
	b.button_up.connect(func() -> void: b.scale = Vector2.ONE)
	b.pressed.connect(f)
	return b


static func row(sep := 6) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return h


static func column(sep := 0) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


static func card(child: Control, edge := Color("4c3f38"), bg := Color(0.115, 0.09, 0.105, 0.95)) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", flat(bg, edge, 1, 6, Vector2(9, 6)))
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.add_child(child)
	return p


## Objet dans son cadre de rareté.
static func item(icon: String, frame: int, s: float, dark := false) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(s, s)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(image("cadre_%d" % frame, s))
	var i := image(icon, s * 0.78)
	i.position = Vector2.ONE * s * 0.11
	c.add_child(i)
	if dark:
		c.modulate = Color(0.32, 0.3, 0.34)
	return c


static func write(c: CanvasItem, p: Vector2, t: String, z: int, col := PALE, align := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, title := false) -> void:
	var f := font(title)
	c.draw_string_outline(f, p, t, align, w, z, 4, Color(0.04, 0.02, 0.04, 0.9 * col.a))
	c.draw_string(f, p, t, align, w, z, col)
