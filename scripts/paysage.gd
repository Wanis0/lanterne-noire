class_name Paysage
## Ce qui habille le terrain : arbres, statues et lanternes parmi les combattants, nuages au sol, météo.
## Le même endroit montre toujours la même chose : tout se déduit de la case, rien n'est gardé.

const CASE := Vector2(230, 185)        ## un élément au plus par case
const PLEIN := 0.55                    ## part des cases occupées

## n : chances de sortir ; vent : pixels de balancement ; feu : lueur (hauteur, couleur) ; bord : pousse aussi au pied de l'horizon
const ELEMENTS := {
	"montagne": {
		"pin": {"n": 3, "vent": 1.5, "bord": true},
		"cerisier": {"n": 2, "vent": 2.0, "bord": true},
		"toro": {"n": 2, "feu": [0.7, Color(1.0, 0.7, 0.3)]},
		"rocher": {"n": 3}, "stele": {"n": 1}},
	"bambous": {
		"bosquet": {"n": 4, "vent": 2.5, "bord": true},
		"autel": {"n": 1, "feu": [0.35, Color(1.0, 0.7, 0.3)]},
		"souche": {"n": 3}, "buddha": {"n": 2}},
	"temple": {
		"lampions": {"n": 3, "vent": 1.0, "feu": [0.6, Color(1.0, 0.45, 0.2)]},
		"tombes": {"n": 3}, "saule": {"n": 2, "vent": 2.5, "bord": true},
		"stupa": {"n": 2, "feu": [0.4, Color(1.0, 0.7, 0.35)]}},
	"tombeau": {
		"colonne": {"n": 3, "bord": true}, "jarres": {"n": 2}, "crane": {"n": 2},
		"arbre_mort": {"n": 2, "vent": 1.0, "bord": true}, "guerrier": {"n": 2}},
	"braises": {
		"cristaux": {"n": 3, "feu": [0.5, Color(1.0, 0.45, 0.1)]},
		"brule": {"n": 2, "vent": 1.0, "bord": true, "feu": [0.5, Color(1.0, 0.4, 0.1)]},
		"brasier": {"n": 2, "feu": [0.75, Color(1.0, 0.55, 0.15)]},
		"idole": {"n": 1}, "aiguille": {"n": 3, "bord": true}},
}
## nuages : couleur de la trame au sol et sa vitesse ; grains : [nombre, couleurs, dessin, chute, dérive, scintille]
const TEMPS := {
	"montagne": {"nuages": Color(0.02, 0.10, 0.12, 0.13), "va": Vector2(14, 4), "grains": [34, ["ffc0d8", "fff0f4", "b8e070"], "petale", 30.0, 34.0, false]},
	"bambous": {"nuages": Color(1.0, 0.95, 0.55, 0.10), "va": Vector2(5, 2), "grains": [30, ["d8f080", "a8d860", "f8f0a0"], "feuille", 26.0, -16.0, false]},
	"temple": {"nuages": Color(0.62, 0.76, 0.96, 0.11), "va": Vector2(-10, 3), "grains": [60, ["ffe8a0", "ffc0dc", "b8dcff"], "luciole", -4.0, 6.0, true]},
	"tombeau": {"nuages": Color(0.36, 0.18, 0.06, 0.12), "va": Vector2(38, 6), "grains": [44, ["fff8e0", "ffe8b8", "f0c888"], "sable", 6.0, 150.0, false]},
	"braises": {"nuages": Color(1.0, 0.25, 0.05, 0.10), "va": Vector2(8, -8), "grains": [90, ["ffc050", "ff8030", "fff0a0"], "braise", -42.0, 10.0, true]},
}

## Réglages de shaders/teinte.gdshaderinc quand le monde n'en dit rien.
const COULEURS := {"feuille": Vector3.ONE, "feuillage": 0.0, "sature": 1.0, "noir": Vector3.ZERO, "milieu": Vector3(0.5, 0.5, 0.5), "clair": Vector3.ONE, "mele": 0.0, "coiffe": 0.0}

var b: Battle
var ici := ""
var monde := {}                        ## Data.MONDES : ses couleurs et sa météo
var sol_mat := ShaderMaterial.new()
var poses := {}                        ## case -> nœud posé
var derniere := Rect2i()
var sol: Image
var pluie := Grains.new()
var lampions := Grains.new()            ## ceux de la fête, qui montent dans le ciel
var vents: Array[ShaderMaterial] = []   ## les quatre premiers balancent, le dernier est immobile
var nuages: Texture2D = load("res://assets/decor/nuages.png")


class Element extends Node2D:
	## Un élément du terrain : ombre, dessin, lueur ; il s'efface quand un combattant passe derrière.
	var image := Sprite2D.new()
	var lueur: Sprite2D
	var large := 20.0
	var boite := Rect2()
	var loin := false

	func _draw() -> void:
		if loin:
			return
		var n := maxf(2.0, roundf(large * 0.2 / Actor.PX))
		for y in range(-int(n), int(n) + 1):
			var w := roundf(large * sqrt(1.0 - pow(y / (n + 0.5), 2.0)) / Actor.PX) * Actor.PX
			draw_rect(Rect2(-w, (y - 1.0) * Actor.PX, w * 2.0, Actor.PX), Color(0.02, 0.05, 0.08, 0.34))


class Grains extends Node2D:
	## Pétales, feuilles, lucioles, sable ou braises. Chaque grain a sa route ; en sortant d'un côté de l'écran il revient de l'autre.
	var zone := Rect2()
	var t := 0.0
	var l := []
	var image: Texture2D
	var brille := false

	func regle(d: Array) -> void:
		image = load("res://assets/decor/grain_%s.png" % d[2])
		brille = d[5]
		l.clear()
		for i in int(d[0]) / (2 if Game.options.eco else 1):
			l.append({"p": Vector2(randf(), randf()) * 4000.0, "v": Vector2(d[4], d[3]) * randf_range(0.6, 1.4), "c": Color(d[1].pick_random() as String), "f": randf() * TAU, "o": randf_range(4.0, 14.0)})

	func _draw() -> void:
		var s := Vector2(image.get_width() / 4, image.get_height())
		for g: Dictionary in l:
			var p: Vector2 = g.p + g.v * t + Vector2(sin(t * 0.9 + g.f), 0.4 * cos(t * 1.3 + g.f)) * g.o
			p = (zone.position + (p - zone.position).posmodv(zone.size)).round()
			var c: Color = g.c
			c.a = 0.9 if not brille else 0.3 + 0.6 * float(sin(t * 2.3 + g.f * 3.0) > -0.2)
			draw_texture_rect_region(image, Rect2(p, s), Rect2(Vector2(s.x * (int(t * 5.0 + g.f * 4.0) % 4), 0), s), c)


func _init(battle: Battle) -> void:
	b = battle
	sol_mat.shader = load("res://shaders/sol.gdshader")
	for i in 5:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/vent.gdshader")
		m.set_shader_parameter("phase", i * 1.7)
		if i == 4:
			m.set_shader_parameter("force", 0.0)
		vents.append(m)


## Change de paysage ou de monde : on efface tout, la météo et les couleurs suivent.
func change(g: String, w := 0) -> void:
	var m: Dictionary = Data.MONDES[w % Data.MONDES.size()]
	var c: Dictionary = m.get("teinte", {})
	if not c.is_empty():
		b.land = b.land.merged({"herbe": Mondes.teinte(b.land.herbe, c)}, true)
	if g == ici and m.id == monde.get("id", ""):
		return
	ici = g
	monde = m
	b.under.material = null if c.is_empty() else sol_mat
	for s: ShaderMaterial in vents + [sol_mat] as Array[ShaderMaterial]:
		for k: String in COULEURS:
			s.set_shader_parameter(k, c.get(k, COULEURS[k]))
	sol = (b.tex.ground as Texture2D).get_image()
	for k: Vector2i in poses:
		if poses[k]:
			poses[k].queue_free()
	poses.clear()
	derniere = Rect2i()
	if pluie.get_parent() == null:          # devant les combattants, derrière les effets
		b.world.add_child(pluie)
		b.world.move_child(pluie, b.over.get_index())
		b.world.add_child(lampions)
		b.world.move_child(lampions, pluie.get_index())
		lampions.regle([14, ["ffffff", "ffe8d0"], "lampion", -13.0, 5.0, false])
	pluie.regle(temps().grains)


func temps() -> Dictionary: return monde if monde.has("grains") else TEMPS[ici]


func suit() -> void:
	var a := Rect2(-b.world.position, b.full)
	pluie.zone = a.grow(12.0)
	pluie.t = b.clock
	pluie.queue_redraw()
	lampions.visible = Game.fete_on() and Game.trial == ""
	if lampions.visible:
		lampions.zone = pluie.zone
		lampions.t = b.clock
		lampions.queue_redraw()
	var c0 := Vector2i((a.position / CASE).floor()) - Vector2i(1, 0)
	var c1 := Vector2i((a.end / CASE).floor()) + Vector2i(1, 1)
	var r := Rect2i(c0, c1 - c0 + Vector2i.ONE)
	if r != derniere:
		derniere = r
		for k: Vector2i in poses.keys():
			if not r.grow(1).has_point(k):
				if poses[k]:
					poses[k].queue_free()
				poses.erase(k)
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var k := Vector2i(x, y)
				if not poses.has(k):
					poses[k] = _pose(k)
	for e: Element in poses.values():
		if e == null or e.loin:
			continue
		var cache := _derriere(e, b.hero.position) or (b.boss != null and _derriere(e, b.boss.position))
		for o in b.enemies:
			cache = cache or _derriere(e, o.position)
		e.image.modulate.a = move_toward(e.image.modulate.a, 0.45 if cache else 1.0, 0.08)
		if e.lueur:
			e.lueur.modulate.a = (0.34 + 0.05 * sin(b.clock * 7.0 + e.position.x)) * (1.0 if b.land.nuit > 0.0 else 0.45)


func _derriere(e: Element, p: Vector2) -> bool: return p.y < e.position.y and e.boite.has_point(p - e.position + Vector2(0, -20))


## Ce qui pousse dans la case k, ou rien. La rangée -1 est le pied de l'horizon.
func _pose(k: Vector2i) -> Element:
	var z := RandomNumberGenerator.new()
	z.seed = hash([k.x, k.y, ici])
	var bord := k.y == -1
	if k.y < -1 or z.randf() > (0.6 if bord else PLEIN):
		return null
	var l: Dictionary = ELEMENTS[ici]
	var noms := []
	for n: String in l:
		if not bord or l[n].has("bord"):
			for i in int(l[n].n):
				noms.append(n)
	var nom: String = noms[z.randi() % noms.size()]
	var p := (Vector2(k) * CASE + Vector2(z.randf_range(40, CASE.x - 40), z.randf_range(30, CASE.y - 20))).round()
	if bord:
		p.y = Battle.NORTH - 6.0 - z.randi() % 10
	elif p.y < Battle.NORTH + 50.0 or p.y > Battle.SOUTH + 60.0 or _chaud(p):
		return null
	var d: Dictionary = l[nom]
	var t: Texture2D = load("res://assets/decor/p_%s.png" % nom)
	var e := Element.new()
	e.loin = bord
	e.position = p
	e.image.texture = t
	e.image.centered = false
	e.image.flip_h = z.randf() < 0.5
	e.image.offset = Vector2(-t.get_width() / 2, 3 - t.get_height())
	if d.has("vent"):
		e.image.material = vents[z.randi() % 4]
	elif monde.has("teinte"):
		e.image.material = vents[4]
	if bord:                               # plus loin : un peu fondu dans la teinte du paysage
		e.image.modulate = Color.WHITE.lerp(b.land.herbe, 0.25).darkened(0.18)
	e.large = t.get_width() * 0.34
	e.boite = Rect2(-t.get_width() * 0.42, -t.get_height(), t.get_width() * 0.84, t.get_height())
	e.add_child(e.image)
	if d.has("feu") and not bord:
		e.lueur = Sprite2D.new()
		e.lueur.texture = b.tex.glow
		e.lueur.material = b.glow_mat
		e.lueur.scale = Vector2.ONE * 2.0
		e.lueur.position = Vector2(0, -t.get_height() * d.feu[0]).round()
		e.lueur.modulate = Color(d.feu[1], 0.3)
		e.add_child(e.lueur)
	b.actors.add_child(e)
	return e


## Rien ne pousse dans la lave.
func _chaud(p: Vector2) -> bool:
	if ici != "braises":
		return false
	for o: Vector2 in [Vector2.ZERO, Vector2(-24, 0), Vector2(24, 0), Vector2(0, -12), Vector2(0, 8)]:
		var q := Vector2i((p + o).posmod(640.0))
		if sol.get_pixelv(q).r > 0.6:
			return true
	return false


## Ombres de nuages, brume ou lueurs, posées sur le sol.
func dessine(r: Rect2) -> void:
	var t := temps()
	var bas := r
	bas.position.y = maxf(r.position.y, Battle.NORTH - 30.0)
	bas.size.y = r.end.y - bas.position.y
	if bas.size.y > 0.0:
		b.under.draw_texture_rect_region(nuages, bas, Rect2((bas.position - t.va * b.clock).round() / 2.0, bas.size / 2.0), t.nuages)
