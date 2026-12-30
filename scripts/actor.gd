class_name Actor
extends Node2D
## Personnage animé : planches de sprites, ombre, éclair d'impact, dissolution.

## Taille d'un pixel de sprite en unités de jeu.
const PX := 1.0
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
var hp := 1.0
var hp_max := 1.0
var dead := false
var dying := 0.0
var cool := 0.0
var hit_done := false
var frozen := 0.0
var knock := Vector2.ZERO
var boss := false


func setup(k: String, o: Vector2, defs: Dictionary, sh: float) -> void:
	origin = o
	shadow = sh
	mat.shader = MAT
	sprite.material = mat
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.scale = Vector2.ONE * PX
	add_child(sprite)
	skin(k, defs)
	play(defs.keys()[0], 10.0)


## Change les planches sans interrompre l'animation en cours.
func skin(k: String, defs: Dictionary) -> void:
	kind = k
	for a: String in defs:
		anims[a] = {"tex": load("res://assets/sprites/%s_%s.png" % [k, a]), "n": defs[a]}
	if anim != "":
		sprite.texture = anims[anim].tex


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


func hit_flash(c := Color.WHITE) -> void:
	flash = 1.0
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
	var w := sprite.texture.get_width() / float(n)
	sprite.offset = Vector2(-origin.x if facing > 0.0 else origin.x - w, -origin.y)
	flash = maxf(0.0, flash - dt * 7.0)
	if frozen > 0.0 and flash <= 0.0:
		mat.set_shader_parameter("flash", Color("7fdcff"))
	mat.set_shader_parameter("amount", maxf(flash * (0.3 if boss else 0.85), 0.45 if frozen > 0.0 else 0.0))
	if dead:
		dying += dt / (1.1 if boss else 0.42)
		mat.set_shader_parameter("dissolve", dying * 1.05)
		queue_redraw()


func _draw() -> void:
	var a := 0.5 * (1.0 - clampf(dying, 0.0, 1.0))
	draw_set_transform(Vector2(0, -1), 0.0, Vector2(1.0, 0.27))
	draw_circle(Vector2.ZERO, shadow * 1.2, Color(0.04, 0.03, 0.05, a))
