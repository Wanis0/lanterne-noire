class_name Battle
extends Node2D
## Combat automatique vu de haut : nuées, frappes, sorts, boss.

signal boss_started
signal boss_ended(won: bool)
signal trial_ended(won: bool, reward: float)
signal loot(icon: String, text: String)

const HERO_ORIGIN := Vector2(84, 170)
const HERO_ANIMS := {"idle": 8, "run": 8, "attack": 6, "cast": 6}
const GROUND := 0.62             ## unités de jeu par pixel du sol peint
const NORTH := 40.0              ## limite du terrain, au pied de l'horizon
const SOUTH := 1100.0

var view := Rect2(0, 0, 390, 600)    ## zone dégagée, où l'on centre l'action
var full := Vector2(390, 844)        ## tout l'écran
var zoom := 1.0                  ## unités de jeu -> unités d'interface
var cam := Vector2(0, 560)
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
var budget := 0                       ## éclats encore permis dans cette image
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
var add_mat := CanvasItemMaterial.new()
var tex := {}
var trial_kind := ""                ## dernière épreuve tentée
var pet := Sprite2D.new()            ## la petite lanterne qui accompagne le héros
var land := {}                       ## chapitre dont on voit le paysage


func _ready() -> void:
	for f: String in ["arc", "lame", "coup_jian", "coup_baton", "coup_guandao", "impact", "critique", "griffes", "touffe", "burst_feu", "burst_eau", "burst_ombre", "smoke", "meteor", "crystal", "glow", "spark", "circle", "talisman", "glyph_feu", "glyph_eau", "glyph_foudre", "glyph_ombre", "glyph_lune", "glyph_lames"]:
		tex[f] = load("res://assets/fx/%s.png" % f)
	_load_ground()
	tex.coin = load("res://assets/ui/or.png")
	world.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	Game.travelled.connect(_travel)
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add_child(world)
	actors.y_sort_enabled = true
	numbers.font = Style.font()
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
	over.draw.connect(_draw_over)
	hero = Actor.new()
	hero.setup("hero_" + Game.weapon, HERO_ORIGIN, HERO_ANIMS, 22.0)
	actors.add_child(hero)
	hero.position = cam + Vector2(0, 26)
	hero.h = 87.0
	pet.texture = load("res://assets/sprites/lanterne_idle.png")
	pet.hframes = 8
	pet.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pet.material = ShaderMaterial.new()
	(pet.material as ShaderMaterial).shader = Actor.MAT
	pet.position = hero.position
	over.add_child(pet)
	hero.hp_max = Game.max_hp()
	hero.hp = hero.hp_max
	for id: String in Data.SPELLS:
		cooldowns[id] = 1.2 + 0.7 * cooldowns.size()
	_make_leaves()


func _load_ground() -> void:
	var g: String = Data.TRIALS[Game.trial].ground if Game.trial != "" else Data.chapter(Game.stage).ground
	tex.ground = load("res://assets/decor/sol_%s.png" % g)
	tex.horizon = load("res://assets/decor/horizon_%s.png" % g)
	for c: Dictionary in Data.CHAPTERS:
		if c.ground == g:
			land = c


func _travel() -> void:
	Game.trial = ""
	if boss:
		boss.dead = true
		boss = null
	for e in alive():
		_kill(e, false)
	_load_ground()
	_wash(Color("202030"), 0.8)


func _make_leaves() -> void:
	var p := CPUParticles2D.new()
	p.name = "Lucioles"
	p.texture = tex.glow
	p.material = add_mat
	p.amount = 26
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(300, 480)
	p.gravity = Vector2(0, -3)
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 14.0
	p.spread = 180.0
	p.scale_amount_min = 0.05
	p.scale_amount_max = 0.12
	p.color = Color(1.0, 0.85, 0.55, 0.7)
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
	budget = 6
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
	var spot := hero.position + Vector2(-46.0 * hero.facing, -78.0 + 4.0 * sin(clock * 2.6))
	pet.position = pet.position.lerp(spot, 1.0 - exp(-7.0 * dt))
	pet.flip_h = hero.facing < 0.0
	pet.frame = int(clock * 9.0) % 8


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
	if Game.trial != "" or (not Game.farming and Game.kills >= Data.KILLS_PER_STAGE):
		_start_boss()
		return
	spawn_t -= dt
	var n := alive().size()
	if n < 5:
		spawn_t = minf(spawn_t, 0.15)
	if spawn_t <= 0.0 and n < Data.MAX_ENEMIES:
		spawn_t = 1.0
		for i in randi_range(1, 3):
			_spawn(_pick(), randf() * TAU)


func _pick() -> String:
	return Data.chapter(Game.stage).mobs.pick_random()


func _spawn(k: String, angle: float) -> Actor:
	var d: Dictionary = Data.ENEMIES[k]
	var r := (view.size / zoom).min(Vector2(560, 640)) * 0.5 + Vector2(50, 40)
	return _place(k, cam + Vector2(cos(angle), sin(angle)) * r * randf_range(0.75, 1.1), 1.0, d.hp)


func _place(k: String, p: Vector2, size: float, hp: float) -> Actor:
	var d: Dictionary = Data.ENEMIES[k]
	var e := Actor.new()
	e.size = size
	e.h = d.h * size
	e.reach = d.reach * (1.0 + (size - 1.0) * 0.7)
	e.speed = d.speed * (1.0 if size == 1.0 else 0.75)
	var defs := Data.ENEMY_ANIMS.duplicate()
	defs.walk = d.get("walk", defs.walk)
	e.setup(k, d.origin, defs, d.shadow)
	e.position = Vector2(p.x, clampf(p.y, NORTH, SOUTH))
	e.hp_max = Game.enemy_hp() * hp
	e.hp = e.hp_max
	e.time = randf()
	e.modulate.a = 0.0
	e.create_tween().tween_property(e, "modulate:a", 1.0, 0.35)
	actors.add_child(e)
	enemies.append(e)
	return e


func _start_boss() -> void:
	for e in alive():
		_kill(e, false)
	var k: String = Data.TRIALS[Game.trial].boss if Game.trial != "" else Data.guardian(Game.stage)
	var big: bool = Data.ENEMIES[k].hp > 9.0
	# le combat se joue au pied de l'horizon
	hero.position.y = minf(hero.position.y, NORTH + 330.0)
	var side := -1.0 if randf() < 0.5 else 1.0
	boss = _place(k, Vector2(hero.position.x + 150.0 * side, maxf(NORTH + 90.0, hero.position.y - 130.0)), 1.0 if big else Data.GIANT, Data.ENEMIES[k].hp if big else Data.GIANT_HP)
	boss.boss = true
	boss.cool = 1.5
	boss_time = Data.BOSS_TIME
	shake = 7.0
	_wash(Color("30101c"), 0.9)
	_smoke(boss.position + Vector2(0, -40), 2.0)
	boss_started.emit()


func _boss_failed() -> void:
	if boss:
		var b := boss
		boss = null
		b.dead = true
		_smoke(b.position + Vector2(0, -50), 1.6)
	if Game.trial != "":
		Game.tries[Game.trial] -= 1
		Game.trial = ""
		_load_ground()
		Game.changed.emit()
		trial_ended.emit(false, 0.0)
		return
	Game.farming = true
	Game.kills = 0
	Game.changed.emit()
	boss_ended.emit(false)


## Percée : colonne de lumière autour du héros.
func celebrate() -> void:
	_wash(Color("ffb040"), 0.8)
	shake = 6.0
	for i in 3:
		_pop("circle", hero.position, Color(1.0, 0.75, 0.3), 0.05, 0.4 + 0.15 * i, 0.9 + 0.2 * i, 3.0 - 2.0 * i)
	_pop("glow", hero.position + Vector2(0, -30), Color(1.0, 0.7, 0.25), 0.5, 3.4, 1.1)


func start_trial(id: String) -> void:
	if boss or respawn > 0.0 or Game.tries[id] < 1:
		return
	for e in alive():
		_kill(e, false)
	Game.trial = id
	trial_kind = id
	_load_ground()


func flee() -> void:
	if boss and not boss.dead:
		_boss_failed()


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
	hero.rush = false
	hero.cool -= dt
	hero.position.y = clampf(hero.position.y, NORTH, SOUTH)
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
	hero.hp = minf(hero.hp_max, hero.hp + hero.hp_max * Game.recovery() * dt)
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
	if v.length() < 270.0 and Game.auto:
		for id: String in Data.SPELLS:
			if Game.spell_unlocked(id) and cooldowns[id] <= 0.0:
				_cast(id)
				return
	hero.face(v.x)
	var reach: float = Data.WEAPONS[Game.weapon].reach + (target.shadow * target.size - 30.0) * 0.6
	if v.length() > reach:
		var fast := v.length() > reach + 22.0
		hero.rush = fast
		hero.position += v.normalized() * (390.0 if fast else 150.0) * dt
		hero.play("run", 20.0 if fast else 13.0)
		if fast and int(clock * 30.0) != int((clock - dt) * 30.0):
			_ghost()
			_tuft(hero.position, 1)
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
	g.modulate = Color(0.03, 0.02, 0.05, 0.6)
	under.add_child(g)


## Coup au pinceau : l'anneau d'encre passe derrière le héros puis devant lui.
func _strike(target: Actor) -> void:
	combo = (combo + 1) % 3
	var dir := Vector2(hero.facing, 0)
	if target:
		dir = (target.position - hero.position).normalized()
	var w: Dictionary = Data.WEAPONS[Game.weapon]
	var spin: bool = w.spin or combo == 0
	var side := hero.facing * (-1.0 if combo == 1 else 1.0)
	_swirl(hero.position + dir * (6.0 if spin else 16.0) + Vector2(0, -38), w.size * (1.18 if spin else 1.0), side)
	for e in alive():
		var d := e.position - hero.position
		var r: float = w.reach + (32.0 if spin else 26.0) + maxf(0.0, e.shadow * e.size - 30.0) * 0.7
		if d.length() < r and (spin or d.normalized().dot(dir) > 0.1):
			hurt(e, w.power * (1.6 if combo == 0 else 1.0), Color.WHITE, dir * (70.0 if spin else 45.0))
	_tuft(hero.position + dir * 24.0, 3)
	if combo == 0:
		shake = maxf(shake, 2.0 * w.size)


func _swirl(p: Vector2, s: float, side: float) -> void:
	for half in 2:
		var f := _sheet("coup_" + Game.weapon, p, 6, 22.0, s * 0.62)
		f.vframes = 2
		f.row = half
		f.flip_h = side < 0.0
		if half == 0:
			f.reparent(under)


## Brins d'herbe arrachés par la course et les coups.
func _tuft(p: Vector2, n: int) -> void:
	for i in n:
		var f := Fx.Leaf.new()
		f.texture = tex.touffe
		f.hframes = 4
		f.frame = randi() % 4
		f.position = p + Vector2(randf_range(-10, 10), randf_range(-5, 3))
		f.vel = Vector2(randf_range(-46, 46), randf_range(-95, -45))
		f.scale = Vector2.ONE * randf_range(0.3, 0.5)
		f.modulate = (land.herbe as Color).darkened(randf_range(0.0, 0.3))
		under.add_child(f)


# ---------------------------------------------------------------- sorts
func cast_by_hand(id: String) -> void:
	if Game.spell_unlocked(id) and cooldowns[id] <= 0.0 and casting == "" and respawn <= 0.0 and not alive().is_empty():
		_cast(id)


func _cast(id: String) -> void:
	casting = id
	cooldowns[id] = Data.SPELLS[id].cd
	hero.play("cast", 14.0, false, true)
	var c: Color = Data.SPELLS[id].color
	var head := hero.position + Vector2(0, -114)
	var g := _pop("glyph_" + id, head, c.lerp(Color.WHITE, 0.25), 0.15, 0.40, 0.95, 0.0, false)
	g.hold = 0.55
	g.rise = 6.0
	var g2 := _pop("glyph_" + id, head, Color(c, 0.6), 0.25, 0.62, 0.95)
	g2.hold = 0.4
	g2.rise = 6.0
	_pop("circle", hero.position, c, 0.06, 0.34, 0.9, 4.0).z_index = -1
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
	var s := Data.SPELLS[id].duplicate() as Dictionary
	s.power *= Game.skill_mult(id)
	match id:
		"feu":
			_wash(Color("ff5a10"), 0.42)
			for i in 12:
				after(i * 0.09, func() -> void: _meteor(_targets(1)[0] + Vector2(randf_range(-12, 12), randf_range(-8, 8)), s))
		"lune":
			_wash(Color("ffa020"), 0.6)
			var t := _nearest()
			var d := (t.position - hero.position).normalized() if t else Vector2(hero.facing, 0)
			for i in 3:
				after(i * 0.16, func() -> void: _moon(d.rotated([0.0, 0.5, -0.5][i]), s.power * (1.0 if i == 0 else 0.6), 1.0 if i == 0 else 0.7))
		"lames":
			_wash(Color("2a5cff"), 0.55)
			for i in 18:
				after(i * 0.055, func() -> void: _blade(_targets(1)[0] + Vector2(randf_range(-22, 22), randf_range(-14, 14)), s.power))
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
				after(i * 0.10, func() -> void: _seal(ps[i], 120.0 if big else 62.0, i))


## Croissant de lumière qui file et tranche tout sur son passage.
func _moon(d: Vector2, power: float, k: float) -> void:
	var m := Fx.Sheet.new()
	m.texture = tex.arc
	m.position = hero.position + Vector2(0, -24)
	m.rotation = d.angle()
	m.scale = Vector2.ONE * 0.52 * k
	m.vel = d * 430.0
	m.loop = true
	m.life = 0.75
	m.material = add_mat
	over.add_child(m)
	m.create_tween().tween_property(m, "scale", Vector2(0.62, 0.86) * k, 0.7)
	m.create_tween().tween_property(m, "modulate:a", 0.0, 0.25).set_delay(0.5)
	shake = maxf(shake, 5.0)
	var hit := {}
	for i in 10:
		after(i * 0.07, func() -> void:
			var c := hero.position + d * (30.0 + i * 30.0)
			for e in alive():
				var v := e.position - c
				if not hit.has(e) and absf(v.dot(d)) < 46.0 and absf(v.dot(d.orthogonal())) < 125.0 * k + (40.0 if e.boss else 0.0):
					hit[e] = true
					hurt(e, power, Color("ffd76a"), d * 120.0)
					_spark(e.position + Vector2(0, -26), Color(1.0, 0.85, 0.4), 1.6))


func _blade(p: Vector2, power: float) -> void:
	var b := Fx.Sheet.new()
	b.texture = tex.lame
	b.rotation = 1.95
	b.position = p + Vector2(95, -235)
	b.scale = Vector2.ONE * 0.5
	b.vel = Vector2(-95, 235) / 0.22
	b.loop = true
	b.life = 0.20
	b.material = add_mat
	over.add_child(b)
	after(0.20, func() -> void:
		var s := Sprite2D.new()
		s.texture = tex.lame
		s.rotation = 1.95
		s.scale = Vector2.ONE * 0.5
		s.position = p + Vector2(12, -34)
		s.material = add_mat
		over.add_child(s)
		var t := s.create_tween()
		t.tween_property(s, "modulate:a", 0.0, 0.55).set_delay(0.12)
		t.tween_callback(s.queue_free)
		_pop("glow", p, Color(0.25, 0.55, 1.0), 0.3, 1.0, 0.35)
		_spark(p + Vector2(0, -4), Color(0.75, 0.9, 1.0), 1.3)
		shake = maxf(shake, 2.0)
		_area(p, 34.0, power, Color("9ccaff"), 30.0))


func _meteor(p: Vector2, s: Dictionary) -> void:
	var m := _sheet("meteor", p + Vector2(120, -250), 4, 14.0, 0.62)
	m.offset = Vector2(0, -82)
	m.rotation = atan2(250.0, -120.0) - PI / 2
	m.vel = Vector2(-120, 250) / 0.36
	m.loop = true
	m.life = 0.36
	var mark := _pop("circle", p, Color(1.0, 0.4, 0.1, 0.7), 0.16, 0.07, 0.36, 5.0)
	mark.reparent(under)
	after(0.36, func() -> void:
		_sheet("burst_feu", p + Vector2(0, -16), 8, 15.0, 0.62)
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
	c.offset = Vector2(-76, -190)
	c.position = p
	c.scale = Vector2(0.4, 0.0)
	actors.add_child(c)
	var h := randf_range(0.42, 0.62)
	var t := c.create_tween()
	t.tween_property(c, "scale", Vector2(h, h * 1.12), 0.10).set_ease(Tween.EASE_OUT)
	t.tween_property(c, "scale", Vector2(h, h), 0.08)
	t.tween_interval(randf_range(0.9, 1.2))
	t.tween_callback(func() -> void:
		_sheet("burst_eau", p + Vector2(0, -24), 8, 24.0, 0.24).modulate.a = 0.75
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
			_area(p, r, Data.SPELLS.ombre.power * Game.skill_mult("ombre"), Color("f07aff"))
			for e in alive():
				if e.position.distance_to(p) < r * 1.5 and not e.boss:
					e.knock += (p - e.position).limit_length(36.0)
			if k % 2 == 0:
				_sheet("burst_ombre", p + Vector2(randf_range(-0.6, 0.6), randf_range(-0.6, 0.6)) * r, 8, 18.0, 0.36))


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
	var crit := randf() < Game.crit_chance()
	var v := Game.attack() * power * randf_range(0.9, 1.1) * (Game.crit_power() if crit else 1.0)
	e.hp -= v
	e.hit_flash()
	if not e.boss:
		e.knock += push
	var at := e.position + Vector2(randf_range(-0.22, 0.22) * e.h, -e.h * randf_range(0.35, 0.6))
	if budget > 0:
		budget -= 1
		_sheet("critique" if crit else "impact", at, 6, 22.0, 0.62 if crit else 0.5).rotation = randf() * TAU
		_pop("glow", at, Color("b040ff") if crit else Color(0.8, 0.95, 1.0, 0.7), 0.2, 0.75, 0.18)
	if Game.options.chiffres:
		numbers.add(at + Vector2(0, -12), Game.fmt(ceilf(v)), Color("ffd84a") if crit else c, 27 if crit else 20)
	if e.hp <= 0.0:
		_kill(e, true)


func _kill(e: Actor, reward: bool) -> void:
	e.dead = true
	var mid := e.position + Vector2(0, -e.h * 0.45)
	_smoke(mid, 1.8 if e.boss else 0.7)
	_tuft(e.position, 4 if reward else 0)
	if not reward:
		return
	var g := Game.enemy_gold() * (0.0 if Game.trial != "" else 12.0 if e.boss else 1.0)
	var n := 18 if e.boss else 3
	for i in n:
		coins.append({"p": e.position, "from": e.position, "z": 12.0, "v": Vector2.from_angle(randf() * TAU) * randf_range(20, 90 if e.boss else 55), "vz": randf_range(70, 130), "t": 0.0, "g": g / n})
	if e == boss:
		boss = null
		shake = 10.0
		_wash(Color("ffb050"), 0.5)
		for i in 9:
			after(i * 0.08, func() -> void:
				var p := mid + Vector2(randf_range(-60, 60), randf_range(-45, 45))
				_sheet("burst_ombre" if i % 2 else "burst_feu", p, 8, 14.0, 0.7)
				_spark(p, Color(1, 0.9, 0.6), 2.0))
		Game.stats.boss += 1
		Game.add_xp((1.0 + Game.fight_stage() * 0.2) * 10.0)
		if Game.trial != "":
			var r := Game.win_trial()
			_load_ground()
			trial_ended.emit(true, r)
			return
		Game.next_stage()
		_load_ground()
		boss_ended.emit(true)
		return
	Game.stats.kill += 1
	Game.quest_kills += 1
	Game.add_xp(1.0 + Game.stage * 0.2)
	loot.emit("or", "Or +%s" % Game.fmt(ceilf(g)))
	loot.emit("tome", "Expérience +%s" % Game.fmt(1.0 + Game.stage * 0.2))
	if not Game.farming:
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
		var v := hero.position - e.position
		if e.anim == "attack" and not e.finished():
			if e.time * e.fps >= 2.0 and not e.hit_done:
				e.hit_done = true
				_enemy_hit(e, v)
			continue
		if e.anim == "attack":
			e.play("walk", 9.0)
		var far := v.length()
		if far > 260.0 and not e.boss:
			# loin du héros, le monstre flâne
			e.cool -= dt
			if e.cool <= 0.0 or e.roam == Vector2.ZERO:
				e.cool = randf_range(3.0, 6.0)
				e.roam = Vector2.from_angle(randf() * TAU) * 0.45 + v.normalized() * 0.4
			e.face(e.roam.x * 10.0)
			e.position += e.roam * e.speed * dt
			e.play("walk", 6.0)
		elif far > e.reach:
			e.face(v.x)
			e.position += v.normalized() * e.speed * dt
			e.play("walk", 9.0)
		elif e.cool <= 0.0 and respawn <= 0.0:
			e.face(v.x)
			e.cool = 1.6 if e.boss else randf_range(1.2, 1.8)
			e.play("attack", 7.0, false, true)
		e.position.y = clampf(e.position.y, NORTH, SOUTH)
		for o in enemies:
			if o != e and not o.dead:
				var s := e.position - o.position
				var m := (e.shadow * e.size + o.shadow * o.size) * 0.85
				s.y *= 1.7
				if s.length_squared() < m * m and not e.boss:
					e.position += (s.normalized() if s.length_squared() > 0.01 else Vector2.from_angle(randf() * TAU)) * 42.0 * dt
	enemies = enemies.filter(func(e: Actor) -> bool: return not (e.dead and e.dying >= 1.0))


func _enemy_hit(e: Actor, v: Vector2) -> void:
	if respawn > 0.0 or v.length() > e.reach + 30.0:
		return
	var s := _sheet("griffes", hero.position + Vector2(-8.0 * signf(v.x), -44), 6, 20.0, 0.75 if e.boss else 0.52)
	s.flip_h = v.x < 0.0
	s.rotation = randf_range(-0.35, 0.35)
	s.z_index = 2
	var dmg := Game.enemy_atk() * (3.0 if e.boss else 1.0) * randf_range(0.9, 1.1)
	hero.hp -= dmg
	hero.hit_flash()
	numbers.add(hero.position + Vector2(0, -84), Game.fmt(ceilf(dmg)), Color("ff3a34"), 20)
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
			c.from = c.from.lerp(c.p - Vector2(0, c.z + 5.0), minf(1.0, dt * 9.0))
			c.p = c.p.move_toward(hero.position + Vector2(0, -14), (140.0 + 900.0 * (c.t - 0.7)) * dt)
			if c.p.distance_to(hero.position + Vector2(0, -14)) < 8.0:
				got += c.g
				c.g = 0.0
	if got > 0.0:
		Game.add_gold(got)
		coins = coins.filter(func(c: Dictionary) -> bool: return c.g > 0.0)
	over.queue_redraw()


func _draw_over() -> void:
	for c in coins:
		var p: Vector2 = c.p - Vector2(0, c.z + 5.0)
		if c.t > 0.7:
			var q: Vector2 = c.from
			for i in 3:
				over.draw_line(p, p.lerp(q, 0.5 + 0.25 * i), Color(1.0, 0.72 + 0.12 * i, 0.2 + 0.2 * i, 0.4), 7.0 - 2.4 * i)
		var w := absf(cos(c.t * 9.0 + p.x)) * 0.8 + 0.2
		over.draw_texture_rect(tex.coin, Rect2(p.x - 6.0 * w, p.y - 6.0, 12.0 * w, 12.0), false)
	if respawn <= 0.0:
		_life(hero, 42.0, Color("35d0b0"))
	for e in enemies:
		if not e.dead and not e.boss and e.hurt_t > 0.0:
			_life(e, 46.0, Color("e23a30"))


func _life(a: Actor, w: float, c: Color) -> void:
	var p := (a.position + Vector2(-w / 2, -a.h - 9.0)).round()
	over.draw_rect(Rect2(p, Vector2(w, 5)), Color(0.05, 0.04, 0.06, 0.85))
	var f := clampf(a.hp / a.hp_max, 0.0, 1.0) * (w - 2.0)
	over.draw_rect(Rect2(p + Vector2(1, 1), Vector2(f, 3)), c)
	over.draw_rect(Rect2(p + Vector2(1, 1), Vector2(f, 1)), c.lightened(0.45))


func _update_camera(dt: float) -> void:
	var goal := hero.position + Vector2(0, -26)
	if boss:
		goal = goal.lerp(boss.position + Vector2(0, -boss.h * 0.5), 0.45)
	# on ne regarde jamais au-dessus de l'horizon
	goal.y = clampf(goal.y, NORTH - 285.0 + view.get_center().y / zoom, SOUTH)
	cam = cam.lerp(goal, 1.0 - exp(-5.0 * dt))
	shake = maxf(0.0, shake - dt * 14.0)
	var c := view.get_center() + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (shake if Game.options.secousses else 0.0)
	world.scale = Vector2.ONE * zoom
	world.position = (c - cam * zoom).round()
	numbers.position = world.position
	numbers.scale = world.scale
	numbers.unit = 1.0 / zoom
	halo.position = hero.position + Vector2(0, -26)
	halo.modulate = Color(1.0, 0.62, 0.22, (0.3 + 0.04 * sin(clock * 9.0) + 0.03 * sin(clock * 23.0)) * land.nuit)
	halo.scale = Vector2.ONE * 1.5
	halo.visible = respawn <= 0.0
	(world.get_node("Lucioles") as Node2D).position = cam
	night.position = -world.position / zoom
	night.size = full / zoom
	night_mat.set_shader_parameter("extent", night.size)
	night_mat.set_shader_parameter("center", (world.position / zoom + hero.position + Vector2(0, -34)) / night.size)
	night_mat.set_shader_parameter("force", land.nuit)
	night_mat.set_shader_parameter("wash", wash)
	wash.a = maxf(0.0, wash.a - dt * 0.6)
	under.queue_redraw()


func _draw_ground() -> void:
	under.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	under.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var s := GROUND
	var r := Rect2(-world.position / zoom - Vector2(20, 20), full / zoom + Vector2(40, 40))
	under.draw_texture_rect_region(tex.ground, r, Rect2(r.position / s, r.size / s))
	# horizon : une bande peinte qui se répète, prolongée vers le haut par sa première ligne
	var hh: float = tex.horizon.get_height() * s
	var y0 := NORTH + 8.0 - hh
	if r.position.y < y0 + hh:
		under.draw_texture_rect_region(tex.horizon, Rect2(r.position.x, y0, r.size.x, hh), Rect2(r.position.x / s, 0, r.size.x / s, hh / s))
		if r.position.y < y0:
			under.draw_texture_rect_region(tex.horizon, Rect2(r.position.x, r.position.y - 1.0, r.size.x, y0 - r.position.y + 2.0), Rect2(r.position.x / s, 1, r.size.x / s, 1))


func _wash(c: Color, a: float) -> void:
	wash = Color(c, maxf(a * 0.6, wash.a * 0.6))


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
	var f := _sheet("smoke", p, 7, 16.0, s * 0.42)
	f.self_modulate = Color(1, 1, 1, 0.8)
	f.fade = true
	f.reparent(under)
