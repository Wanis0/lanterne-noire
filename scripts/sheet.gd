class_name Drawer
extends PanelContainer
## Panneau en pixels, onglets en haut : entraînement, techniques, équipement, percée, royaume, registre, invocation...

const GROUPS := [["entrainement", "techniques", "percee", "heros"], ["equipement", "invocation"], ["quetes", "royaume", "presence", "carte"]]
const HEAD := 36.0
const TITLES := {"entrainement": "Entraîner", "techniques": "Techniques", "equipement": "Équipement", "percee": "Percée", "royaume": "Royaume", "quetes": "Registre", "invocation": "Invocation", "heros": "Héros", "presence": "Présence", "carte": "Carte", "reglages": "Réglages", "absence": "Pendant ton absence"}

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
var won: Control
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
	current = id
	wiping = false
	visible = true
	rebuild()
	scroll.scroll_vertical = 0


func close() -> void:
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
			return "Maximum" if Game.room(id) == 0 else ("+%s" % Game.fmt(n) if n > 1 else ""), func() -> float: return Game.cost(id, _count(id)), func() -> void:
			if Game.room(id) > 0 and not Game.buy(id, _count(id)):
				ui.band("Pas assez d'or"))
		r.add_child(b)
		if want == id:
			hint = b
		live.append(func() -> void:
			lv.text = "Niv. %d" % Game.levels[id]
			d.text = Game.stat_text(id))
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
		var n := Game.fmt(p)
		var x := roundf((b.size.x - Style.width(n, "cerne") - 17.0) / 2.0)
		b.draw_texture(coin, Vector2(x, 20))
		Style.write(b, Vector2(x + 17, 31), n, "cerne", Color("ff9a8a") if p > Game.gold else Color("fff0b0")))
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


# ---------------------------------------------------------------- techniques
func _techniques() -> void:
	for id: String in Data.SPELLS:
		var s: Dictionary = Data.SPELLS[id]
		if not Game.spell_unlocked(id):
			_locked(s.name, "spell_" + id, s.stage)
			continue
		var r := Style.row(8)
		r.add_child(Style.tile("spell_" + id, 42))
		var c := Style.column(3)
		var t := Style.row(4)
		var a := Style.label(s.name, "gras", Style.BRUN)
		a.size_flags_horizontal = SIZE_EXPAND_FILL
		var lv := Style.label("", "texte", Style.OCRE)
		t.add_child(a)
		t.add_child(lv)
		c.add_child(t)
		c.add_child(_text(s.desc))
		var d := Style.pill()
		c.add_child(d)
		r.add_child(c)
		var b := Style.button("", func() -> void: Game.train_skill(id), "vert", "cerne")
		b.custom_minimum_size = Vector2(84, 42)
		r.add_child(b)
		live.append(func() -> void:
			var n: int = Game.skills[id].n if Game.skills.has(id) else 0
			lv.text = "Niv. %d" % Game.skill_level(id)
			d.text = "Puissance %d %%, %s s" % [roundi(Game.skill_mult(id) * 100.0), str(s.cd).replace(".", ",")]
			b.text = "Améliorer\n%d/%d" % [n, Game.skill_need(id)]
			b.disabled = n < Game.skill_need(id))
		_add(Style.card(r))


# ---------------------------------------------------------------- équipement
func _equipement() -> void:
	hint = Style.button("Tout équiper", func() -> void:
		for s: String in Data.GEAR:
			if Game.best_gear(s) >= 0:
				Game.wear(s, Game.best_gear(s))
		rebuild())
	hint.custom_minimum_size = Vector2(132, 32)
	extra.add_child(hint)
	var f := Style.button("Tout fusionner", func() -> void:
		var n := Game.fuse_all()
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
			rebuild())
		w.disabled = Game.worn[slot] == pick
		w.custom_minimum_size = Vector2(66, 40)
		row.add_child(w)
		var u := Style.button("Renforcer\n%d/%d" % [Game.gear[k].n, Game.gear_need(k)], func() -> void:
			Game.forge(k)
			rebuild(), "or", "cerne")
		u.disabled = Game.gear[k].n < Game.gear_need(k)
		u.custom_minimum_size = Vector2(80, 40)
		row.add_child(u)
	_add(Style.card(row))


# ---------------------------------------------------------------- percée
func _percee() -> void:
	var next := mini(Game.rank + 1, Data.RANKS.size() - 1)
	var h := Style.row(14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	var a := Style.label(Data.RANKS[Game.rank], "grand")
	h.add_child(a)
	if next != Game.rank:
		h.add_child(Style.image("pt_avancer", 24))
		h.add_child(Style.label(Data.RANKS[next], "grand_or"))
	_add(h)
	var m := Style.label("Attaque et vie x%s" % ("%.2f" % pow(Data.RANK_POWER, Game.rank)).replace(".", ","), "gras", Style.OCRE)
	m.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add(m)
	if next == Game.rank:
		_add(_text("Tu as atteint le dernier rang."))
		return
	for i in 2:
		var r := Style.row()
		var l := Style.label("", "texte", Style.BRUN)
		l.size_flags_horizontal = SIZE_EXPAND_FILL
		var v := Style.label("", "texte", Style.BRUN)
		r.add_child(l)
		r.add_child(v)
		_add(Style.card(r))
		live.append(func() -> void:
			var ok: bool = Game.level >= Game.rank_level() if i == 0 else Game.gold >= Game.rank_cost()
			l.text = "Atteindre le niveau %d" % Game.rank_level() if i == 0 else "Offrir %s or" % Game.fmt(Game.rank_cost())
			v.text = "Fait" if ok else (str(Game.level) if i == 0 else Game.fmt(floorf(Game.gold)))
			v.add_theme_color_override("font_color", Style.VERT if ok else Style.ROUGE))
	var b := Style.button("Tenter la percée", func() -> void:
		if Game.rank_up():
			ui.battle.celebrate()
			ui.announce(Data.RANKS[Game.rank], "Attaque et vie x1,4")
			rebuild())
	b.custom_minimum_size.y = 42
	hint = b
	live.append(func() -> void: b.disabled = not Game.can_rank())
	_add(b)


# ---------------------------------------------------------------- royaume secret
func _royaume() -> void:
	_add(_text("Un gardien, trente secondes. Trois essais par jour dans chaque lieu."))
	for id: String in Data.TRIALS:
		var t: Dictionary = Data.TRIALS[id]
		var r := Style.row(9)
		r.add_child(Style.tile(id + "_g"))
		var c := Style.column(4)
		c.add_child(Style.label("%s  Niv. %d" % [t.name, Game.trial_level[id]], "gras", Style.BRUN))
		c.add_child(_text(t.desc))
		c.add_child(Style.label("Récompense : %s %s" % [Game.fmt(Game.trial_reward(id) * (Game.gold_mult() if id == "or" else 1.0)), id], "texte", Style.OCRE))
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
	live.append(func() -> void: l.text = "Puissance : %s\nÉtape la plus haute : %d\nEnnemis vaincus : %s\nGardiens vaincus : %d\nÉpreuves réussies : %d" % [Game.fmt(Game.might()), Game.best, Game.fmt(Game.stats.kill), Game.stats.boss, Game.stats.trial])
	_add(Style.card(l))


# ---------------------------------------------------------------- invocation
func _invocation() -> void:
	for k: Array in [["gear", "Équipement", "equipement"], ["skill", "Techniques", "techniques"]]:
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
				d.text = "Une des six techniques, au hasard. Les doubles servent à l'améliorer.")
		_add(Style.card(r))
	_add(_text("Le jade se gagne en jouant : quêtes, présence, étapes et Source de jade."))


func _roll(kind: String, n: int) -> void:
	var got := Game.summon(kind, n)
	if got.is_empty():
		return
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
		r.add_child(Style.tile("portrait_" + id, 46))
		var c := Style.column(4)
		c.add_child(Style.label(w.name, "gras", Style.BRUN))
		c.add_child(_text(w.desc))
		r.add_child(c)
		var b := Style.button("Choisi" if id == Game.weapon else "Choisir", func() -> void:
			Game.equip(id)
			rebuild())
		b.disabled = id == Game.weapon
		b.custom_minimum_size.x = 82
		r.add_child(b)
		_add(Style.card(r, "carte_or" if id == Game.weapon else "carte"))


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
	for o: Array in [["chiffres", "Chiffres de dégâts"], ["secousses", "Secousses de l'écran"], ["eco", "Économie d'énergie (30 images par seconde)"]]:
		var r := Style.row()
		r.add_child(_text(o[1], Style.BRUN))
		var b := Style.button("Oui" if Game.options[o[0]] else "Non", func() -> void:
			Game.options[o[0]] = not Game.options[o[0]]
			Game.apply_options()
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
	r.add_child(Style.label("+%s" % Game.fmt(Game.offline.get("gold", 0.0)), "grand_or"))
	_add(Style.card(r))
	var b := Style.button("Recevoir", close)
	b.custom_minimum_size.y = 42
	_add(b)
