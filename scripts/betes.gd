class_name Betes
extends RefCounted
## Gestes propres des monstres (« acte » dans Data.ENEMIES) et attaque de chaque gardien (Data.ATTAQUES).
## Un gardien annonce toujours son coup : un cercle rouge au sol, son nom au-dessus de lui, puis le choc.

const PAS := 6.5                     ## secondes entre deux attaques d'un gardien

var b: Battle
var tirs: Array[Dictionary] = []     ## projectiles en vol vers le héros
var venin := 0                       ## piqûres qu'il reste à sentir
var venin_t := 0.0
var cri := {"s": "", "c": Color.WHITE, "t": 0.0}     ## attaque annoncée dans le bandeau du gardien


func _init(battle: Battle) -> void:
	b = battle


func debout() -> bool: return b.respawn <= 0.0 and not b.hero.dead


## Vrai si le monstre fait son geste : il ne marche ni ne frappe pendant ce temps.
func agit(e: Actor, dt: float, v: Vector2) -> bool:
	e.acte_t -= dt
	e.pierre = maxf(0.0, e.pierre - dt)
	if e.pret > 0.0:                         # il prend son élan
		e.pret -= dt
		e.play("walk", 22.0)
		return true
	if e.elan_t > 0.0:
		e.elan_t -= dt
		e.position += e.elan * dt
		e.position.y = clampf(e.position.y, Battle.NORTH, Battle.SOUTH)
		if int(b.clock * 20.0) != int((b.clock - dt) * 20.0):
			b._tuft(e.position, 1)
		if not e.elan_fait and v.length() < e.reach + 8.0 and debout():
			e.elan_fait = true
			b.blesse(e, e.elan_force)
			b.shake = maxf(b.shake, 5.0 if e.boss else 2.5)
		return true
	if e.pierre > 0.0:
		return true
	if e.geste > 0.0:                        # un gardien frappe ou récupère
		e.geste -= dt
		if e.anim == "attack" and e.finished():
			e.play("walk", 6.0)
		return true
	if not debout() or e.acte_t > 0.0 or (e.anim == "attack" and not e.finished()):
		return false
	var far := v.length()
	if e.boss:
		if far < 300.0 and Data.ATTAQUES.has(e.kind):
			e.acte_t = PAS * randf_range(0.9, 1.15)
			_attaque(e, v)
			return true
		return false
	match Data.ENEMIES[e.kind].get("acte", ""):
		"charge":
			if far > 70.0 and far < 220.0:
				e.acte_t = randf_range(4.0, 6.0)
				e.face(v.x)
				_elan(e, v.normalized(), 430.0, 0.5, 0.45, 1.3)
				return true
		"plonge":                                # l'oiseau pique, traverse et reprend de la hauteur
			if far > 60.0 and far < 240.0:
				e.acte_t = randf_range(3.0, 4.5)
				e.face(v.x)
				_elan(e, v.normalized(), 520.0, 0.55, 0.2, 1.0)
				return true
		"plume", "toile", "braise":
			if far > e.reach + 30.0 and far < 230.0:
				e.acte_t = randf_range(3.2, 5.0)
				e.face(v.x)
				e.play("attack", 8.0, false, true)
				e.hit_done = true                    # ce coup-là part de loin
				e.geste = 0.6
				b.after(0.28, _tire.bind(e.get_instance_id(), Data.ENEMIES[e.kind].acte))
				return true
		"pierre":                                # il se fige : presque rien ne le blesse
			if far < 200.0:
				e.acte_t = randf_range(5.0, 7.0)
				e.pierre = 1.6
				b._pop("circle_p", e.position + Vector2(0, -14), Color("7af0f0"), 0.3, 1.0, 0.4, 2.0)
				return true
		"seisme":
			if far < 105.0:
				e.acte_t = randf_range(5.0, 7.0)
				e.geste = 1.1
				e.play("attack", 5.0, false, true)
				e.hit_done = true
				var p := e.position
				var id := e.get_instance_id()
				_annonce(p, 92.0, 0.45)
				b.after(0.45, func() -> void:
					if _qui(id):
						Son.joue("seisme")
						b.shake = maxf(b.shake, 3.0)
						b._sheet("seisme", p, 26.0, 0.5)
						_choc(id, p, 92.0, 1.2))
				return true
	return false


## Une touche de ce monstre vient de porter.
func touche(e: Actor) -> void:
	if Data.ENEMIES[e.kind].get("acte", "") == "venin":
		venin = 4
		venin_t = 0.5


## La poupée se déchire en deux ; ses moitiés ne comptent pas comme des victoires.
func tombe(e: Actor) -> void:
	if Data.ENEMIES[e.kind].get("acte", "") != "double" or e.boss or e.copie or Game.trial != "" or b.boss:
		return
	for cote: float in [-1.0, 1.0]:
		var m := b._place(e.kind, e.position + Vector2(20.0 * cote, 4.0), 1.0, 0.3)
		m.copie = true
		m.knock = Vector2(110.0 * cote, 0)
		m.modulate = Color(1.0, 0.82, 0.82, 0.0)


func suit(dt: float) -> void:
	cri.t -= dt
	if venin > 0 and debout():
		venin_t -= dt
		if venin_t <= 0.0:
			venin_t += 0.6
			venin -= 1
			b.hero.hp = maxf(0.05 * b.hero.hp_max, b.hero.hp - 0.02 * b.hero.hp_max)
			b._spark(b.hero.position + Vector2(randf_range(-10, 10), -40), Color("84f06a"))
	elif not debout():
		venin = 0
	for t in tirs:
		t.t -= dt
		if not is_instance_valid(t.n):
			t.t = 0.0
			continue
		t.p += t.v * dt
		t.n.position = t.p + Vector2(0, -26)
		if t.p.distance_to(b.hero.position) < 20.0 and debout():
			t.t = 0.0
			b._spark(b.hero.position + Vector2(0, -28), t.c)
			if is_instance_valid(t.e):
				b.blesse(t.e, 0.8)
			if t.genre == "toile":               # englué : le prochain coup tarde
				b.hero.cool = maxf(b.hero.cool, 0.7)
				b._pop("circle_p", b.hero.position + Vector2(0, -6), Color(0.95, 0.95, 1.0), 1.0, 0.7, 0.8, 0.0, false)
		if t.t <= 0.0:
			t.n.queue_free()
	tirs = tirs.filter(func(t: Dictionary) -> bool: return t.t > 0.0)


func _tire(id: int, genre: String) -> void:
	var e := _qui(id)
	if not e or not debout():
		return
	var d := (b.hero.position - e.position).normalized()
	var c: Color = {"plume": Color("9a7aff"), "toile": Color("f0f0ff"), "braise": Color("ff8a2a")}[genre]
	var n: Node2D
	if genre == "braise":
		n = b._sheet("follet", e.position, 22.0, 0.5)
		n.modulate = Color(1.0, 0.75, 0.55)
	elif genre == "plume":
		n = b._sheet("fleche", e.position, 24.0)
		n.modulate = Color(0.55, 0.4, 0.95)
		n.rotation = d.angle()
	else:
		n = Sprite2D.new()
		n.texture = b.tex.circle_p
		n.scale = Vector2.ONE * 0.5
		b.over.add_child(n)
	if n is Fx.Sheet:
		n.loop = true
		n.life = 9.0
	tirs.append({"n": n, "p": e.position, "v": d * 260.0, "t": 1.3, "e": e, "c": c, "genre": genre})
	Son.joue("coup_lance")


func _elan(e: Actor, d: Vector2, vitesse: float, duree: float, pret: float, force: float) -> void:
	e.pret = pret
	e.elan = d * vitesse
	e.elan_t = duree
	e.elan_force = force
	e.elan_fait = false


## Le monstre de ce numéro, s'il vit encore quand son coup doit tomber.
func _qui(id: int) -> Actor:
	var e := instance_from_id(id) as Actor if is_instance_id_valid(id) else null
	return e if e and not e.dead else null


## Le héros est blessé s'il est encore dans le cercle.
## deja : partagé par les coups d'une même attaque, qui ne portent alors qu'une fois.
func _choc(id: int, p: Vector2, r: float, force: float, deja := [0]) -> void:
	var e := _qui(id)
	if e and debout() and dedans(p, r) and deja.size() < 2:
		deja.append(1)
		b.blesse(e, force)


func dedans(p: Vector2, r: float) -> bool: return ((b.hero.position - p) * Vector2(1.0, 1.0 / Fx.Zone.PLAT)).length() < r


## Cercle rouge au sol : le coup va tomber là.
func _annonce(p: Vector2, r: float, t: float) -> void:
	var z := Fx.Zone.new()
	z.position = p
	z.r = r
	z.life = t
	b.under.add_child(z)


# ---------------------------------------------------------------- gardiens
func _attaque(e: Actor, v: Vector2) -> void:
	var a: Dictionary = Data.ATTAQUES[e.kind]
	var c: Color = a.color
	var h := b.hero.position
	var d := v.normalized()
	var id := e.get_instance_id()
	e.face(v.x)
	e.geste = a.t
	e.cool = a.t + 0.6
	cri = {"s": a.name, "c": c, "t": 1.6}
	Son.joue("incantation")
	match e.kind:
		"taureau":                               # charge : il traverse l'arène
			e.geste = 0.0
			for i in 5:
				_annonce(e.position + d * (50.0 + 55.0 * i), 34.0, 0.7)
			_elan(e, d, 470.0, 0.62, 0.7, 1.5)
			b.after(0.7, Son.joue.bind("seisme"))
		"taureau_os":                            # des pointes d'os courent vers le héros
			e.play("attack", 6.0, false, true)
			e.hit_done = true
			var deja := [0]
			for i in 6:
				var p := e.position + d * (46.0 + 44.0 * i)
				_annonce(p, 34.0, 0.6 + 0.08 * i)
				b.after(0.6 + 0.08 * i, func() -> void:
					Son.joue("seisme")
					b._sheet("pointe", p, 24.0, 0.5).modulate = Color(1.0, 0.96, 0.84)
					_choc(id, p, 38.0, 1.5, deja))
		"dragon":                                # torrent de feu
			_annonce(e.position + d * 90.0, 74.0, 0.6)
			b.after(0.6, func() -> void:
				var m := _qui(id)
				if not m:
					return
				Son.joue("feu")
				m.play("attack", 5.0, false, true)
				m.hit_done = true
				var s := b._sheet("souffle", m.position + Vector2(0, -60) + d * 30.0, 26.0)
				s.loop = true
				s.life = 1.0
				s.rotation = d.angle())
			for i in 3:
				b.after(0.75 + 0.28 * i, func() -> void:
					var m := _qui(id)
					if m and absf(wrapf((b.hero.position - m.position).angle() - d.angle(), -PI, PI)) < 0.6:
						_choc(id, m.position, 260.0, 0.65))
		"dragon_jade":                           # la vague balaie tout et le soigne un peu
			_annonce(h, 80.0, 0.7)
			b.after(0.7, func() -> void:
				var m := _qui(id)
				if not m:
					return
				Son.joue("vague")
				var s := b._sheet("vague", h, 24.0)
				s.flip_h = d.x < 0.0
				s.modulate = Color(0.7, 1.0, 0.85)
				m.hp = minf(m.hp_max, m.hp + 0.02 * m.hp_max)
				b._pop("glow", m.position + Vector2(0, -m.h * 0.5), c, 0.5, 2.0, 0.5)
				_choc(id, h, 90.0, 1.5))
		"ours":                                  # il retombe de tout son poids : le héros est sonné
			_annonce(h, 96.0, 0.9)
			e.play("attack", 3.4, false, true)
			e.hit_done = true
			e.create_tween().tween_property(e, "position", e.position.lerp(h - d * 46.0, 0.8), 0.45).set_delay(0.45)
			b.after(0.9, func() -> void:
				var m := _qui(id)
				if not m:
					return
				Son.joue("seisme")
				b.shake = maxf(b.shake, 9.0)
				b._sheet("seisme", h, 24.0)
				if debout() and dedans(h, 100.0) and b.buff.bouclier <= 0.0:
					b.busy = maxf(b.busy, 0.6)
				_choc(id, h, 100.0, 1.5))
		"mante":                                 # trois passages, faux en avant
			for i in 3:
				b.after(0.35 + 0.42 * i, func() -> void:
					var m := _qui(id)
					if not m or not debout():
						return
					var q := (b.hero.position - m.position).normalized()
					m.face(q.x)
					m.play("attack", 16.0, false, true)
					m.hit_done = true
					_elan(m, q, 620.0, 0.26, 0.0, 0.7)
					var s := b._sheet("faux", b.hero.position + Vector2(0, -10), 30.0)
					s.flip_h = q.x < 0.0
					s.modulate = Color(0.6, 1.3, 0.6)
					Son.joue("coup_croissant"))
		"juge":                                  # le sceau tombe et retarde les pouvoirs
			_annonce(h, 60.0, 1.0)
			var s := b._sheet("sceau", h, 24.0)
			s.loop = true
			s.life = 1.0
			s.modulate = c
			b.after(1.0, func() -> void:
				var m := _qui(id)
				if not m:
					return
				Son.joue("ombre")
				b._sheet("jugement", h, 26.0).modulate = Color(1.0, 0.55, 0.7)
				if debout() and dedans(h, 64.0):
					for pv: String in b.cooldowns:
						b.cooldowns[pv] += 1.0
				_choc(id, h, 64.0, 1.4))
		"empereur":                              # il relève ses soldats
			e.play("attack", 4.0, false, true)
			e.hit_done = true
			if b.alive().size() > 5:
				return
			for i in 3:
				var p := h + Vector2.from_angle(TAU * i / 3.0 + 0.5) * Vector2(110, 70)
				_annonce(p, 30.0, 0.7)
				b.after(0.7, func() -> void:
					if _qui(id) and debout():
						b._sheet("seisme", p, 26.0, 0.5)
						Son.joue("seisme")
						b._place("terracotta", p, 1.0, 1.2).copie = true)
		"cendres":                               # une pluie de braises, une zone après l'autre
			for i in 6:
				b.after(0.16 * i, func() -> void:
					var p := b.hero.position + (Vector2.ZERO if i % 3 == 0 else Vector2(randf_range(-80, 80), randf_range(-50, 50)))
					_annonce(p, 42.0, 0.7)
					b.after(0.42, func() -> void: b._sheet("meteore", p, 22.0))
					b.after(0.7, func() -> void:
						Son.joue("feu")
						b.shake = maxf(b.shake, 3.0)
						_choc(id, p, 44.0, 0.5)))
