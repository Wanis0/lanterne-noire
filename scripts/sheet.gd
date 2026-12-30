class_name Drawer
extends PanelContainer
## Panneau en pixels, onglets en haut : entraînement, techniques, équipement, percée, royaume, registre, invocation...

const GROUPS := [["entrainement", "techniques", "talents", "percee", "renaissance"], ["equipement", "tenues", "heros", "invocation"], ["quetes", "missions", "royaume", "presence", "carte"]]
const HEAD := 36.0
const TITLES := {"entrainement": "Entraîner", "techniques": "Pouvoirs", "equipement": "Équipement", "percee": "Percée", "royaume": "Royaume", "quetes": "Registre", "invocation": "Invocation", "heros": "Armes", "tenues": "Persos", "presence": "Présence", "carte": "Carte", "reglages": "Réglages", "talents": "Talents", "missions": "Missions", "renaissance": "Renaître", "absence": "Pendant ton absence"}

var ui: Ui
var current := ""
var body := VBoxContainer.new()
var scroll := ScrollContainer.new()
var tabs := Style.row(3)
var extra := Style.row(5)            ## onglets du bas
var hint: Control                    ## bouton que montre la flèche du guide
var live: Array[Callable] = []       ## mises à jour sans reconstruire
var buy_n := 1
var slot := "arme"
var pick := 0
var look := ""                       ## tenue regardée
var won: Control
var place := 0                       ## case de pouvoir choisie
var spell := "feu"                   ## pouvoir regardé
var node := "0_0"                    ## talent regardé
var wiping := false


func _ready() -> void:
	visible = false
	add_theme_stylebox_override("panel", Style.box("p_panneau", Vector2(8, 7)))
	# socle clair sous les onglets
	draw.connect(func() -> void:
		draw_rect(Rect2(2, 4, size.x - 4, HEAD - 2), Color("3a3150"))
		draw_rect(Rect2(2, HEAD, size.x - 4, 2), Color("15111c"))
		draw_rect(Rect2(2, HEAD + 2, size.x - 4, 1), Color("5a4f74")))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	add_child(v)
	var h := Style.row(4)
	h.custom_minimum_size.y = HEAD - 8
	v.add_child(h)
	tabs.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(tabs)
	var x := Style.touch(Vector2(26, 28), close)
	x.add_child(Style.image("fermer", 26))
	h.add_child(x)
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	v.add_child(scroll)
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 5)
	scroll.add_child(body)
	extra.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(extra)


func toggle(id: String) -> void:
	if current == id:
		close()
	else:
		open(id)


func open(id: String) -> void:
	Son.joue("ouvrir")
	current = id
	wiping = false
	visible = true
	rebuild()
	scroll.scroll_vertical = 0


func close() -> void:
	if current != "":
		Son.joue("fermer")
	if current == "absence":
		Game.take_offline()
	current = ""
	visible = false
	ui.sheet_moved()


func layout(s: Vector2) -> Rect2:
	var t := ui.banner.position.y + 70.0
	if ui.landscape:
		size = Vector2(384, clampf(body.get_combined_minimum_size().y + (98.0 if extra.visible else 58.0), 180.0, s.y - 24))
		position = Vector2(s.x - ui.inset.size.x - 396, 12)
		return Rect2(0, 30, s.x - (396 if current != "" else 0), s.y - 90)
	var h := clampf(body.get_combined_minimum_size().y + (98.0 if extra.visible else 58.0), 150.0, minf(384.0, s.y * 0.47))
	size = Vector2(s.x - 8, h)
	position = Vector2(4, ui.nav.position.y - h - 2)
	return Rect2(0, t, s.x, position.y - t) if current != "" else Rect2(0, 0, s.x, s.y - 60.0)


func refresh() -> void:
	if current != "":
		for f in live:
			f.call()


func rebuild() -> void:
	live.clear()
	for c in body.get_children() + extra.get_children() + tabs.get_children():
		c.get_parent().remove_child(c)
		c.queue_free()
	hint = null
	var g: Array = [current]
	for l: Array in GROUPS:
		if l.has(current):
			g = l
	for id: String in g:
		var b := Style.button(TITLES[id], func() -> void: open(id), "actif" if id == current else "sombre", "cerne")
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 28
		b.clip_text = true
		b.draw.connect(func() -> void:
			if id != current and ui.dots.get(id, false):
				b.draw_texture(ui.tex.point, Vector2(b.size.x - 11, -2)))
		live.append(b.queue_redraw)
		tabs.add_child(b)
	call("_" + current)
	extra.visible = extra.get_child_count() > 0
	refresh()
	# la hauteur des textes n'est connue qu'une fois la mise en page faite
	await get_tree().process_frame
	ui.sheet_moved()


func _add(c: Control) -> void:
	body.add_child(c)


func _text(t: String, c := Style.GRIS, n := "texte") -> Label:
	var l := Style.label(t, n, c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	return l


# ---------------------------------------------------------------- entraînement
func _entrainement() -> void:
	for m: Array in [["x1", 1], ["x10", 10], ["Max", 0]]:
		var b := Style.button(m[0], func() -> void:
			buy_n = m[1]
			rebuild(), "actif" if buy_n == m[1] else "sombre")
		b.custom_minimum_size = Vector2(78, 30)
		extra.add_child(b)
	var want: String = Game.quest_def().kind
	for id: String in Data.UPGRADES:
		var u: Dictionary = Data.UPGRADES[id]
		if not Game.trained(id):
			_locked(u.name, "obj_" + u.icon, u.stage)
			continue
		var r := Style.row(8)
		r.add_child(Style.tile("obj_" + u.icon))
		var c := Style.column(4)
		var t := Style.row(4)
		var a := Style.label(u.name, "gras", Style.BRUN)
		a.size_flags_horizontal = SIZE_EXPAND_FILL
		var lv := Style.label("", "texte", Style.OCRE)
		t.add_child(a)
		t.add_child(lv)
		c.add_child(t)
		var d := Style.pill("gras")
		c.add_child(d)
		r.add_child(c)
		var b := _pay("Améliorer", func() -> String:
			var n := _count(id)
			return "Maximum" if Game.room(id) == 0 else ("+%s" % Game.fmt(n) if n > 1 else ""), func() -> float: return Game.cost_l(id, _count(id)), func() -> void:
			if Game.room(id) == 0:
				return
			if Game.buy(id, _count(id)):
				Son.joue("achat")
			else:
				ui.band("Pas assez d'or"))
		r.add_child(b)
		if want == id:
			hint = b
		live.append(func() -> void:
			lv.text = "Niv. %d" % Game.levels[id]
			d.text = Game.stat_text(id) + ("   x2 au niv. %d" % Game.next_step(id) if u.max == 0 else ""))
		_add(Style.card(r))


## Bouton vert à deux lignes : l'action, puis son prix, rouge si l'on n'a pas de quoi.
func _pay(t: String, more: Callable, price: Callable, f: Callable) -> Button:
	var b := Style.button("", f)
	b.custom_minimum_size = Vector2(100, 42)
	var coin: Texture2D = load("res://assets/ui/or_p.png")
	b.draw.connect(func() -> void:
		var m: String = more.call()
		if m == "Maximum":
			Style.write(b, Vector2(0, 25), m, "cerne", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, b.size.x)
			return
		Style.write(b, Vector2(0, 16), t + " " + m if m != "" else t, "cerne", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, b.size.x)
		var p: float = price.call()
		var n := Big.text(p)
		var x := roundf((b.size.x - Style.width(n, "cerne") - 17.0) / 2.0)
		b.draw_texture(coin, Vector2(x, 20))
		Style.write(b, Vector2(x + 17, 31), n, "cerne", Color("ff9a8a") if not Game.can_pay(p) else Color("fff0b0")))
	live.append(b.queue_redraw)
	return b


func _locked(t: String, icon: String, stage: int) -> void:
	var r := Style.row(8)
	var i := Style.tile(icon, 46 if icon.begins_with("obj") else 42)
	i.modulate = Color(0.45, 0.42, 0.42)
	r.add_child(i)
	var c := Style.column(4)
	c.add_child(Style.label(t, "gras", Style.DIM))
	c.add_child(Style.label("Terminer l'étape %d" % (stage - 1), "texte", Style.OCRE))
	r.add_child(c)
	r.add_child(Style.image("cadenas", 34))
	_add(Style.card(r, "verrou"))


func _count(id: String) -> int:
	return mini(buy_n, Game.room(id)) if buy_n > 0 else maxi(1, Game.affordable(id))


# ---------------------------------------------------------------- pouvoirs
## Ouvre le choix des pouvoirs sur une case précise.
func aim(i: int) -> void:
	place = i
	if Game.loadout[i] != "":
		spell = Game.loadout[i]
	open("techniques")


func _techniques() -> void:
	var top := Style.row(6)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in Data.SLOTS:
		var id: String = Game.loadout[i]
		var b := Style.touch(Vector2(50, 46), func() -> void:
			place = i
			if Game.loadout[i] != "":
				spell = Game.loadout[i]
			rebuild())
		b.draw.connect(func() -> void:
			b.draw_style_box(Style.box("cadre_4" if place == i else "case", Vector2.ZERO, 6 if place == i else 5), Rect2(3, 1, 44, 44))
			if Game.spell_unlocked(id):
				b.draw_texture(ui.tex["spell_" + id], Vector2(6, 4))
			else:
				Style.write(b, Vector2(0, 27), "Vide" if id == "" else "Ét. %d" % Data.SPELLS[id].stage, "texte", Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, 50.0))
		top.add_child(b)
	_add(top)
	var on := PackedStringArray()
	for c: String in Data.CLASSES:
		if Game.class_count(c) > 1:
			on.append("%s x%d : %s" % [Data.CLASSES[c].name, mini(3, Game.class_count(c)), Data.CLASSES[c].deux + (", " + Data.CLASSES[c].trois if Game.class_count(c) > 2 else "")])
	if Game.harmony():
		on.append(Data.HARMONIE_TEXT)
	_add(_text("\n".join(on) if on.size() else "Deux pouvoirs d'une même classe donnent un bonus.", Style.VERT if on.size() else Style.GRIS))
	var g := Style.row(2)
	g.alignment = BoxContainer.ALIGNMENT_CENTER
	for c: String in Data.CLASSES:
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 2)
		var h := Control.new()
		h.custom_minimum_size = Vector2(50, 22)
		var ci: Texture2D = load("res://assets/ui/cl_%s.png" % c)
		h.draw.connect(func() -> void:
			var n := Game.class_count(c)
			h.draw_texture(ci, Vector2(2, 0))
			Style.write(h, Vector2(26, 15), "%d/3" % mini(3, n), "texte", Data.CLASSES[c].color if n > 1 else Style.DIM))
		v.add_child(h)
		for id: String in Data.SPELLS:
			if Data.SPELLS[id].cl == c:
				v.add_child(_spell_cell(id))
		g.add_child(v)
	_add(g)
	_add(_spell_card(spell))


func _spell_cell(id: String) -> Button:
	var b := Style.touch(Vector2(50, 46), func() -> void:
		spell = id
		rebuild())
	b.draw.connect(func() -> void:
		var r := Rect2(3, 1, 44, 44)
		if not Game.spell_unlocked(id):
			b.draw_style_box(Style.box("p_verrou"), r)
			Style.write(b, Vector2(0, 27), "Ét. %d" % Data.SPELLS[id].stage, "texte", Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, 50.0)
		else:
			var worn: bool = Game.loadout.has(id)
			b.draw_style_box(Style.box("cadre_4" if worn else "case", Vector2.ZERO, 6 if worn else 5), r)
			b.draw_texture(ui.tex["spell_" + id], Vector2(6, 4), Color.WHITE if worn else Color(0.72, 0.7, 0.78))
			if Game.skills.has(id) and Game.skills[id].n >= Game.skill_need(id):
				b.draw_texture(ui.tex.point, Vector2(36, 0))
		if spell == id:
			b.draw_rect(Rect2(1.5, -0.5, 47, 47), Color.WHITE, false, 1.0))
	return b


func _spell_card(id: String) -> Control:
	var s: Dictionary = Data.SPELLS[id]
	var cl: Dictionary = Data.CLASSES[s.cl]
	var r := Style.row(8)
	var c := Style.column(3)
	c.add_child(Style.label("%s   %s" % [s.name, "Niv. %d" % Game.skill_level(id) if Game.spell_unlocked(id) else ""], "gras", Style.BRUN))
	c.add_child(_text(s.desc))
	if not Game.spell_unlocked(id):
		c.add_child(_text("Terminer l'étape %d" % (s.stage - 1), Style.OCRE))
	else:
		c.add_child(_text("Puissance %d %%, recharge %s s" % [roundi(Game.skill_mult(id) * 100.0), ("%.1f" % Game.cooldown(id)).replace(".", ",")], Style.OCRE))
	var n := Game.class_count(s.cl)
	c.add_child(_text("%s x2 : %s" % [cl.name, cl.deux], Style.VERT if n > 1 else Style.GRIS))
	c.add_child(_text("%s x3 : %s" % [cl.name, cl.trois], Style.VERT if n > 2 else Style.GRIS))
	r.add_child(c)
	if Game.spell_unlocked(id):
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 5)
		var worn := Game.loadout.has(id)
		var e := Style.button("Retirer" if worn else "Équiper", func() -> void:
			if worn:
				Game.drop_spell(id)
			else:
				Game.equip_spell(id, place)
				place = maxi(0, Game.loadout.find("")) if Game.loadout.has("") else place
			Son.joue("porter")
			rebuild(), "sombre" if worn else "vert")
		e.custom_minimum_size = Vector2(88, 34)
		v.add_child(e)
		if not worn:
			hint = e
		var have: int = Game.skills[id].n if Game.skills.has(id) else 0
		var u := Style.button("Améliorer\n%d/%d" % [have, Game.skill_need(id)], func() -> void:
			if Game.train_skill(id):
				Son.joue("porter")
				rebuild(), "or", "cerne")
		u.custom_minimum_size = Vector2(88, 38)
		u.disabled = have < Game.skill_need(id)
		v.add_child(u)
		r.add_child(v)
	return Style.card(r)


# ---------------------------------------------------------------- talents
func _talents() -> void:
	var h := Style.row(8)
	var l := Style.label("", "gras", Style.OCRE)
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(l)
	live.append(func() -> void: l.text = "%d point%s à placer" % [Game.talent_points(), "s" if Game.talent_points() > 1 else ""] if Game.talent_points() > 0 else "Un point par niveau de personnage")
	var f := Style.button("Tout reprendre", func() -> void:
		Game.forget_talents()
		Son.joue("fermer")
		rebuild(), "sombre", "cerne")
	f.custom_minimum_size = Vector2(104, 24)
	f.disabled = Game.talents_spent() == 0
	h.add_child(f)
	_add(h)
	for i in Data.TALENTS.size():
		var t: Dictionary = Data.TALENTS[i]
		var p := Control.new()
		p.custom_minimum_size = Vector2(340, 68)
		p.mouse_filter = MOUSE_FILTER_PASS
		p.draw.connect(func() -> void:
			var step := p.size.x / 5.0
			Style.write(p, Vector2(4, 8), t.name, "cerne", t.color)
			for k in 4:                      # le lien s'allume quand la case suivante est ouverte
				var on := Game.talent_open("%d_%d" % [i, k + 1])
				var x := roundf(step * (k + 0.5)) + 22.0
				p.draw_rect(Rect2(x, 30, roundf(step) - 44.0, 6), Style.NUIT)
				p.draw_rect(Rect2(x, 31, roundf(step) - 44.0, 4), t.color if on else Color("4a4262")))
		for k in 5:
			var id := "%d_%d" % [i, k]
			var d: Dictionary = t.nodes[k]
			var ic: Texture2D = load("res://assets/ui/%s.png" % d.icon)
			var b := Style.touch(Vector2(50, 58), func() -> void:
				if node == id and Game.can_learn(id):
					Game.learn(id)
					Son.joue("achat")
				node = id
				rebuild())
			b.draw.connect(func() -> void:
				var n := Game.talent(id)
				var open_ := Game.talent_open(id)
				b.draw_style_box(Style.box("cadre_4" if n > 0 else "case", Vector2.ZERO, 6 if n > 0 else 5) if open_ else Style.box("p_verrou"), Rect2(3, 0, 44, 44))
				Style.put(b, ic, Vector2(25, 22), Color.WHITE if n > 0 else Color(0.7, 0.68, 0.76) if open_ else Color(0.36, 0.34, 0.44))
				if node == id:
					b.draw_rect(Rect2(1.5, -1.5, 47, 47), Color.WHITE, false, 1.0)
				Style.write(b, Vector2(-10, 55), "%d/%d" % [n, d.max] if d.max > 0 else str(n), "cerne", Style.VERT if n > 0 and n == d.max else Style.PALE if n > 0 else Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, 70.0))
			p.resized.connect(func() -> void: b.position = Vector2(roundf(p.size.x / 5.0 * (k + 0.5)) - 25.0, 11))
			p.add_child(b)
		_add(p)
	var d := Game.talent_node(node)
	var r := Style.row(8)
	var c := Style.column(3)
	c.add_child(Style.label(d.name, "gras", Style.BRUN))
	var n := Game.talent(node)
	c.add_child(_text("%s %s   puis %s" % [Data.BOOSTS[d.k], _gain(d, n), _gain(d, n + 1)] if d.max == 0 or n < d.max else "%s %s" % [Data.BOOSTS[d.k], _gain(d, n)], Style.OCRE))
	if not Game.talent_open(node):
		var before: String = Data.TALENTS[int(node[0])].nodes[int(node[2]) - 1].name
		c.add_child(_text("Placer %d points dans %s" % [Data.TALENT_STEP, before]))
	r.add_child(c)
	var b := Style.button("Apprendre", func() -> void:
		if Game.learn(node):
			Son.joue("achat")
		rebuild())
	b.custom_minimum_size = Vector2(96, 38)
	hint = b
	live.append(func() -> void: b.disabled = not Game.can_learn(node))
	r.add_child(b)
	_add(Style.card(r))


## Effet d'un talent pour n points, écrit avec son signe.
func _gain(d: Dictionary, n: int) -> String:
	var v: float = d.v * n * 100.0
	return ("%s%s %%" % ["-" if d.k == "cd" else "+", str(roundi(v)) if absf(v - roundf(v)) < 0.01 else "%.1f" % v]).replace(".", ",")


# ---------------------------------------------------------------- équipement
func _equipement() -> void:
	hint = Style.button("Tout équiper", func() -> void:
		for s: String in Data.GEAR:
			if Game.best_gear(s) >= 0:
				Game.wear(s, Game.best_gear(s))
		Son.joue("porter")
		rebuild())
	hint.custom_minimum_size = Vector2(132, 32)
	extra.add_child(hint)
	var f := Style.button("Tout fusionner", func() -> void:
		var n := Game.fuse_all()
		Son.joue("recompense")
		ui.announce("%d fusion%s" % [n, "s" if n > 1 else ""], "Cinq pièces en trop en donnent une plus rare")
		rebuild(), "or")
	f.custom_minimum_size = Vector2(152, 32)
	extra.add_child(f)
	live.append(func() -> void: f.disabled = not Game.can_fuse())
	var kinds := Style.row(5)
	for s: String in Data.GEAR:
		var g: Dictionary = Data.GEAR[s]
		var b := Style.button("%s\n+%d %% %s" % [g.name, roundi(Game.gear_bonus(s) * 100.0), g.stat.to_lower()], func() -> void:
			slot = s
			pick = maxi(0, Game.worn[s])
			rebuild(), "actif" if slot == s else "sombre", "cerne")
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 40
		kinds.add_child(b)
	_add(kinds)
	var grid := Style.row(6)
	grid.alignment = BoxContainer.ALIGNMENT_CENTER
	for r in 6:
		var k := "%s_%d" % [slot, r]
		var own := Game.gear.has(k)
		var b := Style.touch(Vector2(54, 66), func() -> void:
			pick = r
			rebuild())
		b.add_child(Style.item("obj_" + k, r, 54, not own))
		b.draw.connect(func() -> void:
			if pick == r:
				b.draw_rect(Rect2(-1.5, -1.5, 57, 57), Color("fff4bc"), false, 1.0)
				b.draw_rect(Rect2(-2.5, -2.5, 59, 59), Color("f5b92c"), false, 1.0)
			Style.write(b, Vector2(0, 66), "Porté" if Game.worn[slot] == r else ("Niv. %d" % Game.gear[k].l if own else "-"), "texte", Style.OCRE if Game.worn[slot] == r else Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, 54.0))
		grid.add_child(b)
	_add(grid)
	var k := "%s_%d" % [slot, pick]
	var own := Game.gear.has(k)
	var row := Style.row(8)
	var c := Style.column(4)
	c.add_child(Style.label("%s  (%s)" % [Data.GEAR[slot].items[pick], Data.RARITY[pick]], "gras", Data.RARITY_COLOR[pick].lightened(0.25)))
	if own:
		c.add_child(_text("%s +%d %% une fois porté" % [Data.GEAR[slot].stat, roundi(Game.gear_value(slot, pick) * 100.0)], Style.OCRE))
		c.add_child(_text("Exemplaires en trop : %d" % Game.gear[k].n))
	else:
		c.add_child(_text("À trouver par invocation ou par fusion."))
	row.add_child(c)
	if own:
		var w := Style.button("Porter", func() -> void:
			Game.wear(slot, pick)
			Son.joue("porter")
			rebuild())
		w.disabled = Game.worn[slot] == pick
		w.custom_minimum_size = Vector2(66, 40)
		row.add_child(w)
		var u := Style.button("Renforcer\n%d/%d" % [Game.gear[k].n, Game.gear_need(k)], func() -> void:
			Game.forge(k)
			Son.joue("porter")
			rebuild(), "or", "cerne")
		u.disabled = Game.gear[k].n < Game.gear_need(k)
		u.custom_minimum_size = Vector2(80, 40)
		row.add_child(u)
	_add(Style.card(row))


# ---------------------------------------------------------------- percée
func _percee() -> void:
	var h := Style.row(14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	var a := Style.label(Game.rank_name(Game.rank), "grand")
	h.add_child(a)
	h.add_child(Style.image("pt_avancer", 24))
	h.add_child(Style.label(Game.rank_name(Game.rank + 1), "grand_or"))
	_add(h)
	var m := Style.label("Attaque et vie x%s   puis x%s" % [Big.text(Game.rank * Big.of(Data.RANK_POWER)), Big.text((Game.rank + 1) * Big.of(Data.RANK_POWER))], "gras", Style.OCRE)
	m.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add(m)
	for i in 2:
		var r := Style.row()
		var l := Style.label("", "texte", Style.BRUN)
		l.size_flags_horizontal = SIZE_EXPAND_FILL
		var v := Style.label("", "texte", Style.BRUN)
		r.add_child(l)
		r.add_child(v)
		_add(Style.card(r))
		live.append(func() -> void:
			var ok: bool = Game.level >= Game.rank_level() if i == 0 else Game.can_pay(Game.rank_cost_l())
			l.text = "Atteindre le niveau %d" % Game.rank_level() if i == 0 else "Offrir %s or" % Big.text(Game.rank_cost_l())
			v.text = "Fait" if ok else (str(Game.level) if i == 0 else Big.text(Game.purse))
			v.add_theme_color_override("font_color", Style.VERT if ok else Style.ROUGE))
	var b := Style.button("Tenter la percée", func() -> void:
		if Game.rank_up():
			ui.battle.celebrate()
			ui.announce(Game.rank_name(Game.rank), "Attaque et vie x2")
			rebuild())
	b.custom_minimum_size.y = 42
	hint = b
	live.append(func() -> void: b.disabled = not Game.can_rank())
	_add(b)


# ---------------------------------------------------------------- renaissance
func _renaissance() -> void:
	var h := Style.row(8)
	h.add_child(Style.tile("ic_renaissance"))
	var c := Style.column(4)
	c.add_child(_text("Repartir de l'étape %d. Or, entraînement, niveau et rang reviennent à zéro. Objets, pouvoirs, talents, personnages et jade restent." % Game.start_stage()))
	var g := Style.label("", "gras", Style.OCRE)
	c.add_child(g)
	h.add_child(c)
	_add(Style.card(h, "carte_or"))
	var b := Style.button("Toucher encore pour renaître" if wiping else "Renaître", func() -> void:
		if not wiping:
			wiping = true
			rebuild()
			return
		wiping = false
		var n := Game.be_reborn()
		if n > 0:
			close()
			ui.battle.celebrate()
			ui.reward("Renaissance", "braise", "%d braises" % n))
	b.custom_minimum_size.y = 38
	hint = b
	live.append(func() -> void:
		var ok := Game.can_be_reborn()
		b.disabled = not ok or ui.battle.boss != null or Game.trial != ""
		g.text = "Gain : %d braises, plus si tu vas plus loin" % Game.braises_for(Game.best) if ok else "À partir de l'étape %d (tu en es à %d)" % [Data.REBIRTH, Game.best])
	_add(b)
	var m := Style.row(5)
	m.alignment = BoxContainer.ALIGNMENT_CENTER
	m.add_child(Style.image("braise", 22))
	var have := Style.label("", "moyen_or")
	m.add_child(have)
	live.append(func() -> void: have.text = "%d braises" % Game.braises)
	_add(m)
	for id: String in Data.PERKS:
		var p: Dictionary = Data.PERKS[id]
		var r := Style.row(8)
		r.add_child(Style.tile(p.icon, 42))
		var v := Style.column(4)
		var n: int = Game.perks[id]
		v.add_child(Style.label("%s   Niv. %d" % [p.name, n], "gras", Style.BRUN))
		var now := "" if n == 0 else ("   (x%s)" % Big.text(Game.perk_l(id)) if id in ["atk", "hp", "or"] else "   (+%d %%)" % (30 * n) if id == "xp" else "   (étape %d)" % Game.start_stage())
		v.add_child(_text("%s par niveau%s" % [p.desc, now], Style.OCRE))
		r.add_child(v)
		var u := Style.button("%d braises" % Game.perk_cost(id) if Game.perk_cost(id) > 1 else "1 braise", func() -> void:
			if Game.buy_perk(id):
				Son.joue("achat")
				rebuild(), "or", "cerne")
		u.custom_minimum_size = Vector2(90, 34)
		live.append(func() -> void: u.disabled = Game.braises < Game.perk_cost(id))
		r.add_child(u)
		_add(Style.card(r))


# ---------------------------------------------------------------- royaume secret
func _royaume() -> void:
	var f: int = Game.trial_level.tour
	var tr := Style.row(9)
	tr.add_child(Style.tile("tour_g"))
	var tc := Style.column(4)
	tc.add_child(Style.label("Tour sans fin   Étage %d" % f, "gras", Style.BRUN))
	tc.add_child(_text("Un gardien par étage, sans limite d'essais. Tu montes jusqu'à la défaite."))
	var big := ceili(f / 10.0) * 10
	tc.add_child(Style.label("Étage %d : %d jade et %d braises" % [big, Game.floor_reward(big)[0], Game.floor_reward(big)[1]], "texte", Style.OCRE))
	tr.add_child(tc)
	var go := Style.button("Monter", func() -> void:
		ui.battle.start_trial("tour")
		close())
	go.custom_minimum_size = Vector2(78, 40)
	go.disabled = ui.battle.boss != null or Game.trial != ""
	tr.add_child(go)
	if Game.quest_def().kind == "floor":
		hint = go
	_add(Style.card(tr, "carte_or"))
	_add(_text("Un gardien, trente secondes. Trois essais par jour dans chaque lieu."))
	for id: String in Data.TRIALS:
		var t: Dictionary = Data.TRIALS[id]
		var r := Style.row(9)
		r.add_child(Style.tile(id + "_g"))
		var c := Style.column(4)
		c.add_child(Style.label("%s  Niv. %d" % [t.name, Game.trial_level[id]], "gras", Style.BRUN))
		c.add_child(_text(t.desc))
		c.add_child(Style.label("Récompense : %s %s" % [Big.text(Game.trial_reward_l(id)), id], "texte", Style.OCRE))
		r.add_child(c)
		var b := Style.button("Entrer\n%d/%d" % [Game.tries[id], Data.TRIES], func() -> void:
			ui.battle.start_trial(id)
			close(), "vert", "cerne")
		if hint == null:
			hint = b
		b.disabled = Game.tries[id] < 1 or ui.battle.boss != null or Game.trial != ""
		b.custom_minimum_size = Vector2(78, 40)
		r.add_child(b)
		_add(Style.card(r))


# ---------------------------------------------------------------- registre
func _quetes() -> void:
	for i in range(Game.quest, mini(Game.quest + 3, Data.QUESTS.size() + 1)):
		var q: Dictionary = Data.QUESTS[i] if i < Data.QUESTS.size() else Data.REPEAT
		var r := Style.row(8)
		r.add_child(Style.tile("jade"))
		var c := Style.column(3)
		c.add_child(Style.label(q.text, "gras", Style.BRUN if i == Game.quest else Style.GRIS))
		var p := Style.label("%d jade" % q.jade, "texte", Style.OCRE)
		c.add_child(p)
		r.add_child(c)
		if i == Game.quest:
			var b := Style.button("", func() -> void:
				ui._tap_quest()
				if current == "quetes":
					rebuild())
			b.custom_minimum_size.x = 84
			live.append(func() -> void:
				b.text = "Recevoir" if Game.quest_done() else "%d/%d" % [mini(Game.quest_progress(), Game.quest_def().n), Game.quest_def().n]
				b.disabled = not Game.quest_done())
			r.add_child(b)
		_add(Style.card(r, "carte_or" if i == Game.quest else "carte"))
	_add(Style.label("Chronique", "moyen_or"))
	var l := _text("", Style.BRUN)
	live.append(func() -> void: l.text = "Puissance : %s\nPlus gros coup : %s\nÉtape la plus haute : %d\nÉtages de la tour : %d\nRenaissances : %d\nEnnemis vaincus : %s\nGardiens vaincus : %d\nÉpreuves réussies : %d" % [Big.text(Game.might_l()), Big.text(Game.best_hit), Game.peak, Game.trial_level.tour - 1, Game.births, Game.fmt(Game.stats.kill), Game.stats.boss, Game.stats.trial])
	_add(Style.card(l))


# ---------------------------------------------------------------- missions du jour et succès
func _missions() -> void:
	_add(Style.label("Missions du jour", "moyen_or"))
	for id: String in Game.missions():
		var m: Dictionary = Data.MISSIONS[id]
		_goal(m.icon, m.text % m.n, Game.today[id], m.n, Data.MISSION_JADE, Game.mission_ready(id), Game.today_done[id], func() -> int: return Game.claim_mission(id))
	var done := Game.missions().filter(func(k: String) -> bool: return Game.today_done[k]).size()
	_goal("jade", "Toutes les missions du jour", done, Data.MISSIONS_DAY, Data.MISSIONS_ALL, Game.mission_ready("all"), Game.today_done.all, func() -> int: return Game.claim_mission("all"))
	_add(Style.label("Succès", "moyen_or"))
	var l := Data.FEATS.keys()
	l.sort_custom(func(a: String, b: String) -> bool: return int(Game.feat_ready(a)) > int(Game.feat_ready(b)))
	for id: String in l:
		var g := Game.feat_goal(id)
		_goal(Data.FEATS[id].icon, Data.FEATS[id].text % Game.fmt(g if g > 0 else Data.FEATS[id].goals[-1]), Game.feat_value(id), g, Game.feat_jade(id), Game.feat_ready(id), g == 0, func() -> int: return Game.claim_feat(id))


## Une ligne d'objectif : icône, barre, récompense.
func _goal(icon: String, t: String, have: int, want: int, jade: int, ready_: bool, over: bool, claim: Callable) -> void:
	var r := Style.row(8)
	r.add_child(Style.tile(icon, 38))
	var c := Style.column(4)
	c.add_child(Style.label(t, "gras", Style.GRIS if over else Style.BRUN))
	var b := Control.new()
	b.custom_minimum_size = Vector2(60, 13)
	b.draw.connect(func() -> void:
		Style.bar(b, Rect2(0, 0, b.size.x, 13), 1.0 if over else minf(1.0, float(have) / want), Color("4fc35a") if ready_ or over else Color("4a8ae0"))
		Style.write(b, Vector2(0, 10), "Terminé" if over else "%s / %s" % [Game.fmt(mini(have, want)), Game.fmt(want)], "cerne", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, b.size.x))
	c.add_child(b)
	r.add_child(c)
	var u := Style.button("Reçu" if over else "%d jade" % jade, func() -> void:
		var j: int = claim.call()
		if j > 0:
			Son.joue("recompense")
			ui._loot("jade", "Jade +%d" % j)
			ui.band("+%d jade" % j)
			rebuild(), "or", "cerne")
	u.custom_minimum_size = Vector2(78, 34)
	u.disabled = not ready_
	r.add_child(u)
	_add(Style.card(r, "carte_or" if ready_ else "carte"))


# ---------------------------------------------------------------- invocation
func _invocation() -> void:
	for k: Array in [["gear", "Équipement", "equipement"], ["skill", "Pouvoirs", "techniques"]]:
		var kind: String = k[0]
		var r := Style.row(9)
		r.add_child(Style.tile("ic_" + k[2], 46))
		var c := Style.column(4)
		var a := Style.label("", "gras", Style.BRUN)
		c.add_child(a)
		var d := _text("")
		c.add_child(d)
		r.add_child(c)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		for n: int in [10, 30]:
			var b := Style.button("x%d   %d jade" % [n, n * Data.DRAW_COST], func() -> void: _roll(kind, n), "or", "cerne")
			b.custom_minimum_size = Vector2(104, 32)
			if n == 10 and Game.quest_def().kind == "draw_" + kind:
				hint = b
			live.append(func() -> void: b.disabled = Game.jade < n * Data.DRAW_COST)
			v.add_child(b)
		r.add_child(v)
		live.append(func() -> void:
			var lv := Game.draw_level(kind)
			a.text = "%s  Niv. %d" % [k[1], lv]
			if kind == "gear":
				var o := Game.odds(lv)
				var t := PackedStringArray()
				for i in 6:
					t.append("%s %s %%" % [Data.RARITY[i], ("%.2f" % (o[i] * 100.0)).replace(".", ",")])
				d.text = ", ".join(t)
			else:
				d.text = "Un des pouvoirs que tu connais (%d sur %d). Les doubles servent à l'améliorer." % [Game.known().size(), Data.SPELLS.size()] + "")
		_add(Style.card(r))
	_add(_text("Le jade se gagne en jouant : missions, succès, présence, étapes, tour et Source de jade."))


func _roll(kind: String, n: int) -> void:
	var got := Game.summon(kind, n)
	if got.is_empty():
		return
	Son.joue("invocation")
	Son.vibre(60, 0.5)
	if won:
		won.queue_free()
	won = ColorRect.new()
	won.color = Color(0.04, 0.03, 0.07, 0.95)
	won.size = ui.size
	ui.add_child(won)
	won.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			won.queue_free()
			won = null)
	var cols := 5 if not ui.landscape else 10
	var s := 62.0
	var rows := ceili(float(n) / cols)
	var o := Vector2((ui.size.x - cols * (s + 8) + 8) / 2, (ui.size.y - rows * (s + 8)) / 2).round()
	var t := Style.label("Invocation", "geant_or")
	t.size = Vector2(ui.size.x, 48)
	t.position.y = o.y - 72
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	won.add_child(t)
	var hint := Style.label("Toucher pour continuer", "gras", Style.DIM)
	hint.size = Vector2(ui.size.x, 20)
	hint.position.y = o.y + rows * (s + 8) + 12
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	won.add_child(hint)
	if kind == "gear":
		for i in got.size():
			if int(got[i][-1]) >= 4:                 # légendaire ou mythique : le son attend sa case
				won.create_tween().tween_callback(Son.joue.bind("rare")).set_delay(0.04 * i + 0.15)
				break
	for i in got.size():
		var g: String = got[i]
		var rar := int(g[-1]) if kind == "gear" else 3
		var c := Style.item("obj_" + g if kind == "gear" else "spell_" + g, rar, s)
		c.position = o + Vector2(i % cols, i / cols) * (s + 8)
		c.pivot_offset = Vector2.ONE * s / 2
		c.scale = Vector2.ZERO
		if kind == "gear" and rar >= 2:
			var h := TextureRect.new()
			h.texture = ui.battle.tex.glow
			h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			h.size = Vector2.ONE * s * 1.8
			h.position = -Vector2.ONE * s * 0.4
			h.modulate = Data.RARITY_COLOR[rar]
			h.mouse_filter = MOUSE_FILTER_IGNORE
			h.show_behind_parent = true
			c.add_child(h)
			c.move_child(h, 0)
		won.add_child(c)
		c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.22).set_delay(0.04 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ---------------------------------------------------------------- héros, présence, carte, réglages, absence
func _heros() -> void:
	for id: String in Data.WEAPONS:
		var w: Dictionary = Data.WEAPONS[id]
		var r := Style.row(9)
		r.add_child(Style.tile("portrait_" + id + ("" if Game.skin == "voyage" else "_" + Game.skin), 46))
		var c := Style.column(4)
		c.add_child(Style.label(w.name, "gras", Style.BRUN))
		c.add_child(_text(w.desc))
		r.add_child(c)
		var b := Style.button("Choisi" if id == Game.weapon else "Choisir", func() -> void:
			Game.equip(id)
			Son.joue("porter")
			rebuild())
		b.disabled = id == Game.weapon
		b.custom_minimum_size.x = 82
		r.add_child(b)
		_add(Style.card(r, "carte_or" if id == Game.weapon else "carte"))


## Les personnages en grille, puis celle qu'on regarde : le héros animé, son effet, sa condition.
func _tenues() -> void:
	if look == "":
		look = Game.skin
	var g := GridContainer.new()
	g.columns = 8 if ui.landscape else 7
	g.size_flags_horizontal = SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 2)
	for id: String in Data.SKINS:
		var own := Game.skins.has(id)
		var b := Style.touch(Vector2(48 if not ui.landscape else 44, 62), func() -> void:
			look = id
			rebuild())
		var t := Style.tile("portrait_" + _worn_look(id), 44)
		t.position.x = roundf((b.size.x - 44.0) / 2.0)
		if not own:
			t.modulate = Color(0.45, 0.42, 0.5)
		b.add_child(t)
		b.draw.connect(func() -> void:
			if look == id:
				b.draw_rect(Rect2(t.position - Vector2(1.5, 1.5), Vector2(47, 47)), Color("f5b92c"), false, 1.0)
			var s := "Choisi" if id == Game.skin else "Niv. %d" % Game.skins[id] if own else "Prêt !" if Game.skin_ready(id) else "-"
			Style.write(b, Vector2(0, 58), s, "texte", Style.OCRE if id == Game.skin else Style.VERT if s == "Prêt !" else Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, b.size.x))
		g.add_child(b)
	_add(g)
	var s: Dictionary = Data.SKINS[look]
	var own := Game.skins.has(look)
	var row := Style.row(8)
	var show_ := Panel.new()
	show_.add_theme_stylebox_override("panel", Style.box("case"))
	show_.custom_minimum_size = Vector2(132, 128)
	show_.mouse_filter = MOUSE_FILTER_IGNORE
	var sheet_: Texture2D = load("res://assets/sprites/hero_%s_idle.png" % _worn_look(look))
	show_.draw.connect(func() -> void:
		var i := int(ui.battle.clock * 8.0) % 8
		show_.draw_texture_rect_region(sheet_, Rect2(4, 4, 124, 120), Rect2(i * 270 + 32, 77, 124, 120), Color.WHITE if own else Color(0.5, 0.48, 0.58)))
	show_.set_meta("vif", true)
	row.add_child(show_)
	var c := Style.column(3)
	c.add_child(Style.label(s.name, "gras", Style.BRUN))
	if own:
		c.add_child(_text("Niveau %d" % Game.skins[look]))
	for k: String in s.boost:
		c.add_child(_text("%s +%d %%" % [Data.BOOSTS[k], roundi(Game.skin_value(look, k) * 100.0)], Style.OCRE))
	c.add_child(Style.label(Data.SIGNATURES[look].name, "gras", (Data.SIGNATURES[look].color as Color).lightened(0.2)))
	c.add_child(_text(Data.SIGNATURES[look].desc))
	if not own:
		var p := Game.skin_progress(look)
		c.add_child(_text("%s (%s)" % [Data.NEEDS[s.need[0]] % s.need[1], Game.fmt(mini(p[0], p[1]))]))
	row.add_child(c)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	var pad := Control.new()
	pad.size_flags_vertical = SIZE_EXPAND_FILL
	c.add_child(pad)
	var v := Style.row(4)
	var a := Style.button("Choisi" if look == Game.skin else "Jouer" if own else "Obtenir", func() -> void:
		if own:
			Game.wear_skin(look)
			Son.joue("porter")
		elif Game.take_skin(look):
			ui.battle.celebrate()
			ui.announce(s.name, "Nouveau personnage")
		rebuild())
	a.custom_minimum_size = Vector2(84, 40)
	v.add_child(a)
	if not own:
		hint = a
	live.append(func() -> void: a.disabled = look == Game.skin or not (own or Game.skin_ready(look)))
	if own:
		var full: bool = Game.skins[look] >= Data.SKIN_MAX
		var u := Style.button("Maximum" if full else "Améliorer\n%s jade" % Game.fmt(Game.skin_cost(look)), func() -> void:
			if Game.raise_skin(look):
				Son.joue("achat")
			rebuild(), "or", "cerne")
		u.custom_minimum_size = Vector2(84, 40)
		live.append(func() -> void: u.disabled = full or Game.jade < Game.skin_cost(look))
		v.add_child(u)
	c.add_child(v)
	_add(Style.card(row))
	_add(_text("Le personnage joué donne tout son effet, les autres personnages possédés 20 %."))


## Planches et portrait d'une tenue avec l'arme du moment.
func _worn_look(id: String) -> String: return Game.weapon + ("" if id == "voyage" else "_" + id)


func _process(_dt: float) -> void:
	if current == "tenues":
		for p: Control in body.find_children("*", "Panel", true, false):
			if p.has_meta("vif"):
				p.queue_redraw()


func _presence() -> void:
	_add(_text("Un cadeau par jour. Un jour manqué ne fait rien perdre."))
	var g := GridContainer.new()
	g.columns = 7
	g.add_theme_constant_override("h_separation", 5)
	for i in 7:
		var c := Style.column(4)
		var at := Game.day_index % 7
		var past := i < at or (Game.day_taken and at == 0)
		c.add_child(Style.label("Jour %d" % (i + 1), "texte", Style.GRIS))
		var j := Style.image("jade", 24)
		c.add_child(j)
		var n := Style.label("Reçu" if past else str(Data.DAILY[i]), "gras", Style.GRIS if past else Style.OCRE)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(n)
		if past:
			j.modulate = Color(0.35, 0.35, 0.4)
		var p := Style.card(c, "carte_or" if i == at and not Game.day_taken else "carte")
		p.get_theme_stylebox("panel").content_margin_left = 3
		p.get_theme_stylebox("panel").content_margin_right = 3
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		g.add_child(p)
	_add(g)
	var b := Style.button("Reviens demain" if Game.day_taken else "Recevoir", func() -> void:
		ui.reward("Cadeau du jour", "jade", "%d jade" % Game.claim_day())
		rebuild())
	b.disabled = Game.day_taken
	b.custom_minimum_size.y = 42
	_add(b)


func _carte() -> void:
	var last := Data.chapter_of(Game.best)
	for c in range(last, maxi(-1, last - 12), -1):
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		var h := Style.row(4)
		h.add_child(Style.label("Chapitre %d" % (c + 1), "gras", Style.OCRE))
		h.add_child(Style.label(Data.CHAPTERS[c % Data.CHAPTERS.size()].name, "texte", Style.BRUN))
		v.add_child(h)
		var r := Style.row(5)
		for i in Data.STAGES_PER_CHAPTER:
			var s := c * Data.STAGES_PER_CHAPTER + i + 1
			var b := Style.button(str(s), func() -> void:
				Game.travel(s)
				close(), "actif" if s == Game.stage else "sombre")
			b.disabled = s > Game.best or ui.battle.boss != null
			b.size_flags_horizontal = SIZE_EXPAND_FILL
			r.add_child(b)
		v.add_child(r)
		_add(Style.card(v))


func _reglages() -> void:
	for o: Array in [["musique", "Musique"], ["bruits", "Bruitages"]]:
		var r := Style.row()
		r.add_child(_text(o[1], Style.BRUN))
		var v := int(Game.options[o[0]])
		var b := Style.button(["Non", "Faible", "Moyen", "Fort"][v], func() -> void:
			Game.options[o[0]] = (int(Game.options[o[0]]) + 1) % 4
			Son.regle()
			Son.joue("piece")
			rebuild(), "actif" if v > 0 else "sombre")
		b.custom_minimum_size.x = 84
		r.add_child(b)
		_add(Style.card(r))
	for o: Array in [["vibrations", "Vibrations (téléphone)"], ["chiffres", "Chiffres de dégâts"], ["secousses", "Secousses de l'écran"], ["discrets", "Effets discrets (transparents)"], ["chibi", "Monstres chibi, en gros pixels"], ["eco", "Économie d'énergie (30 images par seconde)"]]:
		var r := Style.row()
		r.add_child(_text(o[1], Style.BRUN))
		var b := Style.button("Oui" if Game.options[o[0]] else "Non", func() -> void:
			Game.options[o[0]] = not Game.options[o[0]]
			Game.apply_options()
			ui.battle.restyle()
			rebuild(), "actif" if Game.options[o[0]] else "sombre")
		b.custom_minimum_size.x = 60
		r.add_child(b)
		_add(Style.card(r))
	_add(Style.button("Toucher encore pour tout effacer et quitter" if wiping else "Effacer ma partie", func() -> void:
		if wiping:
			Game.wipe()
			get_tree().quit()
		wiping = true
		rebuild(), "actif" if wiping else "sombre", "cerne" if wiping else "moyen"))
	_add(_text("Effets en pixels : pixelfx, Patch et Hugo Duprez, licence MIT.", Style.DIM))


func _absence() -> void:
	var t := int(Game.offline.get("time", 0.0))
	_add(_text("La lanterne a veillé %d h %02d min sans toi." % [t / 3600, t / 60 % 60], Style.BRUN))
	var r := Style.row(10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_child(Style.image("or_g", 40))
	r.add_child(Style.label("+%s" % Big.text(Game.offline.get("gold", Big.ZERO)), "grand_or"))
	_add(Style.card(r))
	var x := Style.label("Expérience +%s" % Game.fmt(floorf(Game.offline.get("xp", 0.0))), "gras", Style.VERT)
	x.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add(x)
	var b := Style.button("Recevoir", close)
	b.custom_minimum_size.y = 42
	_add(b)
