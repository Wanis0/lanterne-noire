class_name Style
## Briques d'interface : encre et or sur le combat, parchemin dans les panneaux.

const GOLD := Color("ffcf7a")
const PALE := Color("fff8ea")
const DIM := Color("c4b8a6")
const INK := Color("120c10")
# sur parchemin
const BRUN := Color("4a2f20")
const OCRE := Color("b0541a")
const GRIS := Color("8a7460")
const PAPIER := Color("e6d8ba")
const CREME := Color("f7efdc")


static func font(title := false) -> Font:
	return load("res://assets/fonts/%s.ttf" % ("Knewave-Regular" if title else "MPlusRounded-Black"))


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


## Texte clair : cerné de sombre. Texte sombre : posé tel quel sur le papier.
static func label(t: String, z := 12, c := PALE, title := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font(title))
	l.add_theme_font_size_override("font_size", z)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.05, 0.9))
	l.add_theme_constant_override("outline_size", 4 if c.get_luminance() > 0.5 else 0)
	l.add_theme_constant_override("line_spacing", -4)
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


## Bouton en relief : tranche sombre en bas, reflet en haut.
static func relief(bg: Color, edge: Color, down := false) -> StyleBoxFlat:
	var s := flat(bg, edge, 1, 7, Vector2(8, 4))
	s.border_width_bottom = 1 if down else 4
	s.border_width_top = 3 if down else 1
	s.anti_aliasing_size = 0.6
	return s


## kind : "vert" (action), "or" (dépense de jade), "sombre" (choix), "actif" (choix retenu).
static func dress(b: Button, kind: String) -> void:
	var c := {"vert": [Color("4aa588"), Color("1f5a4c")], "or": [Color("e39a35"), Color("8a4a12")], "actif": [Color("df7f2a"), Color("8a3f10")], "sombre": [Color("c9b48f"), Color("8f7650")]}
	var p: Array = c[kind]
	b.add_theme_stylebox_override("normal", relief(p[0], p[1]))
	b.add_theme_stylebox_override("hover", relief(p[0].lightened(0.08), p[1]))
	b.add_theme_stylebox_override("pressed", relief(p[0].darkened(0.12), p[1], true))
	b.add_theme_stylebox_override("disabled", relief(Color("b5ab9c"), Color("857a6c")))
	b.add_theme_color_override("font_outline_color", p[1].darkened(0.35))


static func button(t: String, f: Callable, kind := "vert", z := 12) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", z)
	b.add_theme_constant_override("line_spacing", -5)
	b.add_theme_constant_override("outline_size", 4)
	for s: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(s, Color("fffaf0"))
	b.add_theme_color_override("font_disabled_color", Color("ece6dc"))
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


static func card(child: Control, edge := Color("bfa579"), bg := CREME) -> PanelContainer:
	var p := PanelContainer.new()
	var s := flat(bg, edge, 1, 7, Vector2(7, 5))
	s.border_width_bottom = 3
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.add_child(child)
	return p


## Icône dans son carré sombre.
static func tile(n: String, s: float, k := 0.8) -> Control:
	var c := Panel.new()
	c.custom_minimum_size = Vector2(s, s)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_theme_stylebox_override("panel", flat(Color("2c2430"), Color("9a7440"), 2, 6))
	var i := image(n, s * k)
	i.position = Vector2.ONE * s * (1.0 - k) / 2.0
	c.add_child(i)
	return c


## Valeur dans une pastille grise.
static func pill(z := 12) -> Label:
	var l := label("", z, BRUN)
	l.add_theme_stylebox_override("normal", flat(Color("d9ccb2"), Color.TRANSPARENT, 0, 8, Vector2(8, 0)))
	l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return l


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
		c.modulate = Color(0.45, 0.42, 0.45)
	return c


static func write(c: CanvasItem, p: Vector2, t: String, z: int, col := PALE, align := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, title := false) -> void:
	var f := font(title)
	if col.get_luminance() > 0.5:
		c.draw_string_outline(f, p, t, align, w, z, 4, Color(0.04, 0.02, 0.04, 0.9 * col.a))
	c.draw_string(f, p, t, align, w, z, col)
