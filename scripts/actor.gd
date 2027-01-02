class_name Actor
extends Node2D
## Personnage animé : planches de sprites, ombre, teinte d'impact, dissolution.

## Taille d'un pixel de sprite en unités de jeu.
const PX := 2.0
const MAT := preload("res://shaders/actor.gdshader")

var sprite := Sprite2D.new()
var mat := ShaderMaterial.new()
var anims := {}
var anim := ""
var time := 0.0
var fps := 10.0
var looping := true
var origin := Vector2.ZERO
var facing := 1.0
var shadow := 16.0
var flash := 0.0
var kind := ""
var hp := 1.0                        ## en multiples de 10^unit, pour ne jamais déborder
var unit := 0.0
var hp_max := 1.0
var dead := false
var dying := 0.0
var cool := 0.0
var hit_done := false
var frozen := 0.0
var brule := 0.0                     ## secondes de brûlure
var tenu := 0.0                      ## secondes sans pouvoir bouger
var knock := Vector2.ZERO
var boss := false
var size := 1.0                      ## 2 pour un géant, qui a ses propres planches (_g)
var h := 60.0                        ## hauteur et portée, déjà à l'échelle
var reach := 40.0
var speed := 0.0
var hurt_t := 0.0                    ## temps restant d'affichage de la barre de vie
var rush := false                    ## course éclair : silhouette d'encre
var roam := Vector2.ZERO
var glace: Fx.Sheet
var trait_ := ""                     ## élite : clé de Data.ELITES
var life := 0.0                      ## temps restant d'un monstre de passage, 0 : il reste
var copie := false                   ## appelé par un autre : il ne rapporte rien
var acte_t := 2.0                    ## avant son prochain geste propre (voir Betes)
var geste := 0.0                     ## temps passé à le faire
var pret := 0.0                      ## élan en préparation, puis course : direction, durée, force, déjà porté
var elan := Vector2.ZERO
var elan_t := 0.0
var elan_force := 1.0
var elan_fait := false
var coque := false                   ## une coque de glace avale le prochain coup
var pierre := 0.0                    ## secondes changé en pierre
var colosse := false                 ## trois fois plus grand


func setup(k: String, o: Vector2, defs: Dictionary, sh: float) -> void:
	origin = o
	shadow = sh
	mat.shader = MAT
	sprite.material = mat
	sprite.centered = false
	sprite.scale = Vector2.ONE * PX
	add_child(sprite)
	skin(k, defs)
	play(defs.keys()[0], 10.0)


## Change les planches sans interrompre l'animation en cours.
func skin(k: String, defs: Dictionary) -> void:
	kind = k
	for a: String in defs:
		var p := k.split("/")                 # hero/arme/forme/personnage : assemblé à la demande
		anims[a] = {"tex": Allure.planche(p[1], int(p[2]), p[3], a) if p.size() == 4 else load("res://assets/sprites/%s_%s.png" % [k, a]), "n": defs[a]}
	if anim != "":
		sprite.texture = anims[anim].tex


func elite(t: String, c: Color) -> void:
	trait_ = t
	mat.set_shader_parameter("aura", c)
	mat.set_shader_parameter("elite", 1.0)


func play(a: String, speed: float, loop := true, restart := false) -> void:
	fps = speed
	looping = loop
	if a == anim and not restart:
		return
	anim = a
	time = 0.0
	hit_done = false
	sprite.frame = 0
	sprite.texture = anims[a].tex
	sprite.hframes = anims[a].n


func finished() -> bool:
	return not looping and time * fps >= anims[anim].n


func face(dx: float) -> void:
	if absf(dx) > 2.0:
		facing = signf(dx)


func hit_flash(c := Color("cc1a12")) -> void:
	flash = 1.0
	hurt_t = 2.5
	mat.set_shader_parameter("flash", c)


func tick(dt: float) -> void:
	if frozen > 0.0:
		frozen -= dt
	else:
		time += dt
	var n: int = anims[anim].n
	var f := int(time * fps)
	sprite.frame = f % n if looping else mini(f, n - 1)
	sprite.flip_h = facing < 0.0
	var g := sprite.scale.x
	sprite.position = (position / g).round() * g - position   # les gros pixels restent sur leur grille
	bloc(frozen > 0.0)
	var w := sprite.texture.get_width() / float(n)
	sprite.offset = Vector2(-origin.x if facing > 0.0 else origin.x - w, -origin.y)
	flash = maxf(0.0, flash - dt * 5.0)
	hurt_t -= dt
	if frozen > 0.0 and flash <= 0.0:
		mat.set_shader_parameter("flash", Color("7fdcff"))
	mat.set_shader_parameter("amount", maxf(minf(1.0, flash * 1.6) * (0.55 if boss else 0.85), 0.55 if frozen > 0.0 else 0.0))
	sprite.self_modulate = Color(0.62, 0.7, 0.78) if pierre > 0.0 else Color.WHITE
	mat.set_shader_parameter("ink", 0.4 if rush else 0.0)
	if dead:
		dying += dt / (1.1 if boss else 0.42)
		mat.set_shader_parameter("dissolve", dying * 1.05)
		queue_redraw()


## Bloc de glace autour d'un monstre gelé ; il éclate à la fin du gel ou à la mort.
func bloc(on: bool) -> void:
	if on and not dead and glace == null and not boss:
		glace = Fx.Sheet.make("bloc", load("res://assets/fx/bloc.png"))
		glace.hold = true
		glace.position = Vector2(0, 4)
		glace.modulate.a = 0.78
		add_child(glace)
	elif glace and (dead or not on):
		glace.modulate.a = 1.0
		glace.hold = false
		glace.t = 2.0 / glace.fps
		if get_parent():
			glace.reparent(get_parent())
		glace = null


## Ombre plate et basse, posée sous les pieds : des lignes de pixels.
func _draw() -> void:
	var a := 1.0 - clampf(dying, 0.0, 1.0)
	var r := roundf(shadow * size * 1.15)
	var n := maxf(2.0, roundf(r * 0.24 / PX))
	for y in range(-int(n), int(n) + 1):
		var w := roundf(r * sqrt(1.0 - pow(y / (n + 0.5), 2.0)) / PX) * PX
		draw_rect(Rect2(-w, (y - size) * PX, w * 2.0, PX), Color(0.02, 0.05, 0.08, 0.38 * a))
