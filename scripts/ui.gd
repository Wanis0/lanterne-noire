class_name Ui
extends Control
## Écran de jeu : combat en plein écran, bandeau à l'encre, techniques, quête, barre du bas.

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
var toast: Label
var toast_sub: Label
var dirty := true
var wait := 0.0
var tex := {}


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR
	set_anchors_preset(PRESET_FULL_RECT)
	for n: String in ["ink_bar", "ink_small", "barre", "nav", "or", "jade", "pt_crane", "auto", "auto_off", "pt_deplacer", "pt_repeter", "pt_avancer", "pt_fuir", "pt_menu"]:
		tex[n] = load("res://assets/ui/%s.png" % n)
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
	Game.changed.connect(func() -> void: dirty = true)
	Game.levelled.connect(func() -> void: announce("Niveau %d" % Game.level))
	battle.boss_started.connect(func() -> void: announce(Data.ENEMIES[battle.boss.kind].name, "Gardien"))
	battle.boss_ended.connect(func(won: bool) -> void:
		if won:
			var c := Data.chapter(Game.stage)
			announce("Étape %d" % Game.stage, c.name)
		else:
			announce("Le gardien t'échappe", "Renforce-toi, puis défie-le de nouveau"))
	battle.trial_ended.connect(func(won: bool, r: float) -> void: announce("Épreuve réussie" if won else "Épreuve manquée", "+%s" % Game.fmt(r) if won else ""))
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
	left_btn = Style.touch(Vector2(50, 46), func() -> void:
		if battle.boss:
			battle.flee()
		else:
			sheet.toggle("carte"))
	left_btn.position = Vector2(4, 12)
	right_btn = Style.touch(Vector2(50, 46), func() -> void:
		if battle.boss == null and Game.trial == "":
			Game.farming = not Game.farming
			Game.kills = 0
			Game.changed.emit())
	right_btn.position = Vector2(284, 12)
	left_btn.draw.connect(func() -> void: _picto(left_btn, "pt_fuir" if battle.boss else "pt_deplacer", "Fuir" if battle.boss else "Carte"))
	right_btn.draw.connect(func() -> void:
		if battle.boss == null:
			_picto(right_btn, "pt_repeter" if Game.farming else "pt_avancer", "Répéter" if Game.farming else "Avancer"))
	banner.add_child(left_btn)
	banner.add_child(right_btn)
	boss_btn = Style.button("Défier le gardien", func() -> void: battle.retry_boss(), "or", 13)
	boss_btn.size = Vector2(150, 32)
	boss_btn.position = Vector2(94, 70)
	banner.add_child(boss_btn)


func _picto(b: Button, t: String, s: String) -> void:
	b.draw_texture_rect(tex[t], Rect2(13, 2, 24, 24), false)
	Style.write(b, Vector2(-6, 40), s, 10, Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, 62.0)


func _draw_banner() -> void:
	var b := battle.boss
	banner.draw_texture_rect(tex.ink_bar, Rect2(-4, -2, 346, 76 if b else 68), false)
	var r := Rect2(56, 28, 226, 17)
	var c := Data.chapter(Game.stage)
	var f := 0.0
	var t := ""
	var col := Color("c8842c")
	if b:
		Style.write(banner, Vector2(76, 21), Data.ENEMIES[b.kind].name, 13, Color("ff9a5c"), HORIZONTAL_ALIGNMENT_LEFT, -1, true)
		Style.write(banner, Vector2(56, 21), "Royaume" if Game.trial != "" else "Étape %d" % Game.stage, 11, Style.DIM, HORIZONTAL_ALIGNMENT_RIGHT, 224.0, true)
		f = maxf(0.0, b.hp / b.hp_max)
		t = "%s / %s" % [Game.fmt(maxf(0.0, ceilf(b.hp))), Game.fmt(ceilf(b.hp_max))]
		col = Color("c42430")
	else:
		var n := Data.chapter_of(Game.stage) + 1
		Style.write(banner, Vector2(62, 21), "Chapitre %d" % n, 12, Color("ffa848"), HORIZONTAL_ALIGNMENT_LEFT, -1, true)
		var x := Style.font(true).get_string_size("Chapitre %d " % n, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		Style.write(banner, Vector2(62 + x, 21), c.name, 11, Style.PALE, HORIZONTAL_ALIGNMENT_LEFT, -1, true)
		Style.write(banner, Vector2(56, 21), "ÉT. %d" % Game.stage, 11, Style.DIM, HORIZONTAL_ALIGNMENT_RIGHT, 220.0, true)
		f = minf(1.0, float(Game.kills) / Data.KILLS_PER_STAGE)
		t = "Répétition" if Game.farming else "%d/%d" % [mini(Game.kills, Data.KILLS_PER_STAGE), Data.KILLS_PER_STAGE]
	banner.draw_texture_rect(tex.barre, r, false)
	if f > 0.0:
		var w := (r.size.x - 18.0) * f
		banner.draw_rect(Rect2(r.position + Vector2(9, 3), Vector2(w, 11)), col)
		banner.draw_rect(Rect2(r.position + Vector2(9, 3), Vector2(w, 4)), col.lightened(0.3))
	Style.write(banner, r.position + Vector2(0, 13), t, 12, Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	if b:
		banner.draw_texture_rect(tex.pt_crane, Rect2(46, 22, 28, 28), false)
		var k := battle.boss_time / Data.BOSS_TIME
		banner.draw_rect(Rect2(74, 50, 172, 7), Color("0d0a10"))
		banner.draw_rect(Rect2(75, 51, 170.0 * clampf(k, 0.0, 1.0), 5), Color("5ec46a") if k > 0.3 else Color("ff7a3a"))
		Style.write(banner, Vector2(250, 58), ("%.1f" % maxf(0.0, battle.boss_time)).replace(".", ","), 11)


# ---------------------------------------------------------------- côtés, quête, techniques, barre du bas
func _emblem(id: String, s: float, z: int) -> Button:
	var b := Style.touch(Vector2(s + 8, s + 14), func() -> void: sheet.toggle(id))
	var t: Texture2D = load("res://assets/ui/ic_%s.png" % id)
	b.draw.connect(func() -> void:
		var on := sheet.current == id
		if on:
			b.draw_texture_rect(battle.tex.glow, Rect2(-8, -10, s + 24, s + 24), false, Color(1.0, 0.6, 0.2, 0.75))
		b.draw_texture_rect(t, Rect2(4, 0, s, s), false)
		Style.write(b, Vector2(-12, s + 9), NAMES[id], z, Style.GOLD if on else Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, s + 32)
		if dots.get(id, false):
			b.draw_circle(Vector2(s - 1, 6), 4.6, Color(1.0, 0.2, 0.15, 0.35))
			b.draw_circle(Vector2(s - 1, 6), 3.2, Color("ff4a3a")))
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
			quest.draw_style_box(Style.flat(Color(1.0, 0.55, 0.12, 0.22 + 0.12 * sin(battle.clock * 5.0)), Color.TRANSPARENT, 0, 8), r.grow(4))
		quest.draw_style_box(Style.flat(Color(0.07, 0.05, 0.06, 0.84), Color("ffb84c") if done else Color("a8743c"), 2 if done else 1, 4), r)
		quest.draw_style_box(Style.flat(Color("3a2a24"), Color("8a6440"), 1, 4), Rect2(6, 5, 36, 36))
		quest.draw_texture_rect(tex.jade, Rect2(11, 6, 26, 26), false)
		Style.write(quest, Vector2(6, 39), str(q.jade), 11, Style.PALE, HORIZONTAL_ALIGNMENT_CENTER, 36.0)
		Style.write(quest, Vector2(50, 18), "[Quête en boucle]" if Game.quest >= Data.QUESTS.size() else "[Quête %d]" % (Game.quest + 1), 11, Color("ffc46a"))
		Style.write(quest, Vector2(50, 35), "Toucher pour recevoir" if done else "%s [%d/%d]" % [q.text, mini(Game.quest_progress(), q.n), q.n], 11))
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
	var j := Game.claim_quest()
	if j > 0:
		announce("+%d jade" % j, "Quête accomplie")
	elif Game.quest_def().panel != "":
		sheet.open(Game.quest_def().panel)


# ---------------------------------------------------------------- vie de l'écran
func _process(dt: float) -> void:
	for c: CanvasItem in [banner, quest, auto, left_btn, right_btn, portrait]:
		c.queue_redraw()
	for s: Control in slots.values():
		s.queue_redraw()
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
	var skill := false
	for id: String in Game.skills:
		skill = skill or Game.skills[id].n >= Game.skill_need(id)
	var forge := Game.can_fuse()
	for k: String in Game.gear:
		forge = forge or Game.gear[k].n >= Game.gear_need(k)
	for s: String in Game.worn:
		forge = forge or Game.best_gear(s) != Game.worn[s]
	dots = {"entrainement": Game.cost("atk") <= Game.gold * 0.1, "techniques": skill, "equipement": forge, "percee": Game.can_rank(), "royaume": Game.tries["or"] + Game.tries.jade > 0,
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


## Place tout et renvoie la zone dégagée du combat.
func layout(s: Vector2, ins: Rect2) -> Rect2:
	inset = ins
	landscape = s.x > s.y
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
