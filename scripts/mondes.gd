class_name Mondes
extends RefCounted
## Règles des mondes en combat, et reliques qui les retournent (Data.MONDES).
## Aucune règle n'achève le héros : elle l'entame, les monstres font le reste.

var b: Battle
var foudre_t := 2.0                  ## avant le prochain éclair de l'orage
var manteau_t := 0.0                 ## avant que le manteau de givre serve à nouveau
var coups := 0                       ## coups d'arme depuis le dernier de l'ombre
var impacts: Array[Dictionary] = []  ## cercles annoncés au sol : p, t, r, et f à l'arrivée


func _init(battle: Battle) -> void:
	b = battle


func debout() -> bool: return b.respawn <= 0.0 and not b.hero.dead


func suit(dt: float) -> void:
	manteau_t = maxf(0.0, manteau_t - dt)
	for i in impacts:
		i.t -= dt
		if i.t <= 0.0:
			i.f.call()
	impacts = impacts.filter(func(i: Dictionary) -> bool: return i.t > 0.0)
	if not Game.regle("orage") or not debout():
		return
	foudre_t -= dt
	if foudre_t <= 0.0:
		foudre_t = randf_range(1.8, 3.2)
		var l := b.alive()
		var vers_lui := randf() < 0.5 or l.is_empty()
		var p: Vector2 = b.hero.position + Vector2(randf_range(-26, 26), randf_range(-16, 16)) if vers_lui else l.pick_random().position
		annonce(p, 46.0, 0.8, Color("ffe14a"), func() -> void:
			eclair(p)
			b._area(p, 46.0, 2.0, Color("ffe14a"), 40.0)
			entame(p, 46.0, 0.08))


## Cercle au sol avant le choc. f ne doit pas retenir un monstre : il peut avoir disparu.
func annonce(p: Vector2, r: float, t: float, c: Color, f: Callable) -> void:
	impacts.append({"p": p, "t": t, "r": r, "d": t, "c": c, "f": f})


func eclair(p: Vector2) -> void:
	b._sheet("eclair", p, 28.0, 0.5).flip_h = randf() < 0.5
	b._pop("glow", p, Color(0.6, 0.7, 1.0), 0.4, 1.6, 0.25)
	Son.joue("foudre")


## Le décor blesse le héros s'il est à moins de r de p : une part de sa vie, sans jamais le tuer.
func entame(p: Vector2, r: float, part: float) -> void:
	if not debout() or b.buff.bouclier > 0.0 or b.hero.position.distance_to(p) > r or manteau():
		return
	b.hero.hp = maxf(minf(b.hero.hp, 0.05 * b.hero.hp_max), b.hero.hp - part * b.hero.hp_max)
	b.hero.hit_flash()


## Un monstre arrive sur le terrain.
func arrive(e: Actor) -> void:
	if Game.regle("hiver"):
		e.coque = true
		e.mat.set_shader_parameter("givre", 1.0)


## Vrai si la coque de glace avale le coup.
func encaisse(e: Actor) -> bool:
	if not e.coque:
		return false
	e.coque = false
	e.mat.set_shader_parameter("givre", 0.0)
	b._spark(e.position + Vector2(0, -e.h * 0.5), Color("c8ecff"), 1.5)
	b._pop("circle_p", e.position + Vector2(0, -e.h * 0.4), Color("a8dcff"), 0.3, 0.9, 0.25)
	return true


## Vrai si le manteau de givre annule le coup reçu.
func manteau() -> bool:
	var repos := Game.relic("hiver")
	if repos <= 0.0 or manteau_t > 0.0:
		return false
	manteau_t = repos
	b._pop("circle_p", b.hero.position + Vector2(0, -30), Color("a8dcff"), 0.6, 1.4, 0.35)
	b._spark(b.hero.position + Vector2(0, -30), Color("e0f6ff"), 1.5)
	return true


## Un monstre a blessé le héros.
func mord(e: Actor) -> void:
	if Game.regle("sang") and not e.dead and not e.colosse and e.hp < e.hp_max:
		e.hp = minf(e.hp_max, e.hp + (0.01 if e.boss else 0.3) * e.hp_max)
		b._spark(e.position + Vector2(0, -e.h * 0.5), Color("ff4a5a"))


## Un monstre vient de mourir pour de bon ; les copies ne comptent pas.
func tombe(e: Actor) -> void:
	var p := e.position
	if Game.relic("sang") > 0.0 and debout():
		b.hero.hp = minf(b.hero.hp_max, b.hero.hp + Game.relic("sang") * b.hero.hp_max)
	if e.boss:
		return
	if Game.regle("automne"):
		annonce(p, 62.0, 0.45, Color("ff8a2a"), func() -> void:
			souffle(p, 1.0)
			entame(p, 62.0, 0.04))
	var graine := Game.relic("automne")
	if graine > 0.0:
		b.after(0.1, func() -> void:
			souffle(p, 0.8)
			b._area(p, 78.0, graine, Color("ffb030"), 50.0))
	if Game.regle("encre") and randf() < 1.0 / 3.0 and b.boss == null:
		var k := e.kind
		b.after(0.45, func() -> void:
			if b.boss or not debout() or Game.trial != "":
				return
			var o := b._place(k, p, 1.0, 0.5 * Data.ENEMIES[k].hp)
			o.copie = true
			o.mat.set_shader_parameter("ombre", 1.0))


func souffle(p: Vector2, s: float) -> void:
	Son.joue("feu")
	b._sheet("burst_feu", p + Vector2(0, 30), 26.0, s)
	b._pop("glow", p + Vector2(0, -14), Color(1.0, 0.5, 0.12), 0.4, 1.6 * s, 0.3)


## Un critique du héros a touché en p.
func critique(p: Vector2) -> void:
	var f := Game.relic("orage")
	if f <= 0.0 or b.rune_t.tambour > 0.0:
		return
	b.rune_t.tambour = 1.2
	b.after(0.08, func() -> void:
		eclair(p)
		b._area(p, 40.0, f, Color("ffe14a"), 30.0))


## Le pinceau : au bout de n coups, une ombre du héros frappe elle aussi.
func coup(dir: Vector2) -> void:
	var n := Game.relic("encre")
	if n <= 0.0:
		return
	coups += 1
	if coups < roundi(n):
		return
	coups = 0
	b.after(0.16, func() -> void:
		if not debout():
			return
		var o := Sprite2D.new()                # la silhouette du héros, à l'encre
		var s := b.hero.sprite
		o.texture = s.texture
		o.hframes = s.hframes
		o.frame = s.frame
		o.centered = false
		o.offset = s.offset
		o.flip_h = s.flip_h
		o.position = b.hero.position + s.position - dir * 18.0
		o.scale = s.scale
		o.modulate = Color(0.06, 0.05, 0.10, 0.75)
		b.over.add_child(o)
		var t := o.create_tween()
		t.tween_property(o, "position", o.position + dir * 42.0, 0.14)
		t.tween_property(o, "modulate:a", 0.0, 0.2)
		t.tween_callback(o.queue_free)
		b._moon(dir, 1.2 * Data.WEAPONS[Game.weapon].power, 0.34, "arc_b", Color("5a5070"), false))


## Cercles au sol, sous les combattants.
func dessine(n: CanvasItem) -> void:
	for i in impacts:
		var k: float = 1.0 - i.t / i.d
		for e: Array in [[i.r, 0.55], [i.r * k, 0.35]]:
			cercle(n, i.p, e[0], Color(i.c, e[1]))


## Ellipse en gros pixels.
static func cercle(n: CanvasItem, p: Vector2, r: float, c: Color) -> void:
	var px := Actor.PX
	var l := maxi(6, int(r * 3.0 / px))
	for k in l:
		var q := Vector2.from_angle(TAU * k / l) * Vector2(r, r * 0.55)
		n.draw_rect(Rect2(((p + q) / px).round() * px, Vector2(px, px)), c)


## Une couleur de GDScript vue dans le monde d : même calcul que shaders/teinte.gdshaderinc.
static func teinte(c: Color, d: Dictionary) -> Color:
	var v := Vector3(c.r, c.g, c.b)
	var l := v.dot(Vector3(0.30, 0.59, 0.11))
	v = v.lerp(d.get("feuille", Vector3.ONE) * l, clampf((c.g - maxf(c.r * 0.92, c.b)) * 7.0, 0.0, 1.0) * d.get("feuillage", 0.0))
	v = (Vector3.ONE * l).lerp(v, d.get("sature", 1.0))
	var g: Vector3 = (d.noir as Vector3).lerp(d.milieu, l * 2.0) if l < 0.5 else (d.milieu as Vector3).lerp(d.clair, l * 2.0 - 1.0)
	v = v.lerp(g, d.mele)
	return Color(v.x, v.y, v.z, c.a)
