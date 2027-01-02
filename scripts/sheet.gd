class_name Drawer
extends PanelContainer
## Panneau en pixels, onglets en haut : entraînement, techniques, équipement, percée, royaume, registre, invocation...

## Les cinq sections de la barre du bas. Chaque écran est rangé à un seul endroit.
const SECTIONS := [
	{"name": "Héros", "icon": "entrainement", "tabs": ["entrainement", "techniques", "talents", "percee", "renaissance"]},
	{"name": "Arsenal", "icon": "equipement", "tabs": ["equipement", "ensembles", "runes", "heros", "invocation"]},
	{"name": "Troupe", "icon": "tenues", "tabs": ["tenues", "compagnons", "expeditions"]},
	{"name": "Aventure", "icon": "royaume", "tabs": ["carte", "royaume", "colosse", "defis", "bestiaire"]},
	{"name": "Journal", "icon": "quetes", "tabs": ["quetes", "missions", "presence", "fete", "recit"]}]
const NUIT := Color(0.17, 0.14, 0.26)        ## silhouette d'une créature inconnue
const TITLES := {"entrainement": "Entraîner", "techniques": "Pouvoirs", "talents": "Talents", "percee": "Percée", "renaissance": "Renaître",
	"equipement": "Équipement", "ensembles": "Ensembles", "runes": "Runes", "heros": "Armes", "invocation": "Invoquer",
	"tenues": "Personnages", "compagnons": "Compagnons", "expeditions": "Expéditions",
	"carte": "Carte", "royaume": "Épreuves", "colosse": "Colosse", "defis": "Défis", "bestiaire": "Bestiaire",
	"quetes": "Quêtes", "missions": "Missions", "presence": "Présence", "fete": "Fête", "recit": "Récit",
	"profil": "Mon profil", "reglages": "Réglages", "absence": "Pendant ton absence"}
## À quoi sert l'écran ouvert, sur la ligne du titre.
const ROLES := {"entrainement": "Ton or devient de la force", "techniques": "Les six pouvoirs que tu lances", "talents": "Un point par niveau gagné", "percee": "Passer au rang suivant", "renaissance": "Recommencer plus fort",
	"equipement": "Ce que tu portes", "ensembles": "Les trésors des gardiens rares", "runes": "Six bonus à poser", "heros": "Changer d'arme et la forger", "invocation": "Le jade contre des objets",
	"tenues": "Qui se bat pour toi", "compagnons": "Qui t'accompagne", "expeditions": "Envoyer les autres au loin",
	"carte": "Choisir où te battre", "royaume": "La tour et les lieux du jour", "colosse": "Un géant par semaine", "defis": "Renaître avec une contrainte", "bestiaire": "Les créatures rencontrées",
	"quetes": "Ce que la lanterne te demande", "missions": "Objectifs du jour et succès", "presence": "Un cadeau par jour", "fete": "Chaque samedi et dimanche", "recit": "L'histoire, à relire ici"}

var ui: Ui
const HAUTES := ["techniques", "runes", "expeditions", "profil", "tenues", "heros", "bestiaire", "equipement", "ensembles", "recit", "fete"]     ## écrans qui prennent plus de place
var current := ""
var body := VBoxContainer.new()
var scroll := ScrollContainer.new()
var tabs := Style.row(2)
var tete := Style.column(4)          ## nom de la section, puis ses onglets
var titre := Control.new()
var avis := ""                       ## quand s'ouvre l'onglet fermé qu'on vient de toucher
var vus := {}                        ## dernier écran ouvert dans chaque section
var extra := Style.row(5)            ## onglets du bas
var fixe := Style.column(0)          ## fiche qui reste en vue au-dessus du défilement
var hint: Control                    ## bouton que montre la flèche du guide
var live: Array[Callable] = []       ## mises à jour sans reconstruire
var buy_n := 1
var slot := "arme"
var pick := 0
var look := ""                       ## tenue regardée
var blade := ""                      ## arme regardée
var mue := 0                         ## forme qu'on essaie des yeux ; 0 : celle du moment
var friend := ""                     ## compagnon regardé
var won: Control
var bete := "loup"                   ## créature regardée
var parure := ""                     ## ensemble regardé, par son paysage
var piece := 0
var page := ""                       ## scène du récit dépliée
var relique := 0                     ## relique de monde regardée
var place := 0                       ## case de pouvoir choisie
var spell := "feu"                   ## pouvoir regardé
var node := "0_0"                    ## talent regardé
var wiping := false
var stone := "echo"                  ## rune regardée
var hole := 0                        ## place de rune choisie
var trip := "marche"                 ## expédition préparée
var envoy := ""                      ## personnage choisi pour partir
var trying := ""                     ## défi à confirmer
var copy := {}                       ## partie lue dans le presse-papiers, à confirmer


func _ready() -> void:
	visible = false
	add_theme_stylebox_override("panel", Style.box("p_panneau", Vector2(8, 7)))
	# bandeau sombre derrière le titre et les onglets
	draw.connect(func() -> void:
		var y := 7.0 + tete.size.y
		draw_rect(Rect2(2, 3, size.x - 4, y - 3), Color("15111c"))
		draw_rect(Rect2(2, y - 1, size.x - 4, 1), Color("75689a")))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	add_child(v)
	v.add_child(tete)
	var h := Style.row(4)
	tete.add_child(h)
	tete.add_child(tabs)
	titre.size_flags_horizontal = SIZE_EXPAND_FILL
	titre.mouse_filter = MOUSE_FILTER_IGNORE
	titre.draw.connect(func() -> void:
		var i := section(current)
		var nom: String = SECTIONS[i].name if i >= 0 else TITLES.get(current, "")
		Style.write(titre, Vector2(2, 18), nom, "moyen_or", Color.WHITE)
		Style.write(titre, Vector2(12 + Style.width(nom, "moyen_or"), 17), avis if avis != "" else ROLES.get(current, ""), "texte", Style.OCRE if avis != "" else Style.GRIS))
	h.add_child(titre)
	var x := Style.touch(Vector2(26, 26), close)
	x.add_child(Style.image("fermer", 26))
	h.add_child(x)
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	v.add_child(fixe)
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


## Rang de la section où se trouve cet écran, -1 s'il est à part (profil, réglages).
static func section(id: String) -> int:
	for i in SECTIONS.size():
		if SECTIONS[i].tabs.has(id):
			return i
	return -1


## La barre du bas : ouvre la section là où on l'avait laissée, ou la referme.
func va(i: int) -> void:
	if section(current) == i:
		close()
	elif Guide.section_ouverte(i):       # un écran tout neuf passe devant
		var l: Array = SECTIONS[i].tabs.filter(Guide.ouvert)
		var n := l.filter(Guide.neuf)
		open(n[0] if not n.is_empty() else vus.get(i, l[0]))
	else:
		ui.band("%s : à l'étape %d" % [SECTIONS[i].name, Guide.ECRANS[Guide.prochain(i)].stage])


func open(id: String) -> void:
	if not Guide.ouvert(id):
		if visible:
			avis = Guide.avis(id)
			titre.queue_redraw()
		else:
			ui.band(Guide.avis(id))
		return
	avis = ""
	if Guide.neuf(id):
		Game.guide[id] = 2
		ui.dirty = true
	Son.joue("ouvrir")
	current = id
	if section(id) >= 0:
		vus[section(id)] = id
	wiping = false
	trying = ""
	copy = {}
	visible = true
	rebuild()
	scroll.scroll_vertical = 0


func close() -> void:
	if current != "":
		Son.joue("fermer")
	if current == "absence":
		Game.offline = {}
	current = ""
	visible = false
	ui.sheet_moved()


## Hauteur de tout le contenu.
func _haut() -> float:
	return body.get_combined_minimum_size().y + tete.get_combined_minimum_size().y + (70.0 if extra.visible else 30.0) + (fixe.get_combined_minimum_size().y + 8.0 if fixe.visible else 0.0)


func layout(s: Vector2) -> Rect2:
	var t := ui.banner.position.y + 70.0
	if ui.landscape:
		size = Vector2(384, clampf(_haut(), 180.0, s.y - 24))
		position = Vector2(s.x - ui.inset.size.x - 396, 12)
		return Rect2(0, 30, s.x - (396 if current != "" else 0), s.y - 90)
	var h := clampf(_haut(), 150.0, minf(464.0 if current in HAUTES else 408.0, s.y * (0.57 if current in HAUTES else 0.5)))
	size = Vector2(s.x - 8, h)
	position = Vector2(4, ui.nav.position.y - h - 2)
	return Rect2(0, t, s.x, position.y - t) if current != "" else Rect2(0, 0, s.x, s.y - 60.0)


func refresh() -> void:
	if current != "":
		for f in live:
			f.call()


func rebuild() -> void:
	live.clear()
	for c in body.get_children() + fixe.get_children() + extra.get_children() + tabs.get_children():
		c.get_parent().remove_child(c)
		c.queue_free()
	hint = null
	var g: Array = SECTIONS[section(current)].tabs.filter(Guide.ouvert) if section(current) >= 0 else []
	tabs.visible = not g.is_empty()
	for id: String in g:
		tabs.add_child(_onglet(id))
	if not g.is_empty() and Guide.prochain(section(current)) != "":
		tabs.add_child(_ferme(Guide.prochain(section(current))))
	titre.queue_redraw()
	call("_" + current)
	extra.visible = extra.get_child_count() > 0
	fixe.visible = fixe.get_child_count() > 0
	refresh()
	# la hauteur des textes n'est connue qu'une fois la mise en page faite
	await get_tree().process_frame
	ui.sheet_moved()


## Un onglet de dossier : celui de l'écran ouvert est soudé au panneau, les autres sont en retrait.
func _onglet(id: String) -> Button:
	var on := id == current
	var b := Style.touch(Vector2(0, 27), func() -> void:
		if id != current:
			open(id))
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.size_flags_stretch_ratio = Style.width(TITLES[id], "cerne") + 12.0      # un mot long prend plus de place
	b.draw.connect(func() -> void:
		b.draw_style_box(Style.box("onglet_on" if on else "onglet"), Rect2(0, 0 if on else 3, b.size.x, 27 if on else 23))
		Style.write(b, Vector2(0, 17 if on else 18), TITLES[id], "cerne", Style.GOLD if on else Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, b.size.x)
		if not on and Guide.neuf(id):
			ui.marque(b, Vector2(b.size.x - 2, -2))
		elif not on and ui.dots.get(id, false):
			b.draw_texture(ui.tex.point, Vector2(b.size.x - 11, -2)))
	live.append(b.queue_redraw)
	b.set_meta("ecran", id)
	return b


## L'onglet qui s'ouvrira ensuite : il dit quand, et son nom si on le touche.
func _ferme(id: String) -> Button:
	var b := Style.touch(Vector2(0, 27), func() -> void: open(id))
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.size_flags_stretch_ratio = Style.width(Guide.quand(id), "texte") + 12.0
	b.draw.connect(func() -> void:
		b.draw_style_box(Style.box("onglet"), Rect2(0, 3, b.size.x, 23))
		Style.write(b, Vector2(0, 18), Guide.quand(id), "texte", Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, b.size.x))
	b.set_meta("ecran", id)
	return b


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
	for i in 3:
		var b := Style.button("Équipe %s" % ["I", "II", "III"][i], func() -> void:
			Game.use_team(i)
			place = 0
			rebuild(), "actif" if Game.team == i else "sombre", "cerne")
		b.custom_minimum_size = Vector2(70, 28)
		extra.add_child(b)
	var g_ := Style.button("Gardiens : %s" % ["comme avant", "équipe I", "équipe II", "équipe III"][Game.team_boss + 1], func() -> void:
		Game.team_boss = -1 if Game.team_boss == 2 else Game.team_boss + 1
		Game.changed.emit()
		rebuild(), "actif" if Game.team_boss >= 0 else "sombre", "cerne")
	g_.custom_minimum_size = Vector2(140, 28)
	extra.add_child(g_)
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
		h.custom_minimum_size = Vector2(50, 34)
		var ci: Texture2D = load("res://assets/ui/cl_%s.png" % c)
		h.draw.connect(func() -> void:
			var n := Game.class_count(c)
			h.draw_texture(ci, Vector2(3, 1))
			Style.write(h, Vector2(0, 32), "%d/3" % mini(3, n), "cerne", Data.CLASSES[c].color if n > 1 else Style.PALE, HORIZONTAL_ALIGNMENT_RIGHT, 50.0))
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
			var ic: Texture2D = load("res://assets/ui/%s.png" % Style.grand(d.icon))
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
		var it := Style.item("obj_" + k, r, 46, not own)
		it.position = Vector2(4, 6)
		b.add_child(it)
		b.draw.connect(func() -> void:
			if pick == r:
				b.draw_rect(Rect2(2.5, 4.5, 49, 49), Color("fff4bc"), false, 1.0)
				b.draw_rect(Rect2(1.5, 3.5, 51, 51), Color("f5b92c"), false, 1.0)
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


# ---------------------------------------------------------------- ensembles
## Un ensemble par gardien rare : trois pièces, un bonus à deux, un pouvoir à trois.
func _ensembles() -> void:
	if parure == "":
		parure = Data.chapter(Game.stage).ground
	var l := Style.row(4)
	l.alignment = BoxContainer.ALIGNMENT_CENTER
	for id: String in Fiches.RARES:
		var ic: Texture2D = load("res://assets/ui/parure_%s_masque.png" % id)
		var own := range(3).filter(func(i: int) -> bool: return Game.parure_level(id, i) > 0).size()
		var b := Style.touch(Vector2(64, 58), func() -> void:
			parure = id
			rebuild())
		b.draw.connect(func() -> void:
			b.draw_style_box(Style.box("p_carte_or") if Game.parure_count(id) > 0 else Style.box("case", Vector2.ZERO, 5), Rect2(9, 0, 46, 44))
			Style.put(b, ic, Vector2(32, 22), Color.WHITE if own > 0 else Color(0.16, 0.14, 0.22))
			Style.write(b, Vector2(0, 55), "%d / 3" % own, "texte", Style.OCRE if own == 3 else Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, 64.0)
			if parure == id:
				b.draw_rect(Rect2(8.5, -0.5, 47, 45), Color.WHITE, false, 1.0))
		l.add_child(b)
	_add(l)
	var r: Dictionary = Fiches.RARES[parure]
	var c := Style.column(4)
	c.add_child(Style.label("Ensemble " + r.de, "gras", r.color))
	var g := Style.row(5)
	for i in 3:
		var n := Game.parure_level(parure, i)
		var ic: Texture2D = load("res://assets/ui/parure_%s_%s.png" % [parure, Fiches.PIECES[i][0]])
		var b := Style.touch(Vector2(110, 62), func() -> void:
			piece = i
			rebuild())
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.draw.connect(func() -> void:
			b.draw_style_box(Style.box("p_carte_or") if Game.mis[i] == parure else Style.box("case", Vector2.ZERO, 5), Rect2(0, 0, 46, 46))
			Style.put(b, ic, Vector2(23, 23), Color.WHITE if n > 0 else Color(0.16, 0.14, 0.22))
			Style.write(b, Vector2(52, 14), Fiches.PIECES[i][1], "gras", Style.PALE if n > 0 else Style.DIM)
			Style.write(b, Vector2(52, 28), "Niv. %d" % n if n > 0 else "À trouver", "texte", Style.GRIS)
			Style.write(b, Vector2(52, 41), "Porté" if Game.mis[i] == parure else "", "texte", Style.OCRE)
			if Game.can_parure(parure, i):
				b.draw_texture(ui.tex.point, Vector2(38, -2))
			if piece == i:
				b.draw_rect(Rect2(-0.5, -0.5, 47, 47), Color.WHITE, false, 1.0))
		g.add_child(b)
	c.add_child(g)
	var n := Game.parure_level(parure, piece)
	var stat: String = Data.BOOSTS[Fiches.PIECES[piece][2]]
	var row := Style.row(6)
	var t := _text("%s +%d %%" % [stat, roundi(Game.parure_value(parure, piece) * 100.0)] if n > 0 else "%s rôde par ici : %s." % [r.name, Fiches.lieux("rare_" + parure)], Style.PALE if n > 0 else Style.GRIS)
	row.add_child(t)
	if n > 0:
		var w := Style.button("Retirer" if Game.mis[piece] == parure else "Porter", func() -> void:
			Game.put_parure(parure, piece)
			Son.joue("porter")
			rebuild())
		w.custom_minimum_size = Vector2(76, 36)
		row.add_child(w)
		var full := n >= Fiches.NIVEAU_MAX
		var u := Style.button("Maximum" if full else "Renforcer\n%d/%d" % [Game.parures["%s_%d" % [parure, piece]].n, Game.parure_need(parure, piece)], func() -> void:
			if Game.raise_parure(parure, piece):
				Son.joue("porter")
			rebuild(), "or", "cerne")
		u.disabled = not Game.can_parure(parure, piece)
		u.custom_minimum_size = Vector2(80, 36)
		row.add_child(u)
	c.add_child(row)
	var on := Game.parure_count(parure)
	for k: String in r.deux:
		c.add_child(_text("Deux pièces : %s +%d %%" % [Data.BOOSTS[k], roundi(r.deux[k] * 100.0)], Style.OCRE if on >= 2 else Style.DIM))
	c.add_child(_text("Trois pièces, %s : %s" % [r.pouvoir, Game.don_text(parure, Game.parure_rang(parure))], Style.OCRE if on >= 3 else Style.DIM))
	_add(Style.card(c))
	var ou := _text("")
	live.append(func() -> void:
		ou.text = "Les gardiens rares passent à partir de l'étape %d." % Fiches.RARE_STAGE if Game.best < Fiches.RARE_STAGE else "Un gardien rare passera dans %d min de combat. Ce sera celui du paysage où tu te bats, avec une pièce de plus par monde, trois au plus." % maxi(1, ceili(Game.rare_t / 60.0)))
	_add(ou)
	var tout := Style.button("Porter l'ensemble", func() -> void:
		for i in 3:
			if Game.mis[i] != parure:
				Game.put_parure(parure, i)
		Son.joue("porter")
		rebuild())
	tout.custom_minimum_size = Vector2(150, 32)
	tout.disabled = on == 3 or Game.parure_rang(parure) == 0
	extra.add_child(tout)
	var s := _etape_de(parure)
	var va := Style.button("Aller l'affronter", func() -> void:
		Game.travel(s)
		close(), "or")
	va.custom_minimum_size = Vector2(150, 32)
	va.disabled = s < Fiches.RARE_STAGE or ui.battle.boss != null or Data.chapter(Game.stage).ground == parure
	extra.add_child(va)


## Plus haute étape atteinte dans ce paysage, 0 s'il est encore inconnu.
func _etape_de(ground: String) -> int:
	for c in range(Data.chapter_of(Game.best), -1, -1):
		if Data.CHAPTERS[c % Data.CHAPTERS.size()].ground == ground:
			return mini(Game.best, (c + 1) * Data.STAGES_PER_CHAPTER)
	return 0


# ---------------------------------------------------------------- bestiaire
func _bestiaire() -> void:
	var toutes := Fiches.toutes()
	var vues := toutes.filter(func(k: String) -> bool: return Game.fiches.get(k, 0.0) >= 1.0)
	var vue := vues.has(bete)
	var n: float = Game.fiches.get(bete, 0.0)
	var genre := Fiches.genre(bete)
	var paliers: Array = Fiches.PALIERS[genre]
	var gagnees := Fiches.etoiles(bete, n)
	# fiche : la créature bouge, avec ce qu'on sait d'elle
	var row := Style.row(8)
	var cadre := Panel.new()
	cadre.add_theme_stylebox_override("panel", Style.box("case"))
	cadre.custom_minimum_size = Vector2(132, 128)
	cadre.mouse_filter = MOUSE_FILTER_IGNORE
	var esp := Fiches.espece(bete)
	var dessin: Texture2D = load("res://assets/sprites/fin_%s_walk.png" % esp)
	var pied: Vector2 = Fins.T[esp][0]
	var im := Control.new()
	im.size = Vector2(124, 120)
	im.position = Vector2(4, 4)
	im.clip_contents = true
	im.mouse_filter = MOUSE_FILTER_IGNORE
	if vue and genre == "rare":
		im.material = ShaderMaterial.new()
		(im.material as ShaderMaterial).shader = Actor.MAT
		Fiches.habille(im.material, bete.trim_prefix("rare_"))
	im.draw.connect(func() -> void:
		var w := dessin.get_width() / 8
		var i := int(ui.battle.clock * 8.0) % 8 if vue else 0
		var a := Rect2(pied - Vector2(62, 112), Vector2(124, 120)).intersection(Rect2(0, 0, w, dessin.get_height()))
		im.draw_texture_rect_region(dessin, Rect2(a.position - pied + Vector2(62, 112), a.size), Rect2(a.position + Vector2(i * w, 0), a.size), Color.WHITE if vue else NUIT))
	im.set_meta("vif", true)
	cadre.add_child(im)
	row.add_child(cadre)
	var c := Style.column(3)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	c.add_child(Style.label(Fiches.nom(bete) if vue else "Inconnu", "gras", Fiches.RARES[bete.trim_prefix("rare_")].color if vue and genre == "rare" else Style.OCRE))
	c.add_child(_text("%s, %s" % [{"monstre": "Monstre", "gardien": "Gardien", "rare": "Gardien rare"}[genre], Fiches.lieux(bete)]))
	if vue:
		c.add_child(_text(Fiches.note(bete), Style.PALE))
	else:
		c.add_child(_text("Bats-le une première fois pour écrire sa fiche."))
	var s := Control.new()
	s.custom_minimum_size = Vector2(60, 12)
	s.mouse_filter = MOUSE_FILTER_IGNORE
	s.draw.connect(func() -> void:
		for i in paliers.size():
			s.draw_texture(ui.tex.etoile if i < gagnees else ui.tex.etoile_0, Vector2(i * 9, 2)))
	c.add_child(s)
	c.add_child(_text("Vaincus : %s%s" % [Game.fmt(floorf(n)), "" if gagnees == paliers.size() else ", prochaine étoile à %s" % Game.fmt(paliers[gagnees])]))
	row.add_child(c)
	fixe.add_child(Style.card(row))
	_add(Style.label("%d créatures sur %d, %d étoiles sur %d" % [vues.size(), toutes.size(), Game.etoiles, toutes.size() * 5], "gras", Style.OCRE))
	_add(_text("Tes étoiles : Attaque et Vie +%d %%. Chaque étoile donne 1 %% et du jade." % roundi(Game.etoiles * Fiches.ETOILE * 100.0)))
	for p: Array in Fiches.pages():
		_add(Style.label(p[0], "texte", Style.BRUN))
		var g := GridContainer.new()
		g.columns = 8
		g.size_flags_horizontal = SIZE_SHRINK_CENTER
		g.add_theme_constant_override("h_separation", 1)
		g.add_theme_constant_override("v_separation", 2)
		for k: String in p[1]:
			g.add_child(_vignette(k))
		_add(g)


func _vignette(k: String) -> Control:
	var b := Style.touch(Vector2(44, 54), func() -> void:
		bete = k
		rebuild())
	var vue: bool = Game.fiches.get(k, 0.0) >= 1.0
	var n := Fiches.etoiles(k, Game.fiches.get(k, 0.0))
	var esp := Fiches.espece(k)
	var t: Texture2D = load("res://assets/sprites/%s_walk.png" % esp)
	var w := t.get_width() / 8
	var haut: float = Data.ENEMIES[esp].origin.y - Data.ENEMIES[esp].h / Actor.PX - 2.0       # le haut du dessin
	var im := Control.new()
	im.position = Vector2(3, 3)
	im.size = Vector2(38, 38)
	im.clip_contents = true
	im.mouse_filter = MOUSE_FILTER_IGNORE
	if vue and k.begins_with("rare_"):
		im.material = ShaderMaterial.new()
		(im.material as ShaderMaterial).shader = Actor.MAT
		Fiches.habille(im.material, k.trim_prefix("rare_"))
	im.draw.connect(func() -> void:
		var y := maxf(0.0, minf(haut, t.get_height() - 38.0))
		var x := roundf(w / 2.0) - 19.0 + (0.0 if Fiches.genre(k) == "monstre" else 22.0)      # un gardien ne montre que sa tête
		im.draw_texture_rect_region(t, Rect2(0, 0, 38, 38), Rect2(x, y, 38, 38), Color.WHITE if vue else NUIT))
	b.draw.connect(func() -> void:
		b.draw_style_box(Style.box("p_carte_or") if n == 5 else Style.box("case", Vector2.ZERO, 5), Rect2(0, 0, 44, 44))
		for i in 5:
			b.draw_texture(ui.tex.etoile if i < n else ui.tex.etoile_0, Vector2(2 + i * 8, 46))
		if bete == k:
			b.draw_rect(Rect2(0.5, 0.5, 43, 43), Color.WHITE, false, 1.0))
	b.add_child(im)
	return b


# ---------------------------------------------------------------- runes
func _runes() -> void:
	var top := Style.row(4)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in Data.SOCKETS.size():
		var b := Style.touch(Vector2(56, 60), func() -> void:
			hole = i
			if Game.socket[i] != "":
				stone = Game.socket[i]
			rebuild())
		b.draw.connect(func() -> void:
			var id: String = Game.socket[i]
			b.draw_style_box(Style.box("cadre_4" if hole == i else "case", Vector2.ZERO, 6 if hole == i else 5) if Game.rune_open(i) else Style.box("p_verrou"), Rect2(6, 0, 44, 44))
			if not Game.rune_open(i):
				Style.write(b, Vector2(0, 26), "Ét. %d" % Data.SOCKETS[i], "texte", Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, 56.0)
			elif id != "":
				Style.put(b, load("res://assets/ui/rune_%s.png" % id), Vector2(28, 22))
			Style.write(b, Vector2(0, 56), Data.GEAR.values()[i / 2].name, "texte", Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, 56.0))
		top.add_child(b)
	_add(top)
	var g := GridContainer.new()
	g.columns = 6
	g.size_flags_horizontal = SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 4)
	g.add_theme_constant_override("v_separation", 2)
	for id: String in Data.RUNES:
		var have := Game.runes.has(id)
		var ic: Texture2D = load("res://assets/ui/rune_%s.png" % id)
		var b := Style.touch(Vector2(56, 52), func() -> void:
			stone = id
			rebuild())
		b.draw.connect(func() -> void:
			var on := Game.socket.has(id)
			if on:
				b.draw_style_box(Style.box("p_carte_or"), Rect2(6, 0, 44, 40))
			Style.put(b, ic, Vector2(28, 20), Color.WHITE if have else Color(0.3, 0.28, 0.38))
			Style.write(b, Vector2(0, 49), "Niv. %d" % Game.rune_level(id) if have else "-", "texte", Style.OCRE if on else Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, 56.0)
			if Game.can_carve(id):
				b.draw_texture(ui.tex.point, Vector2(40, 0))
			if stone == id:
				b.draw_rect(Rect2(5.5, -0.5, 45, 41), Color.WHITE, false, 1.0))
		g.add_child(b)
	_add(g)
	var have := Game.runes.has(stone)
	var l := Game.rune_level(stone)
	var r := Style.row(8)
	var c := Style.column(3)
	c.add_child(Style.label("%s   %s" % [Data.RUNES[stone].name, "Niv. %d" % l if have else ""], "gras", (Data.RUNES[stone].color as Color).lightened(0.2)))
	c.add_child(_text(Game.rune_text(stone, l), Style.PALE))
	if not have:
		c.add_child(_text("À trouver sur les élites, dans les coffres, en expédition ou chez le colosse."))
	elif l < Data.RUNE_MAX:
		c.add_child(_text("Niveau suivant : %s" % Game.rune_text(stone, l + 1)))
	r.add_child(c)
	if have:
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 5)
		var on := Game.socket.has(stone)
		var p := Style.button("Retirer" if on else "Poser", func() -> void:
			if on:
				Game.drop_rune(stone)
			elif Game.set_rune(stone, hole):
				for i in Game.socket.size():      # la place libre suivante est déjà choisie
					if Game.socket[i] == "" and Game.rune_open(i):
						hole = i
						break
			Son.joue("porter")
			rebuild(), "sombre" if on else "vert")
		p.custom_minimum_size = Vector2(88, 34)
		p.disabled = not on and not Game.rune_open(hole)
		if not on:
			hint = p
		v.add_child(p)
		var u := Style.button("Maximum" if l >= Data.RUNE_MAX else "Graver\n%d/%d" % [Game.runes[stone].n, Game.rune_need(stone)], func() -> void:
			if Game.carve(stone):
				Son.joue("achat")
				rebuild(), "or", "cerne")
		u.custom_minimum_size = Vector2(88, 38)
		u.disabled = not Game.can_carve(stone)
		v.add_child(u)
		r.add_child(v)
	_add(Style.card(r))


# ---------------------------------------------------------------- expéditions
static func clock(t: float) -> String:
	var s := ceili(t)
	return "%d h %02d" % [s / 3600, s / 60 % 60] if s >= 3600 else "%d min %02d" % [s / 60, s % 60]


func _expeditions() -> void:
	_add(_text("Un personnage que tu ne joues pas part au loin, même jeu fermé. Départs : %d sur %d." % [Game.expe.size(), Game.expe_slots()]))
	for i in Game.expe.size():
		var e: Dictionary = Game.expe[i]
		var d: Dictionary = Data.EXPEDITIONS[e.d]
		var r := Style.row(8)
		r.add_child(Style.tile("portrait_" + e.s, 44))
		var c := Style.column(4)
		c.add_child(Style.label(d.name, "gras", Style.BRUN))
		var b := Control.new()
		b.custom_minimum_size = Vector2(60, 13)
		b.draw.connect(func() -> void:
			if i >= Game.expe.size():
				return
			var left := Game.expe_left(i)
			Style.bar(b, Rect2(0, 0, b.size.x, 13), 1.0 - left / (d.h * 3600.0), Color("4fc35a") if left <= 0.0 else Color("4a8ae0"))
			Style.write(b, Vector2(0, 10), "De retour" if left <= 0.0 else clock(left), "cerne", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, b.size.x))
		live.append(b.queue_redraw)
		c.add_child(b)
		r.add_child(c)
		var back := Game.expe_left(i) <= 0.0
		var u := Style.button("Recevoir" if back else "Rappeler", func() -> void:
			if Game.expe_left(i) <= 0.0:
				var got := Game.welcome(i)
				if not got.is_empty():
					ui.reward("Retour d'expédition", got[0], got[1])
			else:
				Game.recall(i)
				Son.joue("fermer")
			rebuild(), "vert" if back else "sombre", "cerne")
		u.custom_minimum_size = Vector2(84, 34)
		r.add_child(u)
		_add(Style.card(r, "carte_or" if back else "carte"))
	if Game.expe.size() >= Game.expe_slots():
		for s: int in Data.EXPE_SLOTS:
			if Game.reach() < s:
				_add(_text("Un départ de plus à l'étape %d." % s, Style.DIM))
				break
		return
	var g := Style.row(6)
	g.alignment = BoxContainer.ALIGNMENT_CENTER
	for id: String in Data.EXPEDITIONS:
		var d: Dictionary = Data.EXPEDITIONS[id]
		var open_: bool = Game.reach() >= d.stage
		var ic: Texture2D = load("res://assets/ui/%s.png" % Style.grand(d.icon))
		var b := Style.touch(Vector2(66, 60), func() -> void:
			trip = id
			envoy = ""
			rebuild())
		b.draw.connect(func() -> void:
			b.draw_style_box(Style.box("cadre_4" if trip == id else "case", Vector2.ZERO, 6 if trip == id else 5) if open_ else Style.box("p_verrou"), Rect2(11, 0, 44, 44))
			Style.put(b, ic, Vector2(33, 22), Color.WHITE if open_ else Color(0.4, 0.38, 0.48))
			Style.write(b, Vector2(0, 56), "%d h" % d.h if open_ else "Ét. %d" % d.stage, "texte", Style.OCRE if trip == id else Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, 66.0))
		g.add_child(b)
	_add(g)
	var free := Game.expe_free()
	if free.is_empty():
		_add(_text("Il faut un autre personnage que celui que tu joues. L'onglet Personnages dit comment les obtenir.", Style.OCRE))
		return
	free.sort_custom(func(a: String, b: String) -> bool: return Game.expe_gain(trip, a) > Game.expe_gain(trip, b))
	if not free.has(envoy):
		envoy = free[0]
	var q := GridContainer.new()
	q.columns = 7
	q.size_flags_horizontal = SIZE_SHRINK_CENTER
	for id: String in free:
		var b := Style.touch(Vector2(48, 48), func() -> void:
			envoy = id
			rebuild())
		b.add_child(Style.tile("portrait_" + id, 44))
		b.get_child(0).position = Vector2(2, 2)
		var liked := Game.expe_likes(trip, id)
		var mark := Control.new()
		mark.mouse_filter = MOUSE_FILTER_IGNORE
		mark.draw.connect(func() -> void:
			if liked:
				Style.write(mark, Vector2(4, 44), "+50 %", "cerne", Style.VERT)
			if envoy == id:
				mark.draw_rect(Rect2(0.5, 0.5, 47, 47), Color("f5b92c"), false, 1.0))
		b.add_child(mark)
		q.add_child(b)
	_add(q)
	var d: Dictionary = Data.EXPEDITIONS[trip]
	var r := Style.row(8)
	var c := Style.column(3)
	c.add_child(Style.label("%s, %d h" % [d.name, d.h], "gras", Style.BRUN))
	var n := Game.expe_gain(trip, envoy)
	var gain := {"or": "Or +%s" % Big.text(Game.foe_gold_l() + Big.of(n)), "jade": "Jade +%d" % int(n), "objet": "Équipement +%d" % int(n), "rune": "Runes +%d" % int(n), "braise": "Braises +%d" % int(n)}
	c.add_child(_text("%s avec %s" % [gain[d.kind], Data.SKINS[envoy].name], Style.OCRE))
	c.add_child(_text("À l'aise : effet %s" % ", ".join(d.aime.map(func(k: String) -> String: return Data.BOOSTS[k]))))
	r.add_child(c)
	var go := Style.button("Envoyer", func() -> void:
		if Game.send(trip, envoy):
			Son.joue("victoire")
			envoy = ""
			rebuild())
	go.custom_minimum_size = Vector2(88, 40)
	go.disabled = Game.reach() < d.stage
	hint = go
	r.add_child(go)
	_add(Style.card(r))


# ---------------------------------------------------------------- colosse de la semaine
func _colosse() -> void:
	var fear := Game.colosse_fear()
	var k := Game.colosse_kind()
	var r := Style.row(10)
	r.add_child(Style.tile("ic_colosse", 56))
	var c := Style.column(4)
	c.add_child(Style.label(Data.ENEMIES[k].name, "moyen_or"))
	c.add_child(_text("Une minute. Brise le plus de barres possible, chacune plus dure que la précédente. Essais sans limite."))
	r.add_child(c)
	_add(Style.card(r, "carte_or"))
	var w := Style.row(8)
	w.add_child(Style.tile("cl_" + fear, 34))
	var on := Game.class_count(fear)
	w.add_child(_text("Il craint la classe %s : dégâts +%d %% par pouvoir équipé (%d en ce moment)." % [Data.CLASSES[fear].name, roundi(Data.COLOSSE_WEAK * 100.0), on], Style.VERT if on > 0 else Style.GRIS))
	_add(Style.card(w))
	var n := int(Game.colosse.bars)
	_add(Style.card(_text("Cette semaine : %d barres\nRecord : %d barres\nBarre suivante : %d jade%s" % [n, Game.colosse.record, Data.COLOSSE_JADE, ". À la barre %d : une rune%s" % [(n / 5 + 1) * 5, " et 2 braises" if (n / 5 + 1) % 2 == 0 else ""]], Style.BRUN)))
	var b := Style.button("Affronter", func() -> void:
		ui.battle.start_trial("colosse")
		close())
	b.custom_minimum_size.y = 42
	live.append(func() -> void: b.disabled = ui.battle.boss != null or Game.trial != "")
	hint = b
	_add(b)
	_add(_text("Un autre colosse arrive chaque lundi, et les barres de la semaine repartent de zéro.", Style.DIM))


# ---------------------------------------------------------------- défis de renaissance
func _defis() -> void:
	_add(_text("Un défi te fait renaître à l'étape 1 sous une contrainte. Atteins l'étape demandée : le bonus reste pour toujours."))
	if not Game.defi_open():
		_add(_text("À ouvrir en renaissant une première fois.", Style.OCRE))
	for id: String in Data.DEFIS:
		var d: Dictionary = Data.DEFIS[id]
		var n := int(Game.defis[id])
		var on := Game.defi == id
		var r := Style.row(8)
		r.add_child(Style.tile(d.icon, 42))
		var c := Style.column(3)
		c.add_child(Style.label("%s   %d/%d" % [d.name, n, Data.DEFI_MAX], "gras", Style.BRUN))
		c.add_child(_text(d.desc))
		c.add_child(_text("Terminé" if n >= Data.DEFI_MAX else "Étape %d sur %d" % [Game.best, Game.defi_goal(id)] if on else "Étape %d : %s" % [Game.defi_goal(id), d.gain], Style.VERT if on else Style.OCRE))
		r.add_child(c)
		var b := Style.button("Abandonner" if on else "Confirmer" if trying == id else "Relever", func() -> void:
			if on:
				Game.quit_defi()
				Son.joue("fermer")
			elif trying != id:
				trying = id
			else:
				trying = ""
				var g := Game.start_defi(id)
				if g > 0:
					close()
					ui.battle.celebrate()
					ui.reward(d.name, "braise", "Le défi commence : %d braises" % g)
					return
			rebuild(), "sombre" if on else "actif" if trying == id else "vert", "cerne")
		b.custom_minimum_size = Vector2(88, 36)
		live.append(func() -> void: b.disabled = not on and (Game.defi != "" or not Game.defi_open() or not Game.can_be_reborn() or n >= Data.DEFI_MAX or Game.trial != "" or ui.battle.boss != null))
		if hint == null and not on:
			hint = b
		r.add_child(b)
		_add(Style.card(r, "carte_or" if on else "carte"))
	_add(_text("Un défi se relève à partir de l'étape %d et rapporte aussi les braises de la renaissance." % Data.REBIRTH, Style.DIM))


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


# ---------------------------------------------------------------- profil du joueur
## Deux colonnes « nom, valeur » ; f renvoie [[nom, valeur], ...] et est relue en direct.
func _facts(f: Callable) -> void:
	var c := Control.new()
	c.custom_minimum_size.y = ceili(f.call().size() / 2.0) * 17.0
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var l: Array = f.call()
		var w := roundf((c.size.x - 12.0) / 2.0)
		for i in l.size():
			var p := Vector2((i % 2) * (w + 12.0), (i / 2) * 17.0)
			if i / 2 % 2 == 0:
				c.draw_rect(Rect2(p, Vector2(w, 17)), Color(1, 1, 1, 0.05))
			Style.write(c, p + Vector2(4, 12), l[i][0], "texte", Style.GRIS)
			Style.write(c, p + Vector2(0, 12), l[i][1], "gras", Style.PALE, HORIZONTAL_ALIGNMENT_RIGHT, w - 4.0))
	live.append(c.queue_redraw)
	_add(Style.card(c))


static func _x(v: float) -> String: return "x" + Game.fmt(v)
static func _pc(v: float) -> String: return ("%.1f %%" % (v * 100.0)).replace(".0 ", " ").replace(".", ",")


## Une case du profil : elle ouvre le panneau où l'on change ce qu'elle montre.
func _shown(c: Control, s: float, panel: String) -> Button:
	var b := Style.touch(Vector2(s, s), func() -> void: open(panel))
	b.size_flags_vertical = SIZE_SHRINK_CENTER
	b.add_child(c)
	return b


func _profil() -> void:
	var r := Style.row(10)
	r.add_child(Style.tile("portrait_" + Game.skin, 56))
	var c := Style.column(5)
	c.add_child(Style.label(Game.pseudo if Game.pseudo != "" else "Sans nom", "moyen_or"))
	c.add_child(_text("Niveau %d, %s" % [Game.level, Game.rank_name(Game.rank)], Style.PALE))
	c.add_child(_text("%s, %s" % [Data.SKINS[Game.skin].name, Data.WEAPONS[Game.weapon].name.to_lower()]))
	r.add_child(c)
	var n := Style.button("Modifier" if Game.pseudo != "" else "Choisir", ui.ask_name, "sombre" if Game.pseudo != "" else "vert", "cerne")
	n.custom_minimum_size = Vector2(80, 36)
	r.add_child(n)
	_add(Style.card(r, "carte_or"))
	var p := Control.new()
	p.custom_minimum_size.y = 38
	p.mouse_filter = MOUSE_FILTER_IGNORE
	p.draw.connect(func() -> void:
		Style.write(p, Vector2(0, 9), "PUISSANCE", "cerne", Style.OCRE, HORIZONTAL_ALIGNMENT_CENTER, p.size.x)
		Style.write(p, Vector2(0, 32), Big.text(Game.might_l()), "grand_or", Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, p.size.x))
	live.append(p.queue_redraw)
	_add(p)
	_add(Style.label("Statistiques", "moyen_or"))
	_facts(func() -> Array: return [
		["Attaque", Game.stat_text("atk")], ["Vie", Game.stat_text("hp")],
		["Coups par seconde", ("%.2f" % Game.attack_speed()).replace(".", ",")], ["Récupération", _pc(Game.recovery()) + "/s"],
		["Chance de critique", _pc(Game.crit_chance())], ["Dégâts critiques", _x(Game.crit_power())],
		["Dégâts des pouvoirs", _x(Big.val(Game.defi_l("tech")) * (1.0 + Game.boost("tech")))], ["Recharge", ("-" if Game.boost("cd") > 0.0 else "") + _pc(minf(0.6, Game.boost("cd")))],
		["Contre les gardiens", _x(1.0 + Game.boost("boss"))], ["Pouvoir propre", _x(Game.signature_mult())],
		["Or gagné", "x" + Big.text(Game.gold_l())], ["Expérience", _x(Game.xp_mult())]])
	_add(Style.label("Équipé en ce moment", "moyen_or"))
	var g := Style.row(3)                # trois pièces et six runes tiennent sur la ligne
	g.alignment = BoxContainer.ALIGNMENT_CENTER
	for s: String in Data.GEAR:
		var w := int(Game.worn[s])
		g.add_child(_shown(Style.item("obj_%s_%d" % [s, w], w, 48) if w >= 0 else Style.tile("cadenas", 48), 48, "equipement"))
	for i in Data.SOCKETS.size():
		if Game.socket[i] != "" and Game.rune_open(i):
			g.add_child(_shown(Style.image("rune_" + Game.socket[i], 32), 32, "runes"))
	_add(g)
	var q := Style.row(6)
	q.alignment = BoxContainer.ALIGNMENT_CENTER
	for id: String in Game.teams[Game.team]:
		if Game.spell_unlocked(id):
			q.add_child(_shown(Style.tile("spell_" + id, 44), 44, "techniques"))
	_add(q)
	_add(Style.label("Parcours", "moyen_or"))
	_facts(func() -> Array: return [
		["Étape la plus haute", str(Game.peak)], ["Étape actuelle", str(Game.stage)],
		["Plus gros coup", Big.text(Game.best_hit)], ["Renaissances", str(Game.births)],
		["Ennemis vaincus", Game.fmt(Game.stats.kill)], ["Gardiens vaincus", Game.fmt(Game.stats.boss)],
		["Élites vaincues", Game.fmt(Game.stats.elite)], ["Coffres ouverts", Game.fmt(Game.stats.coffre)],
		["Étages de la tour", str(Game.trial_level.tour - 1)], ["Épreuves réussies", Game.fmt(Game.stats.trial)],
		["Record du colosse", "%d barres" % Game.colosse.record], ["Défis réussis", str(Game.defis.values().reduce(func(a: int, b: int) -> int: return a + int(b), 0))],
		["Expéditions", Game.fmt(Game.stats.expe)], ["Pouvoirs lancés", Game.fmt(Game.stats.cast + Game.stats.sign)],
		["Personnages", "%d/%d" % [Game.skins.size(), Data.SKINS.size()]], ["Runes trouvées", "%d/%d" % [Game.runes.size(), Data.RUNES.size()]],
		["Compagnon", Data.COMPAGNONS[Game.ami].name if Game.ami != "" else "Aucun"], ["Compagnons", "%d/%d" % [Game.amis.size(), Data.COMPAGNONS.size()]]])
	var d := Game.since.split("-")
	var t := _text("", Style.DIM)
	live.append(func() -> void: t.text = "Temps de jeu depuis le %s : %d h %02d" % ["/".join([d[2], d[1], d[0]]) if d.size() == 3 else "début", int(Game.played) / 3600, int(Game.played) / 60 % 60])
	_add(t)
	for l: Array in [["Personnages", "tenues"], ["Armes", "heros"], ["Équipement", "equipement"]]:
		var b := Style.button(l[0], func() -> void: open(l[1]), "sombre", "cerne")
		b.custom_minimum_size = Vector2(108, 32)
		extra.add_child(b)


# ---------------------------------------------------------------- missions du jour et succès
func _missions() -> void:
	_add(Style.label("Missions du jour", "moyen_or"))
	for id: String in Game.missions():
		var m: Dictionary = Data.MISSIONS[id]
		_goal(m.icon, m.text % m.n + (" (étape %d)" % Guide.ECRANS.expeditions.stage if id == "expe" and not Guide.ouvert("expeditions") else ""), Game.today[id], m.n, Data.MISSION_JADE, Game.mission_ready(id), Game.today_done[id], func() -> int: return Game.claim_mission(id))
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
	var s := 48.0 if kind == "gear" else 62.0      # les objets sont dessinés plus petits que les pouvoirs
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
## Les armes en grille, puis celle qu'on regarde : le héros qui frappe, ses forces.
func _heros() -> void:
	if blade == "":
		blade = Game.weapon
	var g := GridContainer.new()
	g.columns = 8 if ui.landscape else 4
	g.size_flags_horizontal = SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 2 if ui.landscape else 14)
	for id: String in Data.WEAPONS:
		var b := Style.touch(Vector2(46 if ui.landscape else 64, 64), func() -> void:
			blade = id
			mue = 0
			rebuild())
		var t := Style.tile("arme_%s%d" % [id, Game.forme(id)], 46)
		t.position.x = roundf((b.size.x - 46.0) / 2.0)
		b.add_child(t)
		b.draw.connect(func() -> void:
			if blade == id:
				b.draw_rect(Rect2(t.position - Vector2(1.5, 1.5), Vector2(49, 49)), Color("f5b92c"), false, 1.0)
			var on := id == Game.weapon
			Style.write(b, Vector2(0, 60), "Choisi" if on else Data.WEAPONS[id].name, "texte", Style.OCRE if on else Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, b.size.x))
		g.add_child(b)
	_add(g)
	var w: Dictionary = Data.WEAPONS[blade]
	var row := Style.row(8)
	var show_ := Panel.new()
	show_.add_theme_stylebox_override("panel", Style.box("case"))
	show_.custom_minimum_size = Vector2(150, 138)
	show_.mouse_filter = MOUSE_FILTER_IGNORE
	show_.clip_contents = true
	var forme := Game.forme(blade)
	var vue := mue if mue > 0 else forme          # la forme qu'on essaie des yeux
	var gestes: Array[Texture2D] = [Allure.planche(blade, vue, Game.skin, "idle"), Allure.planche(blade, vue, Game.skin, "attack")]
	show_.draw.connect(func() -> void:       # une pause, puis un coup
		var t := fmod(ui.battle.clock * (1.0 + w.speed) * 0.5, 1.5)
		var coup := t > 1.0
		var i := mini(int((t - 1.0) * 12.0), 5) if coup else int(t * 8.0) % 8
		show_.draw_texture_rect_region(gestes[1 if coup else 0], Rect2(4, 4, 142, 130), Rect2(i * 270 + 40, 72, 142, 130)))
	show_.set_meta("vif", true)
	row.add_child(show_)
	var c := Style.column(3)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	c.add_child(Style.label(w.name, "gras", Style.BRUN))
	c.add_child(_text("%s, niveau %d" % [Data.FORMES[forme - 1].name, Game.lame_level(blade)], Style.OCRE))
	c.add_child(_text(w.desc))
	for k: Array in [["Force", w.power / 2.2], ["Vitesse", w.speed / 1.65], ["Portée", w.get("ligne", w.reach) / 150.0]]:
		var l := Style.row(5)
		var n := _text(k[0])
		n.custom_minimum_size.x = 46
		n.size_flags_horizontal = SIZE_FILL
		l.add_child(n)
		var j := Control.new()
		j.custom_minimum_size = Vector2(66, 8)
		j.size_flags_vertical = SIZE_SHRINK_CENTER
		j.mouse_filter = MOUSE_FILTER_IGNORE
		j.draw.connect(func() -> void:        # dix cases, comme les autres jauges du jeu
			for i in 10:
				j.draw_rect(Rect2(i * 7, 0, 5, 8), Style.OCRE if i < roundi(k[1] * 10.0) else Color(0, 0, 0, 0.35)))
		l.add_child(j)
		c.add_child(l)
	var a := Style.button("Choisi" if blade == Game.weapon else "Choisir", func() -> void:
		Game.equip(blade)
		Son.joue("porter")
		rebuild())
	a.disabled = blade == Game.weapon
	a.custom_minimum_size = Vector2(84, 36)
	a.size_flags_horizontal = SIZE_SHRINK_BEGIN
	c.add_child(a)
	row.add_child(c)
	_add(Style.card(row))
	_forge(forme, vue)


## Les cinq formes de l'arme regardée, puis le prix du niveau suivant.
func _forge(forme: int, vue: int) -> void:
	var l := Game.lame_level(blade)
	var col := Style.column(4)
	var full := l >= Data.LAME_MAX
	var k := Style.row(6)
	var bonus := _text("Attaque +%d %%%s\nUn cinquième si tu en tiens une autre" % [roundi(Data.LAME_ATK * (l - 1) * 100.0), "" if full else ", puis +%d %%" % roundi(Data.LAME_ATK * l * 100.0)], Style.BRUN)
	bonus.size_flags_horizontal = SIZE_EXPAND_FILL
	k.add_child(bonus)
	k.add_child(Style.image("fer", 22))
	var have := Style.label("", "gras", Style.BRUN)
	k.add_child(have)
	var u := Style.button("Maximum" if full else "Améliorer", func() -> void:
		if Game.hone(blade):
			var n := Game.forme(blade)
			mue = 0
			ui.reward(Data.WEAPONS[blade].name, "arme_%s%d" % [blade, n], "Forme %s : %s" % [(Data.FORMES[n - 1].name as String).to_lower(), Data.FORMES[n - 1].desc])
		Son.joue("porter")
		rebuild())
	u.custom_minimum_size = Vector2(92, 36)
	k.add_child(u)
	live.append(func() -> void:
		have.text = str(Game.fer) if full else "%d / %d" % [Game.fer, Game.lame_cost(l)]
		u.disabled = not Game.can_hone(blade))
	col.add_child(k)
	var g := Style.row(2)
	g.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in Data.FORMES.size():
		var f: Dictionary = Data.FORMES[i]
		var b := Style.touch(Vector2(58, 64), func() -> void:
			mue = i + 1
			rebuild())
		var t := Style.tile("arme_%s%d" % [blade, i + 1], 46)
		t.position.x = 6.0
		if i >= forme:
			t.modulate = Color(0.5, 0.48, 0.58)
		b.add_child(t)
		b.draw.connect(func() -> void:
			if vue == i + 1:
				b.draw_rect(Rect2(t.position - Vector2(1.5, 1.5), Vector2(49, 49)), Color("f5b92c"), false, 1.0)
			Style.write(b, Vector2(0, 60), f.name if i < forme else "Niv. %d" % f.l, "texte", Style.OCRE if i == forme - 1 else Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, b.size.x))
		g.add_child(b)
	col.add_child(g)
	var d: Dictionary = Data.FORMES[vue - 1]
	col.add_child(_text("%s%s" % [d.name, " : " + d.desc if d.desc != "" else " : la forme de départ"], Style.OCRE if vue <= forme else Style.DIM))
	col.add_child(_text("Le fer stellaire tombe des élites, des gardiens, des coffres et des étages de la tour.", Style.DIM))
	_add(Style.card(col))


## Le personnage qu'on regarde : animé, son effet, sa condition ; puis tous les personnages en grille.
func _tenues() -> void:
	if look == "":
		look = Game.skin
	var g := GridContainer.new()
	g.columns = 8 if ui.landscape else 7
	g.size_flags_horizontal = SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 2)
	g.add_theme_constant_override("v_separation", 1)
	for id: String in Data.SKINS:
		var own := Game.skins.has(id)
		var b := Style.touch(Vector2(48 if not ui.landscape else 44, 60), func() -> void:
			look = id
			rebuild())
		var t := Style.tile("portrait_" + id, 44)
		t.position.x = roundf((b.size.x - 44.0) / 2.0)
		if not own:
			t.modulate = Color(0.45, 0.42, 0.5)
		b.add_child(t)
		b.draw.connect(func() -> void:
			if look == id:
				b.draw_rect(Rect2(t.position - Vector2(1.5, 1.5), Vector2(47, 47)), Color("f5b92c"), false, 1.0)
			var s := "Choisi" if id == Game.skin else "En route" if Game.away(id) else "Niv. %d" % Game.skins[id] if own else "Prêt !" if Game.skin_ready(id) else "-"
			Style.write(b, Vector2(0, 57), s, "texte", Style.OCRE if id == Game.skin else Style.VERT if s == "Prêt !" else Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, b.size.x))
		g.add_child(b)
	var s: Dictionary = Data.SKINS[look]
	var own := Game.skins.has(look)
	var row := Style.row(8)
	var show_ := Panel.new()
	show_.add_theme_stylebox_override("panel", Style.box("case"))
	show_.custom_minimum_size = Vector2(132, 128)
	show_.mouse_filter = MOUSE_FILTER_IGNORE
	var sheet_: Texture2D = Allure.planche(Game.weapon, Game.forme(Game.weapon), look, "idle")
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
	var a := Style.button("Choisi" if look == Game.skin else "En route" if Game.away(look) else "Jouer" if own else "Obtenir", func() -> void:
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
	live.append(func() -> void: a.disabled = look == Game.skin or Game.away(look) or not (own or Game.skin_ready(look)))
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
	fixe.add_child(Style.card(row))
	_add(g)
	_add(_text("Le personnage joué donne tout son effet, les autres personnages possédés 20 %."))


# ---------------------------------------------------------------- compagnons
func _compagnons() -> void:
	if friend == "":
		friend = Game.ami if Game.ami != "" else "chat"
		for id: String in Data.COMPAGNONS:
			if Game.ami == "" and Game.ami_ready(id):
				friend = id
				break
	var g := GridContainer.new()
	g.columns = 8
	g.size_flags_horizontal = SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 2)
	for id: String in Data.COMPAGNONS:
		var own := Game.amis.has(id)
		var b := Style.touch(Vector2(44, 62), func() -> void:
			friend = id
			rebuild())
		var t := Style.tile("ami_" + id, 44)
		if not own:
			t.modulate = Color(0.8, 0.78, 0.85) if Game.ami_ready(id) else Color(0.45, 0.42, 0.5)
		b.add_child(t)
		b.draw.connect(func() -> void:
			if friend == id:
				b.draw_rect(Rect2(-1.5, -1.5, 47, 47), Color("f5b92c"), false, 1.0)
			var s := "Avec toi" if id == Game.ami else "Niv. %d" % Game.ami_level(id) if own else "Prêt !" if Game.ami_ready(id) else "-"
			Style.write(b, Vector2(-2, 58), s, "texte", Style.OCRE if id == Game.ami else Style.VERT if s == "Prêt !" else Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, 48))
		g.add_child(b)
	_add(g)
	var s: Dictionary = Data.COMPAGNONS[friend]
	var own := Game.amis.has(friend)
	var row := Style.row(8)
	var show_ := Panel.new()
	show_.add_theme_stylebox_override("panel", Style.box("case"))
	show_.custom_minimum_size = Vector2(132, 128)
	show_.mouse_filter = MOUSE_FILTER_IGNORE
	var walk: bool = s.vol == 0.0
	var sheets: Array = ["idle", "run"].map(func(a: String) -> Texture2D: return load("res://assets/sprites/ami_%s_%s.png" % [friend, a]))
	show_.draw.connect(func() -> void:
		var clock: float = ui.battle.clock
		var run := own and fmod(clock, 6.0) > 3.0       # trois secondes de repos, trois de course
		var i := int(clock * (14.0 if run else 7.0 if walk else 11.0)) % 8
		show_.draw_rect(Rect2(34, 104, 64, 6), Color(0.02, 0.05, 0.08, 0.35))
		show_.draw_texture_rect_region(sheets[int(run)], Rect2(22, 30 if walk else 20, 88, 88), Rect2(i * 44, 0, 44, 44), Color.WHITE if own else Color(0.5, 0.48, 0.58)))
	show_.set_meta("vif", true)
	row.add_child(show_)
	var c := Style.column(3)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	c.add_child(Style.label(s.name, "gras", Style.BRUN))
	for k: String in s.boost:
		c.add_child(_text("%s +%d %%" % [Data.BOOSTS[k], roundi(Game.ami_value(friend, k) * 100.0)], Style.OCRE))
	c.add_child(Style.label(s.act, "gras", (s.color as Color).lightened(0.2)))
	c.add_child(_text(s.desc))
	if not own:
		var p := Game.ami_progress(friend)
		c.add_child(_text("%s (%s)" % [Data.NEEDS[s.need[0]] % s.need[1], Game.fmt(mini(p[0], p[1]))]))
	else:
		c.add_child(_bond())
	var pad := Control.new()
	pad.size_flags_vertical = SIZE_EXPAND_FILL
	c.add_child(pad)
	var v := Style.row(4)
	var a := Style.button("Renvoyer" if friend == Game.ami else "Appeler" if own else "Adopter", func() -> void:
		if own:
			Game.call_ami("" if friend == Game.ami else friend)
			Son.joue("porter")
		elif Game.adopt(friend):
			ui.battle.celebrate()
			ui.reward("Nouveau compagnon", "ami_" + friend, s.name)
		rebuild(), "sombre" if friend == Game.ami else "vert")
	a.custom_minimum_size = Vector2(84, 40)
	v.add_child(a)
	if not own:
		hint = a
	live.append(func() -> void: a.disabled = not (own or Game.ami_ready(friend)))
	if own:
		var full := Game.ami_level(friend) >= Data.AMI_MAX
		var u := Style.button("Maximum" if full else "Friandise\n%s jade" % Game.fmt(Game.ami_cost(friend)), func() -> void:
			if Game.treat_ami(friend):
				Son.joue("achat")
			rebuild(), "or", "cerne")
		u.custom_minimum_size = Vector2(84, 40)
		live.append(func() -> void: u.disabled = full or Game.jade < Game.ami_cost(friend))
		v.add_child(u)
	c.add_child(v)
	row.add_child(c)
	_add(Style.card(row))
	_add(_text("Un compagnon se bat à tes côtés et progresse à chaque ennemi vaincu ensemble. Une friandise lui donne un niveau d'un coup. Ceux qui t'attendent gardent 20 % de leur effet."))


## Niveau d'amitié et ce qu'il reste avant le suivant.
func _bond() -> Control:
	var c := Control.new()
	c.custom_minimum_size.y = 24
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		if not Game.amis.has(friend):
			return
		var full := Game.ami_level(friend) >= Data.AMI_MAX
		Style.write(c, Vector2(0, 11), "Niveau %d" % Game.ami_level(friend), "texte", Style.PALE)
		if not full:
			Style.write(c, Vector2(0, 11), "%d/%d" % [Game.amis[friend].x, Game.ami_need(friend)], "texte", Style.GRIS, HORIZONTAL_ALIGNMENT_RIGHT, c.size.x)
		c.draw_rect(Rect2(0, 16, c.size.x, 6), Color("140c18"))
		c.draw_rect(Rect2(1, 17, roundf((c.size.x - 2.0) * (1.0 if full else minf(1.0, float(Game.amis[friend].x) / Game.ami_need(friend)))), 4), Data.COMPAGNONS[friend].color))
	live.append(c.queue_redraw)
	return c


func _process(_dt: float) -> void:
	if current == "expeditions" and int(ui.battle.clock * 2.0) != int((ui.battle.clock - _dt) * 2.0):
		refresh()
	if current in ["profil", "fete"] and int(ui.battle.clock * 2.0) != int((ui.battle.clock - _dt) * 2.0):
		refresh()
	if current in ["tenues", "compagnons", "bestiaire", "fete", "recit"]:
		for p: Control in find_children("*", "Control", true, false):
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


# ---------------------------------------------------------------- fête du week-end
func _fete() -> void:
	var on := Game.fete_on()
	var f := Fetes.theme(Game.week())
	var r := Style.row(10)
	r.add_child(Style.tile("ic_fete", 50))
	var c := Style.column(3)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	c.add_child(Style.label(f.name, "moyen_or"))
	c.add_child(_text(f.regle, Style.PALE))
	var reste := _text("")
	live.append(func() -> void:
		var h := int(Game.fete_reste() / 3600.0)
		var t := "%d j %d h" % [h / 24, h % 24] if h >= 24 else "%d h %02d min" % [h, int(Game.fete_reste() / 60.0) % 60]
		reste.text = "À partir de l'étape %d." % Fetes.STAGE if Game.reach() < Fetes.STAGE else ("Encore %s." if on else "Dans %s, samedi et dimanche.") % t)
	c.add_child(reste)
	r.add_child(c)
	_add(Style.card(r, "carte_or" if on else "carte"))
	# les paliers de la dernière fête : ils restent à prendre jusqu'à la suivante
	var n := int(Game.fete.n)
	var pris := int(Game.fete.pris)
	var v := Style.column(6)
	v.add_child(Style.label(("%d lampions" if on else "La dernière fête : %d lampions") % n, "gras", Style.OCRE))
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 4)
	g.add_theme_constant_override("v_separation", 4)
	var debut := maxi(0, pris - Fetes.PALIERS.size() + 1) if pris >= Fetes.PALIERS.size() else 0
	for i in range(debut, debut + Fetes.PALIERS.size()):
		g.add_child(_palier(i, n, pris))
	v.add_child(g)
	var b := Style.button("Recevoir", func() -> void:
		var id: String = Fetes.theme(int(Game.fete.week)).id
		var got := Game.claim_fete()
		if got.is_empty():
			return
		if got[0] == "lampe" and Game.lampes.has(id):
			Son.joue("rare")
			ui.reward(Fetes.lampe(id).lampe, "lampe_" + id, got[1], 4.0)
		else:
			Son.joue("recompense")
			ui.band(got[1])
		rebuild())
	b.custom_minimum_size.y = 36
	live.append(func() -> void: b.disabled = Game.fete_prets() <= 0)
	hint = b
	v.add_child(b)
	_add(Style.card(v))
	_add(_text("Chaque étape, chaque élite et chaque gardien laisse des lampions. Ceux qui traversent le ciel valent le plus : touche-les. Tes absences comptent, et un cadeau oublié te sera donné à la fête suivante."))
	_add(Style.label("Lanternes de fête", "moyen_or"))
	_add(_text("Une par thème. Elles comptent toutes, même rangées. Une lanterne déjà gagnée monte d'un niveau."))
	for t: Dictionary in Fetes.THEMES:
		_add(_lampe(t))


func _palier(i: int, n: int, pris: int) -> Control:
	var d := Fetes.cadeau(i)
	var s := Fetes.seuil(i)
	var ic := "lampe_" + str(Fetes.theme(int(Game.fete.week) if Game.fete_on() or n > 0 else Game.week()).id) if d[0] == "lampe" else "ic_ensembles" if d[0] == "parure" else Style.grand(d[0])
	var t: Texture2D = load("res://assets/ui/%s.png" % ic)
	var c := Control.new()
	c.custom_minimum_size = Vector2(60, 68)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var w := c.size.x
		var a := i < pris
		c.draw_style_box(Style.box("p_carte_or") if n >= s and not a else Style.box("case", Vector2.ZERO, 5), Rect2(0, 0, w, 54))
		Style.put(c, t, Vector2(roundf(w / 2.0), 24), Color.WHITE if not a else Color(0.36, 0.34, 0.44))
		Style.write(c, Vector2(0, 50), "Reçu" if a else "" if d[0] in ["lampe", "parure"] else "x%d" % d[1], "cerne", Style.DIM if a else Style.PALE, HORIZONTAL_ALIGNMENT_RIGHT, w - 5.0)
		Style.write(c, Vector2(0, 65), str(s), "texte", Style.OCRE if n >= s else Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, w))
	return c


func _lampe(t: Dictionary) -> Control:
	var l := int(Game.lampes.get(t.id, 0))
	var r := Style.row(8)
	var im := Control.new()
	im.custom_minimum_size = Vector2(40, 48)
	im.mouse_filter = MOUSE_FILTER_IGNORE
	if l > 0:
		im.material = ShaderMaterial.new()
		(im.material as ShaderMaterial).shader = Actor.MAT
		Fetes.habille(im.material, t.id)
	im.draw.connect(func() -> void: Style.frame(im, ui.tex.lanterne, 8, int(ui.battle.clock * 8.0) % 8 if l > 0 else 0, Vector2(2, 1), Color.WHITE if l > 0 else NUIT))
	im.set_meta("vif", true)
	r.add_child(im)
	var c := Style.column(3)
	c.size_flags_horizontal = SIZE_EXPAND_FILL
	c.add_child(Style.label(t.lampe + ("" if l == 0 else "   Niv. %d" % l), "gras", t.color if l > 0 else Style.GRIS))
	c.add_child(_text(Fetes.texte(t.id, maxi(1, l)), Style.VERT if l > 0 else Style.GRIS))
	c.add_child(_text("Thème : %s" % t.name))
	r.add_child(c)
	if l > 0:
		var b := Style.button("Ranger" if Game.lampe == t.id else "Porter", func() -> void:
			Game.lampe = "" if Game.lampe == t.id else t.id
			Son.joue("porter")
			Game.changed.emit()
			rebuild(), "sombre" if Game.lampe == t.id else "vert", "cerne")
		b.custom_minimum_size = Vector2(70, 34)
		b.size_flags_vertical = SIZE_SHRINK_CENTER
		r.add_child(b)
	return Style.card(r, "carte_or" if Game.lampe == t.id else "carte")


# ---------------------------------------------------------------- récit
func _recit() -> void:
	var ouv := Recit.ouvertes()
	_add(Style.label("%d scènes sur %d" % [ouv.size(), Recit.SCENES.size()], "gras", Style.OCRE))
	if not Recit.a_lire().is_empty():
		_add(_text("Un point rouge : pas encore lue.", Style.GRIS))
	var par := {}
	for k: String in Recit.SCENES:
		var m := Recit.monde_de(k)
		par[m] = par.get(m, []) + [k]
	var la := Data.monde_of(Game.peak)
	for m: int in range(mini(la, Data.MONDES.size() - 1), -2, -1):
		if m == -1 and not "retour" in ouv:
			continue
		_add(Style.label("Entre deux voyages" if m < 0 else Data.monde_name(m), "moyen_or"))
		for k: String in par[m]:
			_add(_scene(k, k in ouv))


func _scene(k: String, ouverte: bool) -> Control:
	var d: Array = Recit.SCENES[k]
	var v := Style.column(5)
	var b := Style.button(d[0] if ouverte else "Étape %s" % k, func() -> void:
		page = "" if page == k else k
		Game.lus[k] = true
		ui.dirty = true
		rebuild(), "actif" if page == k else "sombre", "cerne")
	b.disabled = not ouverte
	b.custom_minimum_size.y = 32
	if ouverte and not Game.lus.has(k):
		b.draw.connect(func() -> void: b.draw_texture(ui.tex.point, Vector2(b.size.x - 14, 2)))
	v.add_child(b)
	if page != k or not ouverte:
		return v
	for l: Array in d[1]:
		var r := Style.row(8)
		if l[0] != "":
			var p := Control.new()
			p.custom_minimum_size = Vector2(48, 48)
			p.mouse_filter = MOUSE_FILTER_IGNORE
			p.draw.connect(func() -> void: Recit.portrait(p, l[0], Vector2.ZERO, ui.battle.clock))
			p.set_meta("vif", true)
			r.add_child(p)
		var c := Style.column(2)
		c.size_flags_horizontal = SIZE_EXPAND_FILL
		if l[0] != "":
			c.add_child(Style.label(Recit.nom(l[0]), "gras", Recit.couleur(l[0])))
		c.add_child(_text(l[1], Style.PALE if l[0] != "" else Color("b8a8e0")))
		r.add_child(c)
		v.add_child(Style.card(r))
	if k in ["100", "200", "300", "400", "500", "600"]:
		v.add_child(_text("Fin du monde %d." % (int(k) / 100), Style.DIM))
	return v


func _carte() -> void:
	_mondes()
	var last := Data.chapter_of(Game.best)
	for c in range(last, maxi(-1, last - 6), -1):
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		var h := Style.row(4)
		h.add_child(Style.label("Chapitre %d" % (c + 1), "gras", Style.OCRE))
		h.add_child(Style.label(Data.CHAPTERS[c % Data.CHAPTERS.size()].name, "texte", Style.BRUN))
		var w := Data.monde_of(c * Data.STAGES_PER_CHAPTER + 1)
		if w > 0:
			var m := Style.label(Data.monde_name(w), "texte", Data.MONDES[w % Data.MONDES.size()].color)
			m.size_flags_horizontal = SIZE_EXPAND_FILL
			m.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			h.add_child(m)
		v.add_child(h)
		var r := GridContainer.new()       # un gardien toutes les deux lignes
		r.columns = Data.GUARD_EVERY / 2
		r.add_theme_constant_override("h_separation", 5)
		r.add_theme_constant_override("v_separation", 3)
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


## Le monde où l'on se bat, sa règle, et les reliques gagnées en finissant les autres.
func _mondes() -> void:
	var w := Data.monde_of(Game.stage)
	var n := Data.MONDES.size()
	var d: Dictionary = Data.MONDES[w % n]
	var c := Style.column(3)
	c.add_child(Style.label("Monde %d : %s" % [w + 1, Data.monde_name(w)], "gras", d.color))
	c.add_child(_text(d.regle, Style.PALE))
	if w >= n:
		c.add_child(_text(Data.MONDES[(w + 1) % n].regle, Style.PALE))
	c.add_child(_text("Le finir, étape %d : relique %s." % [(w + 1) * Data.WORLD, d.relique] if Game.peak <= (w + 1) * Data.WORLD else "Fini : sa relique est à toi."))
	var g := Style.row(2)
	g.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in n:
		var l := Game.relic_level(i)
		var ic: Texture2D = load("res://assets/ui/relique_%s.png" % Data.MONDES[i].id)
		var b := Style.touch(Vector2(54, 54), func() -> void:
			relique = i
			rebuild())
		b.draw.connect(func() -> void:
			b.draw_style_box(Style.box("p_carte_or") if l > 0 else Style.box("case", Vector2.ZERO, 5), Rect2(5, 0, 44, 42))
			Style.put(b, ic, Vector2(27, 21), Color.WHITE if l > 0 else Color(0.16, 0.14, 0.22))
			Style.write(b, Vector2(0, 52), "Niv. %d" % l if l > 0 else "Ét. %d" % ((i + 1) * Data.WORLD), "texte", Style.OCRE if l > 0 else Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, 54.0)
			if relique == i:
				b.draw_rect(Rect2(4.5, -0.5, 45, 43), Color.WHITE, false, 1.0))
		g.add_child(b)
	c.add_child(g)
	var r: Dictionary = Data.MONDES[relique]
	var l := Game.relic_level(relique)
	c.add_child(Style.label(r.relique, "gras", r.color))
	c.add_child(_text(Game.relic_text(relique, maxi(1, l)), Style.PALE if l > 0 else Style.GRIS))
	if l > 0 and Game.relic_text(relique, l + 1) != Game.relic_text(relique, l):
		c.add_child(_text("Au prochain passage, étape %d : %s" % [(l * n + relique + 1) * Data.WORLD, Game.relic_text(relique, l + 1)]))
	_add(Style.card(c))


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
	for o: Array in [["veille", "Avancer seul quand le jeu est fermé"], ["vibrations", "Vibrations (téléphone)"], ["chiffres", "Chiffres de dégâts"], ["secousses", "Secousses de l'écran"], ["discrets", "Effets discrets (transparents)"], ["chibi", "Monstres chibi, en gros pixels"], ["eco", "Économie d'énergie (30 images par seconde)"]]:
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
	_add(Style.label("Copie de ma partie", "moyen_or"))
	_add(_text("Ta partie n'existe que sur cet appareil. Le code la contient en entier : colle-le dans une note, un message, ou dans le jeu sur un autre appareil."))
	var two := Style.row(5)
	var cp := Style.button("Copier le code", func() -> void:
		var t := Game.to_code()
		DisplayServer.clipboard_set(t)
		Son.joue("achat")
		ui.band("Code copié : %d caractères" % t.length()), "vert", "cerne")
	cp.name = "Copier"
	var pa := Style.button("Coller un code", func() -> void:
		read_copy(DisplayServer.clipboard_get()), "or", "cerne")
	for b: Button in [cp, pa]:
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 34
		two.add_child(b)
	_add(two)
	if not copy.is_empty():
		_add(Style.card(_text("Ce code contient%s : étape %d, niveau %d, %d personnages.\nIl remplacera ta partie actuelle (étape %d, niveau %d)." % [" la partie de " + Game.clean_name(str(copy.pseudo)) if str(copy.get("pseudo", "")) != "" else "", int(copy.get("best", copy.stage)), int(copy.get("level", 1)), (copy.get("skins", {}) as Dictionary).size() if copy.get("skins") is Dictionary else 1, Game.best, Game.level], Style.PALE), "carte_or"))
		var ok := Style.button("Remplacer ma partie", func() -> void:
			var d := copy
			copy = {}
			Game.replace_with(d)
			ui.restart(), "actif", "cerne")
		ok.custom_minimum_size.y = 34
		_add(ok)
	if Game.has_before():
		var un := Style.button("Reprendre la partie d'avant la copie", func() -> void:
			Game.take_back()
			ui.restart(), "sombre", "cerne")
		_add(un)
	_add(Style.button("Toucher encore pour tout effacer et quitter" if wiping else "Effacer ma partie", func() -> void:
		if wiping:
			Game.wipe()
			get_tree().quit()
		wiping = true
		rebuild(), "actif" if wiping else "sombre", "cerne" if wiping else "moyen"))
	_add(_text("Effets en pixels : pixelfx, Patch et Hugo Duprez, licence MIT.", Style.DIM))


## Vérifie un code collé ; rien ne change avant la confirmation.
func read_copy(t: String) -> void:
	copy = Game.from_code(t)
	if copy.is_empty():
		Son.joue("echec")
		ui.band("Aucun code valable dans le presse-papiers")
	rebuild()


func _absence() -> void:
	var o := Game.offline
	var t := int(o.time)
	_add(_text("La lanterne a veillé %d h %02d min sans toi." % [t / 3600, t / 60 % 60], Style.BRUN))
	var far: int = o.stage[1] - o.stage[0]
	var r := Style.row(10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	if far > 0:
		r.add_child(Style.image("ic_carte", 40))
		r.add_child(Style.label("Étape %d" % o.stage[1], "grand_or"))
		r.add_child(Style.label("+%d" % far, "moyen", Style.VERT))
	else:
		r.add_child(Style.image("or_g", 40))
		r.add_child(Style.label("+%s" % Big.text(o.gold), "grand_or"))
	_add(Style.card(r, "carte_or"))
	_facts(func() -> Array: return [
		["Or trouvé", "+" + Big.text(o.gold)], ["Jade", "+" + Game.fmt(o.jade)], ["Fer stellaire", "+%d" % o.get("fer", 0)],
		["Ennemis vaincus", Game.fmt(o.kill)], ["Gardiens vaincus", str(o.boss)],
		["Ton niveau", "%d  (+%d)" % [o.level[1], o.level[1] - o.level[0]]], ["Percées", "+%d" % (o.rank[1] - o.rank[0])],
		["Attaque entraînée", "+%d" % o.atk], ["Vie entraînée", "+%d" % o.hp]])
	if not o.spells.is_empty():
		_add(Style.label("Pouvoirs débloqués", "moyen_or"))
		var q := HFlowContainer.new()
		q.alignment = FlowContainer.ALIGNMENT_CENTER
		for id: String in o.spells:
			q.add_child(_shown(Style.tile("spell_" + id, 44), 44, "techniques"))
		_add(q)
	if o.defi != "":
		_add(_text("Défi réussi : %s. %s pour toujours." % [Data.DEFIS[o.defi].name, Data.DEFIS[o.defi].gain], Style.VERT))
	if o.stuck:
		_add(_text("Le gardien de l'étape %d t'a arrêté. Talents, équipement et runes t'attendent : ils ne s'améliorent que par toi." % o.stage[1], Style.OCRE))
	var b := Style.button("Reprendre", close)
	b.custom_minimum_size = Vector2(200, 38)
	extra.add_child(b)
