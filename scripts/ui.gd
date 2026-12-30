class_name Ui
extends Control
## Écran de jeu : combat en plein écran, bandeau à l'encre, techniques, quête, barre du bas,
## bannières, butin, bulle et flèche de la petite lanterne qui guide.

const NAV := ["entrainement", "techniques", "equipement", "percee", "royaume", "quetes", "invocation"]
const NAMES := {"entrainement": "Entraîner", "techniques": "Techniques", "equipement": "Équipement", "percee": "Percée", "royaume": "Royaume", "quetes": "Registre", "invocation": "Invoquer", "heros": "Héros", "presence": "Présence", "carte": "Carte"}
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
var slots := {}
var dots := {}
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
var toast: Label
var toast_sub: Label
var dirty := true
var wait := 0.0
var tex := {}


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR
	set_anchors_preset(PRESET_FULL_RECT)
	for n: String in ["ink_bar", "ink_small", "barre", "nav", "or", "jade", "pt_crane", "banniere_or", "banniere_encre", "annonce", "filet", "fleche", "horloge", "fermer", "tome", "auto", "auto_off", "pt_deplacer", "pt_repeter", "pt_avancer", "pt_fuir", "pt_menu"]:
		tex[n] = load("res://assets/ui/%s.png" % n)
	tex.lanterne = load("res://assets/sprites/lanterne_portrait_idle.png")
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
	toast = Style.label("", 26, Style.GOLD, true)
	toast_sub = Style.label("", 14)
	for l: Label in [toast, toast_sub]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_constant_override("outline_size", 8)
		l.modulate.a = 0.0
		add_child(l)
	sheet = Drawer.new()
	sheet.ui = self
	add_child(sheet)
	front.mouse_filter = MOUSE_FILTER_IGNORE
	front.set_anchors_preset(PRESET_FULL_RECT)
	front.draw.connect(_draw_front)
	add_child(front)
	gain.b = Game.might()
	battle.loot.connect(_loot)
	Game.changed.connect(func() -> void: dirty = true)
	Game.levelled.connect(func() -> void: announce("Niveau %d" % Game.level))
	battle.boss_started.connect(func() -> void: _show("encre", "GARDIEN", Data.ENEMIES[battle.boss.kind].name, "", 1.5))
	battle.boss_ended.connect(func(won: bool) -> void:
		if won:
			_show("or", "Étape réussie", "Chapitre %d, étape %d" % [Data.chapter_of(Game.stage - 1) + 1, Game.stage - 1], "", 2.0)
			_loot("jade", "Jade +10")
			for id: String in Data.UPGRADES:
				if Game.stage == Game.best and Data.UPGRADES[id].stage == Game.stage:
					_show("annonce", Data.UPGRADES[id].name, "Entraînement débloqué", "obj_" + Data.UPGRADES[id].icon, 2.6)
			for id: String in Data.SPELLS:
				if Game.stage == Game.best and Data.SPELLS[id].stage == Game.stage:
					_show("annonce", Data.SPELLS[id].name, "Technique débloquée", "spell_" + id, 2.6)
		else:
			announce("Le gardien t'échappe", "Renforce-toi, puis défie-le de nouveau"))
	battle.trial_ended.connect(func(won: bool, r: float) -> void:
		if won:
			reward("Épreuve réussie", battle.trial_kind, "%s %s" % [Game.fmt(r), battle.trial_kind], 3.0)
		else:
			announce("Épreuve manquée", "Reviens plus fort"))
	if not Game.offline.is_empty():
		sheet.open.call_deferred("absence")


# ---------------------------------------------------------------- haut
func _build_top() -> void:
	top.draw.connect(func() -> void:
		var w := top.size.x
		top.draw_texture_rect(tex.ink_small, Rect2(30, 1, 128, 27), false)
		Style.write(top, Vector2(60, 19), "Niv. %d" % Game.level, 11, Style.GOLD)
		Style.write(top, Vector2(103, 19), Data.WEAPONS[Game.weapon].name, 12)
		for i in 2:
			var x := w - 234.0 + i * 100.0
			top.draw_texture_rect(tex.ink_small, Rect2(x, 3, 98, 24), false)
			top.draw_texture_rect(tex["or" if i == 0 else "jade"], Rect2(x + 2, 5, 20, 20), false)
			Style.write(top, Vector2(x + 26, 20), Game.fmt(floorf(Game.gold if i == 0 else Game.jade)), 13)
		top.draw_texture_rect(tex.pt_menu, Rect2(w - 32, 3, 26, 26), false))
	portrait = Style.touch(Vector2(54, 54), func() -> void: sheet.toggle("heros"))
	portrait.position = Vector2(3, 0)
	portrait.draw.connect(func() -> void:
		var c := Vector2(27, 27)
		portrait.draw_circle(c, 26, Style.INK)
		portrait.draw_arc(c, 23.4, 0, TAU, 48, Color("6a4a2c"), 3.0, true)
		# l'expérience remplit l'anneau
		portrait.draw_arc(c, 23.4, -PI / 2, -PI / 2 + TAU * minf(1.0, Game.xp / Game.xp_need()), 48, Style.GOLD, 3.0, true))
	top.add_child(portrait)
	face = Style.image("portrait_jian", 44)
	face.position = Vector2(5, 5)
	face.texture_filter = TEXTURE_FILTER_NEAREST
	face.material = ShaderMaterial.new()
	(face.material as ShaderMaterial).shader = load("res://shaders/round.gdshader")
	portrait.add_child(face)
	var i := 0
	for id: String in Data.BLESSINGS:
		var b := Style.touch(Vector2(24, 24), func() -> void: _bless(id))
		b.position = Vector2(59 + i * 26, 31)
		var t: Texture2D = load("res://assets/ui/%s.png" % id)
		b.draw.connect(func() -> void:
			var on := Game.blessed(id)
			var ready := Game.blessing_wait(id) <= 0.0
			b.draw_texture_rect(t, Rect2(0, 0, 24, 24), false, Color.WHITE if on or ready else Color(0.32, 0.3, 0.34))
			if on:
				Style.write(b, Vector2(-4, 31), "%d:%02d" % [int(Game.blessing_left(id)) / 60, int(Game.blessing_left(id)) % 60], 9, Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, 32.0)
			elif ready:
				b.draw_circle(Vector2(21, 4), 3.2, Color("ff4a3a")))
		top.add_child(b)
		i += 1


func _bless(id: String) -> void:
	var b: Dictionary = Data.BLESSINGS[id]
	if Game.bless(id):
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
	boss_btn = Style.button("Défier le gardien", func() -> void: battle.retry_boss(), "actif", 13)
	flee_btn = Style.button("Se replier", func() -> void: battle.flee(), "sombre", 12)
	flee_btn.size = Vector2(104, 30)
	flee_btn.position = Vector2(117, 76)
	banner.add_child(flee_btn)
	boss_btn.size = Vector2(150, 32)
	boss_btn.position = Vector2(94, 70)
	banner.add_child(boss_btn)


func _picto(b: Button, t: String, s: String) -> void:
	b.draw_texture_rect(tex[t], Rect2(13, 2, 24, 24), false)
	Style.write(b, Vector2(-6, 40), s, 10, Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, 62.0)


func _draw_banner() -> void:
	var b := battle.boss
	banner.draw_texture_rect(tex.ink_bar, Rect2(-4, -2, 346, 78 if b else 68), false)
	var r := Rect2(56, 28, 226, 17)
	var f := 0.0
	var t := ""
	var col := Color("e09a34")
	if b:
		var d := Data.ENEMIES[b.kind].name as String
		Style.write(banner, Vector2(0, 21), d if Game.trial != "" else "%s, étape %d" % [d, Game.stage], 15, Color("ffb070"), HORIZONTAL_ALIGNMENT_CENTER, 338.0, true)
		r = Rect2(40, 27, 270, 20)
		f = maxf(0.0, b.hp / b.hp_max)
		t = "%s / %s" % [Game.fmt(maxf(0.0, ceilf(b.hp))), Game.fmt(ceilf(b.hp_max))]
		col = Color("d3242c")
	else:
		var n := "Étape %d" % Game.stage
		var x := Style.font(true).get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		Style.write(banner, Vector2(62, 21), n, 14, Color("ffb04c"), HORIZONTAL_ALIGNMENT_LEFT, -1, true)
		Style.write(banner, Vector2(69 + x, 21), Data.chapter(Game.stage).name, 13, Style.PALE, HORIZONTAL_ALIGNMENT_LEFT, -1, true)
		f = minf(1.0, float(Game.kills) / Data.KILLS_PER_STAGE)
		t = "Répétition" if Game.farming else "%d/%d" % [mini(Game.kills, Data.KILLS_PER_STAGE), Data.KILLS_PER_STAGE]
	banner.draw_texture_rect(tex.barre, r, false)
	if f > 0.0:
		var w := (r.size.x - 18.0) * f
		var q := Rect2(r.position + Vector2(9, 3), Vector2(w, r.size.y - 6.0))
		banner.draw_rect(q, col)
		banner.draw_rect(Rect2(q.position, Vector2(w, q.size.y * 0.4)), col.lightened(0.3))
	Style.write(banner, r.position + Vector2(0, r.size.y - 4.0), t, 12, Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	if b:
		banner.draw_texture_rect(tex.pt_crane, Rect2(16, 15, 42, 42), false)
		var k := battle.boss_time / Data.BOSS_TIME
		banner.draw_rect(Rect2(82, 53, 176, 10), Color("0d0a10"))
		banner.draw_rect(Rect2(84, 55, 172.0 * clampf(k, 0.0, 1.0), 6), Color("5ecb5a") if k > 0.3 else Color("ff7a3a"))
		banner.draw_rect(Rect2(84, 55, 172.0 * clampf(k, 0.0, 1.0), 2), Color(1, 1, 1, 0.35))
		banner.draw_texture_rect(tex.horloge, Rect2(68, 48, 20, 20), false)
		Style.write(banner, Vector2(263, 62), ("%.1f" % maxf(0.0, battle.boss_time)).replace(".", ","), 12)


# ---------------------------------------------------------------- côtés, quête, techniques, barre du bas
func _emblem(id: String, s: float, z: int) -> Button:
	var b := Style.touch(Vector2(s + 8, s + 14), func() -> void: sheet.toggle(id))
	var t: Texture2D = load("res://assets/ui/ic_%s.png" % id)
	b.draw.connect(func() -> void:
		var on := sheet.current == id
		if on:
			b.draw_texture_rect(battle.tex.glow, Rect2(-8, -10, s + 24, s + 24), false, Color(1.0, 0.6, 0.2, 0.75))
		b.draw_texture_rect(t, Rect2(4, 0, s, s), false, Color(0.5, 0.5, 0.5) if on else Color.WHITE)
		if on:
			b.draw_texture_rect(tex.fermer, Rect2(4 + s * 0.14, s * 0.12, s * 0.72, s * 0.72), false)
		Style.write(b, Vector2(-12, s + 9), "Fermer" if on else NAMES[id], z, Style.GOLD if on else Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, s + 32)
		if dots.get(id, false):
			b.draw_circle(Vector2(s - 2, 7), 5.0, Color("fff4e0"))
			b.draw_circle(Vector2(s - 2, 7), 3.8, Color("e8301e")))
	return b


func _build_side() -> void:
	var i := 0
	for id: String in ["presence", "heros"]:
		var b := _emblem(id, 38, 10)
		b.position = Vector2(0, i * 58)
		side.add_child(b)
		i += 1


func _build_nav() -> void:
	nav.draw.connect(func() -> void:
		var w := nav.size.x
		nav.draw_texture_rect(tex.nav, Rect2(-600 if landscape else 0, -16, w + (1200 if landscape else 0), nav.size.y + 20), false))
	for id: String in NAV:
		nav.add_child(_emblem(id, 46 if id != "percee" else 50, 9))


func _build_low() -> void:
	quest = Style.touch(Vector2(250, 46), _tap_quest)
	quest.draw.connect(func() -> void:
		var q := Game.quest_def()
		var done := Game.quest_done()
		var r := Rect2(0, 0, 250, 46)
		if done:
			quest.draw_style_box(Style.flat(Color(1.0, 0.78, 0.2, 0.35 + 0.2 * sin(battle.clock * 5.0)), Color.TRANSPARENT, 0, 11), r.grow(5))
		quest.draw_style_box(Style.flat(Color("fff6df") if done else Color(0.96, 0.92, 0.82, 0.95), Color("f0a020") if done else Color("7a5a38"), 3 if done else 2, 8), r)
		quest.draw_style_box(Style.flat(Color("2c2430"), Color("9a7440"), 2, 6), Rect2(6, 5, 36, 36))
		quest.draw_texture_rect(tex.jade, Rect2(11, 6, 26, 26), false)
		Style.write(quest, Vector2(6, 39), str(q.jade), 12, Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, 36.0)
		Style.write(quest, Vector2(50, 18), "Mission en boucle" if Game.quest >= Data.QUESTS.size() else "Mission %d" % (Game.quest + 1), 11, Style.OCRE)
		Style.write(quest, Vector2(50, 36), "Toucher pour recevoir" if done else "%s (%s/%s)" % [q.text, Game.fmt(mini(Game.quest_progress(), q.n)), Game.fmt(q.n)], 12, Color("2c8a4c") if done else Style.BRUN))
	low.add_child(quest)
	var i := 0
	for id: String in Data.SPELLS:
		var s := Style.touch(Vector2(SLOT, SLOT), func() -> void:
			if Game.spell_unlocked(id) and not Game.auto:
				battle.cast_by_hand(id)
			else:
				sheet.open("techniques"))
		s.position = Vector2(i * (SLOT + 5), 0)
		var icon: Texture2D = load("res://assets/ui/spell_%s.png" % id)
		s.draw.connect(func() -> void: _draw_slot(s, id, icon))
		slots[id] = s
		low.add_child(s)
		i += 1
	auto = Style.touch(Vector2(50, 50), func() -> void:
		Game.auto = not Game.auto
		dirty = true)
	auto.draw.connect(func() -> void:
		auto.draw_texture_rect(tex.auto if Game.auto else tex.auto_off, Rect2(-6, -6, 62, 62), false)
		if Game.auto:
			var a := battle.clock * 2.4
			auto.draw_arc(Vector2(25, 25), 22.9, a, a + 1.3, 16, Color("fff6d0"), 2.2, true)
		Style.write(auto, Vector2(0, 24), "AUTO", 11, Style.PALE if Game.auto else Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, 50.0)
		Style.write(auto, Vector2(0, 36), "OUI" if Game.auto else "NON", 11, Style.PALE if Game.auto else Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, 50.0))
	low.add_child(auto)


func _draw_slot(s: Control, id: String, icon: Texture2D) -> void:
	var d: Dictionary = Data.SPELLS[id]
	var r := Rect2(0, 0, SLOT, SLOT)
	if not Game.spell_unlocked(id):
		s.draw_style_box(Style.flat(Color(0.17, 0.13, 0.13, 0.82), Color("4a3c38"), 1, 4), r)
		Style.write(s, Vector2(0, 25), "Ét. %d" % d.stage, 10, Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, SLOT)
		return
	s.draw_style_box(Style.flat(Color("0c080c"), d.color.lerp(Color("5a4a60"), 0.45), 1, 4), r)
	s.draw_texture_rect(icon, r.grow(-2), false)
	var cd: float = battle.cooldowns[id]
	if cd > 0.0:
		# voile en éventail qui se referme
		var pts := PackedVector2Array([Vector2.ONE * SLOT / 2])
		var k: float = cd / d.cd
		for i in 25:
			var v := Vector2.from_angle(-PI / 2 - TAU * k * i / 24.0)
			pts.append(Vector2.ONE * SLOT / 2 + v * (SLOT / 2 - 2.0) / maxf(absf(v.x), absf(v.y)))
		if k > 0.02:
			s.draw_colored_polygon(pts, Color(0.02, 0.01, 0.03, 0.72))
		Style.write(s, Vector2(0, 27), ("%.1f" % cd).replace(".", ","), 14, Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, SLOT)
	elif not Game.auto:
		s.draw_rect(r.grow(-1), d.color, false, 2.0)


func _tap_quest() -> void:
	var q := Game.quest_def()
	var j := Game.claim_quest()
	if j > 0:
		announce("+%d jade" % j, "Mission accomplie")
		_loot("jade", "Jade +%d" % j)
	elif q.panel != "":
		sheet.open(q.panel)
	else:
		band("Continue d'avancer, la lanterne t'éclaire")


# ---------------------------------------------------------------- vie de l'écran
func _process(dt: float) -> void:
	for c: CanvasItem in [banner, quest, auto, left_btn, right_btn, portrait]:
		c.queue_redraw()
	for s: Control in slots.values():
		s.queue_redraw()
	front.queue_redraw()
	low.queue_redraw()
	flee_btn.visible = battle.boss != null
	left_btn.visible = battle.boss == null
	shade.color.a = move_toward(shade.color.a, 0.42 if sheet.current != "" and not landscape else 0.0, dt * 3.0)
	for l in log_:
		l.t += dt
	log_ = log_.filter(func(l: Dictionary) -> bool: return l.t < 3.2)
	for g in rings:
		g.t += dt
	rings = rings.filter(func(g: Dictionary) -> bool: return g.t < 0.4)
	note.t += dt
	gain.t += dt
	talk -= dt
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
	face.texture = load("res://assets/ui/portrait_%s.png" % Game.weapon)
	sheet.refresh()
	var m := Game.might()
	if m > gain.b * 1.0005:
		gain.a = gain.b if gain.t > 1.4 else gain.a
		gain.t = 0.0
	gain.b = m
	var skill := false
	for id: String in Game.skills:
		skill = skill or Game.skills[id].n >= Game.skill_need(id)
	var forge := Game.can_fuse()
	for k: String in Game.gear:
		forge = forge or Game.gear[k].n >= Game.gear_need(k)
	for s: String in Game.worn:
		forge = forge or Game.best_gear(s) != Game.worn[s]
	dots = {"entrainement": Game.cost("atk") <= Game.gold, "techniques": skill, "equipement": forge, "percee": Game.can_rank(), "royaume": Game.tries["or"] + Game.tries.jade > 0,
		"quetes": Game.quest_done(), "invocation": Game.jade >= Data.DRAW_COST * 10, "presence": not Game.day_taken}
	for b in nav.get_children() + side.get_children():
		b.queue_redraw()


func announce(t: String, s := "") -> void:
	toast.text = t
	toast_sub.text = s
	toast.pivot_offset = toast.size / 2
	toast.scale = Vector2.ONE * 1.5
	var w := create_tween().set_parallel()
	w.tween_property(toast, "modulate:a", 1.0, 0.12)
	w.tween_property(toast_sub, "modulate:a", 1.0, 0.2)
	w.tween_property(toast, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.tween_property(toast, "modulate:a", 0.0, 0.4).set_delay(1.3)
	w.tween_property(toast_sub, "modulate:a", 0.0, 0.4).set_delay(1.3)


## Butin récent, sur des coups d'encre à gauche.
func _draw_log() -> void:
	if talk > 0.0 and not Game.quest_done():
		return
	var y := quest.position.y - 30.0
	for i in range(log_.size() - 1, -1, -1):
		var l := log_[i]
		var a: float = minf(1.0, l.t * 8.0) * (1.0 - smoothstep(2.6, 3.2, l.t))
		low.draw_texture_rect(tex.ink_small, Rect2(-14, y - 2, 176, 26), false, Color(1, 1, 1, 0.8 * a))
		low.draw_texture_rect(l.i, Rect2(6, y + 2, 18, 18), false, Color(1, 1, 1, a))
		Style.write(low, Vector2(30, y + 16), l.s, 12, Color(Style.PALE, a))
		y -= 24.0


## Bannière au pinceau. kind : "or" (victoire), "encre" (gardien), "annonce" (nouveauté).
func _show(kind: String, a: String, b: String, icon: String, life: float) -> void:
	shows.append({"k": kind, "a": a, "b": b, "i": load("res://assets/ui/%s.png" % icon) if icon != "" else null, "life": life, "t": 0.0})


func band(t: String) -> void:
	note = {"s": t, "t": 0.0}


func _loot(icon: String, t: String) -> void:
	log_.append({"i": tex[icon], "s": t, "t": 0.0})
	if log_.size() > 4:
		log_.pop_front()


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		rings.append({"p": e.position, "t": 0.0})


## Grand texte cerné, centré sur x.
func _big(c: CanvasItem, x: float, y: float, t: String, z: int, col: Color, edge: Color, a: float, w := 8) -> void:
	var f := Style.font(true)
	var p := Vector2(x - f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x / 2.0, y)
	c.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, w, Color(edge, a))
	c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, Color(col, a))


func _draw_front() -> void:
	var w := size.x - (396.0 if landscape and sheet.current != "" else 0.0)
	var cx := w / 2.0
	if popup == null and sheet.won == null:
		if not shows.is_empty() and (sheet.current == "" or landscape):
			_draw_show(shows[0], cx, minf(w, 470.0))
		if talk > 0.0 and low.visible and shows.is_empty() and Game.quest_def().has("dit") and not Game.quest_done():
			_draw_talk()
		_draw_guide()
	if gain.t < 1.4:
		var a := 1.0 - smoothstep(1.0, 1.4, gain.t)
		var y: float = (sheet.position.y - 40.0) if sheet.current != "" and not landscape else low.position.y - 40.0
		front.draw_texture_rect(tex.ink_bar, Rect2(cx - 140, y - 5, 280, 40), false, Color(1, 1, 1, a))
		Style.write(front, Vector2(cx - 140, y + 20), "Puissance %s  >  %s" % [Game.fmt(gain.a), Game.fmt(lerpf(gain.a, gain.b, minf(1.0, gain.t * 2.5)))], 15, Color(Color("9cf07a"), a), HORIZONTAL_ALIGNMENT_CENTER, 280.0)
	if note.t < 1.4:
		var a := 1.0 - smoothstep(1.0, 1.4, note.t)
		var y := size.y * 0.42
		front.draw_texture_rect(tex.ink_bar, Rect2(cx - 200, y - 28, 400, 56), false, Color(1, 1, 1, a))
		Style.write(front, Vector2(cx - 200, y + 6), note.s, 15, Color(1, 0.94, 0.84, a), HORIZONTAL_ALIGNMENT_CENTER, 400.0)
	for g in rings:
		var k: float = g.t / 0.4
		var r := 8.0 + 22.0 * (1.0 - pow(1.0 - k, 3.0))
		front.draw_arc(g.p, r, 0, TAU, 40, Color(0.05, 0.04, 0.08, 0.75 * (1.0 - k)), 6.0 * (1.0 - k) + 1.0, true)
		front.draw_arc(g.p, r - 1.0, 0, TAU, 40, Color(0.8, 1.0, 0.95, 0.9 * (1.0 - k)), 2.0, true)


func _draw_show(s: Dictionary, cx: float, w: float) -> void:
	var o := 1.0 - pow(1.0 - clampf(s.t / 0.22, 0.0, 1.0), 3.0)
	var a := o * (1.0 - smoothstep(s.life - 0.35, s.life, s.t))
	var y := banner.position.y + 168.0
	var white := Color(1, 1, 1, a)
	match s.k:
		"or":
			var h := w * 0.31
			front.draw_texture_rect(tex.banniere_or, Rect2(cx - w * o / 2, y - h / 2, w * o, h), false, white)
			_big(front, cx, y + 8, s.a, int(40.0 * (1.9 - 0.9 * o)), Color("fffbe8"), Color("5a2408"), a, 11)
			_big(front, cx, y + 32, s.b, 15, Color("6a2c08"), Color("ffe9a8"), a, 5)
		"encre":
			var h := w * 0.33
			front.draw_texture_rect(tex.banniere_encre, Rect2(cx - w * o / 2, y - h / 2, w * o, h), false, white)
			var n: int = s.a.length()
			for i in n:                                  # les lettres claquent une à une
				var k := clampf((s.t - 0.12 - i * 0.05) / 0.12, 0.0, 1.0)
				if k > 0.0:
					_big(front, cx + (i - (n - 1) / 2.0) * 40.0, y + 12, s.a[i], int(44.0 * (2.0 - k)), Color("ff4638"), Color("fff0d8"), a * k, 5)
			_big(front, cx, y + 38, s.b, 17, Color("ffe2b0"), Color("1a0c0c"), a, 5)
		"annonce":
			front.draw_texture_rect(tex.annonce, Rect2(cx - w / 2, y - 34 * o, w, 68 * o), false, white)
			if o > 0.7:
				var x := cx - 118.0
				front.draw_style_box(Style.flat(Color(0.17, 0.14, 0.19, a), Color(Color("c98a34"), a), 2, 7), Rect2(x, y - 23, 46, 46))
				front.draw_texture_rect(s.i, Rect2(x + 4, y - 19, 38, 38), false, white)
				front.draw_style_box(Style.flat(Color(Color("e8301e"), a), Color(1, 1, 1, a), 1, 5), Rect2(x - 12, y - 32, 58, 16))
				Style.write(front, Vector2(x - 12, y - 20), "NOUVEAU", 10, white, HORIZONTAL_ALIGNMENT_CENTER, 58.0)
				Style.write(front, Vector2(x + 58, y - 4), s.b, 12, Color(Style.OCRE, a))
				Style.write(front, Vector2(x + 58, y + 16), s.a, 17, Color(Style.BRUN, a))


## La petite lanterne parle, dans une bulle nacrée.
func _draw_talk() -> void:
	var a := minf(1.0, talk * 3.0) * clampf((6.0 - talk) * 4.0, 0.0, 1.0)
	var f := Style.font()
	var t: String = Game.quest_def().dit
	var h := f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, 218.0, 12).y
	var o := low.position + quest.position + Vector2(-22, -h - 34)
	var r := Rect2(o.x + 44, o.y, 242, h + 18)
	front.draw_style_box(Style.flat(Color(0.98, 0.98, 1.0, 0.96 * a), Color(Color("9ab8c8"), a), 2, 12), r)
	front.draw_colored_polygon([r.position + Vector2(3, r.size.y - 24), r.position + Vector2(-9, r.size.y - 12), r.position + Vector2(3, r.size.y - 10)], Color(0.98, 0.98, 1.0, 0.96 * a))
	front.draw_multiline_string(f, r.position + Vector2(13, 20), t, HORIZONTAL_ALIGNMENT_LEFT, 218.0, 12, -1, Color(Style.BRUN, a))
	var c := Vector2(o.x + 14, r.end.y - 16)
	front.draw_circle(c, 28, Color(0.07, 0.06, 0.12, a))
	front.draw_texture_rect_region(tex.lanterne, Rect2(c.x - 24, c.y - 32, 48, 55), Rect2(96 * (int(battle.clock * 8.0) % 8), 0, 96, 110), Color(1, 1, 1, a))
	front.draw_arc(c, 28, 0, TAU, 48, Color(Color("e8b860"), a), 3.0, true)


## Flèche verte : montre où toucher pour la mission en cours.
func _draw_guide() -> void:
	if Game.quest >= Data.QUESTS.size() or battle.boss != null:
		return
	var c: Control = null
	var q := Game.quest_def()
	if sheet.current == "":
		if Game.quest_done():
			c = quest
		elif NAV.has(q.panel):
			c = nav.get_child(NAV.find(q.panel))
	elif sheet.current == q.panel and not Game.quest_done():
		c = sheet.hint
	if c == null or not c.is_visible_in_tree() or (c is Button and c.disabled):
		return
	var r := c.get_global_rect()
	if sheet.current != "" and not sheet.get_global_rect().encloses(r):
		return
	var s := 38.0 + 3.0 * sin(battle.clock * 7.0)
	front.draw_texture_rect(tex.fleche, Rect2(r.get_center().x - s / 2, r.position.y - s + 6.0 - 6.0 * absf(sin(battle.clock * 3.5)), s, s), false)


## Récompense plein écran, entre deux filets d'or.
func reward(t: String, icon: String, text: String, life := 0.0) -> void:
	if popup:
		popup.queue_free()
	var p := ColorRect.new()
	popup = p
	p.color = Color(0.02, 0.01, 0.03, 0.8)
	p.size = size
	add_child(p)
	var cy := size.y * 0.42
	var pic: Texture2D = load("res://assets/ui/%s.png" % icon)
	var frame: Texture2D = load("res://assets/ui/cadre_4.png")
	p.draw.connect(func() -> void:
		var x := size.x / 2.0
		p.draw_rect(Rect2(0, cy - 74, size.x, 148), Color(0.05, 0.03, 0.05, 0.85))
		p.draw_texture_rect(tex.filet, Rect2(0, cy - 82, size.x, 16), false)
		p.draw_texture_rect(tex.filet, Rect2(0, cy + 66, size.x, 16), false)
		p.draw_texture_rect(battle.tex.glow, Rect2(x - 110, cy - 110, 220, 220), false, Color(1.0, 0.7, 0.25, 0.6))
		_big(p, x, cy - 88, t, 32, Color("ffe08a"), Color("4a1c06"), 1.0, 10)
		p.draw_texture_rect(frame, Rect2(x - 36, cy - 50, 72, 72), false)
		p.draw_texture_rect(pic, Rect2(x - 27, cy - 41, 54, 54), false)
		Style.write(p, Vector2(0, cy + 48), text, 20, Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, size.x)
		Style.write(p, Vector2(0, cy + 112), "Toucher pour fermer", 13, Style.DIM, HORIZONTAL_ALIGNMENT_CENTER, size.x))
	var out := func() -> void:
		if popup == p:
			popup = null
			p.queue_free()
	p.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			out.call())
	if life > 0.0:
		p.create_tween().tween_callback(out).set_delay(life)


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
	banner.size = Vector2(338, 76)
	banner.position = Vector2(maxf((w - 338.0) / 2.0, 160.0 if landscape else 0.0), top.position.y + (4.0 if landscape else 66.0))
	var nw := minf(s.x, 520.0)
	var nh := 74.0 + ins.size.y * 0.6
	nav.size = Vector2(nw, nh)
	nav.position = Vector2((w - nw) / 2.0, s.y - nh)
	var i := 0
	for b: Control in nav.get_children():
		var u := (i + 0.5) / NAV.size()
		b.position = Vector2(nw * u - b.size.x / 2, 6.0 + 9.0 * sin(u * PI) - (4.0 if i == 3 else 0.0))
		i += 1
	var lw := 6 * (SLOT + 5) + 54.0
	low.size = Vector2(lw, 104)
	low.position = Vector2((w - lw) / 2.0, nav.position.y - 112.0)
	quest.position = Vector2(6 * (SLOT + 5) / 2 - 125 - 3, 0)
	for c: Control in slots.values():
		c.position.y = 54
	auto.position = Vector2(lw - 50, 50)
	side.position = Vector2(s.x - ins.size.x - 50, banner.position.y + 84.0)
	toast.position = Vector2(0, banner.position.y + 80.0)
	toast.size = Vector2(w, 40)
	toast_sub.position = toast.position + Vector2(0, 36)
	toast_sub.size = Vector2(w, 20)
	return sheet.layout(s)


## Un panneau s'ouvre ou se ferme : le combat se recentre dans ce qui reste visible.
func sheet_moved() -> void:
	low.visible = landscape or sheet.current == ""
	side.visible = low.visible and not (landscape and sheet.current != "")
	battle.view = layout(size, inset)
	dirty = true
