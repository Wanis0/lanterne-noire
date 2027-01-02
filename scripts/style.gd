class_name Style
## Briques d'interface en pixels : plaques nuit à liseré clair, lettres biseautées, rubans, or.
## Un pixel dessiné = une unité ; aucune image n'est agrandie autrement que d'un facteur entier.

const GOLD := Color("ffde5e")
const PALE := Color("fbf8ff")
const DIM := Color("9a92b4")
const NUIT := Color("0d0a14")
const VERT := Color("9be86a")
const ROUGE := Color("ff7a5c")
# textes posés sur une plaque
const BRUN := PALE
const OCRE := Color("ffcf5e")
const GRIS := Color("b9b0d2")
const KINDS := {"vert": "vert", "or": "or", "actif": "rouge", "sombre": "violet"}

static var _fonts := {}
static var _tex := {}                 ## garde en mémoire les images des cadres dessinés à la volée


## Polices : texte (7 px), gras (7), cerne (7, contour), moyen (10, capitales), grand (14), geant (28).
static func font(n: String) -> FontFile:
	if not _fonts.has(n):
		var f: FontFile = load("res://assets/polices/%s.fnt" % n)
		f.modulate_color_glyphs = true
		_fonts[n] = f
	return _fonts[n]


static func height(n: String) -> int:
	return {"moyen": 10, "grand": 14, "geant": 28}.get(n.get_slice("_", 0), 7)


static func width(t: String, n: String) -> float:
	return font(n).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, height(n)).x


## Cadre extensible. Les images p_*, b_*, cadre_*, case et creux gardent leurs coins intacts.
static func box(n: String, pad := Vector2(8, 5), side := 5) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	if not _tex.has(n):
		_tex[n] = load("res://assets/ui/%s.png" % n)
	s.texture = _tex[n]
	s.set_texture_margin_all(side)
	s.content_margin_left = pad.x
	s.content_margin_right = pad.x
	s.content_margin_top = pad.y
	s.content_margin_bottom = pad.y
	return s


static func label(t: String, n := "gras", c := PALE) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font(n))
	l.add_theme_font_size_override("font_size", height(n))
	l.add_theme_color_override("font_color", c)
	l.add_theme_constant_override("line_spacing", 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Image à sa taille d'origine, centrée dans un carré de côté s.
static func image(n: String, s: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/ui/%s.png" % n)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	t.custom_minimum_size = Vector2(s, s)
	t.size = Vector2(s, s)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## kind : "vert" (action), "or" (dépense de jade), "sombre" (choix), "actif" (choix retenu).
static func dress(b: Button, kind: String) -> void:
	var up := box("b_%s_n" % KINDS[kind], Vector2(6, 4))
	var down := box("b_%s_p" % KINDS[kind], Vector2(6, 4))
	up.content_margin_bottom = 7
	down.content_margin_top = 6
	b.add_theme_stylebox_override("normal", up)
	b.add_theme_stylebox_override("hover", up)
	b.add_theme_stylebox_override("pressed", down)
	var off := up.duplicate()
	off.texture = load("res://assets/ui/b_gris_n.png")
	b.add_theme_stylebox_override("disabled", off)


static func button(t: String, f: Callable, kind := "vert", n := "moyen") -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", font(n))
	b.add_theme_font_size_override("font_size", height(n))
	b.add_theme_constant_override("line_spacing", 0)
	for s: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(s, PALE)
	b.add_theme_color_override("font_disabled_color", DIM)
	b.custom_minimum_size.y = 32
	dress(b, kind)
	b.pressed.connect(Son.joue.bind("toucher"))
	b.pressed.connect(f)
	return b


## Zone tactile sans habillage, qui s'éclaire sous le doigt.
static func touch(size: Vector2, f: Callable) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = size
	b.size = size
	for s: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b.button_down.connect(func() -> void: b.modulate = Color(1.35, 1.35, 1.35))
	b.button_up.connect(func() -> void: b.modulate = Color.WHITE)
	b.pressed.connect(Son.joue.bind("toucher"))
	b.pressed.connect(f)
	return b


static func row(sep := 6) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return h


static func column(sep := 3) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


## kind : "carte", "carte_or" (à retenir) ou "verrou".
static func card(child: Control, kind := "carte") -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box("p_" + kind, Vector2(6, 5)))
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.add_child(child)
	return p


## Icône dans sa case cerclée d'or.
## Dans une case, les monnaies prennent leur grand dessin.
static func grand(n: String) -> String:
	return n + "_g" if n in ["or", "jade", "braise", "tome", "horloge"] else n


static func tile(n: String, s := 46.0) -> Control:
	var c := Panel.new()
	c.custom_minimum_size = Vector2(s, s)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_theme_stylebox_override("panel", box("case"))
	c.add_child(image(grand(n), s))
	return c


## Valeur dans un creux sombre.
static func pill(n := "texte") -> Label:
	var l := label("", n, VERT)
	l.add_theme_stylebox_override("normal", box("creux", Vector2(6, 1)))
	l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return l


## Objet dans son cadre de rareté.
static func item(icon: String, frame: int, s: float, dark := false) -> Control:
	var c := Panel.new()
	c.custom_minimum_size = Vector2(s, s)
	c.size = Vector2(s, s)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_theme_stylebox_override("panel", box("cadre_%d" % frame, Vector2.ZERO, 6))
	c.add_child(image(icon, s))
	if dark:
		c.modulate = Color(0.42, 0.4, 0.5)
	return c


## Écrit à partir de la ligne de base p, calé sur la grille.
static func write(c: CanvasItem, p: Vector2, t: String, n := "cerne", col := PALE, align := HORIZONTAL_ALIGNMENT_LEFT, w := 0.0) -> void:
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		p.x += (w - width(t, n)) / 2.0
	elif align == HORIZONTAL_ALIGNMENT_RIGHT:
		p.x += w - width(t, n)
	c.draw_string(font(n), p.round(), t, HORIZONTAL_ALIGNMENT_LEFT, -1, height(n), col)


## Pose une image à sa taille, centrée en p.
static func put(c: CanvasItem, t: Texture2D, p: Vector2, col := Color.WHITE) -> void:
	if t == null:                        # dans le jeu exporté, une image absente fermerait l'application
		return
	c.draw_texture(t, (p - t.get_size() / 2.0).round(), col)


## Une case d'une planche horizontale de n images, coin haut gauche en p.
static func frame(c: CanvasItem, t: Texture2D, n: int, i: int, p: Vector2, col := Color.WHITE) -> void:
	if t == null:
		return
	var s := Vector2(t.get_width() / float(n), t.get_height())
	c.draw_texture_rect_region(t, Rect2(p.round(), s), Rect2(Vector2(s.x * clampi(i, 0, n - 1), 0), s), col)


## Barre : creux sombre, remplissage à trois tons, graduations, pointe blanche.
static func bar(c: CanvasItem, r: Rect2, f: float, col: Color, ticks := 0) -> void:
	c.draw_style_box(box("creux"), r)
	var q := r.grow(-2)
	var w := roundf(q.size.x * clampf(f, 0.0, 1.0))
	if w > 0.0:
		c.draw_rect(Rect2(q.position, Vector2(w, q.size.y)), col)
		c.draw_rect(Rect2(q.position, Vector2(w, maxf(1.0, floorf(q.size.y * 0.25)))), col.lerp(Color.WHITE, 0.55))
		var d := maxf(1.0, floorf(q.size.y * 0.3))
		c.draw_rect(Rect2(q.position + Vector2(0, q.size.y - d), Vector2(w, d)), col.lerp(Color("2a0a2c"), 0.42))
		if f < 1.0:
			c.draw_rect(Rect2(q.position + Vector2(w - 1.0, 0), Vector2(1, q.size.y)), Color.WHITE)
	for i in range(1, ticks):
		c.draw_rect(Rect2(q.position + Vector2(roundf(q.size.x * i / ticks), 0), Vector2(1, q.size.y)), Color(NUIT, 0.45))
