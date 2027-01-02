class_name Fx
## Petits nœuds d'effets, qui se suppriment tout seuls.


class Sheet extends Sprite2D:
	## Planche animée ; celles de Planches.T sont posées sur leur point d'appui.
	var fps := 18.0
	var t := 0.0
	var n := 1
	var pivot := Vector2.ZERO
	var vel := Vector2.ZERO
	var loop := false
	var life := 0.0
	var hold := false        ## reste sur la première image

	static func make(k: String, tx: Texture2D, images := 1) -> Sheet:
		var s := Sheet.new()
		s.texture = tx
		s.scale = Vector2.ONE * Actor.PX
		s.hframes = images
		s.n = images
		if Planches.T.has(k):
			var d: Dictionary = Planches.T[k]
			s.n = d.n
			s.hframes = d.c
			s.vframes = d.r
			s.pivot = d.o
			s.centered = false
		return s

	func _ready() -> void:
		_process(0.0)

	func _process(dt: float) -> void:
		t += dt
		position += vel * dt
		if not centered:
			offset = Vector2(pivot.x - texture.get_width() / float(hframes) if flip_h else -pivot.x, -pivot.y)
		var f := 0 if hold else int(t * fps)
		if loop:
			frame = f % n
			if t >= life:
				queue_free()
		elif f >= n:
			queue_free()
		else:
			frame = f


class Zone extends Node2D:
	## Avertissement au sol, en pixels : l'anneau dit où le coup va tomber, le rouge qui le remplit dit quand.
	const PLAT := 0.55       ## le sol est vu de biais
	var r := 60.0
	var t := 0.0
	var life := 0.8
	var c := Color("ff3a2a")

	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
		if t >= life:
			queue_free()

	func _draw() -> void:
		var px := Actor.PX
		var fond := Color(c, 0.2)
		var plein := Color(c, 0.34)
		var bord := Color(c.lightened(0.25), 0.95 if int(t * 12.0) % 2 == 0 else 0.7)
		var g := r * minf(1.0, t / (life * 0.9))
		var h := int(r * PLAT / px)
		for j in range(-h, h + 1):
			var y := j * px
			var x := _demi(r, y)
			draw_rect(Rect2(-x, y, 2.0 * x, px), fond)
			var q := _demi(g, y)
			if q > 0.0:
				draw_rect(Rect2(-q, y, 2.0 * q, px), plein)
			var w := maxf(px * 1.5, x - _demi(r, (absi(j) + 1) * px))
			w = minf(snappedf(w, px), x)
			draw_rect(Rect2(-x, y, w, px), bord)
			draw_rect(Rect2(x - w, y, w, px), bord)

	func _demi(rayon: float, y: float) -> float:
		return snappedf(sqrt(maxf(0.0, rayon * rayon - y * y / (PLAT * PLAT))), Actor.PX)


class Pop extends Sprite2D:
	## Image fixe qui grandit puis s'efface.
	var t := 0.0
	var life := 0.4
	var s0 := 0.3
	var s1 := 1.0
	var spin := 0.0
	var rise := 0.0
	var hold := 0.0
	var col := Color.WHITE

	func _ready() -> void:
		_process(0.0)

	func _process(dt: float) -> void:
		t += dt
		var k := minf(t / life, 1.0)
		var e := 1.0 - pow(1.0 - k, 4.0)
		scale = Vector2.ONE * lerpf(s0, s1, e) * Actor.PX
		rotation += spin * dt
		position.y -= rise * dt
		modulate = Color(col, col.a * (1.0 - smoothstep(hold, 1.0, k)))
		if k >= 1.0:
			queue_free()


class Ghost extends Sprite2D:
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		modulate.a = 0.6 * (1.0 - t / 0.28)
		if t > 0.28:
			queue_free()


class Bolt extends Node2D:
	## Arc électrique brisé entre deux points, en gros pixels.
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var t := 0.0
	var pts: Array[Vector2] = []

	func _process(dt: float) -> void:
		if int(t * 30.0) % 2 == 0 or pts.is_empty():
			pts = [a]
			var n := maxi(3, int(a.distance_to(b) / 16.0))
			var o := (b - a).orthogonal().normalized()
			for i in range(1, n):
				pts.append(a.lerp(b, i / float(n)) + o * randf_range(-10, 10))
			pts.append(b)
		t += dt
		queue_redraw()
		if t > 0.18:
			queue_free()

	func _draw() -> void:
		for w: Array in [[6.0, Color(0.35, 0.45, 1.0, 0.5)], [2.0, Color("fffbe0")]]:
			for i in pts.size() - 1:
				draw_line((pts[i] / 2.0).round() * 2.0, (pts[i + 1] / 2.0).round() * 2.0, w[1], w[0])


class Chest extends Node2D:
	## Coffre tombé du ciel : il s'ouvre seul au bout d'un moment, plus tôt et mieux si on le touche.
	var tx: Texture2D
	var t := 0.0
	var open := 0.0

	func _process(dt: float) -> void:
		t += dt
		if open > 0.0:
			open += dt
			modulate.a = 1.0 - smoothstep(0.8, 1.2, open)
			if open > 1.2:
				queue_free()
		queue_redraw()

	func _draw() -> void:
		var z := maxf(0.0, 90.0 - t * 330.0) + (absf(sin(t * 6.0)) * 5.0 if fmod(t, 2.0) > 1.4 and open == 0.0 else 0.0)
		draw_rect(Rect2(-20, -2, 40, 6), Color(0.02, 0.05, 0.08, 0.38))
		var s := Vector2(tx.get_width() / 2.0, tx.get_height())
		draw_texture_rect_region(tx, Rect2((Vector2(-s.x, -s.y * 2.0 - z) / 2.0).round() * 2.0, s * 2.0), Rect2(Vector2(s.x if open > 0.0 else 0.0, 0), s))


class Lampion extends Node2D:
	## Lampion de fête : il traverse l'écran en se balançant, où que soit le héros.
	var b: Battle
	var t := 0.0
	var pris := 0.0
	var sens := 1.0
	var haut := -100.0

	func _ready() -> void:
		var g := Sprite2D.new()
		g.texture = b.tex.glow
		g.material = b.glow_mat
		g.modulate = Color(1.0, 0.6, 0.2, 0.55)
		g.scale = Vector2.ONE * 2.0
		g.show_behind_parent = true
		add_child(g)
		suit()

	func suit() -> void:
		if pris == 0.0:
			var large := minf(b.view.size.x, 560.0) / 2.0 - 34.0
			position = (b.view.get_center() - b.world.position + Vector2(sens * lerpf(-large, large, t / Fetes.VOL), haut + 9.0 * sin(t * 1.9))).round()

	func _process(dt: float) -> void:
		t += dt
		suit()
		if pris > 0.0:
			pris += dt
			position.y -= 60.0 * dt
			if pris > 0.35:
				queue_free()
		modulate.a = minf(1.0, t * 3.0) * (1.0 - pris / 0.35)
		queue_redraw()

	func _draw() -> void:
		draw_texture(b.tex.lampion, Vector2(-17, -17))


class Leaf extends Sprite2D:
	## Brin projeté, qui retombe en tournant.
	var t := 0.0
	var vel := Vector2.ZERO
	var spin := randf_range(-9.0, 9.0)

	func _process(dt: float) -> void:
		t += dt
		vel.y += 330.0 * dt
		position += vel * dt
		rotation += spin * dt
		self_modulate.a = 1.0 - smoothstep(0.35, 0.55, t)
		if t > 0.55:
			queue_free()


class Numbers extends Node2D:
	## Dégâts flottants : petites lettres cernées en gros pixels ; un critique éclate en or.
	var items: Array[Dictionary] = []

	func add(p: Vector2, s: String, c: Color, crit: bool) -> void:
		if items.size() > 40:
			items.pop_front()
		items.append({"p": p, "s": s.to_upper() + "!" if crit else s, "c": c, "crit": crit, "t": 0.0, "x": randf_range(-16, 16)})

	func _process(dt: float) -> void:
		for i in items:
			i.t += dt
		items = items.filter(func(i: Dictionary) -> bool: return i.t < 0.85)
		queue_redraw()

	## Deux images plus grandes et en blanc, puis le chiffre se tasse, tient, monte et clignote.
	func _draw() -> void:
		for i in items:
			if i.t > 0.68 and fmod(i.t, 0.066) < 0.033:
				continue
			var big: bool = i.t < 0.06
			var n := "moyen_or" if i.crit and not big else "moyen" if i.crit or big else "cerne"
			var w := Style.width(i.s, n)
			var p: Vector2 = ((i.p + Vector2(i.x, 5.0 - 34.0 * maxf(0.0, i.t - 0.45))) / Actor.PX).round() * Actor.PX
			draw_set_transform(p, 0.0, Vector2.ONE * Actor.PX)
			Style.write(self, Vector2(-roundf(w / 2.0), 0), i.s, n, Color.WHITE if big or i.crit else i.c)
		draw_set_transform(Vector2.ZERO)
