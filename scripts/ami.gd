class_name Ami
extends Actor
## Le compagnon : il suit le héros, choisit ses cibles et attaque à sa façon. Rien ne peut le blesser.

const ANIMS := {"idle": 8, "run": 8}
const RAYON := 260.0                 ## il ne quitte pas le héros pour plus loin

var b: Battle
var id := ""
var side := -1.0                     ## côté du héros où il se tient
var turn := 0.0                      ## depuis quand le héros lui fait face
var prey: Actor                      ## vers qui il bondit
var leap := 0.0
var moving := false


func _init(battle: Battle) -> void:
	b = battle
	visible = false


func suit(dt: float) -> void:
	if id != Game.ami:
		_change()
	if id == "":
		return
	var hero := b.hero
	# il reste derrière le héros, sans changer de côté au moindre demi-tour
	turn = turn + dt if side == hero.facing else 0.0
	if turn > 0.7:
		side = -hero.facing
		turn = 0.0
	if position.distance_to(hero.position) > 520.0:
		position = hero.position + _place()
		prey = null
	cool -= dt
	if prey:
		_pounce(dt)
	else:
		_follow(dt)
		if cool <= 0.0 and b.respawn <= 0.0:
			_act()
	position.y = clampf(position.y, Battle.NORTH, Battle.SOUTH)
	tick(dt)


func _change() -> void:
	id = Game.ami
	prey = null
	visible = id != ""
	if id == "":
		return
	var d: Dictionary = Data.COMPAGNONS[id]
	if anim == "":
		setup("ami_" + id, Vector2.ZERO, ANIMS, 8.0)
		sprite.scale = Vector2.ONE       # aussi fin que le héros
	else:
		skin("ami_" + id, ANIMS)
	origin = Vector2(22, 38.0 + d.vol)
	h = 30.0 + d.vol
	cool = 1.0
	position = b.hero.position + _place()
	b._pop("glow", position + Vector2(0, -d.vol - 14.0), d.color, 0.2, 1.2, 0.4)


## Un peu devant le héros : les gros monstres le cachent moins.
func _place() -> Vector2: return Vector2(46.0 * side, 24)


func _follow(dt: float) -> void:
	var v := b.hero.position + _place() - position
	var far := v.length()
	moving = far > (6.0 if moving else 26.0)
	if moving:
		position += v.normalized() * minf(clampf(far * 5.0, 110.0, 430.0) * dt, far)
		face(v.x)
		play("run", 20.0 if far > 60.0 else 14.0)
	else:
		facing = b.hero.facing
		play("idle", 7.0 if Data.COMPAGNONS[id].vol == 0.0 else 12.0)


func _target() -> Actor:
	var best: Actor = null
	for e in b.alive():
		if e.position.distance_to(b.hero.position) < RAYON and (best == null or e.position.distance_squared_to(position) < best.position.distance_squared_to(position)):
			best = e
	return best


func _act() -> void:
	var d: Dictionary = Data.COMPAGNONS[id]
	if id == "grue" and b.hero.hp < b.hero.hp_max * 0.9:
		cool = d.cd
		b.pouvoirs.soigne(0.08)
		return
	var e := _target()
	if e == null:
		return
	cool = d.cd
	face(e.position.x - position.x)
	if d.corps:
		prey = e
		leap = 0.0
		return
	var w := Game.ami_power(id)
	var c: Color = d.color
	var mouth := position + Vector2(13.0 * facing, -d.vol - 14.0)
	var p := e.position
	b._pop("glow", mouth, c, 0.15, 0.7, 0.25)
	match id:
		"lanterne":
			b.pouvoirs.frappe(p, "burst_feu", 26.0, 0.12, 46.0, w, c, {"s": 0.5, "push": 30.0, "choc": 0.0, "son": "feu"})
			b.after(0.13, func() -> void:
				for o in b.alive():
					if o.position.distance_to(p) < 46.0:
						o.brule = 3.0)
		"renard":
			for i in 2:
				b.pouvoirs.errant(position + Vector2(0, 8.0 - 16.0 * i), "follet", 22.0, 2.6, 0.35, 26.0, w, c, 220.0, {"s": 0.5})
		"grue":
			for i in 3:
				b.after(i * 0.1, func() -> void:
					if is_instance_valid(e) and not e.dead:
						b._sheet("dague", e.position + Vector2(-40.0 * facing, 6), 30.0, 0.5 if i % 2 else 1.0).flip_h = facing < 0.0
						Son.joue("lame")
						b.hurt(e, w / 2.0, c, Vector2(30.0 * facing, 0)))
		"fantome":
			b.pouvoirs.frappe(p, "flocons", 22.0, 0.15, 52.0, w, c, {"y": 40.0, "gel": 1.4, "choc": 0.0, "son": "glace"})
		"phenix":
			var l := b._targets(3)
			for i in 3:
				b.after(i * 0.18, func() -> void: b._meteor(l[i], {"power": w}))
		"dragon":
			var dir := (p + Vector2(0, -e.h * 0.4) - mouth).normalized()
			var f := b._sheet("souffle", mouth, 26.0, 0.6)
			f.rotation = dir.angle()
			f.modulate = Color(0.4, 1.25, 2.6)
			Son.joue("feu")
			var o := position
			for k in 2:
				b.after(0.15 + 0.2 * k, func() -> void:
					for x in b.alive():
						var v: Vector2 = x.position - o
						var along := v.dot(dir)
						if along > -10.0 and along < 190.0 and absf(v.cross(dir)) < 40.0 + x.shadow:
							b.hurt(x, w / 2.0, c, dir * 40.0))


## Chat et panda : ils y vont eux-mêmes.
func _pounce(dt: float) -> void:
	if not is_instance_valid(prey) or prey.dead or b.respawn > 0.0:
		prey = null
		return
	leap += dt
	var v := prey.position + Vector2(-signf(prey.position.x - position.x) * (14.0 + prey.shadow * prey.size * 0.6), 3) - position
	face(prey.position.x - position.x)
	play("run", 22.0)
	if v.length() > 10.0 and leap < 1.2:
		position += v.normalized() * minf(460.0 * dt, v.length())
		return
	var w := Game.ami_power(id)
	var c: Color = Data.COMPAGNONS[id].color
	var e := prey
	prey = null
	if id == "panda":
		b._sheet("seisme", position, 28.0, 0.5)
		Son.joue("seisme")
		b.shake = maxf(b.shake, 3.0)
		b._area(position, 78.0, w, c, 45.0, 0.0, 1.2)
		return
	for i in 2:
		b.after(i * 0.14, func() -> void:
			if not is_instance_valid(e) or e.dead:
				return
			b._sheet("griffes", e.position + Vector2(-26.0 * facing, -4), 28.0).flip_h = (facing < 0.0) != (i == 1)
			Son.joue("griffe")
			b.hurt(e, w, c, Vector2(25.0 * facing, 0)))
