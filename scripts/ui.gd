class_name Ui
extends Control
## Écran de jeu, en pixels : combat en plein écran, bandeau, techniques, quête, barre du bas,
## rubans, butin, bulle et flèche de la petite lanterne qui guide.

const ATTEND := ["presence", "missions", "expeditions", "fete"]      ## à droite, seulement quand il y a quelque chose à prendre
const SLOT := 42.0

var battle: Battle
var inset := Rect2()                 ## marges de sécurité : position = haut/gauche, size = bas/droite
var landscape := false
var sheet: Drawer
var top := Control.new()             ## portrait, monnaies, menu
var banner := Control.new()          ## chapitre ou boss
var low := Control.new()             ## quête, techniques, AUTO
var nav := Control.new()
var side := Control.new()
var portrait: Button
var face: TextureRect
var quest: Button
var auto: Button
var left_btn: Button
var right_btn: Button
var boss_btn: Button
var slots: Array[Control] = []       ## les six pouvoirs équipés
var own: Button                      ## pouvoir propre au personnage
var cut := {"id": "", "t": 9.0}      ## bandeau du pouvoir propre
var dots := {}
var a_dire := []                     ## écrans ouverts que la lanterne n'a pas encore présentés
var flee_btn: Button
var shade := ColorRect.new()         ## assombrit le combat derrière un panneau
var front := Control.new()           ## bannières, flèche, ondes, au-dessus de tout
var shows: Array[Dictionary] = []    ## bannières en attente, jouées l'une après l'autre
var log_: Array[Dictionary] = []     ## butin récent
var rings: Array[Dictionary] = []    ## ondes sous le doigt
var note := {"s": "", "t": 9.0}      ## bandeau d'avertissement
var gain := {"a": 0.0, "b": 0.0, "t": 9.0}
var said := -1                       ## quête déjà commentée
var talk := 0.0
var popup: Control
var boite: Button                    ## dialogue du récit, au-dessus de la mission
var scene := {}                      ## scène jouée : k, ligne i, temps t, touche
var ouvertes := 0                    ## scènes ouvertes quand on a regardé la dernière fois
var toast: Label
var toast_sub: Label
var dirty := true
var wait := 0.0
var tex := {}


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	for n: String in ["or", "jade", "tome", "or_p", "jade_p", "tome_p", "pt_crane", "filet", "fleche", "horloge", "fermer", "auto", "anneau", "voile", "onde", "point", "sceau", "queue", "ruban_rouge", "pt_deplacer", "pt_repeter", "pt_avancer", "pt_menu", "case", "braise_p", "fer_p", "rune_p", "objet_p", "ami_p", "lampion_p", "etoile", "etoile_0", "cadenas"]:
		tex[n] = load("res://assets/ui/%s.png" % n)
	for id: String in Data.SPELLS:
		tex["spell_" + id] = load("res://assets/ui/spell_%s.png" % id)
	tex.lanterne = load("res://assets/sprites/lanterne_bulle_idle.png")
	tex.rayons = load("res://assets/fx/rayons.png")
	shade.color = Color(0.02, 0.01, 0.03, 0.0)
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)
	low.draw.connect(_draw_log)
	for c: Control in [top, banner, side, low, nav]:
		c.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(c)
	_build_top()
	_build_banner()
	_build_side()
	_build_low()
	_build_nav()
	_build_boite()
	toast = Style.label("", "grand_or")
	toast_sub = Style.label("", "cerne")
	for l: Label in [toast, toast_sub]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.modulate.a = 0.0
		add_child(l)
	sheet = Drawer.new()
	sheet.ui = self
	add_child(sheet)
	front.mouse_filter = MOUSE_FILTER_IGNORE
	front.draw.connect(_draw_front)
	add_child(front)
	gain.b = Game.might_l()
	battle.loot.connect(_loot)
	Game.changed.connect(func() -> void: dirty = true)
	Game.levelled.connect(func() -> void:
		Son.joue("niveau")
		announce("Niveau %d" % Game.level))
	Game.bonded.connect(func(id: String) -> void: _loot("ami", "%s : niveau %d" % [Data.COMPAGNONS[id].name, Game.ami_level(id)]))
	Game.lettered.connect(func() -> void:
		Son.joue("lettre")
		_show("annonce", Big.text(floorf(Game.best_hit / 3.0) * 3.0), "Tes coups gagnent une lettre !", "obj_arme_5", 2.4))
	battle.boss_started.connect(func() -> void:
		if Game.trial == "tour":
			if shows.is_empty():
				_show("encre", "ÉTAGE %d" % Game.trial_level.tour, Data.ENEMIES[battle.boss.kind].name, "", 0.9)
		elif Game.rare != "":
			_show("encre", "GARDIEN RARE", Fiches.RARES[Game.rare].name, "", 1.8)
		elif Game.trial == "colosse":
			_show("encre", "COLOSSE", Data.ENEMIES[battle.boss.kind].name, "", 1.5)
		else:
			_show("encre", "GARDIEN", Data.ENEMIES[battle.boss.kind].name, "", 1.5))
	battle.rare_ended.connect(func(id: String, got: Array) -> void:
		var r: Dictionary = Fiches.RARES[id]
		if got.is_empty():
			announce("%s s'en va" % r.name, "Il repassera dans ce paysage")
			return
		Son.joue("victoire")
		var p := "parure_%s_%s" % [id, Fiches.PIECES[got[0]][0]]
		reward(r.name, p, Game.piece_name(id, got[0]) if got.size() == 1 else "%d pièces de son ensemble" % got.size(), 3.5))
	Game.etoile.connect(func(k: String, n: int) -> void: _loot("jade", "%s, étoile %d : jade +%d" % [Fiches.nom(k), n, Fiches.ETOILE_JADE * n]))
	Game.palier.connect(func() -> void: _loot("lampion", "Un cadeau de fête t'attend"))
	battle.lampion_pris.connect(func(n: int, touche: bool) -> void:
		_loot("lampion", "Lampions +%d" % n)
		if touche:
			band("Lampion attrapé : +%d" % n))
	battle.floor_cleared.connect(func(f: int, g: Array) -> void:
		_loot("jade", "Jade +%d" % g[0])
		if g[1] > 0:
			shows.clear()
			Son.joue("victoire")
			_loot("braise", "Braises +%d" % g[1])
			_show("or", "Étage %d" % f, "+%d jade, +%d braises" % g, "", 1.8))
	battle.chest_opened.connect(func(got: Array, touched: bool) -> void:
		_loot(got[0], got[1])
		band(("Touché à temps, double part ! " if touched else "") + got[1]))
	battle.colosse_ended.connect(func(r: Dictionary) -> void:
		var t := PackedStringArray()
		for k: Array in [["jade", "jade"], ["rune", "rune"], ["braise", "braises"]]:
			if r[k[0]] > 0:
				t.append("+%d %s" % [r[k[0]], k[1]])
				_loot(k[0], "%s +%d" % [(k[1] as String).capitalize(), r[k[0]]])
		shows.clear()
		if t.is_empty():
			announce("%d barres" % r.bars, "Ta meilleure marque de la semaine reste %d" % Game.colosse.bars)
		else:
			Son.joue("victoire")
			_show("or", "%s%d barres" % ["Record : " if r.best else "", r.bars], ", ".join(t), "", 3.0))
	battle.signed.connect(func(id: String) -> void: cut = {"id": id, "t": 0.0})
	battle.boss_ended.connect(func(won: bool) -> void:
		if won:
			Son.joue("victoire")
			_show("or", "Étape réussie", "Chapitre %d, étape %d" % [Data.chapter_of(Game.stage - 1) + 1, Game.stage - 1], "", 2.0)
			if Game.fresh:
				_loot("jade", "Jade +%d" % Data.RECORD_JADE)
				if Game.stage % Data.WORLD == 1:
					_monde()
			if Game.won_defi != "":
				reward("Défi réussi", "braise", Data.DEFIS[Game.won_defi].gain)
				Game.won_defi = ""
			for id: String in Data.UPGRADES:
				if Game.fresh and Data.UPGRADES[id].stage == Game.stage:
					_show("annonce", Data.UPGRADES[id].name, "Entraînement débloqué", "obj_" + Data.UPGRADES[id].icon, 2.6)
			for id: String in Data.SPELLS:
				if Game.fresh and Data.SPELLS[id].stage == Game.stage:
					_show("annonce", Data.SPELLS[id].name, "Pouvoir débloqué", "spell_" + id, 2.6)
		else:
			announce("Le gardien t'échappe", "Renforce-toi, puis défie-le de nouveau"))
	battle.trial_ended.connect(func(won: bool, r: String) -> void:
		if battle.trial_kind == "tour":
			announce("Étage %d" % Game.trial_level.tour, "La tour t'attendra ici")
		elif won:
			reward("Épreuve réussie", battle.trial_kind, "%s %s" % [r, battle.trial_kind], 3.0)
		else:
			announce("Épreuve manquée", "Reviens plus fort"))
	Game.returned.connect(func() -> void: sheet.open("absence"))
	if not Game.etale.is_empty():        # partie d'avant la version 7
		reward.call_deferred("Le chemin s'allonge", "tour", "Ton étape %d vaut l'étape %d" % Game.etale)
		Game.etale = []
	if not Game.offline.is_empty():
		sheet.open.call_deferred("absence")
	ouvertes = Recit.ouvertes().size()
	if ouvertes == 1 and Recit.a_lire().size() == 1:      # tout premier départ
		ouvertes = 0


# ---------------------------------------------------------------- haut
func _build_top() -> void:
	top.draw.connect(func() -> void:
		var w := top.size.x
		top.draw_style_box(Style.box("p_voile"), Rect2(28, 4, 132, 21))
		Style.write(top, Vector2(61, 18), Game.pseudo if Game.pseudo != "" else "Ton pseudo ?", "cerne", Style.PALE if Game.pseudo != "" else Style.GOLD)
		for i in 2:
			var x := w - 214.0 + i * 91.0
			top.draw_style_box(Style.box("p_voile"), Rect2(x, 4, 86, 21))
			Style.put(top, tex["or" if i == 0 else "jade"], Vector2(x + 11, 14))
			Style.write(top, Vector2(x, 18), Big.text(Game.purse if i == 0 else Big.of(floorf(Game.jade))), "cerne", Style.PALE, HORIZONTAL_ALIGNMENT_RIGHT, 80.0)
		top.draw_style_box(Style.box("b_violet_n"), Rect2(w - 32, 1, 29, 27))
		Style.put(top, tex.pt_menu, Vector2(w - 17.5, 13)))
	portrait = Style.touch(Vector2(54, 54), func() -> void: sheet.toggle("profil"))
	portrait.position = Vector2(3, 0)
	# l'expérience remplit l'anneau
	portrait.draw.connect(func() -> void: Style.frame(portrait, tex.anneau, 33, int(32.0 * Game.xp / Game.xp_need()), Vector2.ZERO))
	top.add_child(portrait)
	face = Style.image("portrait_voyage", 42)
	face.position = Vector2(6, 6)
	face.material = ShaderMaterial.new()
	(face.material as ShaderMaterial).shader = load("res://shaders/round.gdshader")
	portrait.add_child(face)
	var lv := Control.new()              # niveau, au bas de l'anneau
	lv.mouse_filter = MOUSE_FILTER_IGNORE
	lv.draw.connect(func() -> void:
		var t := str(Game.level)
		var w := Style.width(t, "cerne") + 8.0
		lv.draw_style_box(Style.box("p_nuit"), Rect2(roundf(27.0 - w / 2.0), 42, w, 15))
		Style.write(lv, Vector2(0, 53), t, "cerne", Style.GOLD, HORIZONTAL_ALIGNMENT_CENTER, 54.0)
		if Game.pseudo == "":
			lv.draw_texture(tex.point, Vector2(42, 2)))
	portrait.add_child(lv)
	var i := 0
	for id: String in Data.BLESSINGS:
		var b := Style.touch(Vector2(24, 24), func() -> void: _bless(id))
		b.position = Vector2(59 + i * 26, 31)
		var t: Texture2D = load("res://assets/ui/%s.png" % id)
		b.draw.connect(func() -> void:
			var on := Game.blessed(id)
			var ready := Game.blessing_wait(id) <= 0.0
			b.draw_texture(t, Vector2.ZERO, Color.WHITE if on or ready else Color(0.36, 0.34, 0.44))
			if on:
				Style.write(b, Vector2(-4, 32), "%d:%02d" % [int(Game.blessing_left(id)) / 60, int(Game.blessing_left(id)) % 60], "cerne", Style.GOLD, HORIZONTAL_ALIGNMENT_CENTER, 32.0)
			elif ready:
				b.draw_texture(tex.point, Vector2(16, -2)))
		top.add_child(b)
		i += 1


func _bless(id: String) -> void:
	var b: Dictionary = Data.BLESSINGS[id]
	if Game.bless(id):
		Son.joue("recompense")
		announce(b.name, "%s pendant 5 minutes" % b.desc)
	elif not Game.blessed(id):
		announce(b.name, "De retour dans %d min" % ceili(Game.blessing_wait(id) / 60.0))


# ---------------------------------------------------------------- bandeau
func _build_banner() -> void:
	banner.draw.connect(_draw_banner)
	left_btn = Style.touch(Vector2(50, 46), func() -> void: sheet.toggle("carte"))
	left_btn.position = Vector2(4, 12)
	right_btn = Style.touch(Vector2(50, 46), func() -> void:
		if battle.boss == null and Game.trial == "":
			Game.farming = not Game.farming
			Game.kills = 0
			Game.changed.emit())
	right_btn.position = Vector2(284, 12)
	left_btn.draw.connect(func() -> void: _picto(left_btn, "pt_deplacer", "Carte"))
	right_btn.draw.connect(func() -> void:
		if battle.boss == null:
			_picto(right_btn, "pt_repeter" if Game.farming else "pt_avancer", "Répéter" if Game.farming else "Avancer"))
	banner.add_child(left_btn)
	banner.add_child(right_btn)
	boss_btn = Style.button("Défier le gardien", func() -> void: battle.retry_boss(), "actif")
	flee_btn = Style.button("Se replier", func() -> void: battle.flee(), "sombre")
	flee_btn.size = Vector2(110, 30)
	flee_btn.position = Vector2(114, 78)
	banner.add_child(flee_btn)
	boss_btn.size = Vector2(178, 32)
	boss_btn.position = Vector2(80, 66)
	banner.add_child(boss_btn)


func _picto(b: Button, t: String, s: String) -> void:
	Style.put(b, tex[t], Vector2(25, 13))
	Style.write(b, Vector2(-6, 36), s, "texte", Style.GRIS, HORIZONTAL_ALIGNMENT_CENTER, 62.0)


func _draw_banner() -> void:
	var b := battle.boss
	banner.draw_style_box(Style.box("p_panneau"), Rect2(2, 4, 334, 68 if b else 56))
	if b:
		var d: String = Fiches.RARES[Game.rare].name if Game.rare != "" else Data.ENEMIES[b.kind].name
		if Game.trial == "tour":
			d = "Étage %d, %s" % [Game.trial_level.tour, d]
		elif Game.trial == "colosse":
			d = "Barre %d, %s" % [Game.bars + 1, d]
		var cri := battle.betes.cri
		Style.write(banner, Vector2(48, 23), cri.s if cri.t > 0.0 else d, "moyen", cri.c if cri.t > 0.0 else Color("ffb48a"), HORIZONTAL_ALIGNMENT_CENTER, 278.0)
		Style.bar(banner, Rect2(48, 30, 278, 17), b.hp / b.hp_max, Color("e8383a"), 10)
		Style.write(banner, Vector2(48, 42), "%s / %s" % [Big.text(b.unit + Big.of(maxf(0.0, b.hp))) if b.hp > 0.0 else "0", Big.text(b.unit + Big.of(b.hp_max))], "cerne", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, 278.0)
		var k := battle.boss_time / battle.boss_max
		Style.bar(banner, Rect2(74, 53, 214, 9), k, Color("4fc35a") if k > 0.3 else Color("ff7a2a"))
		Style.write(banner, Vector2(292, 61), ("%.1f" % maxf(0.0, battle.boss_time)).replace(".", ","), "gras", Style.PALE if k > 0.3 else Style.ROUGE)
		Style.put(banner, tex.pt_crane, Vector2(26, 34))
		Style.put(banner, tex.horloge, Vector2(64, 57))
		return
	var n := "Étape %d" % Game.stage
	var name_: String = Data.chapter(Game.stage).name
	var x := roundf((338.0 - Style.width(n, "moyen_or") - 7.0 - Style.width(name_, "gras")) / 2.0)
	Style.write(banner, Vector2(x, 27), n, "moyen_or")
	Style.write(banner, Vector2(x + Style.width(n, "moyen_or") + 7.0, 26), name_, "gras", Style.PALE if Game.stage <= Data.WORLD else Data.monde(Game.stage).color)
	Style.bar(banner, Rect2(58, 35, 222, 16), float(Game.kills) / Game.kills_need(), Color("f0a020"), 5)
	Style.write(banner, Vector2(58, 46), "Répétition" if Game.farming else "%d / %d" % [mini(Game.kills, Game.kills_need()), Game.kills_need()], "cerne", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, 222.0)


# ---------------------------------------------------------------- côtés, quête, techniques, barre du bas
## À droite du combat : ce qui attend d'être récupéré. Le bouton s'en va une fois que c'est fait.
func _build_side() -> void:
	for id: String in ATTEND:
		var b := Style.touch(Vector2(50, 52), func() -> void: sheet.toggle(id))
		var t: Texture2D = load("res://assets/ui/ic_%s.png" % id)
		b.draw.connect(func() -> void:
			Style.put(b, t, Vector2(25, 19))
			Style.write(b, Vector2(-6, 47), Drawer.TITLES[id], "cerne", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, 62)
			if dots.get(id, false):
				b.draw_texture(tex.point, Vector2(34, 0)))
		side.add_child(b)


func _build_nav() -> void:
	nav.draw.connect(func() -> void:
		var out := 600.0 if landscape else 0.0
		nav.draw_style_box(Style.box("nav"), Rect2(-out, 0, nav.size.x + out * 2.0, nav.size.y + 6)))
	for i in Drawer.SECTIONS.size():
		var b := Style.touch(Vector2(72, 54), func() -> void: sheet.va(i))
		var t: Texture2D = load("res://assets/ui/ic_%s.png" % Drawer.SECTIONS[i].icon)
		b.draw.connect(func() -> void:
			var on := Drawer.section(sheet.current) == i
			var c := Vector2(roundf(b.size.x / 2.0), 20)
			if not Guide.section_ouverte(i):
				b.draw_texture(tex.cadenas, c - Vector2(16, 16), Color(1, 1, 1, 0.7))
				Style.write(b, Vector2(0, 48), Guide.quand(Guide.prochain(i)), "texte", Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, b.size.x)
				return
			if on:                       # la section ouverte rejoint le panneau
				b.draw_style_box(Style.box("nav_on"), Rect2(1, -7, b.size.x - 2, 60))
			Style.put(b, t, c)
			Style.write(b, Vector2(0, 48), Drawer.SECTIONS[i].name, "cerne" if on else "texte", Style.GOLD if on else Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, b.size.x)
			if Guide.section_neuve(i):
				marque(b, Vector2(c.x + 32, 0))
			elif _attire(i):
				b.draw_texture(tex.point, Vector2(c.x + 11, 0)))
		nav.add_child(b)


## Un point rouge sur la section si un de ses autres écrans en a un. Entraîner n'y compte pas : on peut presque toujours y dépenser.
func _attire(i: int) -> bool:
	for id: String in Drawer.SECTIONS[i].tabs:
		if id != "entrainement" and id != sheet.current and dots.get(id, false):
			return true
	return false


## Le dialogue : un portrait, un nom, une réplique qui s'écrit. Le combat continue derrière.
func _build_boite() -> void:
	boite = Style.touch(Vector2(374, 84), func() -> void: _suite(true))
	boite.visible = false
	boite.draw.connect(func() -> void:
		if scene.is_empty():
			return
		var l: Array = scene.l[scene.i]
		var w := boite.size.x
		boite.draw_style_box(Style.box("p_panneau"), Rect2(Vector2.ZERO, boite.size))
		var x := 16.0
		if l[0] != "":
			x = 66.0
			Recit.portrait(boite, l[0], Vector2(9, 10), battle.clock)
			Style.write(boite, Vector2(x, 20), Recit.nom(l[0]), "gras", Recit.couleur(l[0]))
		var t: String = l[1]
		var avant := 0
		var y := 34.0 if l[0] != "" else 26.0
		for s: String in _lignes(t, w - x - 14.0):
			var vu := clampi(int(scene.t * 48.0) - avant, 0, s.length())
			avant += s.length()
			Style.write(boite, Vector2(x, y), s.left(vu), "texte", Style.PALE if l[0] != "" else Color("b8a8e0"))
			y += 13.0
		if not _va().visible and scene.t * 48.0 > t.length() and fmod(battle.clock, 0.8) < 0.5:
			Style.write(boite, Vector2(x, boite.size.y - 9), "Toucher", "texte", Style.DIM, HORIZONTAL_ALIGNMENT_RIGHT, w - x - 12.0))
	add_child(boite)
	var b := Style.touch(Vector2(58, 26), func() -> void:
		_lue()
		_fin_scene())
	b.name = "Passer"
	b.draw.connect(func() -> void: Style.write(b, Vector2(0, 17), "Passer", "texte", Style.GRIS, HORIZONTAL_ALIGNMENT_RIGHT, 48.0))
	boite.add_child(b)
	var v := Style.button("Y aller", func() -> void:
		var id: String = scene.va
		_fin_scene()
		sheet.open(id), "vert", "cerne")
	v.size = Vector2(76, 26)
	boite.add_child(v)


func _va() -> Button: return boite.get_child(1)


## Les scènes du récit se retiennent, pas ce que dit le guide.
func _lue() -> void:
	if Recit.SCENES.has(scene.k):
		Game.lus[scene.k] = true


## Coupe une réplique à la largeur donnée.
static func _lignes(t: String, w: float) -> PackedStringArray:
	var l := PackedStringArray([""])
	for m in t.split(" "):
		var essai := m if l[-1] == "" else l[-1] + " " + m
		if Style.width(essai, "texte") > w and l[-1] != "":
			l.append(m)
		else:
			l[-1] = essai
	return l


func raconte(k: String) -> void:
	scene = {"k": k, "l": Recit.SCENES[k][1], "va": "", "i": 0, "t": 0.0, "touche": false}


## La lanterne présente un écran qui vient de s'ouvrir, avec un bouton pour y aller.
func presente(l: Array) -> void:
	Son.joue("ouvrir")
	scene = {"k": "guide", "l": Guide.paroles(l), "va": l[0] if l.size() <= Guide.BEAUCOUP and Drawer.TITLES.has(l[0]) else "", "i": 0, "t": 0.0, "touche": false}


## La marque « Neuf », posée par son coin haut droit.
func marque(c: CanvasItem, p: Vector2) -> void:
	c.draw_style_box(Style.box("b_or_n"), Rect2(p.x - 28, p.y, 28, 14))
	Style.write(c, p + Vector2(-28, 10), "Neuf", "cerne", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, 28.0)


## Réplique suivante ; un toucher termine d'abord celle qui s'écrit.
func _suite(touche: bool) -> void:
	if scene.is_empty():
		return
	var l: Array = scene.l
	scene.touche = scene.touche or touche
	if touche and scene.t * 48.0 < (l[scene.i][1] as String).length():
		scene.t = (l[scene.i][1] as String).length() / 48.0
		return
	scene.i += 1
	scene.t = 0.0
	if scene.i >= l.size():
		if scene.touche:                 # personne n'a touché l'écran : elle reste à lire dans le Récit
			_lue()
		_fin_scene()


func _fin_scene() -> void:
	scene = {}
	boite.visible = false
	dirty = true


func _recite(dt: float) -> void:
	var libre := popup == null and sheet.won == null and low.visible and (sheet.current == "" or landscape)
	var n := Recit.ouvertes()
	if n.size() > ouvertes:              # la plus récente ; les autres attendent dans le Récit
		ouvertes = n.size()
		var l := Recit.a_lire().filter(func(k: String) -> bool: return k != "retour" or Game.best < 5)
		if not l.is_empty():
			raconte(l[-1])
	ouvertes = mini(ouvertes, n.size())
	boite.visible = libre and not scene.is_empty() and shows.is_empty()
	if boite.visible:
		var r: Array = scene.l[scene.i]
		_va().visible = scene.va != ""
		scene.t += dt
		if scene.t > Recit.lecture(r[1]):
			_suite(false)
		boite.queue_redraw()
	elif libre and shows.is_empty() and scene.is_empty() and not a_dire.is_empty():
		presente(a_dire if a_dire.size() > Guide.BEAUCOUP else [a_dire[0]])
		a_dire = [] if a_dire.size() > Guide.BEAUCOUP else a_dire.slice(1)
	elif libre and shows.is_empty() and scene.is_empty() and Game.fete_on() and not Game.fete.vu and int(Game.fete.week) == Game.week():
		Game.fete.vu = true
		var f := Fetes.theme(Game.week())
		Son.joue("victoire")
		_show("annonce", f.name, f.regle, "ic_fete", 4.5)


func _build_low() -> void:
	quest = Style.touch(Vector2(250, 46), _tap_quest)
	quest.draw.connect(func() -> void:
		var q := Game.quest_def()
		var done := Game.quest_done()
		if done and fmod(battle.clock, 0.8) < 0.4:
			quest.draw_style_box(Style.box("b_or_n"), Rect2(-3, -3, 256, 52))
		quest.draw_style_box(Style.box("p_carte_or" if done else "p_panneau"), Rect2(0, 0, 250, 46))
		quest.draw_style_box(Style.box("case"), Rect2(5, 5, 36, 36))
		Style.put(quest, tex.jade, Vector2(23, 17))
		Style.write(quest, Vector2(5, 37), str(q.jade), "cerne", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, 36.0)
		Style.write(quest, Vector2(48, 17), "Mission en boucle" if Game.quest >= Data.QUESTS.size() else "Mission %d" % (Game.quest + 1), "texte", Style.OCRE)
		Style.write(quest, Vector2(48, 17), "%s / %s" % [Game.fmt(mini(Game.quest_progress(), q.n)), Game.fmt(q.n)], "texte", Style.GRIS, HORIZONTAL_ALIGNMENT_RIGHT, 194.0)
		Style.write(quest, Vector2(48, 28), "Toucher pour recevoir" if done else q.text, "gras", Style.VERT if done else Style.PALE)
		Style.bar(quest, Rect2(48, 33, 194, 7), float(Game.quest_progress()) / q.n, Color("4fc35a") if done else Color("4a8ae0")))
	low.add_child(quest)
	for i in Data.SLOTS:
		var s := Style.touch(Vector2(SLOT, SLOT), func() -> void:
			if Game.spell_unlocked(Game.loadout[i]) and not Game.auto:
				battle.cast_by_hand(Game.loadout[i])
			else:
				sheet.aim(i))
		s.position = Vector2(i * (SLOT + 5), 0)
		s.draw.connect(func() -> void: _draw_slot(s, Game.loadout[i]))
		slots.append(s)
		low.add_child(s)
	own = Style.touch(Vector2(48, 48), func() -> void:
		if Game.auto:
			sheet.open("tenues")
		else:
			battle.cast_by_hand(Battle.SIGN))
	own.draw.connect(_draw_own)
	low.add_child(own)
	auto = Style.touch(Vector2(50, 50), func() -> void:
		Game.auto = not Game.auto
		dirty = true)
	auto.draw.connect(func() -> void:
		Style.frame(auto, tex.auto, 9, int(battle.clock * 10.0) % 8 if Game.auto else 8, Vector2.ZERO)
		Style.write(auto, Vector2(0, 24), "AUTO", "cerne", Style.GOLD if Game.auto else Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, 50.0)
		Style.write(auto, Vector2(0, 35), "OUI" if Game.auto else "NON", "cerne", Style.PALE if Game.auto else Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, 50.0))
	low.add_child(auto)


func _draw_slot(s: Control, id: String) -> void:
	var r := Rect2(0, 0, SLOT, SLOT)
	if not Game.spell_unlocked(id):
		s.draw_style_box(Style.box("p_verrou"), r)
		Style.write(s, Vector2(0, 25), "Vide" if id == "" else "Ét. %d" % Data.SPELLS[id].stage, "texte", Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, SLOT)
		return
	s.draw_style_box(Style.box("case"), r)
	s.draw_texture(tex["spell_" + id], Vector2(2, 2))
	var cd: float = battle.cooldowns[id]
	var c := Data.tint(id)
	if cd > 0.0:
		Style.frame(s, tex.voile, 25, ceili(24.0 * cd / Game.cooldown(id)), Vector2(2, 2))
		Style.write(s, Vector2(0, 26), ("%.1f" % cd).replace(".", ","), "moyen", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, SLOT)
	elif not Game.usable(id):
		s.draw_rect(Rect2(2, 2, SLOT - 4, SLOT - 4), Color(Style.NUIT, 0.72))
	elif not Game.auto and fmod(battle.clock, 0.6) < 0.4:
		s.draw_rect(Rect2(1.5, 1.5, SLOT - 3, SLOT - 3), c, false, 1.0)
	# un trait par pouvoir de la même classe, dès que le bonus est actif
	var n: int = battle.classes.get(Data.SPELLS[id].cl, 0)
	if n > 1:
		for k in mini(n, 3) if Game.usable(id) else 0:
			s.draw_rect(Rect2(SLOT / 2.0 - mini(n, 3) * 5.0 + k * 10.0 + 1.0, SLOT + 2.0, 8, 3), c)


## Pouvoir propre : le portrait se remplit pendant la recharge, puis scintille.
func _draw_own() -> void:
	var c: Color = Data.SIGNATURES[Game.skin].color
	var k := battle.sign_cd / Game.signature_cd()
	own.draw_style_box(Style.box("cadre_4" if k <= 0.0 else "cadre_0", Vector2.ZERO, 6), Rect2(0, 0, 48, 48))
	own.draw_texture(face.texture, Vector2(3, 3), Color.WHITE if k <= 0.0 else Color(0.62, 0.58, 0.7))
	if k > 0.0:
		var h := roundf(42.0 * k)
		own.draw_rect(Rect2(3, 3, 42, h), Color(Style.NUIT, 0.62))
		own.draw_rect(Rect2(3, 3.0 + h, 42, 1), c)
		Style.write(own, Vector2(0, 30), str(ceili(battle.sign_cd)), "moyen", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, 48.0)
	else:
		for i in 4:
			_twinkle(own, Vector2(6 + 36 * (i % 2), 6 + 36 * (i / 2)), i, c.lightened(0.5))


func _tap_quest() -> void:
	var q := Game.quest_def()
	var j := Game.claim_quest()
	if j > 0:
		Son.joue("recompense")
		announce("+%d jade" % j, "Mission accomplie")
		_loot("jade", "Jade +%d" % j)
	elif q.panel != "":
		sheet.open(q.panel)
	else:
		band("Continue d'avancer, la lanterne t'éclaire")


# ---------------------------------------------------------------- vie de l'écran
func _process(dt: float) -> void:
	_recite(dt)
	for c: CanvasItem in [banner, quest, auto, own, left_btn, right_btn, portrait]:
		c.queue_redraw()
	for s: Control in slots:
		s.queue_redraw()
	front.queue_redraw()
	low.queue_redraw()
	flee_btn.visible = battle.boss != null
	left_btn.visible = battle.boss == null and Guide.ouvert("carte")
	shade.color.a = move_toward(shade.color.a, 0.42 if sheet.current != "" and not landscape else 0.0, dt * 3.0)
	for l in log_:
		l.t += dt
	log_ = log_.filter(func(l: Dictionary) -> bool: return l.t < 3.2)
	for g in rings:
		g.t += dt
	rings = rings.filter(func(g: Dictionary) -> bool: return g.t < 0.4)
	note.t += dt
	cut.t += dt
	gain.t += dt
	talk -= dt if not boite.visible else 0.0
	if not shows.is_empty():
		shows[0].t += dt
		if shows[0].t > shows[0].life:
			shows.pop_front()
	if Game.quest != said and shows.is_empty() and sheet.current == "":
		said = Game.quest
		talk = 6.0 if Game.quest_def().has("dit") else 0.0
	boss_btn.visible = Game.farming and Game.stage == Game.best and battle.respawn <= 0.0 and battle.boss == null and Game.trial == ""
	wait -= dt
	if wait > 0.0:
		return
	wait = 0.2
	for i in Data.BLESSINGS.size():
		(top.get_child(1 + i) as Control).queue_redraw()
	if not dirty:
		return
	dirty = false
	top.queue_redraw()
	(portrait.get_child(1) as Control).queue_redraw()
	face.texture = load("res://assets/ui/portrait_%s.png" % Game.skin)
	sheet.refresh()
	var m := Game.might_l()
	if m > gain.b + 0.0002:
		gain.a = gain.b if gain.t > 1.4 else gain.a
		gain.t = 0.0
	gain.b = m
	var skill := false
	for id: String in Game.skills:
		skill = skill or Game.skills[id].n >= Game.skill_need(id)
	var forge := Game.can_fuse()
	for k: String in Game.gear:
		forge = forge or Game.gear[k].n >= Game.gear_need(k)
	var rentre := range(Game.expe.size()).any(func(i: int) -> bool: return Game.expe_left(i) <= 0.0)
	for s: String in Game.worn:
		forge = forge or Game.best_gear(s) != Game.worn[s]
	dots = {"entrainement": Game.can_pay(Game.cost_l("atk")), "techniques": skill, "equipement": forge, "percee": Game.can_rank(), "royaume": Game.tries["or"] + Game.tries.jade > 0,
		"quetes": Game.quest_done(), "ensembles": Game.parures.keys().any(func(k: String) -> bool: return Game.can_parure(k.get_slice("_", 0), int(k.get_slice("_", 1)))), "invocation": Game.jade >= Data.DRAW_COST * 10, "presence": not Game.day_taken, "missions": Game.gifts(),
		"talents": Game.talent_points() > 0, "renaissance": Data.PERKS.keys().any(func(k: String) -> bool: return Game.braises >= Game.perk_cost(k)),
		"tenues": Data.SKINS.keys().any(Game.skin_ready), "compagnons": Data.COMPAGNONS.keys().any(Game.ami_ready), "runes": Game.runes_ready(), "heros": Game.can_hone(Game.weapon),
		"fete": Game.fete_prets() > 0, "recit": not Recit.a_lire().is_empty(),
		"expeditions": rentre or (Game.expe.size() < Game.expe_slots() and not Game.expe_free().is_empty()), "colosse": int(Game.colosse.bars) == 0 and Game.peak > 10}
	for id: String in dots:
		dots[id] = dots[id] and Guide.ouvert(id)
	a_dire.append_array(Guide.nouveaux().filter(func(id: String) -> bool: return Guide.ECRANS[id].has("dit")))
	for k in Data.BLESSINGS.size():
		(top.get_child(1 + k) as Control).visible = Guide.ouvert("benedictions")
	var y := 0.0
	for k in ATTEND.size():
		var b: Control = side.get_child(k)
		b.visible = Game.fete_on() or dots.fete if ATTEND[k] == "fete" else rentre if ATTEND[k] == "expeditions" else bool(dots[ATTEND[k]])
		b.position.y = y
		y += 54.0 if b.visible else 0.0
	for b in nav.get_children() + side.get_children():
		b.queue_redraw()


func announce(t: String, s := "") -> void:
	toast.text = t
	toast_sub.text = s
	toast.pivot_offset = toast.size / 2
	toast.scale = Vector2.ONE * 2.0
	var w := create_tween().set_parallel()
	w.tween_property(toast, "modulate:a", 1.0, 0.12)
	w.tween_property(toast_sub, "modulate:a", 1.0, 0.2)
	w.tween_property(toast, "scale", Vector2.ONE, 0.0).set_delay(0.06)
	w.tween_property(toast, "modulate:a", 0.0, 0.4).set_delay(1.3)
	w.tween_property(toast_sub, "modulate:a", 0.0, 0.4).set_delay(1.3)


## Butin récent, sur de petites plaques à gauche.
func _draw_log() -> void:
	if (talk > 0.0 and not Game.quest_done()) or boite.visible:
		return
	var y := quest.position.y - 30.0
	for i in range(log_.size() - 1, -1, -1):
		var l := log_[i]
		var a: float = minf(1.0, l.t * 8.0) * (1.0 - smoothstep(2.6, 3.2, l.t))
		var x := roundf(-40.0 * pow(1.0 - minf(1.0, l.t * 6.0), 2.0))
		var plate := Style.box("p_voile")
		plate.modulate_color.a = a
		low.draw_style_box(plate, Rect2(x, y, Style.width(l.s, "gras") + 32.0, 20))
		Style.put(low, l.i, Vector2(x + 12, y + 10), Color(1, 1, 1, a))
		Style.write(low, Vector2(x + 24, y + 13), l.s, "gras", Color(Style.PALE, a))
		y -= 22.0


## Grande annonce. kind : "or" (ruban de victoire), "encre" (gardien), "annonce" (nouveauté).
func _show(kind: String, a: String, b: String, icon: String, life: float) -> void:
	shows.append({"k": kind, "a": a, "b": b, "i": load("res://assets/ui/%s.png" % icon) if icon != "" else null, "life": life, "t": 0.0})


func band(t: String) -> void:
	note = {"s": t, "t": 0.0}


func _loot(icon: String, t: String) -> void:
	log_.append({"i": tex[icon + "_p"], "s": t, "t": 0.0})
	if log_.size() > 4:
		log_.pop_front()


## Un toucher qu'aucun bouton n'a pris : peut-être un coffre.
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and popup == null and sheet.won == null:
		battle.tap(e.position)


## La partie vient d'être remplacée : tout l'écran est refait.
func restart() -> void:
	get_tree().reload_current_scene()


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		rings.append({"p": e.position, "t": 0.0})


## Étoile qui scintille : une croix d'un pixel qui s'ouvre et se referme.
func _twinkle(c: CanvasItem, p: Vector2, seed_: float, col := Color("fff4bc")) -> void:
	var k := fmod(battle.clock * 1.6 + seed_ * 7.31, 1.0)
	var r := roundf(5.0 * sin(k * PI) - 1.0)
	if r < 0.0:
		return
	p = p.round()
	c.draw_rect(Rect2(p.x - r, p.y, r * 2.0 + 1.0, 1), col)
	c.draw_rect(Rect2(p.x, p.y - r, 1, r * 2.0 + 1.0), col)
	if r > 1.0:
		c.draw_rect(Rect2(p - Vector2.ONE, Vector2(3, 3)), Color.WHITE)


func _draw_front() -> void:
	var w := size.x - (396.0 if landscape and sheet.current != "" else 0.0)
	var cx := w / 2.0
	if popup == null and sheet.won == null:
		if not shows.is_empty() and (sheet.current == "" or landscape):
			_draw_show(shows[0], cx, minf(w, 470.0))
		if talk > 0.0 and low.visible and not boite.visible and shows.is_empty() and Game.quest_def().has("dit") and not Game.quest_done():
			_draw_talk()
		if not boite.visible:
			_draw_guide()
	if cut.t < 1.1 and low.visible:
		_draw_cut()
	if gain.t < 1.4:
		var a := 1.0 - smoothstep(1.0, 1.4, gain.t)
		var y: float = (sheet.position.y - 40.0) if sheet.current != "" and not landscape else low.position.y - (128.0 if boite.visible else 40.0)
		_plate("Puissance %s > %s" % [Big.text(gain.a), Big.text(lerpf(gain.a, gain.b, minf(1.0, gain.t * 2.5)))], cx, y, Style.VERT, a)
	if note.t < 1.4:
		var a := 1.0 - smoothstep(1.0, 1.4, note.t)
		var y := size.y * 0.42
		_plate(note.s, cx, y - 14.0, Style.PALE, a, "gras")
	for g in rings:
		Style.frame(front, tex.onde, 7, int(g.t / 0.4 * 7.0), g.p - Vector2(32, 32))


## Le personnage entre par la gauche avec le nom de son pouvoir.
func _draw_cut() -> void:
	var c: Color = Data.SIGNATURES[cut.id].color
	var a := 1.0 - smoothstep(0.85, 1.1, cut.t)
	var n: String = Data.SIGNATURES[cut.id].name
	var w := Style.width(n, "moyen_or") + 78.0
	var x := roundf(low.position.x - 240.0 * pow(1.0 - minf(1.0, cut.t / 0.16), 3.0))
	var y := roundf(low.position.y + quest.position.y - (98.0 if gain.t < 1.4 else 62.0) - (88.0 if boite.visible else 0.0))
	for i in 5:                              # traînées de vitesse
		var l := 60.0 + 34.0 * ((i * 7) % 4)
		front.draw_rect(Rect2(x + w - 6.0 + 26.0 * ((i * 3) % 4), y + 6.0 + i * 8.0, l * (1.0 - minf(1.0, cut.t / 0.5)), 2), Color(c, a))
	var b := Style.box("p_panneau")
	b.modulate_color.a = a
	front.draw_style_box(b, Rect2(x, y + 4, w, 40))
	front.draw_rect(Rect2(x + 4, y + 40, w - 8, 2), Color(c, a))
	var f := Style.box("cadre_4", Vector2.ZERO, 6)
	f.modulate_color.a = a
	front.draw_style_box(f, Rect2(x + 4, y, 48, 48))
	front.draw_texture(face.texture, Vector2(x + 7, y + 3), Color(1, 1, 1, a))
	Style.write(front, Vector2(x + 62, y + 29), n, "moyen_or", Color(1, 1, 1, a))


## Message court sur une plaque à sa mesure, centrée sur cx.
func _plate(t: String, cx: float, y: float, col: Color, a: float, n := "moyen") -> void:
	var w := Style.width(t, n) + 28.0
	var b := Style.box("p_panneau")
	b.modulate_color.a = a
	front.draw_style_box(b, Rect2(roundf(cx - w / 2.0), roundf(y), w, 30))
	Style.write(front, Vector2(cx - w / 2.0, roundf(y) + (20.0 if n == "moyen" else 19.0)), t, n, Color(col, a), HORIZONTAL_ALIGNMENT_CENTER, w)


func _draw_show(s: Dictionary, cx: float, w: float) -> void:
	var o := 1.0 - pow(1.0 - clampf(s.t / 0.22, 0.0, 1.0), 3.0)
	var a := 1.0 - smoothstep(s.life - 0.25, s.life, s.t)
	var y := roundf(banner.position.y + 168.0)
	var white := Color(1, 1, 1, a)
	match s.k:
		"or":                                            # le ruban se déroule, les lettres tombent, le sceau frappe
			var full := Style.width(s.a, "grand_or") + 84.0
			var rw := roundf(maxf(56.0, full * o))
			var x := roundf(cx - rw / 2.0)
			if s.t > 0.2:
				Style.put(front, tex.rayons, Vector2(cx, y), Color(1, 1, 1, a))
			var r := Style.box("ruban_rouge", Vector2.ZERO, 0)
			r.texture_margin_left = 28
			r.texture_margin_right = 28
			r.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
			r.modulate_color.a = a
			front.draw_style_box(r, Rect2(x, y - 17, rw, 40))
			var p := Vector2(cx - full / 2.0 + 36.0, y + 8)
			for i in s.a.length():
				var k: float = s.t - 0.2 - i * 0.03
				if k > 0.0:
					Style.write(front, p - Vector2(0, roundf(maxf(0.0, 0.1 - k) * 90.0)), s.a[i], "grand" if k < 0.08 else "grand_or", white)
				p.x += Style.width(s.a[i], "grand_or")
			var z: float = s.t - 0.75
			if z > 0.0:
				var q := Vector2(roundf(cx + full / 2.0 - 30.0), y + 4)
				if z < 0.07:
					front.draw_texture_rect(tex.sceau, Rect2(q - Vector2(34, 34), Vector2(68, 68)), false, white)
				else:
					Style.put(front, tex.sceau, q, white)
				for i in 7:
					_twinkle(front, Vector2(cx, y) + Vector2(cos(i * 2.4) * full * 0.52, sin(i * 2.4) * 34.0), i, white)
				Style.write(front, Vector2(cx - 150, y + 42), s.b, "moyen", white, HORIZONTAL_ALIGNMENT_CENTER, 300.0)
		"encre":                                         # bande sombre, lettres qui claquent une à une
			var h := roundf(54.0 * o)
			front.draw_rect(Rect2(cx - w / 2, y - h, w, h * 2), Color(Style.NUIT, 0.82 * a))
			for e: float in [-h, h - 1.0]:
				front.draw_rect(Rect2(cx - w / 2, y + e - 1, w, 3), Color(Color("7a1820"), a))
				front.draw_rect(Rect2(cx - w / 2, y + e, w, 1), Color(Color("ff9a74"), a))
			var x := cx - Style.width(s.a, "geant_feu") / 2.0
			for i in s.a.length():
				var k: float = s.t - 0.14 - i * 0.055
				if k > 0.0:
					Style.write(front, Vector2(x, y + 10 - roundf(maxf(0.0, 0.09 - k) * 400.0)), s.a[i], "geant_or" if k < 0.13 else "geant_feu", white)
				x += Style.width(s.a[i], "geant_feu")
			Style.write(front, Vector2(cx - 180, y + 36), s.b, "moyen", Color(Color("ffd0a8"), a), HORIZONTAL_ALIGNMENT_CENTER, 360.0)
		"annonce":                                       # plaque qui glisse depuis la droite, un reflet la balaie
			var pw := maxf(216.0, maxf(Style.width(s.a, "moyen_or"), Style.width(s.b, "gras")) + 82.0)
			var x := roundf(cx - pw / 2.0 + (1.0 - o) * 220.0 - 4.0 * sin(clampf((s.t - 0.2) / 0.15, 0.0, 1.0) * PI))
			var b := Style.box("p_panneau")
			b.modulate_color.a = a
			front.draw_style_box(b, Rect2(x, y - 28, pw, 56))
			var c := Style.box("case")
			c.modulate_color.a = a
			front.draw_style_box(c, Rect2(x + 7, y - 21, 44, 44))
			Style.put(front, s.i, Vector2(x + 29, y + 1), white)
			Style.write(front, Vector2(x + 60, y - 5), s.b, "gras", Color(Style.GRIS, a))
			Style.write(front, Vector2(x + 60, y + 14), s.a, "moyen_or", white)
			var tag := Style.box("b_rouge_n")
			tag.modulate_color.a = a
			front.draw_style_box(tag, Rect2(x - 8, y - 38, 62, 18))
			Style.write(front, Vector2(x - 8, y - 26), "NOUVEAU", "cerne", white, HORIZONTAL_ALIGNMENT_CENTER, 62.0)
			var g: float = (s.t - 0.7) / 0.35
			if g > 0.0 and g < 1.0:
				for i in 50:
					var u := roundf(lerpf(-34.0, pw, g) + (50 - i) * 0.6)
					if u > 2.0 and u < pw - 5.0:
						front.draw_rect(Rect2(x + u, y - 25 + i, 3, 1), Color(1, 1, 1, 0.75 * a))


## La petite lanterne parle, dans une bulle claire.
func _draw_talk() -> void:
	var a := minf(1.0, talk * 3.0) * clampf((6.0 - talk) * 4.0, 0.0, 1.0)
	var f := Style.font("gras")
	var t: String = Game.quest_def().dit
	var h := f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, 216.0, 7).y
	var o := (low.position + quest.position + Vector2(-20, -h - 34)).round()
	var r := Rect2(o.x + 44, o.y, 240, h + 16)
	var b := Style.box("p_bulle", Vector2.ZERO, 7)
	b.modulate_color.a = a
	front.draw_style_box(b, r)
	front.draw_texture(tex.queue, Vector2(r.position.x - 8, r.end.y - 24), Color(1, 1, 1, a))
	front.draw_multiline_string(f, r.position + Vector2(12, 18), t, HORIZONTAL_ALIGNMENT_LEFT, 216.0, 7, -1, Color(Color("2a2338"), a))
	var c := Vector2(o.x - 14, r.end.y - 48)
	Style.frame(front, tex.anneau, 33, 32, c, Color(1, 1, 1, a))
	Style.frame(front, tex.lanterne, 8, int(battle.clock * 8.0) % 8, c + Vector2(7, 0), Color(1, 1, 1, a))


## Flèche verte : montre où toucher pour la mission en cours.
func _draw_guide() -> void:
	var c := _cible()
	if c:
		var r := c.get_global_rect()
		Style.put(front, tex.fleche, Vector2(r.get_center().x, r.position.y - 9.0 - 6.0 * absf(sin(battle.clock * 3.5))))


## Ce que la flèche montre : la mission finie, sinon la section, puis l'onglet, puis le bouton.
func _cible() -> Control:
	if Game.quest >= Data.QUESTS.size() or battle.boss != null:
		return null
	var c: Control = null
	var q := Game.quest_def()
	var dans := Drawer.section(q.panel)
	if sheet.current == "":
		c = quest if Game.quest_done() else nav.get_child(dans) as Control if dans >= 0 else null
	elif Game.quest_done() or dans < 0:
		return null
	elif sheet.current == q.panel:
		c = sheet.hint
		if c and not sheet.get_global_rect().encloses(c.get_global_rect()):
			return null
	elif Drawer.section(sheet.current) == dans:      # bonne section, autre onglet
		for o in sheet.tabs.get_children():
			c = o if o.get_meta("ecran") == q.panel else c
	return c if c and c.is_visible_in_tree() and not (c is Button and c.disabled) else null


## Récompense plein écran, entre deux filets d'or, sur des rayons.
func reward(t: String, icon: String, text: String, life := 0.0) -> void:
	Son.joue("recompense")
	if popup:
		popup.queue_free()
	var p := ColorRect.new()
	popup = p
	p.color = Color(0.02, 0.01, 0.03, 0.8)
	p.size = size
	add_child(p)
	var cy := roundf(size.y * 0.42)
	var big := "res://assets/ui/%s_g.png" % icon          # les armes n'ont qu'une taille
	var pic: Texture2D = load(big if ResourceLoader.exists(big) else "res://assets/ui/%s.png" % icon)
	p.set_meta("image", pic)
	p.draw.connect(func() -> void:
		var x := roundf(size.x / 2.0)
		p.draw_rect(Rect2(0, cy - 66, size.x, 132), Color(Style.NUIT, 0.8))
		for y: float in [cy - 70, cy + 62]:
			for k in ceili(size.x / 130.0) + 1:
				p.draw_texture(tex.filet, Vector2(x - 32 + (k / 2 + k % 2) * 65 * (1 if k % 2 else -1), y))
			p.draw_rect(Rect2(0, y + 3, size.x, 1), Color("ffe88a"))
			p.draw_rect(Rect2(0, y + 4, size.x, 1), Color("f5b92c"))
			p.draw_rect(Rect2(0, y + 5, size.x, 1), Color("9a5a0e"))
			p.draw_texture(tex.filet, Vector2(x - 32, y))
		Style.put(p, tex.rayons, Vector2(x, cy - 16))
		var n := "geant_or" if Style.width(t, "geant_or") < size.x - 16.0 else "grand_or"
		Style.write(p, Vector2(0, cy - 88), t, n, Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, size.x)
		p.draw_style_box(Style.box("cadre_4", Vector2.ZERO, 6), Rect2(x - 28, cy - 44, 56, 56))
		Style.put(p, pic, Vector2(x, cy - 16))
		Style.write(p, Vector2(0, cy + 42), text, "grand", Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, size.x)
		for i in 9:
			_twinkle(p, Vector2(x, cy - 16) + Vector2(cos(i * 2.4), sin(i * 2.4)) * (44.0 + i % 3 * 12.0), i)
		Style.write(p, Vector2(0, cy + 92), "Toucher pour fermer", "gras", Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, size.x))
	p.create_tween().set_loops().tween_callback(p.queue_redraw).set_delay(0.05)
	var out := func() -> void:
		if popup == p:
			popup = null
			p.queue_free()
	p.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			out.call())
	if life > 0.0:
		p.create_tween().tween_callback(out).set_delay(life)


## Un monde de fini : sa relique, puis le nom et la règle du suivant.
func _monde() -> void:
	var w := Data.monde_of(Game.stage)
	var i := (w - 1) % Data.MONDES.size()
	var l := Game.relic_level(i)
	reward(Data.MONDES[i].relique, "relique_" + Data.MONDES[i].id, "Relique gagnée" if l == 1 else "Relique au niveau %d" % l, 4.0)
	popup.tree_exited.connect(func() -> void:          # l'un après l'autre
		if is_inside_tree():
			_show("annonce", Data.monde_name(w), Data.MONDES[w % Data.MONDES.size()].regle, "relique_" + Data.MONDES[w % Data.MONDES.size()].id, 4.5))
	_loot("jade", "Nouveau monde : jade +%d" % Data.MONDE_JADE)


## Saisie du pseudo, en haut de l'écran : le clavier du téléphone couvre le bas.
func ask_name() -> void:
	if popup:
		popup.queue_free()
	var p := ColorRect.new()
	popup = p
	p.color = Color(0.02, 0.01, 0.03, 0.8)
	p.size = size
	add_child(p)
	var c := PanelContainer.new()
	c.add_theme_stylebox_override("panel", Style.box("p_panneau", Vector2(14, 12)))
	c.custom_minimum_size.x = 300
	c.position = Vector2(roundf((size.x - 300.0) / 2.0), inset.position.y + (12.0 if landscape else 96.0))
	p.add_child(c)
	var v := Style.column(8)
	c.add_child(v)
	v.add_child(Style.label("Ton pseudo", "moyen_or"))
	var f := LineEdit.new()
	f.name = "Saisie"
	f.text = Game.pseudo
	f.placeholder_text = "Douze lettres au plus"
	f.max_length = Data.NAME_MAX
	f.context_menu_enabled = false
	f.caret_blink = true
	f.add_theme_font_override("font", Style.font("gras"))
	f.add_theme_font_size_override("font_size", Style.height("gras"))
	f.add_theme_color_override("font_color", Style.PALE)
	f.add_theme_color_override("font_placeholder_color", Style.DIM)
	f.add_theme_color_override("caret_color", Style.GOLD)
	f.add_theme_color_override("selection_color", Color("6a4fa0"))
	for k: String in ["normal", "focus"]:
		f.add_theme_stylebox_override(k, Style.box("creux", Vector2(10, 9)))
	f.custom_minimum_size.y = 32
	v.add_child(f)
	var r := Style.row(5)
	var out := func() -> void:
		f.release_focus()                # range le clavier du téléphone
		if popup == p:
			popup = null
		p.queue_free()
	var done := func() -> void:
		if Game.rename(f.text):
			Son.joue("recompense")
			out.call()
			if sheet.current == "profil":
				sheet.rebuild()
	var ok := Style.button("Valider", done, "vert", "cerne")
	var any := Style.button("Au hasard", func() -> void:
		f.text = Game.random_name()
		ok.disabled = false, "or", "cerne")
	for b: Button in [Style.button("Annuler", out, "sombre", "cerne"), any, ok]:
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 34
		r.add_child(b)
	v.add_child(r)
	ok.disabled = f.text == ""
	f.text_changed.connect(func(t: String) -> void:
		var s := Game.clean_name(t)
		if s != t:
			var at := f.caret_column
			f.text = s
			f.caret_column = mini(at, s.length())
		ok.disabled = s.strip_edges() == "")
	f.text_submitted.connect(func(_t: String) -> void: done.call())
	f.grab_focus()
	f.edit()


## Place tout et renvoie la zone dégagée du combat.
func layout(s: Vector2, ins: Rect2) -> Rect2:
	inset = ins
	landscape = s.x > s.y
	shade.size = s
	var w := s.x - (396.0 if landscape and sheet.current != "" else 0.0)     # largeur libre à côté du panneau
	top.position = Vector2(ins.position.x, ins.position.y + 6)
	top.size = Vector2(s.x - ins.position.x - ins.size.x, 60)
	var menu: Node = top.get_node_or_null("Menu")
	if menu == null:
		menu = Style.touch(Vector2(40, 38), func() -> void: sheet.toggle("reglages"))
		menu.name = "Menu"
		top.add_child(menu)
	(menu as Control).position = Vector2(top.size.x - 40, -2)
	front.size = s
	banner.size = Vector2(338, 76)
	banner.position = Vector2(maxf(roundf((w - 338.0) / 2.0), 160.0 if landscape else 0.0), top.position.y + (4.0 if landscape else 66.0))
	var nw := minf(s.x, 520.0)
	var nh := 60.0 + roundf(ins.size.y * 0.6)
	nav.size = Vector2(nw, nh)
	nav.position = Vector2(roundf((w - nw) / 2.0), s.y - nh)
	var i := 0
	for b: Control in nav.get_children():
		var u := (i + 0.5) / Drawer.SECTIONS.size()
		b.size.x = roundf(nw / Drawer.SECTIONS.size()) - 4.0
		b.position = Vector2(roundf(nw * u - b.size.x / 2), 7.0)
		i += 1
	var lw := 6 * (SLOT + 5) + 54.0
	low.size = Vector2(lw, 104)
	low.position = Vector2(roundf((w - lw) / 2.0), nav.position.y - 106.0)
	quest.position = Vector2(6 * (SLOT + 5) / 2 - 125 - 3, 0)
	own.position = Vector2(lw - 49, -1)
	for c: Control in slots:
		c.position.y = 54
	auto.position = Vector2(lw - 50, 50)
	boite.size = Vector2(minf(w - 12.0, 374.0), 84)
	boite.position = Vector2(roundf((w - boite.size.x) / 2.0), low.position.y - 90.0)
	(boite.get_child(0) as Control).position = Vector2(boite.size.x - 60.0, 0)
	_va().position = Vector2(boite.size.x - 84.0, 51)
	side.position = Vector2(s.x - ins.size.x - 54, banner.position.y + (64.0 if landscape else 84.0))
	toast.position = Vector2(0, banner.position.y + 80.0)
	toast.size = Vector2(w, 40)
	toast_sub.position = toast.position + Vector2(0, 30)
	toast_sub.size = Vector2(w, 20)
	return sheet.layout(s)


## Un panneau s'ouvre ou se ferme : le combat se recentre dans ce qui reste visible.
func sheet_moved() -> void:
	low.visible = landscape or sheet.current == ""
	side.visible = low.visible and not (landscape and sheet.current != "")
	battle.view = layout(size, inset)
	dirty = true
