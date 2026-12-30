class_name Battle
extends Node2D
## Combat automatique vu de haut : nuées, frappes, sorts, boss.

signal boss_started
signal boss_ended(won: bool)

const HERO_ORIGIN := Vector2(92, 132)
const HERO_ANIMS := {"idle": 8, "run": 8, "attack": 6, "cast": 6}
const PERIOD := 640.0            ## les décors se répètent sur cette distance

var view := Rect2(0, 0, 390, 600)
var zoom := 1.0                  ## unités de jeu -> unités d'interface
var cam := Vector2.ZERO
var shake := 0.0
var hero: Actor
var enemies: Array[Actor] = []
var boss: Actor
var boss_time := 0.0
var cooldowns := {}
var casting := ""
var combo := 0
var spawn_t := 0.0
var respawn := 0.0
var clock := 0.0
var wash := Color(0, 0, 0, 0)
var pending: Array[Dictionary] = []      ## {t, f} : actions différées
var seals: Array[Dictionary] = []
var coins: Array[Dictionary] = []

var world := Node2D.new()
var under := Node2D.new()
var actors := Node2D.new()
var over := Node2D.new()
var numbers := Fx.Numbers.new()
var night := ColorRect.new()
var night_mat := ShaderMaterial.new()
var halo := Sprite2D.new()
var props: Array[Dictionary] = []
var add_mat := CanvasItemMaterial.new()
var tex := {}


func _ready() -> void:
	for f: String in ["slash", "slash_or", "slash_red", "slash_foe", "burst_feu", "burst_eau", "burst_ombre", "smoke", "meteor", "crystal", "glow", "spark", "circle", "talisman", "glyph_feu", "glyph_eau", "glyph_foudre", "glyph_ombre"]:
		tex[f] = load("res://assets/fx/%s.png" % f)
	tex.ground = load("res://assets/decor/ground.png")
	tex.coin = load("res://assets/ui/or.png")
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add_child(world)
	actors.y_sort_enabled = true
	numbers.font = Ui.font()
	world.add_child(under)
	world.add_child(actors)
	halo.texture = tex.glow
	halo.material = add_mat
	halo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	world.add_child(halo)
	world.add_child(over)
	night_mat.shader = load("res://shaders/night.gdshader")
	night.material = night_mat
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(night)
	world.move_child(night, actors.get_index() + 1)
	add_child(numbers)
	under.draw.connect(_draw_ground)
	over.draw.connect(_draw_coins)
	hero = Actor.new()
	hero.setup("hero_" + Game.weapon, HERO_ORIGIN, HERO_ANIMS, 16.0)
	actors.add_child(hero)
	hero.hp_max = Game.max_hp()
	hero.hp = hero.hp_max
	for id: String in Data.SPELLS:
		cooldowns[id] = 1.2
	_make_props()
	_make_leaves()


func _make_props() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var kinds := [["cerisier", Vector2(58, 97)], ["rocher1", Vector2(17, 27)], ["torii", Vector2(48, 106)], ["orbe", Vector2(24, 45)], ["lanterne", Vector2(21, 105)], ["etendard", Vector2(14, 68)], ["rocher3", Vector2(17, 25)], ["cerisier", Vector2(58, 97)], ["stele", Vector2(24, 45)], ["rocher2", Vector2(17, 23)], ["lanterne", Vector2(21, 105)], ["jarre", Vector2(14, 26)]]
	for i in kinds.size():
		var k: Array = kinds[i]
		var s := Sprite2D.new()
		s.texture = load("res://assets/decor/%s.png" % k[0])
		s.centered = false
		s.offset = -k[1]
		s.scale = Vector2.ONE * Actor.PX
		s.flip_h = rng.randf() < 0.5 and k[0] != "stele"
		actors.add_child(s)
		s.modulate = Color(0.86, 0.86, 0.95)
		if k[0] in ["lanterne", "orbe"]:
			var g := Sprite2D.new()
			g.texture = tex.glow
			g.material = add_mat
			g.position = Vector2(-29 if s.flip_h else 29, -62) if k[0] == "lanterne" else Vector2(0, -24)
			g.modulate = Color(1.0, 0.42, 0.12, 0.6) if k[0] == "lanterne" else Color(0.15, 0.4, 1.0, 0.7)
			g.scale = Vector2.ONE * 1.25
			g.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			s.add_child(g)
		props.append({"s": s, "tall": k[1].y > 60.0, "p": (Vector2(i % 3, i / 3) + Vector2(rng.randf_range(0.0, 0.55), rng.randf_range(0.1, 0.6))) * Vector2(PERIOD / 3.0, PERIOD / 4.0) - Vector2.ONE * PERIOD * 0.42})


func _make_leaves() -> void:
	var p := CPUParticles2D.new()
	p.name = "Lucioles"
	p.texture = tex.glow
	p.material = add_mat
	p.amount = 26
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(260, 330)
	p.gravity = Vector2(0, -3)
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 14.0
	p.spread = 180.0
	p.scale_amount_min = 0.05
	p.scale_amount_max = 0.12
	p.color = Color(1.0, 0.85, 0.4)
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.3, Color(1, 1, 1, 1))
	g.add_point(0.6, Color(1, 1, 1, 0.3))
	g.add_point(0.8, Color(1, 1, 1, 1))
	p.color_ramp = g
	p.local_coords = false
	world.add_child(p)


# ---------------------------------------------------------------- boucle
func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	clock += dt
	for p in pending:
		p.t -= dt
	var ready := pending.filter(func(p: Dictionary) -> bool: return p.t <= 0.0)
	pending = pending.filter(func(p: Dictionary) -> bool: return p.t > 0.0)
	for p in ready:
		p.f.call()
	_update_spawns(dt)
	_update_hero(dt)
	_update_enemies(dt)
	_update_seals(dt)
	_update_coins(dt)
	_update_camera(dt)


func after(t: float, f: Callable) -> void:
	pending.append({"t": t, "f": f})


func alive() -> Array[Actor]:
	return enemies.filter(func(e: Actor) -> bool: return not e.dead)


func _update_spawns(dt: float) -> void:
	if respawn > 0.0:
		return
	if boss:
		boss_time -= dt
		if boss_time <= 0.0 and not boss.dead:
			_boss_failed()
		return
	if not Game.farming and Game.kills >= Data.KILLS_PER_STAGE:
		_start_boss()
		return
	spawn_t -= dt
	var n := alive().size()
	if n < 7:
		spawn_t = minf(spawn_t, 0.12)
	if spawn_t <= 0.0 and n < Data.MAX_ENEMIES:
		spawn_t = 1.3
		var a := randf() * TAU
		for i in randi_range(4, 7):
			_spawn(_pick(), a + randf_range(-0.7, 0.7))


func _pick() -> String:
	var elite := randf() < 0.12
	for e in alive():
		elite = elite and not Data.ENEMIES[e.kind].elite
	var l: Array[String] = []
	for k: String in Data.ENEMIES:
		if Data.ENEMIES[k].stage <= Game.stage and Data.ENEMIES[k].elite == elite:
			l.append(k)
	return l.pick_random() if l else "squelette"


func _spawn(k: String, angle: float, dist := 0.0) -> Actor:
	var d: Dictionary = Data.ENEMIES[k]
	var e := Actor.new()
	e.setup(k, d.origin, {"walk": d.walk, "attack": d.attack}, d.shadow)
	var r := dist if dist > 0.0 else minf(minf(view.size.x, view.size.y) / zoom, 420.0) * 0.5 + 40.0
	e.position = cam + Vector2(cos(angle) * r, sin(angle) * r * 1.1)
	e.hp_max = Game.enemy_hp() * d.hp
	e.hp = e.hp_max
	e.time = randf()
	actors.add_child(e)
	enemies.append(e)
	return e


func _start_boss() -> void:
	for e in alive():
		_kill(e, false)
	boss = _spawn(Data.boss_of(Game.stage), -PI / 2, 170.0)
	boss.boss = true
	boss.cool = 1.5
	boss_time = Data.BOSS_TIME
	shake = 7.0
	_wash(Color("8a2be2"), 0.6)
	_pop("circle", boss.position + Vector2(0, -60), Color(0.8, 0.3, 1.0), 0.1, 0.6, 0.9, 2.0)
	boss_started.emit()


func _boss_failed() -> void:
	if boss:
		var b := boss
		boss = null
		b.dead = true
		_smoke(b.position + Vector2(0, -50), 1.6)
	Game.farming = true
	Game.kills = 0
	Game.changed.emit()
	boss_ended.emit(false)


func retry_boss() -> void:
	if boss or respawn > 0.0:
		return
	Game.farming = false
	Game.kills = Data.KILLS_PER_STAGE
	Game.changed.emit()


# ---------------------------------------------------------------- héros
func _nearest() -> Actor:
	var best: Actor = null
	var bd := INF
	for e in enemies:
		if not e.dead:
			var d := (e.position - hero.position).length_squared()
			if d < bd:
				bd = d
				best = e
	return best


func _update_hero(dt: float) -> void:
	if hero.kind != "hero_" + Game.weapon:
		hero.skin("hero_" + Game.weapon, HERO_ANIMS)
		_pop("circle", hero.position + Vector2(0, -24), Color(1.0, 0.8, 0.3), 0.04, 0.2, 0.5, 5.0)
	hero.tick(dt)
	hero.cool -= dt
	var hm := Game.max_hp()
	if not is_equal_approx(hm, hero.hp_max):
		hero.hp += maxf(0.0, hm - hero.hp_max)
		hero.hp_max = hm
	if respawn > 0.0:
		respawn -= dt
		if respawn <= 0.0:
			hero.dead = false
			hero.dying = 0.0
			hero.mat.set_shader_parameter("dissolve", 0.0)
			hero.hp = hero.hp_max
			hero.queue_redraw()
			_pop("circle", hero.position, Color(1.0, 0.7, 0.2), 0.05, 0.3, 0.7, 3.0)
		return
	hero.hp = minf(hero.hp_max, hero.hp + hero.hp_max * 0.03 * dt)
	for id: String in cooldowns:
		cooldowns[id] = maxf(0.0, cooldowns[id] - dt)
	var target := _nearest()
	if casting != "":
		if hero.time * hero.fps >= 2.0 and not hero.hit_done:
			hero.hit_done = true
			_release(casting)
		if hero.finished():
			casting = ""
		return
	if hero.anim == "attack" and not hero.finished():
		hero.position += Vector2(hero.facing * 40.0 * dt, 0) if hero.time * hero.fps < 3.0 else Vector2.ZERO
		if hero.time * hero.fps >= 2.0 and not hero.hit_done:
			hero.hit_done = true
			_strike(target)
		return
	if target == null:
		hero.play("idle", 8.0)
		return
	var v := target.position - hero.position
	if v.length() < 230.0:
		for id: String in Data.SPELLS:
			if Game.spell_unlocked(id) and cooldowns[id] <= 0.0:
				_cast(id)
				return
	hero.face(v.x)
	var reach: float = Data.WEAPONS[Game.weapon].reach + (18.0 if target.boss else 0.0)
	if v.length() > reach:
		var fast := v.length() > 105.0
		hero.position += v.normalized() * (240.0 if fast else 130.0) * dt
		hero.play("run", 17.0 if fast else 13.0)
		if fast and int(clock * 22.0) != int((clock - dt) * 22.0):
			_ghost()
	elif hero.cool <= 0.0:
		hero.cool = 1.0 / Game.attack_speed()
		hero.play("attack", maxf(15.0, 6.5 * Game.attack_speed()), false, true)
	else:
		hero.play("idle", 8.0)


func _ghost() -> void:
	var g := Fx.Ghost.new()
	g.texture = hero.sprite.texture
	g.hframes = hero.sprite.hframes
	g.frame = hero.sprite.frame
	g.flip_h = hero.sprite.flip_h
	g.centered = false
	g.offset = hero.sprite.offset
	g.scale = hero.sprite.scale
	g.position = hero.position
	g.modulate = Color(0.3, 0.75, 1.0, 0.5)
	g.material = add_mat
	under.add_child(g)


func _strike(target: Actor) -> void:
	combo = (combo + 1) % 3
	var dir := Vector2(hero.facing, 0)
	if target:
		dir = (target.position - hero.position).normalized()
	var c := hero.position + Vector2(0, -30)
	var w: Dictionary = Data.WEAPONS[Game.weapon]
	var spin: bool = w.spin or combo == 0
	for i in (2 if spin else 1):
		var s := _sheet(w.slash, c + dir * (4.0 if spin else 12.0), 6, 20.0, w.size * (1.2 if spin else 1.0))
		s.rotation = dir.angle() + PI * i
		s.flip_v = (hero.facing < 0.0) != (combo == 1)
		s.z_index = 1
	for e in alive():
		var d := e.position - hero.position
		var r: float = w.reach + (32.0 if spin else 24.0)
		if d.length() < r + (24.0 if e.boss else 0.0) and (spin or d.normalized().dot(dir) > 0.1):
			hurt(e, w.power * (1.6 if combo == 0 else 1.0), Color.WHITE, dir * (90.0 if spin else 55.0))
			_spark(e.position + Vector2(randf_range(-6, 6), -Data.ENEMIES[e.kind].h * 0.5), Color(0.6, 0.9, 1.0))
	if combo == 0:
		shake = maxf(shake, 2.0 * w.size)


# ---------------------------------------------------------------- sorts
func _cast(id: String) -> void:
	casting = id
	cooldowns[id] = Data.SPELLS[id].cd
	hero.play("cast", 14.0, false, true)
	var c: Color = Data.SPELLS[id].color
	var head := hero.position + Vector2(0, -98)
	var g := _pop("glyph_" + id, head, c.lerp(Color.WHITE, 0.25), 0.15, 0.40, 0.95, 0.0, false)
	g.hold = 0.55
	g.rise = 6.0
	var g2 := _pop("glyph_" + id, head, Color(c, 0.6), 0.25, 0.62, 0.95)
	g2.hold = 0.4
	g2.rise = 6.0
	_pop("circle", hero.position, c, 0.04, 0.24, 0.8, 4.0).z_index = -1
	_pop("glow", head, Color(c, 0.8), 0.3, 1.2, 0.8)


func _targets(n: int) -> Array[Vector2]:
	var l: Array[Vector2] = []
	var a := alive()
	a.shuffle()
	for i in n:
		if a.is_empty():
			l.append(hero.position + Vector2.from_angle(randf() * TAU) * randf_range(30, 120))
		else:
			var e: Actor = a[i % a.size()]
			l.append(e.position + (Vector2.ZERO if i < a.size() else Vector2.from_angle(randf() * TAU) * randf_range(16, 60)))
	return l


func _area(p: Vector2, r: float, power: float, c: Color, push := 0.0, freeze := 0.0) -> void:
	for e in alive():
		var d := e.position - p
		if d.length() < r + (30.0 if e.boss else 0.0):
			if freeze > 0.0 and not e.boss:
				e.frozen = freeze
			hurt(e, power, c, d.normalized() * push)


func _release(id: String) -> void:
	var s: Dictionary = Data.SPELLS[id]
	match id:
		"feu":
			_wash(Color("ff5a10"), 0.42)
			for i in 9:
				after(i * 0.11, func() -> void: _meteor(_targets(1)[0] + Vector2(randf_range(-12, 12), randf_range(-8, 8)), s))
		"foudre":
			_wash(Color("6a5cff"), 0.45)
			for i in 6:
				after(i * 0.09, func() -> void:
					var p := _targets(1)[0]
					var b := Fx.Bolt.new()
					b.a = p + Vector2(randf_range(-50, 50), -260)
					b.b = p
					b.material = add_mat
					over.add_child(b)
					_pop("glow", p + Vector2(0, -8), Color(1.0, 0.85, 0.3), 0.4, 1.3, 0.3)
					_spark(p + Vector2(0, -10), Color(1, 1, 0.7), 1.6)
					_smoke(p, 0.8)
					shake = maxf(shake, 3.0)
					_area(p, 30.0, s.power, Color("ffe14a"), 40.0))
		"eau":
			_wash(Color("20b8ff"), 0.55)
			var n := 0
			for ring in 3:
				for k in 4 + ring * 3:
					var a := TAU * k / (4 + ring * 3) + ring * 0.5 + randf_range(-0.12, 0.12)
					var p := hero.position + Vector2(cos(a), sin(a) * 0.85) * (52.0 + ring * 46.0)
					n += 1
					after(ring * 0.14 + randf() * 0.06, func() -> void: _crystal(p))
				after(ring * 0.14, func() -> void:
					shake = maxf(shake, 4.0)
					for e in alive():
						var d := (e.position - hero.position).length()
						if (d >= ring * 52.0 and d < (ring + 1) * 56.0) or (e.boss and ring == 1):
							e.frozen = 0.0 if e.boss else 1.6
							hurt(e, s.power, Color("8ce8ff"), Vector2.ZERO))
		"ombre":
			_wash(Color("a01ee6"), 0.5)
			var ps := _targets(4)
			ps.append(hero.position)
			for i in ps.size():
				var big := i == ps.size() - 1
				after(i * 0.10, func() -> void: _seal(ps[i], 92.0 if big else 56.0, i))


func _meteor(p: Vector2, s: Dictionary) -> void:
	var m := _sheet("meteor", p + Vector2(120, -250), 4, 14.0, 1.0)
	m.offset = Vector2(0, -31)
	m.rotation = atan2(250.0, -120.0) - PI / 2
	m.vel = Vector2(-120, 250) / 0.36
	m.loop = true
	m.life = 0.36
	var mark := _pop("circle", p, Color(1.0, 0.4, 0.1, 0.7), 0.16, 0.07, 0.36, 5.0)
	mark.reparent(under)
	after(0.36, func() -> void:
		_sheet("burst_feu", p + Vector2(0, -14), 8, 17.0, 1.0)
		_pop("glow", p + Vector2(0, -8), Color(1.0, 0.5, 0.12), 0.6, 1.9, 0.4)
		shake = maxf(shake, 3.5)
		for i in 3:
			_spark(p + Vector2(randf_range(-24, 24), randf_range(-34, 4)), Color(1.0, 0.8, 0.3), 0.7)
		_area(p, 46.0, s.power, Color("ffb030"), 70.0))


func _crystal(p: Vector2) -> void:
	var c := Sprite2D.new()
	c.texture = tex.crystal
	c.hframes = 3
	c.frame = randi() % 3
	c.centered = false
	c.offset = Vector2(-38, -90)
	c.position = p
	c.scale = Vector2(0.7, 0.0)
	actors.add_child(c)
	var h := randf_range(0.7, 1.0)
	var t := c.create_tween()
	t.tween_property(c, "scale", Vector2(h, h * 1.12), 0.10).set_ease(Tween.EASE_OUT)
	t.tween_property(c, "scale", Vector2(h, h), 0.08)
	t.tween_interval(randf_range(0.9, 1.2))
	t.tween_callback(func() -> void:
		_sheet("burst_eau", p + Vector2(0, -24), 8, 24.0, 0.42).material = add_mat
		_spark(p + Vector2(0, -30), Color(0.7, 0.95, 1.0), 1.0))
	t.tween_callback(c.queue_free)
	_pop("glow", p + Vector2(0, -14), Color(0.2, 0.75, 1.0, 0.8), 0.3, 1.1, 0.5)


func _seal(p: Vector2, r: float, i: int) -> void:
	var s := Fx.Seal.new()
	s.r = r
	s.dir = 1.0 if i % 2 else -1.0
	s.position = p
	under.add_child(s)
	s.setup(tex.circle, tex.glow, add_mat)
	var n := 6 if r > 80.0 else 1
	for k in n:
		var t := Sprite2D.new()
		t.texture = tex.talisman
		t.scale = Vector2.ONE * Actor.PX
		over.add_child(t)
		seals.append({"s": t, "p": p, "a": TAU * k / n, "r": r * 0.92 if n > 1 else 0.0, "t": 0.0})
	for k in 7:
		after(0.35 + k * 0.28, func() -> void:
			_area(p, r, Data.SPELLS.ombre.power, Color("f07aff"))
			for e in alive():
				if e.position.distance_to(p) < r * 1.5 and not e.boss:
					e.knock += (p - e.position).limit_length(36.0)
			if k % 2 == 0:
				_sheet("burst_ombre", p + Vector2(randf_range(-0.6, 0.6), randf_range(-0.6, 0.6)) * r, 8, 18.0, 0.6))


func _update_seals(dt: float) -> void:
	for d in seals:
		d.t += dt
		var s: Sprite2D = d.s
		var o := minf(d.t / 0.3, 1.0)
		var c := 1.0 - smoothstep(2.25, 2.6, d.t)
		s.position = (d.p + Vector2.from_angle(d.a + d.t * 1.3) * d.r * o + Vector2(0, -8.0 - 3.0 * sin(d.t * 5.0 + d.a) - (1.0 - o) * 30.0)).round()
		s.modulate.a = o * c
		if d.t > 2.6:
			s.queue_free()
	seals = seals.filter(func(d: Dictionary) -> bool: return d.t <= 2.6)


# ---------------------------------------------------------------- monstres
func hurt(e: Actor, power: float, c: Color, push: Vector2) -> void:
	if e.dead:
		return
	var crit := randf() < 0.15
	var v := Game.attack() * power * randf_range(0.9, 1.1) * (2.0 if crit else 1.0)
	e.hp -= v
	e.hit_flash()
	if not e.boss:
		e.knock += push
	numbers.add(e.position + Vector2(0, -Data.ENEMIES[e.kind].h * (0.7 if e.boss else 1.0)), Game.fmt(ceilf(v)) + ("!" if crit else ""), Color("ffd23f") if crit else c, 26 if crit else 18)
	if e.hp <= 0.0:
		_kill(e, true)


func _kill(e: Actor, reward: bool) -> void:
	e.dead = true
	var mid := e.position + Vector2(0, -Data.ENEMIES[e.kind].h * 0.45)
	_smoke(mid, 1.8 if e.boss else 0.7)
	if not reward:
		return
	var g := Game.enemy_gold() * (12.0 if e.boss else 4.0 if Data.ENEMIES[e.kind].elite else 1.0)
	var n := 18 if e.boss else 3
	for i in n:
		coins.append({"p": e.position, "z": 12.0, "v": Vector2.from_angle(randf() * TAU) * randf_range(20, 90 if e.boss else 55), "vz": randf_range(70, 130), "t": 0.0, "g": g / n})
	if e == boss:
		boss = null
		shake = 10.0
		_wash(Color("ffb050"), 0.5)
		for i in 9:
			after(i * 0.08, func() -> void:
				var p := mid + Vector2(randf_range(-60, 60), randf_range(-45, 45))
				_sheet("burst_ombre" if i % 2 else "burst_feu", p, 8, 16.0, 1.0)
				_spark(p, Color(1, 0.9, 0.6), 2.0))
		Game.next_stage()
		boss_ended.emit(true)
	elif not Game.farming:
		Game.kills += 1
		Game.changed.emit()


func _update_enemies(dt: float) -> void:
	for e in enemies:
		e.tick(dt)
		if e.dead:
			if e.dying >= 1.0:
				e.queue_free()
			continue
		e.position += e.knock * dt * 5.0
		e.knock *= exp(-9.0 * dt)
		if e.frozen > 0.0:
			continue
		e.cool -= dt
		var d: Dictionary = Data.ENEMIES[e.kind]
		var v := hero.position - e.position
		if e.anim == "attack" and not e.finished():
			if e.time * e.fps >= 2.0 and not e.hit_done:
				e.hit_done = true
				_enemy_hit(e, v)
			continue
		if e.anim == "attack":
			e.play("walk", 9.0)
		e.face(v.x)
		if v.length() > d.reach:
			e.position += v.normalized() * d.speed * dt
		elif e.cool <= 0.0 and respawn <= 0.0:
			e.cool = 1.6 if e.boss else randf_range(1.2, 1.8)
			e.play("attack", 7.0, false, true)
		for o in enemies:
			if o != e and not o.dead:
				var s := e.position - o.position
				var m := 34.0 if not (e.boss or o.boss) else 60.0
				if Data.ENEMIES[e.kind].elite or Data.ENEMIES[o.kind].elite:
					m = 56.0
				if s.length_squared() < m * m:
					e.position += (s.normalized() if s.length_squared() > 0.01 else Vector2.from_angle(randf() * TAU)) * 42.0 * dt
	enemies = enemies.filter(func(e: Actor) -> bool: return not (e.dead and e.dying >= 1.0))


func _enemy_hit(e: Actor, v: Vector2) -> void:
	if respawn > 0.0 or v.length() > Data.ENEMIES[e.kind].reach + 26.0:
		return
	if e.kind not in ["araignee", "loup", "renard"]:
		var s := _sheet("slash_foe", e.position + Vector2(0, -44 if e.boss else -24) + v.normalized() * (30.0 if e.boss else 10.0), 6, 20.0, 1.9 if e.boss else 0.62)
		s.rotation = v.angle()
	var dmg := Game.enemy_atk() * (3.0 if e.boss else 1.0) * randf_range(0.9, 1.1)
	hero.hp -= dmg
	hero.hit_flash(Color("ff5060"))
	numbers.add(hero.position + Vector2(0, -76), Game.fmt(ceilf(dmg)), Color("ff6a70"), 17)
	if hero.hp <= 0.0:
		_hero_down()


func _hero_down() -> void:
	hero.hp = 0.0
	hero.dead = true
	casting = ""
	respawn = 2.0
	shake = 6.0
	_wash(Color("c01030"), 0.6)
	if boss:
		_boss_failed()
	else:
		Game.farming = true
		Game.kills = 0
		Game.changed.emit()
	for e in alive():
		_kill(e, false)


# ---------------------------------------------------------------- or, caméra, dessin
func _update_coins(dt: float) -> void:
	var got := 0.0
	for c in coins:
		c.t += dt
		if c.t < 0.7:
			c.p += c.v * dt
			c.vz -= 380.0 * dt
			c.z += c.vz * dt
			if c.z < 0.0:
				c.z = 0.0
				c.vz *= -0.45
				c.v *= 0.6
		else:
			c.p = c.p.move_toward(hero.position + Vector2(0, -14), (140.0 + 900.0 * (c.t - 0.7)) * dt)
			if c.p.distance_to(hero.position + Vector2(0, -14)) < 8.0:
				got += c.g
				c.g = 0.0
	if got > 0.0:
		Game.add_gold(got)
		coins = coins.filter(func(c: Dictionary) -> bool: return c.g > 0.0)
	over.queue_redraw()


func _draw_coins() -> void:
	for c in coins:
		var p: Vector2 = c.p
		var w := absf(cos(c.t * 9.0 + p.x)) * 0.8 + 0.2
		over.draw_texture_rect(tex.coin, Rect2(p.x - 5.0 * w, p.y - c.z - 10.0, 10.0 * w, 10.0), false)


func _update_camera(dt: float) -> void:
	var goal := hero.position + Vector2(0, -26)
	if boss:
		goal = goal.lerp(boss.position + Vector2(0, -125), 0.5)
	cam = cam.lerp(goal, 1.0 - exp(-5.0 * dt))
	shake = maxf(0.0, shake - dt * 14.0)
	# en paysage, le bandeau mange le haut de l'écran : on descend un peu l'action
	var c := view.get_center() + Vector2(0, 34 if view.size.y < 420.0 else 0) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake
	world.scale = Vector2.ONE * zoom
	world.position = (c - cam * zoom).round()
	numbers.position = world.position
	numbers.scale = world.scale
	numbers.unit = 1.0 / zoom
	halo.position = hero.position + Vector2(10.0 * hero.facing, -36)
	halo.modulate = Color(1.0, 0.62, 0.22, 0.34 + 0.05 * sin(clock * 9.0) + 0.03 * sin(clock * 23.0))
	halo.scale = Vector2.ONE * 1.5
	halo.visible = respawn <= 0.0
	(world.get_node("Lucioles") as Node2D).position = cam
	for d in props:
		var s: Sprite2D = d.s
		s.position = d.p + ((cam - d.p) / PERIOD).round() * PERIOD
		if d.tall:
			var near := _behind(hero, s.position)
			for e in enemies:
				near = near or _behind(e, s.position)
			s.modulate.a = move_toward(s.modulate.a, 0.35 if near else 1.0, dt * 4.0)
	night.position = -world.position / zoom
	night.size = (view.size + view.position) / zoom
	night_mat.set_shader_parameter("extent", night.size)
	night_mat.set_shader_parameter("center", (world.position / zoom + hero.position + Vector2(0, -34)) / night.size)
	night_mat.set_shader_parameter("wash", wash)
	wash.a = maxf(0.0, wash.a - dt * 0.55)
	under.queue_redraw()


## Vrai si le personnage passe derrière un grand décor posé en p.
func _behind(a: Actor, p: Vector2) -> bool:
	var r := a.position - p
	return absf(r.x) < 40.0 and r.y < 4.0 and r.y > -150.0


func _draw_ground() -> void:
	under.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	under.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var s := 1.0
	var r := Rect2(-world.position / zoom - Vector2(20, 20), (view.size + view.position) / zoom + Vector2(40, 40))
	under.draw_texture_rect_region(tex.ground, r, Rect2(r.position / s, r.size / s))


func _wash(c: Color, a: float) -> void:
	wash = Color(c, maxf(a, wash.a * 0.6))


func _sheet(t: String, p: Vector2, n: int, fps: float, s: float) -> Fx.Sheet:
	var f := Fx.Sheet.new()
	f.texture = tex[t]
	f.hframes = n
	f.fps = fps
	f.position = p
	f.scale = Vector2.ONE * s * Actor.PX
	over.add_child(f)
	return f


func _pop(t: String, p: Vector2, c: Color, s0: float, s1: float, life: float, spin := 0.0, additive := true) -> Fx.Pop:
	var f := Fx.Pop.new()
	f.texture = tex[t]
	f.position = p
	f.col = c
	f.s0 = s0
	f.s1 = s1
	f.life = life
	f.spin = spin
	f.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if additive:
		f.material = add_mat
	over.add_child(f)
	return f


func _spark(p: Vector2, c: Color, s := 1.0) -> void:
	_pop("spark", p, c, 1.1 * s, 0.3 * s, 0.22).rotation = randf() * 0.8


func _smoke(p: Vector2, s: float) -> void:
	var f := _sheet("smoke", p, 8, 20.0, s)
	f.self_modulate = Color(0.75, 0.7, 1.0, 0.45)
	f.fade = true
