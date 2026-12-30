class_name Ui
extends Control
## Interface : bandeau à l'encre, sorts, améliorations. Portrait (iPhone) ou paysage (PC).

const PANEL_W := 262.0
const PANEL_H := 270.0
const GOLD := Color("ffd98a")

var battle: Battle
var inset := Rect2()            ## marges de sécurité : position = haut/gauche, size = bas/droite
var landscape := false
var buy_n := 1

var top := Control.new()
var ink: TextureRect
var title: Label
var sub: Label
var bar: ProgressBar
var bar_text: Label
var gold: Label
var level: Label
var hp: ProgressBar
var retry: Button
var slots := {}
var slot_row := HBoxContainer.new()
var panel := PanelContainer.new()
var rows := {}
var modes: Array[Button] = []
var arms := {}
var toast: Label
var portrait: Control
var pill: TextureRect


static func font() -> Font:
	return load("res://assets/fonts/Jersey15.ttf")


static func box(n: String, m: int, pad := Vector2(6, 4)) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("res://assets/ui/%s.png" % n)
	s.set_texture_margin_all(m)
	s.content_margin_left = pad.x
	s.content_margin_right = pad.x
	s.content_margin_top = pad.y
	s.content_margin_bottom = pad.y
	return s


func _label(t: String, z: int, c := Color("f4ecff"), golden := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", z)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_outline_color", Color("120a1c"))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = MOUSE_FILTER_IGNORE
	if golden:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/gold.gdshader")
		m.set_shader_parameter("h", z * 1.35)
		l.material = m
	return l


func _button(t: String, z := 17) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = FOCUS_NONE
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", z)
	b.add_theme_constant_override("line_spacing", -5)
	for s: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(s, Color("fff6d8"))
	b.add_theme_color_override("font_disabled_color", Color("8c86a4"))
	b.add_theme_color_override("font_outline_color", Color("3a1608"))
	b.add_theme_constant_override("outline_size", 4)
	b.add_theme_stylebox_override("normal", box("btn", 5))
	b.add_theme_stylebox_override("hover", box("btn", 5))
	b.add_theme_stylebox_override("pressed", box("btn_down", 5))
	b.add_theme_stylebox_override("disabled", box("btn_off", 5))
	return b


func _bar(c: Color, edge: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.max_value = 1.0
	b.step = 0.0
	b.mouse_filter = MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("0b0812")
	bg.border_color = edge
	bg.set_border_width_all(1)
	var fg := StyleBoxFlat.new()
	fg.bg_color = c
	fg.border_color = c.lightened(0.35)
	fg.border_width_top = 2
	fg.set_expand_margin_all(-1)
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fg)
	return b


func _tex(n: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load("res://assets/%s.png" % n)
	t.mouse_filter = MOUSE_FILTER_IGNORE
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	return t


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(PRESET_FULL_RECT)
	top.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(top)
	_build_top()
	_build_slots()
	_build_panel()
	toast = _label("", 34, Color.WHITE, true)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.add_theme_constant_override("outline_size", 8)
	toast.modulate.a = 0.0
	add_child(toast)
	Game.changed.connect(refresh)
	battle.boss_started.connect(func() -> void: announce(Data.ENEMIES[battle.boss.kind].name))
	battle.boss_ended.connect(func(won: bool) -> void: announce("Étape %d !" % Game.stage if won else "Le boss t'échappe…"))
	refresh()


func _build_top() -> void:
	var k := _tex("ui/ink_small")
	k.stretch_mode = TextureRect.STRETCH_SCALE
	k.position = Vector2(26, 2)
	k.size = Vector2(150, 42)
	top.add_child(k)
	portrait = Control.new()
	portrait.size = Vector2(44, 44)
	portrait.position = Vector2(4, 2)
	portrait.mouse_filter = MOUSE_FILTER_IGNORE
	portrait.draw.connect(func() -> void:
		var c := Vector2(22, 22)
		portrait.draw_circle(c, 22, Color("120a1c"))
		portrait.draw_circle(c, 20.5, Color("c08a44"))
		portrait.draw_circle(c, 18.8, Color("171c30"))
		var face: Texture2D = load("res://assets/ui/portrait_%s.png" % Game.weapon)
		var pts := PackedVector2Array()
		var uv := PackedVector2Array()
		for i in 40:
			var q := Vector2.from_angle(TAU * i / 40.0)
			pts.append(c + q * 18.67)
			uv.append(Vector2(0.5, 0.5) + q * 0.5)
		portrait.draw_colored_polygon(pts, Color.WHITE, uv, face))
	top.add_child(portrait)
	level = _label("", 17, Color("f4ecff"))
	level.position = Vector2(54, 2)
	top.add_child(level)
	hp = _bar(Color("4cc46a"), Color("8a6a3a"))
	hp.position = Vector2(54, 24)
	hp.size = Vector2(96, 8)
	top.add_child(hp)
	pill = _tex("ui/ink_small")
	pill.stretch_mode = TextureRect.STRETCH_SCALE
	pill.size = Vector2(130, 32)
	top.add_child(pill)
	var c := _tex("ui/or")
	c.position = Vector2(14, 8)
	c.size = Vector2(16, 16)
	pill.add_child(c)
	gold = _label("0", 19, GOLD)
	gold.position = Vector2(36, 4)
	pill.add_child(gold)
	ink = _tex("ui/ink_bar")
	ink.stretch_mode = TextureRect.STRETCH_SCALE
	ink.size = Vector2(300, 62)
	top.add_child(ink)
	title = _label("", 20, Color.WHITE, true)
	title.position = Vector2(0, 4)
	title.size = Vector2(300, 20)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ink.add_child(title)
	bar = _bar(Color("c8283a"), Color("d8a050"))
	bar.position = Vector2(50, 31)
	bar.size = Vector2(200, 14)
	ink.add_child(bar)
	bar_text = _label("", 16)
	bar_text.position = Vector2(50, 26)
	bar_text.size = Vector2(200, 18)
	bar_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ink.add_child(bar_text)
	retry = _button("Affronter le boss", 19)
	retry.size = Vector2(160, 34)
	retry.pressed.connect(func() -> void: battle.retry_boss())
	add_child(retry)


func _build_slots() -> void:
	slot_row.add_theme_constant_override("separation", 4)
	slot_row.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(slot_row)
	for id: String in Data.SPELLS:
		var s := Control.new()
		s.custom_minimum_size = Vector2(40, 40)
		s.mouse_filter = MOUSE_FILTER_IGNORE
		var icon: Texture2D = load("res://assets/ui/spell_%s.png" % id)
		var frame := box("slot", 5)
		s.draw.connect(func() -> void:
			var open := Game.spell_unlocked(id)
			s.draw_style_box(frame, Rect2(0, 0, 40, 40))
			s.draw_texture_rect(icon, Rect2(4, 4, 32, 32), false, Color.WHITE if open else Color(0.22, 0.2, 0.3))
			var f := font()
			if not open:
				_center(s, f, "Ét. %d" % Data.SPELLS[id].stage, 16)
				return
			var cd: float = battle.cooldowns[id]
			if cd > 0.0:
				var h: float = 32.0 * cd / Data.SPELLS[id].cd
				s.draw_rect(Rect2(4, 4, 32, 32), Color(0.03, 0.02, 0.07, 0.35))
				s.draw_rect(Rect2(4, 4, 32, h), Color(0.03, 0.02, 0.07, 0.6))
				_center(s, f, ("%.1f" % cd).replace(".", ","), 20)
			else:
				s.draw_rect(Rect2(3, 3, 34, 34), Data.SPELLS[id].color, false, 2.0))
		slots[id] = s
		slot_row.add_child(s)


func _center(c: Control, f: Font, t: String, z: int) -> void:
	var p := Vector2(0, 20 + z * 0.35)
	c.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_CENTER, 40, z, 5, Color("120a1c"))
	c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_CENTER, 40, z, Color.WHITE)


func _build_panel() -> void:
	panel.add_theme_stylebox_override("panel", box("panel", 7, Vector2(10, 8)))
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	panel.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	v.add_child(h)
	var t := _label("Entraînement", 22, Color.WHITE, true)
	t.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(t)
	for m: Array in [["x1", 1], ["x10", 10], ["Max", 0]]:
		var b := _button(m[0], 16)
		b.custom_minimum_size = Vector2(36, 28)
		b.pressed.connect(func() -> void:
			buy_n = m[1]
			refresh())
		b.set_meta("n", m[1])
		modes.append(b)
		h.add_child(b)
	var w := HBoxContainer.new()
	w.add_theme_constant_override("separation", 4)
	v.add_child(w)
	for id: String in Data.WEAPONS:
		var b := _button(Data.WEAPONS[id].name, 17)
		b.icon = load("res://assets/ui/portrait_%s.png" % id)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 22)
		b.add_theme_constant_override("h_separation", 2)
		b.custom_minimum_size = Vector2(0, 36)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: Game.equip(id))
		arms[id] = b
		w.add_child(b)
	for id: String in Data.UPGRADES:
		var u: Dictionary = Data.UPGRADES[id]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", box("card", 5, Vector2(8, 5)))
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 8)
		card.add_child(r)
		var i := _tex("ui/" + u.icon)
		i.custom_minimum_size = Vector2(24, 24)
		i.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		r.add_child(i)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", -5)
		col.size_flags_horizontal = SIZE_EXPAND_FILL
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		r.add_child(col)
		var a := _label("", 19)
		var b2 := _label("", 16, Color("b8b0d8"))
		col.add_child(a)
		col.add_child(b2)
		var b := _button("", 17)
		b.custom_minimum_size = Vector2(76, 40)
		b.pressed.connect(func() -> void: Game.buy(id, _count(id)))
		r.add_child(b)
		rows[id] = {"a": a, "b": b2, "btn": b}
		v.add_child(card)


func _count(id: String) -> int:
	return mini(buy_n, Game.room(id)) if buy_n > 0 else maxi(1, Game.affordable(id))


func refresh() -> void:
	portrait.queue_redraw()
	gold.text = Game.fmt(floorf(Game.gold))
	level.text = "Porteur · Ét. %d" % Game.stage
	for id: String in rows:
		var u: Dictionary = Data.UPGRADES[id]
		var r: Dictionary = rows[id]
		var n := _count(id)
		r.a.text = "%s  niv. %d" % [u.name, Game.levels[id]]
		r.b.text = "%s : %s" % [u.desc if u.desc.length() < 10 else "Vitesse", Game.stat_text(id)]
		if Game.room(id) == 0:
			r.btn.text = "Max"
			r.btn.disabled = true
		else:
			var c := Game.cost(id, n)
			r.btn.text = "+%s\n%s or" % [Game.fmt(n), Game.fmt(c)]
			r.btn.disabled = c > Game.gold
	for id: String in arms:
		arms[id].add_theme_stylebox_override("normal", box("btn" if id == Game.weapon else "btn_off", 5, Vector2(4, 2)))
	for b in modes:
		b.add_theme_stylebox_override("normal", box("btn" if b.get_meta("n") == buy_n else "btn_off", 5))


func _process(_dt: float) -> void:
	hp.value = battle.hero.hp / battle.hero.hp_max
	for s: Control in slots.values():
		s.queue_redraw()
	var b := battle.boss
	if b:
		title.text = Data.ENEMIES[b.kind].name
		bar.value = maxf(0.0, b.hp / b.hp_max)
		bar_text.text = "%s  ·  %.0f s" % [Game.fmt(maxf(0.0, ceilf(b.hp))), ceilf(battle.boss_time)]
	else:
		title.text = "Sanctuaire · Étape %d" % Game.stage
		bar.value = 1.0 if Game.farming else float(Game.kills) / Data.KILLS_PER_STAGE
		bar_text.text = "Récolte" if Game.farming else "%d/%d" % [Game.kills, Data.KILLS_PER_STAGE]
	retry.visible = Game.farming and battle.respawn <= 0.0 and b == null


func announce(t: String) -> void:
	toast.text = t
	toast.pivot_offset = toast.size / 2
	toast.scale = Vector2.ONE * 1.6
	var w := create_tween()
	w.tween_property(toast, "modulate:a", 1.0, 0.12)
	w.parallel().tween_property(toast, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.tween_interval(1.1)
	w.tween_property(toast, "modulate:a", 0.0, 0.4)


## Place tout et renvoie la zone visible du combat.
func layout(s: Vector2, ins: Rect2) -> Rect2:
	inset = ins
	landscape = s.x > s.y
	var area: Rect2
	if landscape:
		area = Rect2(0, 0, s.x - PANEL_W, s.y)
		panel.position = Vector2(s.x - PANEL_W, 0)
		panel.size = Vector2(PANEL_W, s.y)
	else:
		var h := PANEL_H + ins.size.y
		area = Rect2(0, 0, s.x, s.y - h + 6.0)
		panel.position = Vector2(0, s.y - h)
		panel.size = Vector2(s.x, h)
	top.position = ins.position + Vector2(2, 4)
	var w := area.size.x
	pill.position = Vector2(w - 134.0, 4)
	ink.position = Vector2((w - 300.0) / 2.0, 44)
	slot_row.reset_size()
	slot_row.position = Vector2((w - 178.0) / 2.0, area.size.y - 52.0)
	retry.position = Vector2((w - 160.0) / 2.0, area.size.y - 94.0)
	toast.position = Vector2(0, top.position.y + (112.0 if landscape else 150.0))
	toast.size = Vector2(w, 34)
	return area
