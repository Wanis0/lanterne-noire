class_name Battle
extends Node2D
## Combat automatique vu de haut : nuées, frappes, sorts, boss.

signal boss_started
signal rare_ended(id: String, got: Array)      ## pièces gagnées, vide s'il s'est enfui
signal boss_ended(won: bool)
signal trial_ended(won: bool, reward: String)
signal floor_cleared(floor: int, reward: Array)
signal signed(id: String)            ## le personnage lance son pouvoir propre
signal colosse_ended(result: Dictionary)
signal chest_opened(got: Array, touched: bool)
signal lampion_pris(n: int, touche: bool)
signal loot(icon: String, text: String)

const HERO_ORIGIN := Vector2(100, 192)
## Hauteur des personnages, coiffe comprise.
const HERO_H := 94.0
const HERO_TALL := {"oni": 106.0, "selene": 110.0}
const PX := Actor.PX
const HERO_ANIMS := {"idle": 8, "run": 8, "attack": 6, "cast": 6}
const SIGN := "signature"          ## pouvoir propre au personnage
const NORTH := 40.0              ## limite du terrain, au pied de l'horizon
const SOUTH := 1100.0

var view := Rect2(0, 0, 390, 600)    ## zone dégagée, où l'on centre l'action
var full := Vector2(390, 844)        ## tout l'écran
var cam := Vector2(0, 560)
var shake := 0.0
var hero: Actor
var enemies: Array[Actor] = []
var boss: Actor
var boss_time := 0.0
var cooldowns := {}
var casting := ""
var last_cast := {}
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
var over := Node2D.new()             ## effets, devant tout le monde
var front := Node2D.new()            ## lanterne, pièces, barres de vie
var numbers := Fx.Numbers.new()     ## posés par main.gd, devant le héros
var night := ColorRect.new()
var night_mat := ShaderMaterial.new()
var halo := Sprite2D.new()
var halo_c := Color(1.0, 0.62, 0.22)  ## lueur de la lanterne
var add_mat := CanvasItemMaterial.new()
var glow_mat := ShaderMaterial.new()
var tex := {}
var trial_kind := ""                ## dernière épreuve tentée
var pet := Sprite2D.new()            ## la petite lanterne qui accompagne le héros
var compagnon := Ami.new(self)       ## celui qu'on a choisi, s'il y en a un
var pouvoirs := Pouvoirs.new(self)
var betes := Betes.new(self)
var mondes := Mondes.new(self)
var paysage := Paysage.new(self)
var sign_cd := 9.0                   ## recharge du pouvoir propre
var busy := 0.0                      ## le héros est tout à son pouvoir
var pause := 0.0                     ## répit entre deux étages de la tour
var buff := {"atk": 0.0, "vitesse": 0.0, "bouclier": 0.0, "or": 0.0}     ## secondes restantes
var classes := {}                    ## pouvoirs équipés par classe, relu à chaque image
var arc_t := 0.0
var boss_max := Data.BOSS_TIME       ## durée du combat en cours contre un gardien
var elite_t := 15.0                  ## avant la prochaine élite
var chest_t := 45.0                  ## avant le prochain coffre
var chest: Fx.Chest
var lampion_t := 25.0                ## avant le prochain lampion volant
var lampion: Fx.Lampion
var eclat := ""                      ## lanterne de fête portée, telle qu'elle est dessinée
var strikes := 0                     ## coups portés, pour la rune du météore
var soldat_t := 2.0                  ## avant le prochain soldat d'argile
var frenesie := {"n": 0, "t": 0.0}   ## ennemis vaincus d'affilée
var rune_t := {"sang": 0.0, "phenix": 0.0, "orage": 0.0, "tambour": 0.0}     ## repos des runes
var land := {}                       ## chapitre dont on voit le paysage


func _ready() -> void:
	for f: String in ["arc", "lame", "touffe", "glow", "spark", "piece", "circle", "circle_p", "talisman", "glyph_feu", "glyph_eau", "glyph_foudre", "glyph_ombre", "glyph_lune", "glyph_lames", "glyph_bois", "arc_b", "lame_b", "coffre", "enclume", "lampion"]:
		tex[f] = load("res://assets/fx/%s.png" % f)
	for f: String in Planches.T:
		tex[f] = load("res://assets/fx/%s.png" % f)
	Game.travelled.connect(_travel)
	glow_mat.shader = load("res://shaders/lueur.gdshader")
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add_child(world)
	actors.y_sort_enabled = true
	world.add_child(under)
	world.add_child(actors)
	halo.texture = tex.glow
	halo.material = glow_mat
	world.add_child(halo)
	world.add_child(over)
	world.add_child(front)
	night_mat.shader = load("res://shaders/night.gdshader")
	night.material = night_mat
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(night)
	world.move_child(night, actors.get_index() + 1)
	under.draw.connect(_draw_ground)
	front.draw.connect(_draw_front)
	hero = Actor.new()
	hero.setup(_look(), HERO_ORIGIN, HERO_ANIMS, 16.0)
	actors.add_child(hero)             # trié par profondeur avec les monstres
	hero.position = cam + Vector2(0, 26)
	hero.h = HERO_TALL.get(Game.skin, HERO_H)
	hero.sprite.scale = Vector2.ONE
	pet.texture = load("res://assets/sprites/lanterne_idle.png")
	pet.hframes = 8
	pet.scale = Vector2.ONE * PX
	pet.material = ShaderMaterial.new()
	(pet.material as ShaderMaterial).shader = Actor.MAT
	pet.position = hero.position
	front.add_child(pet)
	actors.add_child(compagnon)
	hero.unit = Game.hp_l()
	for id: String in Data.SPELLS:
		cooldowns[id] = 1.2 + 0.7 * cooldowns.size()
	_load_ground()


## Planches du héros selon son arme et sa tenue.
func _look() -> String: return "hero/%s/%d/%s" % [Game.weapon, Game.forme(Game.weapon), Game.skin]


func _load_ground() -> void:
	var g: String = Data.chapter(Game.trial_level.tour if Game.trial == "tour" else 5 * Game.week() if Game.trial == "colosse" else Game.stage).ground
	if Data.TRIALS.has(Game.trial):
		g = Data.TRIALS[Game.trial].ground
	tex.ground = load("res://assets/decor/sol_%s.png" % g)
	tex.horizon = load("res://assets/decor/horizon_%s.png" % g)
	for c: Dictionary in Data.CHAPTERS:
		if c.ground == g:
			land = c
	mondes.impacts.clear()
	paysage.change(g, 0 if Game.trial != "" else Data.monde_of(Game.stage))


func _travel() -> void:
	Game.trial = ""
	if Game.rare != "":                  # parti pendant le combat : il repassera
		Game.rare = ""
		Game.rare_t = Fiches.RARE_ATTENTE[0]
	if boss:
		boss.dead = true
		boss = null
	for e in alive():
		_kill(e, false)
	Game.guard = false
	_load_ground()
	_wash(Color("202030"), 0.8)


# ---------------------------------------------------------------- boucle
func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	clock += dt
	budget = 4
	arc_t -= dt
	for c: String in Data.CLASSES:
		classes[c] = Game.class_count(c)
	for k: String in buff:
		buff[k] = maxf(0.0, buff[k] - dt)
	for p in pending:
		p.t -= dt
	var ready := pending.filter(func(p: Dictionary) -> bool: return p.t <= 0.0)
	pending = pending.filter(func(p: Dictionary) -> bool: return p.t > 0.0)
	for p in ready:
		p.f.call()
	_update_spawns(dt)
	_update_surprises(dt)
	_update_hero(dt)
	compagnon.suit(dt)
	_update_enemies(dt)
	pouvoirs.suit(dt)
	betes.suit(dt)
	mondes.suit(dt)
	_update_seals(dt)
	_update_coins(dt)
	_update_camera(dt)
	# un gardien vite abattu ne change pas la musique ; un long combat, si
	Son.musique("gardien" if boss and boss_time < boss_max - 3.0 else str(land.ground))
	var spot := hero.position + Vector2(-32.0 * hero.facing, -54.0 + 3.0 * sin(clock * 2.6))
	pet.position = pet.position.lerp(spot, 1.0 - exp(-7.0 * dt))
	pet.flip_h = hero.facing < 0.0
	pet.frame = int(clock * 9.0) % 8
	if Game.lampe != eclat:
		eclat = Game.lampe
		Fetes.habille(pet.material, eclat)
	halo_c = Color(1.0, 0.62, 0.22) if eclat == "" else Fetes.lampe(eclat).color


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
	if pause > 0.0:
		pause -= dt
		return
	if Game.trial != "" or (not Game.farming and Game.kills >= Game.kills_need()):
		_start_boss()
		return
	spawn_t -= dt
	var n := alive().size()
	if n < 8:
		spawn_t = minf(spawn_t, 0.15)
	if spawn_t <= 0.0 and n < Data.MAX_ENEMIES:
		spawn_t = 1.0
		for i in randi_range(2, 4):
			_spawn(_pick(), randf() * TAU)
		if elite_t <= 0.0 and Game.stage >= Data.ELITE_STAGE:
			var or_ := Game.fete_regle("renard")
			elite_t = randf_range(18.0, 30.0) * (0.5 if or_ else 1.0)
			crown(_spawn(_pick(), randf() * TAU), "dore" if or_ and randf() < 0.5 else Data.ELITES.keys().pick_random())


# ---------------------------------------------------------------- élites et coffres
## Fait d'un monstre ordinaire une élite.
func crown(e: Actor, t: String) -> void:
	var d: Dictionary = Data.ELITES[t]
	e.elite(t, d.color)
	e.hp_max *= d.hp
	e.hp = e.hp_max
	e.speed *= d.speed
	e.cool = 2.0
	if t == "dore":
		e.life = Data.DORE_TIME
	e.hurt_t = 9999.0                    # sa barre reste affichée


func _update_surprises(dt: float) -> void:
	for k: String in rune_t:
		rune_t[k] = maxf(0.0, rune_t[k] - dt)
	if rune_t.orage <= 0.0 and Game.rune("orage") > 0.0 and respawn <= 0.0 and not alive().is_empty():
		rune_t.orage = 4.0
		pouvoirs._foudroie(hero.position, Game.rune("orage"))
	if soldat_t <= 0.0 and Game.parure("tombeau") > 0.0 and respawn <= 0.0 and not alive().is_empty():
		soldat_t = 5.0
		_soldat(_nearest().position)
	soldat_t -= dt
	frenesie.t -= dt
	if frenesie.t <= 0.0:
		frenesie.n = 0
	if is_instance_valid(chest) and chest.open == 0.0 and chest.t > Data.CHEST_TIME:
		open_chest(false)
	if is_instance_valid(lampion) and lampion.pris == 0.0 and lampion.t > Fetes.VOL:
		prend_lampion(false)
	if boss or Game.trial != "" or respawn > 0.0:
		return
	if Game.stage >= Fiches.RARE_STAGE:
		Game.rare_t -= dt * (3.0 if Game.fete_regle("jade") else 1.0)
		if Game.rare_t <= 0.0:
			Game.rare = land.ground
			_start_boss()
			return
	if Game.fete_on() and not is_instance_valid(lampion):
		lampion_t -= dt * (3.0 if Game.fete_regle("rouge") else 1.0)
		if lampion_t <= 0.0:
			lampion_t = randf_range(Fetes.ATTENTE[0], Fetes.ATTENTE[1])
			lance_lampion()
	elite_t -= dt
	chest_t -= dt
	if chest_t <= 0.0 and not is_instance_valid(chest):
		chest_t = randf_range(70.0, 110.0)
		drop_chest(hero.position + Vector2(randf_range(60, 120) * (1.0 if randf() < 0.5 else -1.0), randf_range(-60, 90)))


func drop_chest(p: Vector2) -> void:
	chest = Fx.Chest.new()
	chest.tx = tex.coffre
	chest.position = Vector2(p.x, clampf(p.y, NORTH + 30.0, SOUTH)).round()
	actors.add_child(chest)
	after(0.27, func() -> void:
		Son.joue("impact")
		if is_instance_valid(chest):
			_tuft(chest.position, 5))


func open_chest(touched: bool) -> void:
	if not is_instance_valid(chest) or chest.open > 0.0:
		return
	chest.open = 0.01
	Son.joue("recompense")
	Son.vibre(60, 0.5)
	var p := chest.position + Vector2(0, -24)
	_sheet("burst_feu", p + Vector2(0, 40), 24.0)
	_pop("glow", p, Color("ffd23a"), 0.4, 2.6, 0.6)
	for i in 6:
		_spark(p + Vector2(randf_range(-30, 30), randf_range(-30, 16)), Color("ffe88a"))
	chest_opened.emit(Game.open_chest(touched), touched)


## Un lampion de fête traverse l'écran ; on le touche, ou il laisse un peu moins en partant.
func lance_lampion() -> void:
	lampion = Fx.Lampion.new()
	lampion.b = self
	lampion.sens = 1.0 if randf() < 0.5 else -1.0
	lampion.haut = randf_range(-150.0, -70.0)
	front.add_child(lampion)


func prend_lampion(touche: bool) -> void:
	if not is_instance_valid(lampion) or lampion.pris > 0.0:
		return
	lampion.pris = 0.01
	var n: float = Fetes.GAIN["vole" if touche else "echappe"]
	if touche:
		Son.joue("recompense")
		Son.vibre(60, 0.5)
		for i in 7:
			_spark(lampion.position + Vector2(randf_range(-34, 34), randf_range(-34, 24)), [Color("ffd23a"), Color("ff7a4a"), Color("fff4bc")].pick_random())
	_pop("glow", lampion.position, Color("ff9a3a"), 0.4, 2.2 if touche else 1.0, 0.5)
	Game.ramasse(n)
	lampion_pris.emit(int(n), touche)


## Le doigt touche le combat en p (écran). Vrai s'il y avait un lampion ou un coffre dessous.
func tap(p: Vector2) -> bool:
	if is_instance_valid(lampion) and lampion.pris == 0.0 and p.distance_to(world.position + lampion.position) < 40.0:
		prend_lampion(true)
		return true
	if not is_instance_valid(chest) or chest.open > 0.0 or p.distance_to(world.position + chest.position + Vector2(0, -20)) > 40.0:
		return false
	open_chest(true)
	return true


## Le monstre doré s'échappe, le guérisseur soigne ses voisins. Vrai si le monstre a fini de bouger.
func _elite_acts(e: Actor, dt: float) -> bool:
	if e.trait_ == "soigneur":
		var k := int(e.time / 2.5)
		if int((e.time - dt) / 2.5) != k:
			_pop("circle_p", e.position + Vector2(0, -8), Color("84f06a"), 0.3, 1.6, 0.6, 2.0)
			for o in alive():
				if o.position.distance_to(e.position) < 150.0 and o.hp < o.hp_max:
					o.hp = minf(o.hp_max, o.hp + 0.2 * o.hp_max)
					_pop("glow", o.position + Vector2(0, -o.h * 0.5), Color(0.4, 1.0, 0.5), 0.3, 0.9, 0.4)
	if e.trait_ != "dore":
		return false
	e.life -= dt
	if e.life <= 0.0:
		_kill(e, false)
		return true
	var v := e.position - hero.position
	if v.length() < 230.0:
		var d := (v.normalized() + Vector2(0.0, 0.8 if e.position.y < NORTH + 60.0 else -0.8 if e.position.y > SOUTH - 60.0 else 0.0)).normalized()
		e.position += d * e.speed * dt
		e.position.y = clampf(e.position.y, NORTH, SOUTH)
		e.face(d.x * 10.0)
		e.play("walk", 14.0)
		if int(clock * 8.0) != int((clock - dt) * 8.0):
			_spark(e.position + Vector2(randf_range(-14, 14), -randf_range(4, e.h)), Color("ffe88a"))
	else:
		e.play("walk", 5.0)
	return true


func _pick() -> String:
	return Data.chapter(Game.stage).mobs.pick_random()


func _spawn(k: String, angle: float) -> Actor:
	var d: Dictionary = Data.ENEMIES[k]
	var r := view.size.min(Vector2(560, 640)) * 0.5 + Vector2(50, 40)
	return _place(k, cam + Vector2(cos(angle), sin(angle)) * r * randf_range(0.75, 1.1), 1.0, d.hp)


func _place(k: String, p: Vector2, size: float, hp: float) -> Actor:
	var d: Dictionary = Data.ENEMIES[k]
	var e := Actor.new()
	e.size = size
	e.speed = d.speed * (1.0 if size == 1.0 else 0.75)
	e.setup(k, d.origin, Data.ENEMY_ANIMS, d.shadow)
	_dress(e)
	e.position = Vector2(p.x, clampf(p.y, NORTH, SOUTH))
	e.unit = Game.foe_hp_l()
	e.hp_max = hp
	e.hp = e.hp_max
	e.time = randf()
	e.modulate.a = 0.0
	e.create_tween().tween_property(e, "modulate:a", 1.0, 0.35)
	actors.add_child(e)
	enemies.append(e)
	mondes.arrive(e)
	return e


## Planches et mesures d'un monstre : dessin d'origine en pixels fins, ou chibi en gros pixels.
func _dress(e: Actor) -> void:
	var k := e.kind
	var d: Dictionary = Data.ENEMIES[k]
	var giant := e.size > 1.0
	var larger := 1.0
	if not Game.options.chibi:
		# un gardien ou un roi d'origine est doublé : ses pixels rejoignent ceux du décor
		var n := 3.0 if e.colosse else 2.0 if giant or d.hp > 9.0 else 1.0
		e.skin("fin_" + k, Data.ENEMY_ANIMS)
		e.origin = Fins.T[k][0]
		e.sprite.scale = Vector2.ONE * n
		e.h = Fins.T[k][1] * n
		e.origin.y += roundf(d.get("vol", 0.0) / n)
		larger = 1.45 if n == 1.0 else 1.7 if e.colosse else 1.2
	else:
		e.skin(k + ("_g" if giant else ""), Data.ENEMY_ANIMS)
		e.origin = d.geant if giant else d.origin
		e.sprite.scale = Vector2.ONE * PX
		e.h = d.h * e.size
		e.origin.y += roundf(d.get("vol", 0.0) * 0.6 / PX)
	e.kind = k
	e.shadow = d.shadow * larger
	e.reach = d.reach * (1.0 + (e.size - 1.0) * 0.7) * larger
	e.queue_redraw()


## Le réglage des monstres vient de changer.
func restyle() -> void:
	for e in enemies:
		if not e.dead:
			_dress(e)


func _start_boss() -> void:
	for e in alive():
		_kill(e, false)
	var giant := Game.trial == "colosse"
	var rare: Dictionary = Fiches.RARES.get(Game.rare, {})
	var k: String = rare.kind if not rare.is_empty() else Game.colosse_kind() if giant else Data.TRIALS[Game.trial].boss if Data.TRIALS.has(Game.trial) else Data.guardian(Game.trial_level.tour if Game.trial == "tour" else Game.stage)
	var big: bool = Data.ENEMIES[k].hp > 9.0
	# le combat se joue au pied de l'horizon
	hero.position.y = minf(hero.position.y, NORTH + 330.0)
	var side := -1.0 if randf() < 0.5 else 1.0
	boss = _place(k, Vector2(hero.position.x + 150.0 * side, maxf(NORTH + 90.0, hero.position.y - 130.0)), 1.0 if big else Data.GIANT, Fiches.RARE_HP if not rare.is_empty() else Data.ENEMIES[k].hp if big else Data.GIANT_HP)
	boss.boss = true
	boss.cool = 1.5
	if giant:
		boss.colosse = true
		boss.elite("", Data.CLASSES[Game.colosse_fear()].color)
		boss.mat.set_shader_parameter("elite", 0.3)
		_dress(boss)
	if not rare.is_empty():
		Fiches.habille(boss.mat, Game.rare)
	boss_max = Data.COLOSSE_TIME if giant else Fiches.RARE_TIME if not rare.is_empty() else Data.BOSS_TIME
	boss_time = boss_max
	if Game.team_boss >= 0:
		Game.guard = true
	if Game.rune("aube") > 0.0:
		for id: String in Game.loadout:
			if id != "":
				cooldowns[id] = 0.0
		buff.atk = maxf(buff.atk, Game.rune("aube"))
	shake = 7.0
	_wash(Color("30101c"), 0.9)
	_smoke(boss.position + Vector2(0, -40), 2.0)
	Son.joue("gardien")
	Son.vibre(180, 0.7)
	boss_started.emit()


func _boss_failed() -> void:
	if not hero.dead:
		Son.joue("echec")
	if boss:
		var b := boss
		boss = null
		b.dead = true
		_smoke(b.position + Vector2(0, -50), 1.6)
	Game.guard = false
	if Game.rare != "":                  # il reviendra : rien n'est perdu
		var id := Game.rare
		Game.rare = ""
		Game.rare_t = Fiches.RARE_ATTENTE[0]
		Game.changed.emit()
		rare_ended.emit(id, [])
		return
	if Game.trial == "colosse":
		var r := Game.end_colosse()
		_load_ground()
		colosse_ended.emit(r)
		return
	if Game.trial != "":
		if Game.trial != "tour":
			Game.tries[Game.trial] -= 1
		Game.trial = ""
		_load_ground()
		Game.changed.emit()
		trial_ended.emit(false, "")
		return
	Game.farming = true
	Game.kills = 0
	Game.changed.emit()
	boss_ended.emit(false)


## Percée : colonne de lumière autour du héros.
func celebrate() -> void:
	Son.joue("percee")
	Son.vibre(350, 1.0)
	_wash(Color("ffb040"), 0.8)
	shake = 6.0
	_sheet("colonne", hero.position, 15.0).reparent(hero)
	_pop("circle", hero.position, Color(1.0, 0.75, 0.3), 0.2, 1.0, 0.9, 3.0).reparent(hero)
	_pop("glow", hero.position + Vector2(0, -20), Color(1.0, 0.7, 0.25), 0.5, 3.4, 1.1)


func start_trial(id: String) -> void:
	if boss or respawn > 0.0 or not Game.can_enter(id):
		return
	for e in alive():
		_kill(e, false)
	Game.trial = id
	Game.bars = 0
	trial_kind = id
	_load_ground()


func flee() -> void:
	if boss and not boss.dead:
		_boss_failed()


func retry_boss() -> void:
	if boss or respawn > 0.0:
		return
	Game.farming = false
	Game.kills = Game.kills_need()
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
	if hero.kind != _look():
		hero.skin(_look(), HERO_ANIMS)
		hero.h = HERO_TALL.get(Game.skin, HERO_H)
		_pop("circle_p", hero.position + Vector2(0, -18), Color(1.0, 0.8, 0.3), 0.3, 1.0, 0.5, 5.0)
	hero.tick(dt)
	hero.rush = false
	hero.cool -= dt
	hero.position.y = clampf(hero.position.y, NORTH, SOUTH)
	# la vie est une fraction : quand le maximum monte, le gain est offert
	var u := Game.hp_l()
	if u > hero.unit and respawn <= 0.0:
		hero.hp = 1.0 - (1.0 - hero.hp) * pow(10.0, hero.unit - u)
	hero.unit = u
	if respawn > 0.0:
		respawn -= dt
		if respawn <= 0.0:
			hero.dead = false
			hero.dying = 0.0
			hero.mat.set_shader_parameter("dissolve", 0.0)
			hero.hp = hero.hp_max
			hero.queue_redraw()
			_sheet("colonne", hero.position, 18.0)
			Son.joue("retour")
		return
	hero.hp = minf(hero.hp_max, hero.hp + hero.hp_max * Game.recovery() * dt)
	for id: String in cooldowns:
		cooldowns[id] = maxf(0.0, cooldowns[id] - dt)
	sign_cd = maxf(0.0, sign_cd - dt)
	if busy > 0.0:
		busy -= dt
		return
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
	if v.length() < 270.0 and Game.auto and sign_cd <= 0.0 and Game.defi != "muet" and (boss or alive().size() > 4):
		_cast(SIGN)
		return
	if v.length() < 270.0 and Game.auto:
		# la technique prête depuis le plus longtemps passe d'abord
		var next := ""
		for id: String in Game.loadout:
			if Game.usable(id) and cooldowns[id] <= 0.0 and (next == "" or last_cast.get(id, -9.0) < last_cast.get(next, -9.0)):
				next = id
		if next != "":
			_cast(next)
			return
	hero.face(v.x)
	var reach: float = Data.WEAPONS[Game.weapon].reach + (target.shadow * target.size - 20.0) * 0.6
	if v.length() > reach:
		var fast := v.length() > reach + 18.0
		hero.rush = fast
		hero.position += v.normalized() * (390.0 if fast else 150.0) * dt
		hero.play("run", 20.0 if fast else 13.0)
		if fast and int(clock * 30.0) != int((clock - dt) * 30.0):
			_ghost()
			_tuft(hero.position, 1)
	elif hero.cool <= 0.0:
		var speed: float = Game.attack_speed() * (2.0 if buff.vitesse > 0.0 else 1.0) * (1.0 + frenesie.n * Game.parure("bambous"))
		hero.cool = 1.0 / speed
		hero.play("attack", maxf(15.0, 6.5 * speed), false, true)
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
	var side := hero.facing * (-1.0 if spin and combo == 1 else 1.0)
	var c := _sheet("tour" if spin and Game.weapon == "jian" else w.get("fx", "coup_" + Game.weapon), hero.position + (Vector2.ZERO if spin else Vector2(0, dir.y * 14.0)), 30.0)
	c.flip_h = side < 0.0
	var f := Game.forme(Game.weapon)
	c.modulate = Color.WHITE.lerp(Data.FORMES[f - 1].color, 0.75)      # le coup prend la couleur de l'arme
	if w.has("ligne"):                       # la lance pointe vers sa cible
		c.flip_h = dir.x < 0.0
		c.pivot.y = 19.0                      # tourne autour de la main, pas des pieds
		c.position = hero.position + Vector2(0, -32)
		c.rotation = dir.angle() if dir.x >= 0.0 else wrapf(dir.angle() - PI, -PI, PI)
		spin = false
	Son.joue("coup_" + Game.weapon)
	for e in alive():
		var d := e.position - hero.position
		var r: float = w.reach + (24.0 if spin else 19.0) + maxf(0.0, e.shadow * e.size - 20.0) * 0.7
		var touche := d.length() < r and (spin or d.normalized().dot(dir) > 0.1)
		if w.has("ligne") and not touche:
			touche = d.dot(dir) > 0.0 and d.dot(dir) < w.ligne and absf(d.dot(dir.orthogonal())) < 20.0 + e.shadow * e.size * 0.4
		if touche:
			var recul: Vector2 = -d.limit_length(55.0) if w.has("tire") else (d.normalized() if w.has("recul") else dir) * (70.0 if spin else 45.0) * w.get("recul", 1.0)
			hurt(e, w.power * (1.6 if combo == 0 else 1.0), Color.WHITE, recul)
			if Game.parure("braises") > 0.0:
				e.brule = 3.0
	_tuft(hero.position + dir * 16.0, 3)
	strikes += 1
	mondes.coup(dir)
	if Game.rune("meteore") > 0.0 and strikes % 12 == 0:
		_meteor(_targets(1)[0], {"power": Game.rune("meteore")})
	if combo == 0:
		shake = maxf(shake, 2.0 * w.size)
		if w.has("choc"):
			_sheet("seisme", hero.position + dir * 30.0, 26.0, 0.5)
			_area(hero.position + dir * 30.0, 84.0, w.choc, Color("7af0f0"), 40.0)
		if w.has("onde"):
			_moon(dir, w.onde, 0.34, "arc_b", Color("c8d4ff"), false)
		if f >= 4:
			var p := (target.position if target and not target.dead else hero.position + dir * 50.0)
			_sheet("burst_feu", p + Vector2(0, 24), 26.0)
			_area(p, 70.0, 0.7 * w.power, Color("ff9a3a"), 30.0)
		if f >= 5:
			_moon(dir, 0.9 * w.power, 0.34, "arc_b", Color("ffe07a"), false)
		if Game.rune("fracas") > 0.0:
			_sheet("seisme", hero.position, 26.0, 0.5)
			_area(hero.position, 96.0, Game.rune("fracas"), Color("e0b080"), 50.0)


## Garde d'argile : un soldat se dresse, frappe devant lui et retombe en poussière.
func _soldat(p: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = load("res://assets/sprites/fin_terracotta_attack.png")
	s.hframes = Data.ENEMY_ANIMS.attack
	s.centered = false
	s.flip_h = p.x < hero.position.x
	var pied: Vector2 = Fins.T.terracotta[0]
	s.offset = -pied if not s.flip_h else Vector2(pied.x - s.texture.get_width() / float(s.hframes), -pied.y)
	s.position = p + Vector2(40.0 if s.flip_h else -40.0, 2.0)
	s.modulate = Color(0.75, 1.0, 0.85, 0.0)
	actors.add_child(s)
	_smoke(s.position, 0.7)
	var t := s.create_tween()
	t.tween_property(s, "modulate:a", 0.92, 0.15)
	t.tween_property(s, "frame", s.hframes - 1, 0.45)
	t.tween_property(s, "modulate:a", 0.0, 0.35)
	t.tween_callback(s.queue_free)
	after(0.4, func() -> void:
		Son.joue("impact")
		_sheet("seisme", p, 26.0, 0.5)
		_area(p, 54.0, Game.parure("tombeau"), Fiches.RARES.tombeau.color, 60.0))


## Brins d'herbe arrachés par la course et les coups.
func _tuft(p: Vector2, n: int) -> void:
	for i in n:
		var f := Fx.Leaf.new()
		f.texture = tex.touffe
		f.scale = Vector2.ONE * PX
		f.hframes = 4
		f.frame = randi() % 4
		f.position = p + Vector2(randf_range(-10, 10), randf_range(-5, 3))
		f.vel = Vector2(randf_range(-46, 46), randf_range(-95, -45))
		f.modulate = (land.herbe as Color).darkened(randf_range(0.0, 0.3))
		under.add_child(f)


# ---------------------------------------------------------------- sorts
func can_cast() -> bool: return casting == "" and busy <= 0.0 and respawn <= 0.0 and not alive().is_empty()


func cast_by_hand(id: String) -> void:
	if can_cast() and (sign_cd <= 0.0 and Game.defi != "muet" if id == SIGN else Game.usable(id) and cooldowns[id] <= 0.0):
		_cast(id)


func _cast(id: String) -> void:
	casting = id
	var own := id == SIGN
	if own:
		sign_cd = Game.signature_cd()
		Game.count("sign")
		Son.joue("signature")
		Son.vibre(60, 0.5)
		signed.emit(Game.skin)
	else:
		cooldowns[id] = Game.cooldown(id)
		if randf() < Game.parure("temple"):
			cooldowns[id] = 0.4
			_pop("circle_p", hero.position + Vector2(0, -30), Fiches.RARES.temple.color, 0.4, 1.2, 0.4, 4.0)
		last_cast[id] = clock
		Game.count("cast")
		Son.joue("incantation")
	hero.play("cast", 14.0, false, true)
	var c: Color = Data.SIGNATURES[Game.skin].color if own else Data.tint(id)
	var head := hero.position + Vector2(0, -80)
	if not own:
		var g := _pop("glyph_" + Data.CLASSES[Data.SPELLS[id].cl].glyph, head, c.lerp(Color.WHITE, 0.55), 0.4, 1.0, 0.95, 0.0, false)
		g.hold = 0.55
		g.rise = 6.0
	_pop("circle", hero.position, c, 0.2, 1.4 if own else 1.0, 0.9, 3.0).reparent(under)
	_pop("glow", head, Color(c, 0.8), 0.3, 2.0 if own else 1.2, 0.8)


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


func _area(p: Vector2, r: float, power: float, c: Color, push := 0.0, freeze := 0.0, tient := 0.0) -> void:
	for e in alive():
		var d := e.position - p
		if d.length() < r + (30.0 if e.boss else 0.0):
			if freeze > 0.0 and not e.boss:
				e.frozen = maxf(e.frozen, freeze)
			if tient > 0.0 and not e.boss:
				e.tenu = maxf(e.tenu, tient)
			hurt(e, power, c, d.normalized() * push, true)


func _release(id: String, again := false) -> void:
	if id == SIGN:
		pouvoirs.signature(Game.skin, Game.signature_mult())
		return
	var s := Data.SPELLS[id].duplicate() as Dictionary
	s.power *= Game.skill_mult(id)
	if not again and randf() < Game.rune("echo"):
		after(0.55, func() -> void:
			if respawn <= 0.0:
				_pop("circle_p", hero.position + Vector2(0, -18), Data.RUNES.echo.color, 0.3, 1.1, 0.4, 5.0)
				_release(id, true))
	match id:
		"feu":
			_wash(Color("ff5a10"), 0.42)
			for i in 9:
				after(i * 0.12, func() -> void: _meteor(_targets(1)[0] + Vector2(randf_range(-12, 12), randf_range(-8, 8)), s))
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
				after(i * 0.11, func() -> void:
					var p := _targets(1)[0]
					_pop("glow", p + Vector2(0, -8), Color(1.0, 0.85, 0.3), 0.4, 1.3, 0.3)
					Son.joue("foudre")
					_sheet("eclair", p, 26.0).flip_h = randf() < 0.5
					shake = maxf(shake, 3.0)
					_area(p, 30.0, s.power, Color("ffe14a"), 40.0))
		"eau":
			_wash(Color("20b8ff"), 0.55)
			Son.joue("glace")
			_glace(s.power)
		"ombre":
			_wash(Color("a01ee6"), 0.5)
			Son.joue("ombre")
			var ps := _targets(4)
			ps.append(hero.position)
			for i in ps.size():
				var big := i == ps.size() - 1
				after(i * 0.10, func() -> void: _seal(ps[i], 120.0 if big else 62.0))
		_:
			pouvoirs.lance(id, s.power)


## Croissant de lumière qui file et tranche tout sur son passage.
func _moon(d: Vector2, power: float, k: float, t := "arc", tint := Color.WHITE, fort := true) -> void:
	if fort:
		Son.joue("lune")
	var m := Fx.Sheet.new()
	m.texture = tex[t]
	m.modulate = tint
	m.position = hero.position + Vector2(0, -18)
	m.rotation = d.angle()
	m.scale = Vector2.ONE * k * PX
	m.vel = d * 430.0
	m.loop = true
	m.life = 0.75
	m.material = add_mat if t == "arc" else null     # teinté : couleur pleine
	over.add_child(m)
	m.create_tween().tween_property(m, "scale", Vector2(1.2, 1.65) * k * PX, 0.7)
	m.create_tween().tween_property(m, "modulate:a", 0.0, 0.25).set_delay(0.5)
	if fort:
		shake = maxf(shake, 5.0)
	var hit := {}
	for i in 10:
		after(i * 0.07, func() -> void:
			var c := hero.position + d * (30.0 + i * 30.0)
			for e in alive():
				var v := e.position - c
				if not hit.has(e) and absf(v.dot(d)) < 46.0 and absf(v.dot(d.orthogonal())) < 125.0 * k + (40.0 if e.boss else 0.0):
					hit[e] = true
					hurt(e, power, Color("ffd76a") if t == "arc" else tint, d * 120.0, true)
					_spark(e.position + Vector2(0, -20), Color(1.0, 0.85, 0.4), 1.6))


func _blade(p: Vector2, power: float, tint := Color.WHITE) -> void:
	var own := tint != Color.WHITE
	var b := Fx.Sheet.new()
	b.texture = tex.lame_b if own else tex.lame
	b.modulate = tint
	b.scale = Vector2.ONE * PX
	b.position = p + Vector2(95, -235)
	b.vel = Vector2(-95, 235) / 0.22
	b.loop = true
	b.life = 0.20
	b.material = add_mat
	over.add_child(b)
	after(0.10, Son.joue.bind("lame"))          # le tintement tombe avec la lame
	after(0.20, func() -> void:
		var s := Sprite2D.new()
		s.texture = tex.lame_b if own else tex.lame
		s.modulate = tint
		s.scale = Vector2.ONE * PX
		s.position = p + Vector2(12, -34)
		s.material = add_mat
		over.add_child(s)
		var t := s.create_tween()
		t.tween_property(s, "modulate:a", 0.0, 0.55).set_delay(0.12)
		t.tween_callback(s.queue_free)
		_pop("glow", p, tint if own else Color(0.25, 0.55, 1.0), 0.3, 1.0, 0.35)
		_spark(p + Vector2(0, -4), Color(0.75, 0.9, 1.0), 1.3)
		shake = maxf(shake, 2.0)
		_area(p, 34.0, power, tint if own else Color("9ccaff"), 30.0))


## Le météore tombe d'en haut ; il touche le sol à la sixième image de sa planche.
func _meteor(p: Vector2, s: Dictionary) -> void:
	_sheet("meteore", p, 22.0).flip_h = randf() < 0.5
	after(6.0 / 22.0, func() -> void:
		Son.joue("feu")
		_pop("glow", p + Vector2(0, -20), Color(1.0, 0.5, 0.12), 0.8, 2.2, 0.4)
		shake = maxf(shake, 3.5)
		_area(p, 54.0, s.power, Color("ffb030"), 70.0))


## Glace : une couronne de pics jaillit du héros, puis des vagues de lances courent de chaque côté.
func _glace(power: float) -> void:
	var o := hero.position
	_sheet("nova", o, 20.0)
	_pop("glow", o + Vector2(0, -20), Color(0.35, 0.8, 1.0), 0.6, 3.4, 0.7)
	var n := 0
	for y: float in [-86.0, 0.0, 84.0]:
		for side: float in [-1.0, 1.0]:
			n += 1
			after(0.28 + n * 0.07, func() -> void:
				var w := _sheet("pics", o + Vector2(side * (30.0 if y == 0.0 else 4.0), y + randf_range(-12, 12)), 22.0)
				w.flip_h = side < 0.0
				shake = maxf(shake, 3.0))
	for ring in 3:
		after(0.12 + ring * 0.2, func() -> void:
			shake = maxf(shake, 4.0)
			for e in alive():
				var d := (e.position - o).length()
				if (d >= ring * 62.0 and d < (ring + 1) * 66.0) or (e.boss and ring == 1):
					e.frozen = 0.0 if e.boss else 1.7
					hurt(e, power, Color("a6ecff"), Vector2.ZERO, true)
					_sheet("flocons", e.position + Vector2(0, 40), 20.0))


## Sceau : cercle de runes au sol ; le grand s'ouvre sur un trou noir. Il attire, blesse, puis éclate.
func _seal(p: Vector2, r: float) -> void:
	var big := r > 80.0
	var s := _sheet("sceau", p, 14.0, 2.0 if big else 1.0)
	s.loop = true
	s.life = 2.5
	s.reparent(under)
	_pop("glow", p, Color(0.6, 0.1, 0.95, 0.8), 0.4, r * 0.04, 2.4)
	if big:
		var h := _sheet("trou", p + Vector2(0, -40), 20.0)
		h.loop = true
		h.life = 2.3
	for k in 6 if big else 1:
		var t := Sprite2D.new()
		t.texture = tex.talisman
		t.scale = Vector2.ONE * PX
		over.add_child(t)
		seals.append({"s": t, "p": p, "a": TAU * k / 6.0, "r": r * 0.92 if big else 0.0, "t": 0.0})
	for k in 7:
		after(0.35 + k * 0.28, func() -> void:
			_area(p, r, Data.SPELLS.ombre.power * Game.skill_mult("ombre"), Color("f07aff"))
			for e in alive():
				if e.position.distance_to(p) < r * 1.5 and not e.boss:
					e.knock += (p - e.position).limit_length(36.0)
			if k == 6 or (k == 2 and not big):
				_sheet("burst_ombre", p + Vector2(0, 20), 22.0))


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
## art : le coup vient d'un pouvoir, les effets de classe s'y ajoutent.
func hurt(e: Actor, power: float, c: Color, push: Vector2, art := false) -> void:
	if e.dead or mondes.encaisse(e):
		return
	var crit := randf() < Game.crit_chance()
	power *= randf_range(0.9, 1.1) * (Game.crit_power() if crit else 1.0) * (1.5 if buff.atk > 0.0 else 1.0)
	if e.boss:
		power *= 1.0 + Game.boost("boss") + (Data.COLOSSE_WEAK * classes.get(Game.colosse_fear(), 0) if e.colosse else 0.0)
	if e.boss or e.trait_ != "":
		power *= 1.0 + Game.rune("geant")
	if crit and rune_t.sang <= 0.0 and Game.rune("sang") > 0.0 and respawn <= 0.0:
		rune_t.sang = 0.1
		hero.hp = minf(hero.hp_max, hero.hp + Game.rune("sang") * hero.hp_max)
	if e.frozen > 0.0 and classes.givre > 2:
		power *= 1.5
	var v := Game.attack_l() + Big.of(power)
	Game.record(v)
	e.hp -= Big.val(minf(v - e.unit, 300.0)) * (0.2 if e.pierre > 0.0 else 1.0)
	e.hit_flash()
	if art and classes.feu > 2:
		e.brule = 3.0
	if art and classes.givre > 2 and not e.boss and randf() < 0.25:
		e.frozen = maxf(e.frozen, 1.0)
	if classes.ombre > 2 and not e.boss and e.hp > 0.0 and e.hp < e.hp_max * 0.2:
		e.hp = 0.0
		_pop("glow", e.position + Vector2(0, -e.h * 0.5), Color(0.7, 0.2, 1.0), 0.3, 1.2, 0.3)
	if crit:
		mondes.critique(e.position)
	if crit and classes.foudre > 2 and arc_t <= 0.0:
		_chain(e)
	if not e.boss:
		e.knock += push
	var at := e.position + Vector2(randf_range(-0.22, 0.22) * e.h, -e.h * randf_range(0.35, 0.6))
	if budget > 0:
		budget -= 1
		Son.joue("critique" if crit else "impact")
		_sheet("critique" if crit else "impact", at + Vector2(0, 52 if crit else 40), 32.0).flip_h = e.position.x < hero.position.x
		_pop("glow", at, Color(1.0, 0.62, 0.2, 0.9 if crit else 0.55), 0.2, 0.8 if crit else 0.5, 0.18)
	if Game.options.chiffres:
		# un ennemi collé au héros : son chiffre passe au-dessus, pas sur le visage
		if absf(at.x - hero.position.x) < 44.0 and at.y > hero.position.y - 84.0 and at.y < hero.position.y + 24.0:
			at = Vector2(at.x, hero.position.y - randf_range(84.0, 112.0))
		numbers.add(at + Vector2(0, -12), _amount(v), c, crit)
	if e.hp <= 0.0:
		if e.colosse:
			_break_bar(e)
		else:
			_kill(e, true)


## Une barre du colosse cède : la suivante est plus dure, et ce qui dépasse l'entame.
func _break_bar(e: Actor) -> void:
	while e.hp <= 0.0:
		var over := -e.hp
		Game.bars += 1
		var u := e.unit
		e.unit = Game.foe_hp_l()
		e.hp = e.hp_max - over * pow(10.0, u - e.unit)
	shake = maxf(shake, 6.0)
	Son.joue("lettre")
	var p := e.position + Vector2(0, -e.h * 0.5)
	_sheet("burst_ombre", p + Vector2(randf_range(-40, 40), 40), 22.0)
	_pop("circle", e.position, Data.CLASSES[Game.colosse_fear()].color, 0.4, 2.0, 0.5, 2.0)


## Foudre x3 : un critique saute sur l'ennemi le plus proche.
func _chain(e: Actor) -> void:
	arc_t = 0.16
	var o: Actor = null
	for a in alive():
		if a != e and a.position.distance_to(e.position) < (o.position.distance_to(e.position) if o else 170.0):
			o = a
	if o == null:
		return
	var l := Fx.Bolt.new()
	l.a = e.position + Vector2(0, -e.h * 0.5)
	l.b = o.position + Vector2(0, -o.h * 0.5)
	over.add_child(l)
	hurt(o, 1.2, Color("ffe14a"), Vector2.ZERO)


## Les petits montants s'arrondissent au-dessus : jamais de « 0 ».
func _amount(l: float) -> String: return Big.text(l if l > 3.0 else Big.of(ceilf(Big.val(l))))


func _kill(e: Actor, reward: bool) -> void:
	e.dead = true
	var mid := e.position + Vector2(0, -e.h * 0.45)
	_smoke(mid, 1.8 if e.boss else 0.7)
	_tuft(e.position, 4 if reward else 0)
	if not reward:
		return
	Son.joue("mort")
	if e.copie:                          # un soldat relevé, une moitié de poupée
		return
	betes.tombe(e)
	mondes.tombe(e)
	if Game.rune("hate") > 0.0:
		for id: String in cooldowns:
			cooldowns[id] = maxf(0.0, cooldowns[id] - Game.rune("hate"))
	var rich := 1.0
	if not e.boss and randf() < Game.rune("moisson"):
		rich = 10.0
		_pop("glow", mid, Color("ffd23a"), 0.3, 1.6, 0.4)
	if e.trait_ != "":
		rich *= Data.ELITES[e.trait_].or
		_elite_falls(e)
	var g := Big.ZERO if Game.trial != "" else Game.foe_gold_l() + (Big.of(12.0) if e.boss else 0.0) + (Big.of(3.0) if buff.or > 0.0 else 0.0) + Big.of(rich)
	var n := 18 if e.boss else 10 if rich > 1.0 else 3
	for i in n:
		coins.append({"p": e.position, "from": e.position, "z": 12.0, "v": Vector2.from_angle(randf() * TAU) * randf_range(20, 90 if e.boss else 55), "vz": randf_range(70, 130), "t": 0.0, "g": g - Big.of(n)})
	if e == boss:
		boss = null
		shake = 10.0
		Son.joue("feu")
		Son.vibre(250, 0.9)
		_wash(Color("ffb050"), 0.5)
		for i in 9:
			after(i * 0.08, func() -> void:
				var p := mid + Vector2(randf_range(-60, 60), randf_range(-45, 45))
				_sheet("burst_ombre" if i % 4 == 1 else "burst_feu", p + Vector2(0, 40), 20.0)
				_spark(p, Color(1, 0.9, 0.6), 2.0))
		Game.count("boss")
		Game.observe("rare_" + Game.rare if Game.rare != "" else e.kind)
		Game.guard = false
		Game.add_xp(Game.foe_xp() * 10.0)
		if Game.rare != "":
			var id := Game.rare
			pause = 1.2
			_pop("circle", e.position, Fiches.RARES[id].color, 0.3, 2.4, 0.8, 3.0)
			Game.ramasse(Fetes.GAIN.rare)
			rare_ended.emit(id, Game.rare_falls())
			return
		if Game.trial == "tour":
			var f: int = Game.trial_level.tour
			floor_cleared.emit(f, Game.climb())
			hero.hp = hero.hp_max
			pause = 0.9
			_load_ground()
			return
		if Game.trial != "":
			var r := Game.win_trial()
			_load_ground()
			trial_ended.emit(true, r)
			return
		loot.emit("fer", Game.gift("fer", Data.FER.boss))
		Game.ramasse(Fetes.GAIN.gardien)
		Game.next_stage()
		_load_ground()
		boss_ended.emit(true)
		return
	Game.count("kill")
	Game.observe(e.kind, 2.0 if Game.fete_regle("etoile") else 1.0)
	Game.ramasse(Fetes.PAR_ENNEMI)
	if Game.parure("bambous") > 0.0:
		frenesie = {"n": mini(10, frenesie.n + 1), "t": 4.0}
	Game.bond(1)
	Game.quest_kills += 1
	Game.add_xp(Game.foe_xp())
	loot.emit("or", "Or +%s" % _amount(g))
	loot.emit("tome", "Expérience +%s" % Game.fmt(Game.foe_xp()))
	if not Game.farming:
		Game.kills += 1
		Game.changed.emit()


## Dernier geste d'une élite, et son butin.
func _elite_falls(e: Actor) -> void:
	Son.vibre(80, 0.5)
	Game.count("elite")
	Game.ramasse(Fetes.GAIN.elite)
	Game.jade += Data.ELITE_JADE
	loot.emit("jade", "Élite : jade +%d" % Data.ELITE_JADE)
	loot.emit("fer", Game.gift("fer", Data.FER.elite))
	if Game.rune_open(0) and (randf() < Data.ELITE_RUNE or Game.runes.is_empty()):
		loot.emit("rune", Game.gift("rune", 1.0))
		_pop("circle_p", e.position + Vector2(0, -30), Color("c86aff"), 0.3, 1.8, 0.7, 4.0)
	_spark(e.position + Vector2(0, -30), Data.ELITES[e.trait_].color, 2.0)
	if e.trait_ == "explosif":
		var p := e.position
		after(0.12, func() -> void:
			Son.joue("feu")
			shake = maxf(shake, 6.0)
			_sheet("burst_feu", p + Vector2(0, 40), 20.0, 2.0)
			_pop("glow", p + Vector2(0, -20), Color(1.0, 0.5, 0.12), 0.8, 3.4, 0.5)
			_area(p, 110.0, 8.0, Color("ffb030"), 120.0)
			if hero.position.distance_to(p) < 80.0 and respawn <= 0.0 and buff.bouclier <= 0.0:
				hero.hp = maxf(minf(hero.hp, 0.05 * hero.hp_max), hero.hp - 0.15 * hero.hp_max)
				hero.hit_flash())


func _update_enemies(dt: float) -> void:
	for e in enemies:
		e.tick(dt)
		if e.dead:
			if e.dying >= 1.0:
				e.queue_free()
			continue
		e.position += e.knock * dt * 5.0
		e.knock *= exp(-9.0 * dt)
		if e.brule > 0.0:
			var k := int(e.brule * 2.0)
			e.brule -= dt
			if int(e.brule * 2.0) != k:
				_spark(e.position + Vector2(randf_range(-12, 12), -e.h * randf_range(0.2, 0.7)), Color(1.0, 0.6, 0.2))
				hurt(e, maxf(0.35, Game.parure("braises")), Color("ff9a4a"), Vector2.ZERO)
				if e.dead:
					continue
		if e.frozen > 0.0:
			continue
		if e.tenu > 0.0:
			e.tenu -= dt
			continue
		if e.trait_ != "" and _elite_acts(e, dt):
			continue
		e.cool -= dt
		var v := hero.position - e.position
		if betes.agit(e, dt, v):
			continue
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
	if respawn <= 0.0 and v.length() <= e.reach + 22.0:
		blesse(e, 1.0)


## Le héros encaisse un coup de e, « force » fois son coup ordinaire.
func blesse(e: Actor, force: float) -> void:
	var v := hero.position - e.position
	var n := 2.0 if e.boss else 1.0
	var s := _sheet("griffes", hero.position + Vector2(-60.0 * n * signf(v.x), 28.0 * n - 22.0), 26.0, n)
	s.flip_h = v.x < 0.0
	Son.joue("griffe")
	if randf() < Game.rune("miroir"):
		_pop("circle_p", hero.position + Vector2(0, -30), Data.RUNES.miroir.color, 0.8, 1.3, 0.3)
		return
	if mondes.manteau():
		return
	if Game.rune("epine") > 0.0:
		_spark(e.position + Vector2(0, -e.h * 0.4), Data.RUNES.epine.color)
		hurt(e, Game.rune("epine"), Data.RUNES.epine.color, Vector2.ZERO)
	var dmg := Game.foe_atk_l() + Big.of(force * (3.0 if e.boss else 1.5 if e.trait_ != "" else 1.0) * (0.3 if buff.bouclier > 0.0 else 1.0) * (1.0 - (Game.parure("montagne") if hero.hp < 0.5 * hero.hp_max else 0.0)) * randf_range(0.9, 1.1))
	hero.hp -= Big.val(minf(dmg - hero.unit, 3.0))
	betes.touche(e)
	mondes.mord(e)
	if e.colosse:                        # une minute pleine : le colosse blesse, il n'achève pas
		hero.hp = maxf(hero.hp, 0.1 * hero.hp_max)
	hero.hit_flash()
	numbers.add(hero.position + Vector2(0, -90), _amount(dmg), Color("ff5a48"), false)
	if hero.hp <= 0.0 and Game.rune("phenix") > 0.0 and rune_t.phenix <= 0.0:
		rune_t.phenix = Game.rune("phenix")
		hero.hp = 0.5 * hero.hp_max
		_sheet("colonne", hero.position, 18.0)
		_wash(Color("ff8a20"), 0.6)
		Son.joue("retour")
		_area(hero.position, 120.0, 6.0, Color("ffb030"), 160.0)
	if hero.hp <= 0.0:
		_hero_down()


func _hero_down() -> void:
	hero.hp = 0.0
	hero.dead = true
	Son.joue("chute")
	Son.vibre(400, 0.8)
	casting = ""
	busy = 0.0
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
	var got := Big.ZERO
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
				got = Big.add(got, c.g)
				c.t = -1.0
	if got > Big.ZERO:
		Game.earn(got)
		Son.joue("piece")
	coins = coins.filter(func(c: Dictionary) -> bool: return c.t >= 0.0)
	front.queue_redraw()


func _draw_front() -> void:
	for c in coins:
		var p: Vector2 = c.p - Vector2(0, c.z + 5.0)
		if c.t > 0.7:
			var q: Vector2 = c.from
			for i in 3:
				front.draw_line(p, p.lerp(q, 0.5 + 0.25 * i), Color(1.0, 0.72 + 0.12 * i, 0.2 + 0.2 * i, 0.4), 7.0 - 2.4 * i)
		var w := roundf(absf(cos(c.t * 9.0 + c.v.x)) * 2.0) * 4.0 + 6.0
		front.draw_texture_rect(tex.piece, Rect2(roundf(p.x / PX) * PX - w / 2.0, roundf(p.y / PX) * PX - 7.0, w, 14.0), false)
	if respawn <= 0.0:
		_life(hero, 42.0, Color("35d0b0"))
	for e in enemies:
		if not e.dead and not e.boss and e.hurt_t > 0.0:
			_life(e, 46.0, Color("e23a30"))
			if e.trait_ != "":
				var d: Dictionary = Data.ELITES[e.trait_]
				Style.write(front, e.position + Vector2(-60, -e.h - 16.0), d.name, "cerne", d.color, HORIZONTAL_ALIGNMENT_CENTER, 120.0)
	if is_instance_valid(chest) and chest.open == 0.0 and chest.t > 0.5:
		_touche(chest.position + Vector2(0, -44.0 - 3.0 * absf(sin(clock * 4.0))), 1.0 - chest.t / Data.CHEST_TIME)
	if is_instance_valid(lampion) and lampion.pris == 0.0:
		_touche((lampion.position + Vector2(0, -26)).round(), 1.0 - lampion.t / Fetes.VOL)


func _touche(p: Vector2, reste: float) -> void:
	Style.write(front, p + Vector2(-60, 0), "Touche !", "cerne", Color("ffe88a"), HORIZONTAL_ALIGNMENT_CENTER, 120.0)
	front.draw_rect(Rect2(p + Vector2(-20, 4), Vector2(40, 4)), Color("140c18"))
	front.draw_rect(Rect2(p + Vector2(-19, 5), Vector2(roundf(38.0 * reste), 2)), Color("ffd23a"))


func _life(a: Actor, w: float, c: Color) -> void:
	var p := ((a.position + Vector2(-w / 2, -a.h - 12.0)) / PX).round() * PX
	front.draw_rect(Rect2(p, Vector2(w, 4.0 * PX)), Color("140c18"))
	var f := ceilf(clampf(a.hp / a.hp_max, 0.0, 1.0) * (w / PX - 2.0)) * PX
	front.draw_rect(Rect2(p + Vector2(PX, PX), Vector2(f, 2.0 * PX)), c)
	front.draw_rect(Rect2(p + Vector2(PX, PX), Vector2(f, PX)), c.lightened(0.45))


func _update_camera(dt: float) -> void:
	var goal := hero.position + Vector2(0, -18)
	if boss:
		goal = goal.lerp(boss.position + Vector2(0, -boss.h * 0.5), 0.45)
	# on ne regarde jamais au-dessus de l'horizon
	goal.y = clampf(goal.y, NORTH - 285.0 + view.get_center().y, SOUTH)
	cam = cam.lerp(goal, 1.0 - exp(-5.0 * dt))
	shake = maxf(0.0, shake - dt * 14.0)
	var c := view.get_center() + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (shake if Game.options.secousses else 0.0)
	world.position = ((c - cam) / PX).round() * PX
	numbers.position = world.position
	halo.position = hero.position + Vector2(0, -18)
	halo.modulate = Color(halo_c, (0.3 + 0.04 * sin(clock * 9.0) + 0.03 * sin(clock * 23.0)) * land.nuit)
	halo.scale = Vector2.ONE * 1.5 * PX
	halo.visible = respawn <= 0.0
	paysage.suit()
	night.position = -world.position
	night.size = full
	night_mat.set_shader_parameter("extent", night.size)
	night_mat.set_shader_parameter("center", (world.position + hero.position + Vector2(0, -24)) / night.size)
	night_mat.set_shader_parameter("force", land.nuit)
	night_mat.set_shader_parameter("wash", wash)
	wash.a = maxf(0.0, wash.a - dt * 0.6)
	over.modulate.a = 0.55 if Game.options.discrets else 1.0
	under.queue_redraw()


func _draw_ground() -> void:
	under.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var r := Rect2(-world.position - Vector2(8, 8), full + Vector2(16, 16))
	under.draw_texture_rect_region(tex.ground, r, r)
	paysage.dessine(r)
	mondes.dessine(under)
	# horizon : une bande qui se répète, prolongée vers le haut par sa première ligne
	var hh: float = tex.horizon.get_height()
	var y0 := NORTH + 14.0 - hh
	if r.position.y < y0 + hh:
		under.draw_texture_rect_region(tex.horizon, Rect2(r.position.x, y0, r.size.x, hh), Rect2(r.position.x, 0, r.size.x, hh))
		if r.position.y < y0:
			under.draw_texture_rect_region(tex.horizon, Rect2(r.position.x, r.position.y - 1.0, r.size.x, y0 - r.position.y + 1.0), Rect2(r.position.x, 0, r.size.x, 1))


func _wash(c: Color, a: float) -> void:
	wash = Color(c, maxf(a * 0.6, wash.a * 0.6))


func _sheet(t: String, p: Vector2, fps: float, s := 1.0, n := 1) -> Fx.Sheet:
	var f := Fx.Sheet.make(t, tex[t], n)
	f.fps = fps
	f.position = p
	f.scale *= s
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
	if additive:
		f.material = glow_mat if t == "glow" else add_mat
	over.add_child(f)
	return f


func _spark(p: Vector2, c: Color, _s := 1.0) -> void:
	var f := _sheet("spark", p, 26.0, 1.0, 7)
	f.modulate = c


func _smoke(p: Vector2, s: float) -> void:
	_sheet("smoke", p + Vector2(0, 34), 28.0, 2.0 if s > 1.5 else 1.0).reparent(under)
