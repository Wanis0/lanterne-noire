class_name Pouvoirs
extends RefCounted
## Pouvoirs ajoutés aux six premiers, et pouvoir propre à chaque personnage.
## Tout est bâti sur cinq gestes : frapper un point, errer d'ennemi en ennemi, balayer, danser, souffler.

var b: Battle
var errants: Array[Dictionary] = []      ## tornades, orbes, feux follets : {n, t, d...}


func _init(battle: Battle) -> void:
	b = battle


# ---------------------------------------------------------------- gestes
## Une planche posée en p ; les dégâts tombent après « hit » secondes.
func frappe(p: Vector2, fx: String, fps: float, hit: float, r: float, power: float, c: Color, o := {}) -> Fx.Sheet:
	var s := b._sheet(fx, p + Vector2(0, o.get("y", 0.0)), fps, o.get("s", 1.0))
	s.flip_h = o.get("flip", randf() < 0.5)
	s.modulate = o.get("teinte", Color.WHITE)
	b.after(hit, func() -> void:
		if o.has("son"):
			Son.joue(o.son)
		b.shake = maxf(b.shake, o.get("choc", 2.0))
		b._area(p, r, power, c, o.get("push", 0.0), o.get("gel", 0.0), o.get("tient", 0.0)))
	return s


## Un effet en boucle qui poursuit les ennemis et frappe à chaque « pas ».
func errant(p: Vector2, fx: String, fps: float, vie: float, pas: float, r: float, power: float, c: Color, v: float, o := {}) -> void:
	var s := b._sheet(fx, p, fps, o.get("s", 1.0))
	s.loop = true
	s.life = vie
	s.t = randf()
	s.life += s.t
	s.modulate = o.get("teinte", Color.WHITE)
	s.create_tween().tween_property(s, "modulate:a", 0.0, 0.3).set_delay(vie - 0.3)
	errants.append({"n": s, "t": vie, "pas": pas, "next": 0.1, "r": r, "power": power, "c": c, "v": v, "o": o, "cible": null, "p": p})


func suit(dt: float) -> void:
	for m in errants:
		m.t -= dt
		if m.t <= 0.0 or not is_instance_valid(m.n):
			continue
		if m.o.has("orbite"):                    # tourne autour du héros
			m.o.angle += dt * m.v
			m.o.orbite += dt * m.o.get("grandit", 0.0)
			m.p = b.hero.position + Vector2(cos(m.o.angle), 0.6 * sin(m.o.angle)) * m.o.orbite
		else:
			if m.cible == null or not is_instance_valid(m.cible) or m.cible.dead or m.p.distance_to(m.cible.position) < 14.0:
				var l := b.alive().filter(func(e: Actor) -> bool: return e != m.cible and e.position.distance_to(b.hero.position) < 300.0)
				m.cible = l.pick_random() if not l.is_empty() else b._nearest()
			if m.cible:
				m.p = m.p.move_toward(m.cible.position, m.v * dt)
		m.n.position = (m.p + Vector2(0, m.o.get("y", 0.0))).round()
		m.next -= dt
		if m.next <= 0.0:
			m.next += m.pas
			b._area(m.p, m.r, m.power, m.c, m.o.get("push", 0.0), m.o.get("gel", 0.0))
			if m.o.has("eclair"):
				_foudroie(m.p, m.o.eclair)
	errants = errants.filter(func(m: Dictionary) -> bool: return m.t > 0.0)


## Un éclair sur un ennemi à portée de p.
func _foudroie(p: Vector2, power: float) -> void:
	var l := b.alive().filter(func(e: Actor) -> bool: return e.position.distance_to(p) < 120.0)
	if l.is_empty():
		return
	var q: Vector2 = l.pick_random().position
	b._sheet("eclair", q, 28.0, 0.5).flip_h = randf() < 0.5
	b._pop("glow", q, Color(0.6, 0.7, 1.0), 0.4, 1.3, 0.25)
	Son.joue("foudre")
	b._area(q, 36.0, power, Color("ffe14a"), 40.0)


## Tout ce qui se trouve d'un côté du héros, touché de proche en proche.
func bande(side: float, longueur: float, haut: float, duree: float, power: float, c: Color, push: float, tient := 0.0) -> void:
	var o := b.hero.position
	for e in b.alive():
		var v := e.position - o
		var x := v.x * side
		if x > -30.0 and x < longueur + (40.0 if e.boss else 0.0) and absf(v.y) < haut + (40.0 if e.boss else 0.0):
			b.after(maxf(0.05, x / longueur * duree), func() -> void:
				if is_instance_valid(e):
					if tient > 0.0 and not e.boss:
						e.tenu = tient
					b.hurt(e, power, c, Vector2(side * push, 0), true))


## Le héros bondit d'ennemi en ennemi ; f(p) dessine le coup.
func danse(n: int, pas: float, power: float, c: Color, f: Callable) -> void:
	b.busy = n * pas + 0.1
	b.casting = ""
	for i in n:
		b.after(i * pas, func() -> void:
			var l := b.alive()
			if b.respawn > 0.0 or l.is_empty():
				return
			var e: Actor = b.boss if b.boss and i % 2 == 0 else l.pick_random()
			if e.position.distance_to(b.hero.position) > 340.0:
				e = b._nearest()
			b._ghost()
			var cote := -1.0 if i % 2 else 1.0
			b.hero.position = e.position + Vector2(cote * (22.0 + e.shadow * e.size * 0.5), 2.0)
			b.hero.position.y = clampf(b.hero.position.y, Battle.NORTH, Battle.SOUTH)
			b.hero.facing = -cote
			b.hero.play("attack", 34.0, false, true)
			b._ghost()
			f.call(e.position)
			Son.joue("coup_jian")
			b._area(e.position, 46.0, power, c, 30.0))


## Croissants lancés en éventail complet.
func salve(n: int, power: float, k: float, c: Color, tour := 0.0) -> void:
	for i in n:
		b._moon(Vector2.from_angle(tour + TAU * i / n), power, k, "arc_b", c)


## Jet de feu fixé au héros, qui pivote de « tour » radians pendant sa vie.
func souffle(angle: float, tour: float, vie: float, s := 1.0) -> void:
	var f := b._sheet("souffle", b.hero.position + Vector2(0, -30), 26.0, s)
	f.loop = true
	f.life = vie
	f.rotation = angle
	f.create_tween().tween_property(f, "rotation", angle + tour, vie)
	f.create_tween().tween_property(f, "modulate:a", 0.0, 0.2).set_delay(vie - 0.2)


## Ondes successives autour du héros.
func ondes(l: Array, pas: float, power: float, c: Color, push := 60.0) -> void:
	for i in l.size():
		b.after(0.25 + i * pas, func() -> void:
			b.shake = maxf(b.shake, 4.0)
			b._pop("circle", b.hero.position, c, 0.3, l[i] / 74.0, 0.5, 2.0)
			b._pop("glow", b.hero.position + Vector2(0, -20), Color(c, 0.8), 0.5, l[i] / 42.0, 0.45)
			b._area(b.hero.position, l[i], power, c, push))


func soigne(part: float) -> void:
	b.hero.hp = minf(b.hero.hp_max, b.hero.hp + part * b.hero.hp_max)
	Son.joue("soin")
	b._pop("glow", b.hero.position + Vector2(0, -40), Color(0.4, 1.0, 0.6), 0.6, 2.2, 0.7)
	b.numbers.add(b.hero.position + Vector2(0, -96), "+%s" % Big.text(Game.hp_l() + Big.of(part)), Color("8af0a4"), false)


func bouclier(duree: float, c := Color.WHITE) -> void:
	b.buff.bouclier = duree
	var s := b._sheet("bouclier", b.hero.position + Vector2(0, -6), 18.0)
	s.reparent(b.hero)
	s.loop = true
	s.life = duree
	s.modulate = Color(c, 0.7)


# ---------------------------------------------------------------- pouvoirs équipés
func lance(id: String, w: float) -> void:
	var c := Data.tint(id)
	var o := b.hero.position
	b._wash(c.darkened(0.2), 0.45)
	match id:
		"tornade":
			Son.joue("feu")
			Son.joue("vent")
			errant(o + Vector2(30.0 * b.hero.facing, 0), "tornade", 24.0, 4.6, 0.3, 58.0, w, Color("ffb030"), 135.0, {"push": 14.0})
		"pilier":
			var l := b._targets(5)
			for i in 5:
				b.after(i * 0.16, func() -> void: frappe(l[i], "pilier", 24.0, 0.1, 50.0, w, Color("ffb030"), {"son": "feu", "choc": 3.0, "push": 60.0}))
		"vague":
			Son.joue("vague")
			for side: float in [-1.0, 1.0]:
				for i in 2:
					b.after(i * 0.22, func() -> void: b._sheet("vague", o + Vector2(side * 170.0, 18.0 - 62.0 * i), 20.0).flip_h = side < 0.0)
				b.after(0.12, bande.bind(side, 230.0, 105.0, 0.5, w, Color("a6ecff"), 170.0))
		"blizzard":
			Son.joue("vent")
			Son.joue("glace")
			b._sheet("nova", o, 24.0)
			for i in 2:
				errant(o, "blizzard", 22.0, 4.4, 0.36, 78.0, w, Color("a6ecff"), 2.6, {"orbite": 74.0, "angle": PI * i, "gel": 0.7})
		"boule":
			Son.joue("foudre")
			for i in 3:
				errant(o + Vector2.from_angle(TAU * i / 3.0) * 30.0, "boule", 26.0, 3.3, 0.24, 36.0, w, Color("8ad4ff"), 300.0, {"push": 16.0, "s": 0.5 if i else 1.0})
		"orage":
			var t := b._targets(1)[0]
			errant(t, "nuage", 14.0, 4.4, 0.34, 0.0, 0.0, c, 60.0, {"s": 0.5, "y": -64.0, "teinte": Color(1.7, 1.7, 1.9), "eclair": w})
		"etoiles":
			Son.joue("lune")
			for i in 4:
				b.after(i * 0.2, func() -> void:
					b._sheet("etoiles", b._targets(1)[0] + Vector2(randf_range(-20, 20), 0), 20.0).flip_h = randf() < 0.5
					for k in 4:
						b.after(0.18 + k * 0.13, func() -> void:
							var p := b._targets(1)[0]
							Son.joue("lame")
							b._spark(p + Vector2(0, -12), Color("fff0a0"))
							b._area(p, 40.0, w, Color("ffe88a"), 24.0)))
		"soleil":
			Son.joue("lune")
			var s := b._sheet("soleil", o + Vector2(0, -150), 16.0)
			s.loop = true
			s.life = 1.8
			s.scale = Vector2.ONE * 0.4
			s.create_tween().tween_property(s, "scale", Vector2.ONE * Battle.PX, 0.3)
			s.create_tween().tween_property(s, "modulate:a", 0.0, 0.3).set_delay(1.4)
			ondes([100.0, 160.0, 220.0], 0.42, w, Color("ffd76a"))
		"dagues":
			danse(9, 0.12, w, Color("c7dcff"), func(p: Vector2) -> void: b._sheet("dague", p + Vector2(-40.0 * b.hero.facing, 6), 30.0).flip_h = b.hero.facing < 0.0)
		"faux":
			for i in 2:
				b.after(i * 0.34, func() -> void:
					Son.joue("coup_guandao")
					b.shake = maxf(b.shake, 4.0)
					for a: float in [0.0, PI]:
						var s := b._sheet("faux", b.hero.position + Vector2(0, -14), 26.0)
						s.rotation = a
						s.flip_h = i == 1
					b._area(b.hero.position, 145.0, w, Color("c7dcff"), 50.0))
		"feuilles":
			Son.joue("vent")
			for i in 3:
				errant(o + Vector2.from_angle(TAU * i / 3.0) * 40.0, "feuilles", 20.0, 3.6, 0.26, 46.0, w, Color("c0ec84"), 130.0, {"s": 0.5 if i else 1.0, "push": 8.0})
		"ronces":
			Son.joue("seisme")
			for side: float in [-1.0, 1.0]:
				for i in 2:
					b.after(i * 0.12, func() -> void: b._sheet("ronces", o + Vector2(side * 26.0, 22.0 - 60.0 * i), 22.0).flip_h = side < 0.0)
				bande(side, 260.0, 90.0, 0.35, w, Color("c0ec84"), 10.0, 1.6)
			b.shake = maxf(b.shake, 4.0)
		"lotus":
			b._sheet("lotus", o + Vector2(0, 14), 16.0).reparent(b.hero)
			b.after(0.45, func() -> void:
				soigne(0.3)
				ondes([150.0], 0.0, w, Color("ff9ac4"), 150.0))
		"mains":
			Son.joue("ombre")
			var l := b._targets(4)
			for i in 4:
				b.after(i * 0.12, func() -> void:
					b._sheet("mains", l[i] + Vector2(0, 12), 15.0).flip_h = randf() < 0.5
					for k in 4:
						b.after(0.2 + k * 0.28, func() -> void: b._area(l[i], 64.0, w, Color("e08aff"), 0.0, 0.0, 0.5)))
		"cranes":
			Son.joue("ombre")
			for i in 2:
				errant(o + Vector2(50.0 * (i * 2 - 1), 0), "cranes", 20.0, 4.8, 0.36, 72.0, w, Color("9af0c8"), 85.0, {})


# ---------------------------------------------------------------- pouvoirs propres
func signature(id: String, m: float) -> void:
	var c: Color = Data.SIGNATURES[id].color
	m *= Data.SIGNATURES[id].force
	var o := b.hero.position
	b._wash(c.darkened(0.15), 0.8)
	b.shake = maxf(b.shake, 6.0)
	match id:
		"voyage":
			lance("soleil", 2.6 * m)
			var l := b._targets(6)
			for i in 6:
				b.after(0.4 + i * 0.14, func() -> void: frappe(l[i], "jugement", 26.0, 0.12, 44.0, 2.2 * m, c, {"son": "lame", "s": 0.5}))
		"bambou":
			Son.joue("seisme")
			for i in 18:
				var k := i / 7 if i < 7 else 1
				var r := 70.0 if k == 0 else 135.0
				var a := TAU * (i / 7.0 if k == 0 else (i - 7) / 11.0)
				b.after(0.02 * i + 0.1 * k, func() -> void: frappe(o + Vector2(cos(a), 0.75 * sin(a)) * r, "pointe", 24.0, 0.12, 52.0, 1.9 * m, c, {"s": 0.5, "teinte": Color(0.62, 1.0, 0.45), "push": 60.0, "tient": 0.6}))
		"boxeur":
			for i in 20:
				b.after(i * 0.07, func() -> void: frappe(b._targets(1)[0], "critique", 34.0, 0.04, 38.0, 1.5 * m, c, {"y": 44.0, "son": "critique", "choc": 3.0, "push": 26.0}))
		"jade":
			soigne(0.5)
			bouclier(6.0, Color(0.5, 1.0, 0.75))
			ondes([120.0, 190.0], 0.3, 4.0 * m, c, 130.0)
		"solitaire":
			for i in 3:
				b.after(i * 0.3, func() -> void:
					Son.joue("griffe")
					b.shake = maxf(b.shake, 4.0)
					for e in b.alive().slice(0, 14):
						if e.position.distance_to(b.hero.position) < 280.0:
							var s := b._sheet("griffes", e.position + Vector2(-34.0 if i % 2 else 34.0, -4), 26.0)
							s.flip_h = i % 2 == 0
							s.modulate = c
							b.hurt(e, 3.4 * m, c, Vector2.ZERO, true))
		"renard":
			Son.joue("feu")
			for i in 7:
				errant(o + Vector2.from_angle(TAU * i / 7.0) * 46.0, "follet", 22.0, 4.2, 0.3, 34.0, 1.15 * m, c, 210.0, {"push": 10.0, "s": 1.0 if i % 2 else 0.5})
		"duelliste":
			salve(8, 3.0 * m, 0.6, c)
			b.after(0.4, func() -> void:
				salve(8, 3.0 * m, 0.6, c.lightened(0.3), PI / 8.0)
				b._sheet("fleurs", b.hero.position + Vector2(0, -20), 24.0).modulate = Color(1.0, 0.45, 0.5))
		"nuit":
			danse(8, 0.15, 4.4 * m, c, func(p: Vector2) -> void:
				b._sheet("burst_ombre", p + Vector2(0, 20), 26.0, 0.5)
				b._sheet("dague", p + Vector2(-40.0 * b.hero.facing, 6), 30.0).flip_h = b.hero.facing < 0.0)
		"pretresse":
			Son.joue("feu")
			b.busy = 1.0
			for i in 9:
				b.after(i * 0.03, souffle.bind(TAU * i / 9.0, 0.5, 1.1, 0.5 if i % 2 else 1.0))
			for k in 5:
				b.after(0.15 + k * 0.2, func() -> void: b._area(b.hero.position, 215.0, 2.1 * m, c, 20.0))
		"braise":
			for i in 14:
				var near := i < 6
				var a := TAU * (i / 6.0 if near else (i - 6) / 8.0 + 0.06)
				b.after(0.05 * i, func() -> void: frappe(o + Vector2(cos(a), 0.7 * sin(a)) * (75.0 if near else 155.0), "pilier", 26.0, 0.1, 58.0, 2.6 * m, c, {"s": 0.5, "son": "feu", "choc": 4.0, "push": 40.0}))
		"bretteuse":
			b.after(0.15, func() -> void:
				b.shake = 9.0
				Son.joue("coup_guandao")
				salve(2, 11.0 * m, 1.15, c)
				for a: float in [0.0, PI]:
					b._sheet("faux", b.hero.position + Vector2(0, -14), 20.0, 1.0).rotation = a)
		"kunoichi":
			for i in 30:
				b.after(i * 0.035, func() -> void: b._blade(b._targets(1)[0] + Vector2(randf_range(-26, 26), randf_range(-16, 16)), 1.35 * m, c))
		"lune":
			soigne(0.2)
			var l := b._targets(6)
			for i in 6:
				b.after(i * 0.16, func() -> void: frappe(l[i], "clair", 20.0, 0.3, 56.0, 3.6 * m, c, {"s": 0.5, "son": "lune"}))
		"garde":
			bouclier(6.0, c)
			b.buff.atk = 8.0
			b._pop("circle", o, c, 0.3, 2.4, 0.7, 2.0)
			b._pop("glow", o, c, 0.5, 4.0, 0.6)
			frappe(o, "seisme", 24.0, 0.1, 190.0, 6.5 * m, c, {"son": "seisme", "choc": 9.0, "push": 140.0})
		"espionne":
			Son.joue("tictac")
			b._sheet("temps", o + Vector2(0, 40), 26.0).modulate = Color.WHITE
			for e in b.alive():
				if not e.boss:
					e.frozen = 1.6
			b.after(1.1, func() -> void:
				b._wash(Color.WHITE, 0.5)
				b.shake = 9.0
				for e in b.alive():
					if e.position.distance_to(b.hero.position) < 330.0:
						b._sheet("critique", e.position + Vector2(0, 30), 30.0)
						b.hurt(e, 11.0 * m, c, Vector2.ZERO, true))
		"marchand":
			b.buff.or = 8.0
			for i in 26:
				b.after(i * 0.05, func() -> void: _lingot(b._targets(1)[0] + Vector2(randf_range(-20, 20), randf_range(-12, 12)), 1.5 * m, c))
		"dragon":
			for i in 12:
				b.after(i * 0.1, func() -> void: b._meteor(b._targets(1)[0] + Vector2(randf_range(-14, 14), randf_range(-8, 8)), {"power": 2.5 * m}))
			for i in 3:
				b.after(0.3 + i * 0.35, func() -> void: b._sheet("fleurs", o + Vector2(90.0 * (i - 1), -120.0 + 40.0 * (i % 2)), 24.0).modulate = c)
		"general":
			for i in 5:
				b.after(i * 0.11, func() -> void:
					Son.joue("seisme")
					for side: float in [-1.0, 1.0]:
						for y: float in [-46.0, 34.0]:
							frappe(o + Vector2(side * (46.0 + 46.0 * i), y), "pointe", 24.0, 0.1, 50.0, 2.6 * m, c, {"s": 0.5, "choc": 4.0, "push": 50.0}))
		"oni":
			b.buff.vitesse = 8.0
			for i in 3:
				b.after(i * 0.36, func() -> void:
					b._pop("circle", b.hero.position, c, 0.3, 1.5 + 0.6 * i, 0.5, 2.0)
					b._pop("glow", b.hero.position, c, 0.5, 2.6 + i, 0.4)
					frappe(b.hero.position, "seisme", 26.0, 0.08, 110.0 + 50.0 * i, 4.4 * m, c, {"son": "seisme", "choc": 8.0, "push": 90.0, "s": 0.5 if i == 0 else 1.0}))
		"selene":
			Son.joue("ombre")
			var s := b._sheet("eclipse", o + Vector2(0, -120), 16.0, 0.5)
			s.loop = true
			s.life = 2.1
			s.create_tween().tween_property(s, "scale", Vector2.ONE * Battle.PX, 0.0).set_delay(0.5)
			for k in 6:
				b.after(0.2 + k * 0.25, func() -> void:
					b._area(b.hero.position, 260.0, 0.8 * m, c)
					for e in b.alive():
						if not e.boss and e.position.distance_to(b.hero.position) < 300.0:
							e.knock += (b.hero.position - e.position).limit_length(60.0))
			b.after(1.85, func() -> void:
				b._wash(Color("fff0ff"), 0.7)
				b.shake = 9.0
				frappe(b.hero.position, "burst_ombre", 22.0, 0.05, 210.0, 8.5 * m, c, {"y": 20.0, "son": "feu", "push": 160.0}))
		"long":
			b.busy = 2.0
			Son.joue("seisme")
			var a := (b._targets(1)[0] - o).angle()
			for k in 2:
				souffle(a + PI * k, TAU * 0.75, 2.0)
			for k in 10:
				b.after(k * 0.19, func() -> void:
					Son.joue("feu")
					b.shake = maxf(b.shake, 3.0)
					var d := Vector2.from_angle(a + TAU * 0.75 * k / 10.0)
					for e in b.alive():
						var v := e.position - b.hero.position
						if v.length() < 270.0 and (v.length() < 50.0 or absf(v.normalized().dot(d)) > 0.72):
							b.hurt(e, 3.0 * m, Color("ffb030"), v.normalized() * 30.0, true))
		"moine":
			soigne(0.15)
			for i in 14:
				var pres := i < 6
				errant(o, "perle", 20.0, 4.6, 0.3, 36.0, 1.1 * m, c, 2.8 if pres else -1.9, {"orbite": 62.0 if pres else 128.0, "angle": TAU * (i / 6.0 if pres else (i - 6) / 8.0), "y": 34.0, "s": 0.5, "push": 12.0})
			b.after(4.3, ondes.bind([120.0, 200.0], 0.2, 2.6 * m, c, 90.0))
		"archere":
			b.busy = 1.2
			for i in 3:
				b.after(0.1 + i * 0.28, func() -> void:
					var a := (b._targets(1)[0] - b.hero.position).angle()
					b.hero.play("attack", 30.0, false, true)
					for j in 9:
						fleche(Vector2.from_angle(a + (j - 4) * 0.13), 1.5 * m, c))
			b.after(1.0, func() -> void:
				b._pop("circle_p", b.hero.position + Vector2(0, -20), c, 0.3, 1.6, 0.4, 3.0)
				for j in 24:
					fleche(Vector2.from_angle(TAU * j / 24.0), 1.7 * m, c))
		"flamme":
			Son.joue("vent")
			Son.joue("feu")
			for i in 4:
				errant(o, "tornade", 20.0, 3.6, 0.3, 46.0, 1.5 * m, c, 2.5, {"orbite": 50.0, "angle": TAU * i / 4.0, "grandit": 34.0, "s": 0.5 if i % 2 else 1.0, "push": 10.0})
			b.after(3.5, func() -> void:
				for i in 6:
					frappe(b.hero.position + Vector2(cos(TAU * i / 6.0), 0.7 * sin(TAU * i / 6.0)) * 120.0, "burst_feu", 24.0, 0.05, 62.0, 2.0 * m, c, {"s": 0.5, "son": "feu", "choc": 5.0, "push": 60.0}))
		"samourai":
			b.busy = 1.75
			for i in 5:
				b.after(0.15 + i * 0.28, traverse.bind(TAU * (0.06 + i * 0.4), 4.6 * m, c))
			b.after(1.65, func() -> void:
				b._pop("circle", b.hero.position, c, 0.3, 2.6, 0.5, 2.0)
				Son.joue("lune"))
		"opera":
			for i in 5:
				b.after(0.1 + i * 0.42, _visage.bind(i, m))
		"forgeron":
			b.buff.atk = 8.0
			var p := b._targets(1)[0].lerp(o, 0.25)
			var e := Sprite2D.new()
			e.texture = b.tex.enclume
			e.scale = Vector2.ONE * Battle.PX
			e.offset = Vector2(0, -e.texture.get_height() * 0.5 + 6.0)
			e.position = p + Vector2(0, -330)
			b.over.add_child(e)
			var t := e.create_tween()
			t.tween_property(e, "position", p, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_interval(1.5)
			t.tween_property(e, "modulate:a", 0.0, 0.3)
			t.tween_callback(e.queue_free)
			for i in 4:                       # la chute, puis trois coups qui sonnent de plus en plus loin
				b.after(0.3 + i * 0.42, func() -> void:
					Son.joue("coup_hache")
					if i > 0:
						Son.joue("critique")
						b._sheet("critique", p + Vector2(0, 6), 30.0)
					b._pop("glow", p, c, 0.5, 2.4 + i, 0.35)
					frappe(p, "marteau", 26.0, 0.03, 110.0 + 34.0 * i, 3.4 * m, c, {"son": "seisme", "choc": 8.0, "push": 60.0, "s": 0.5 if i == 1 else 1.0}))


## Masque d'opéra : feu, givre, foudre, ombre, puis le visage blanc.
func _visage(i: int, m: float) -> void:
	var t: Color = [Color("ff5a2a"), Color("7ad0ff"), Color("ffe14a"), Color("8a4aff"), Color("fff4e0")][i]
	var p := b.hero.position
	b._wash(t, 0.45)
	b._pop("circle_p", p + Vector2(0, -20), t, 0.4, 2.0, 0.4, 4.0)
	match i:
		0:
			for q in b._targets(6):
				frappe(q, "burst_feu", 24.0, 0.05, 50.0, 1.6 * m, t, {"s": 0.5, "son": "feu"})
		1:
			frappe(p, "nova", 26.0, 0.12, 170.0, 2.0 * m, t, {"son": "glace", "gel": 1.0})
		2:
			for k in 8:
				b.after(k * 0.04, func() -> void: _foudroie(b._targets(1)[0], 1.8 * m))
		3:
			for q in b._targets(6):
				frappe(q, "burst_ombre", 24.0, 0.1, 52.0, 1.8 * m, t, {"s": 0.5, "son": "ombre", "y": 16.0})
		4:
			soigne(0.25)
			b._sheet("soleil", p, 24.0)
			ondes([130.0, 200.0], 0.2, 2.2 * m, t, 110.0)


## Une flèche file droit et perce tout ce qu'elle croise.
func fleche(d: Vector2, power: float, c: Color) -> void:
	var o := b.hero.position
	var s := b._sheet("fleche", o + Vector2(0, -24), 24.0)
	s.loop = true
	s.life = 0.55
	s.rotation = d.angle()
	s.vel = d * 620.0
	s.create_tween().tween_property(s, "modulate:a", 0.0, 0.12).set_delay(0.42)
	Son.joue("coup_lance")
	var vus := {}
	for i in 9:
		b.after(i * 0.06, func() -> void:
			for e in b.alive():
				if not vus.has(e) and e.position.distance_to(o + d * (16.0 + 36.0 * i)) < 24.0 + e.shadow * e.size * 0.25:
					vus[e] = true
					b.hurt(e, power, c, d * 30.0, true))


## Charge éclair à travers la mêlée : le héros passe d'un bord à l'autre et tranche toute la ligne.
func traverse(angle: float, power: float, c: Color) -> void:
	if b.respawn > 0.0 or b.alive().is_empty():
		return
	var d := Vector2(cos(angle), 0.55 * sin(angle)).normalized()
	var m: Vector2 = b._targets(1)[0]
	if m.distance_to(b.hero.position) > 320.0:
		m = b._nearest().position
	var bout := func(p: Vector2) -> Vector2: return Vector2(p.x, clampf(p.y, Battle.NORTH, Battle.SOUTH))
	var p0: Vector2 = bout.call(m - d * 125.0)
	var p1: Vector2 = bout.call(m + d * 125.0)
	b.hero.facing = 1.0 if d.x >= 0.0 else -1.0
	b.hero.play("attack", 34.0, false, true)
	for i in 7:
		b.hero.position = p0.lerp(p1, i / 6.0)
		b._ghost()
	Son.joue("coup_sabre")
	b.shake = maxf(b.shake, 4.0)
	var n := 0
	for e in b.alive():
		if Geometry2D.get_closest_point_to_segment(e.position, p0, p1).distance_to(e.position) < 40.0 + e.shadow * e.size * 0.3:
			b.hurt(e, power, c, d * 20.0, true)
			if n < 6:
				var s := b._sheet("croix", e.position + Vector2(-96.0 * b.hero.facing, 30.0), 34.0)
				s.flip_h = b.hero.facing < 0.0
			n += 1


## Une pièce géante tombe, frappe, et laisse un peu d'or.
func _lingot(p: Vector2, power: float, c: Color) -> void:
	var s := Fx.Sheet.new()
	s.texture = b.tex.piece
	s.scale = Vector2.ONE * 2.0 * Battle.PX
	s.position = p + Vector2(0, -240)
	s.vel = Vector2(0, 240) / 0.24
	s.loop = true
	s.life = 0.23
	b.over.add_child(s)
	b.after(0.23, func() -> void:
		Son.joue("piece")
		b._spark(p, Color("fff0a0"))
		b.shake = maxf(b.shake, 2.0)
		b._area(p, 40.0, power, c, 24.0)
		if Game.trial == "":
			b.coins.append({"p": p, "from": p, "z": 8.0, "v": Vector2.from_angle(randf() * TAU) * 40.0, "vz": 90.0, "t": 0.0, "g": Game.foe_gold_l() - Big.of(3.0)}))
