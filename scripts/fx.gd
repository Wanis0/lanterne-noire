class_name Fx
## Petits nœuds d'effets, qui se suppriment tout seuls.


class Sheet extends Sprite2D:
	var fps := 18.0
	var t := 0.0
	var vel := Vector2.ZERO
	var fade := false
	var loop := false
	var life := 0.0
	var row := 0             ## étage de la planche

	func _ready() -> void:
		_process(0.0)

	func _process(dt: float) -> void:
		t += dt
		position += vel * dt
		var f := int(t * fps)
		if loop:
			frame = f % hframes
			if t >= life:
				queue_free()
		elif f >= hframes:
			queue_free()
		else:
			frame = f + row * hframes
		if fade:
			modulate.a = 1.0 - t * fps / hframes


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
		scale = Vector2.ONE * lerpf(s0, s1, e)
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


class Bolt extends Node2D:
	## Éclair : ligne brisée redessinée plusieurs fois, épaisse puis fine.
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var t := 0.0
	var _next := 0.0
	var _p: Array[PackedVector2Array] = []

	func _process(dt: float) -> void:
		t += dt
		if t > 0.34:
			queue_free()
			return
		_next -= dt
		if _next <= 0.0:
			_next = 0.045
			_p = [_path(a, b, 9, 13.0)]
			for i in 2:
				var s: Vector2 = _p[0][randi_range(2, 6)]
				_p.append(_path(s, s + (b - a).normalized().rotated(randf_range(-1.1, 1.1)) * randf_range(24, 52), 4, 7.0))
		queue_redraw()

	func _path(p: Vector2, q: Vector2, n: int, j: float) -> PackedVector2Array:
		var o := PackedVector2Array([p])
		var side := (q - p).normalized().orthogonal()
		for i in range(1, n):
			o.append(p.lerp(q, float(i) / n) + side * randf_range(-j, j))
		o.append(q)
		return o

	func _draw() -> void:
		var k := 1.0 - t / 0.34
		for i in _p.size():
			var w := (1.0 if i == 0 else 0.5) * (0.4 + 0.6 * k)
			draw_polyline(_p[i], Color(1.0, 0.72, 0.1, 0.22 * k), 15.0 * w)
			draw_polyline(_p[i], Color(1.0, 0.85, 0.25, 0.6 * k), 6.0 * w)
			draw_polyline(_p[i], Color(1.0, 1.0, 0.9, k), 2.4 * w)


class Seal extends Node2D:
	## Cercle rituel : s'ouvre, tourne, se referme.
	var t := 0.0
	var life := 2.6
	var r := 58.0
	var dir := 1.0
	var ring: Sprite2D
	var halo: Sprite2D
	var col := Color("e03cff")

	func setup(circle: Texture2D, glow: Texture2D, add: Material) -> void:
		halo = Sprite2D.new()
		halo.texture = glow
		halo.material = add
		halo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		ring = Sprite2D.new()
		ring.texture = circle
		ring.material = add
		ring.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		add_child(halo)
		add_child(ring)
		_process(0.0)

	func _process(dt: float) -> void:
		t += dt
		if t >= life:
			queue_free()
			return
		var o := 1.0 - pow(1.0 - clampf(t / 0.35, 0.0, 1.0), 3.0)
		var c := 1.0 - smoothstep(life - 0.35, life, t)
		ring.rotation = dir * (t * 0.9 - (1.0 - o) * 2.0)
		ring.scale = Vector2.ONE * r * 2.0 / 512.0 * (0.4 + 0.6 * o) * (1.0 + (1.0 - c) * 0.15)
		ring.modulate = Color(col, o * c)
		halo.scale = Vector2.ONE * r * 2.5 / 128.0 * o
		halo.modulate = Color(0.6, 0.1, 0.95, (0.42 + 0.1 * sin(t * 11.0)) * o * c)


class Numbers extends Node2D:
	## Dégâts flottants, dessinés en une seule passe.
	var font: Font
	var items: Array[Dictionary] = []
	var unit := 1.0          ## taille du texte constante à l'écran, quel que soit le zoom

	func add(p: Vector2, s: String, c: Color, size: int) -> void:
		if items.size() > 40:
			items.pop_front()
		items.append({"p": p, "s": s, "c": c, "z": size, "t": 0.0, "x": randf_range(-16, 16)})

	func _process(dt: float) -> void:
		for i in items:
			i.t += dt
		items = items.filter(func(i: Dictionary) -> bool: return i.t < 0.85)
		queue_redraw()

	## Le chiffre naît énorme et transparent, se tasse d'un coup, tient, puis s'efface.
	func _draw() -> void:
		for i in items:
			var k := clampf(i.t / 0.13, 0.0, 1.0)
			var z := int(i.z * lerpf(2.2, 1.0, k * (2.0 - k)) * unit)
			var a := (0.35 + 0.65 * k) * (1.0 - smoothstep(0.62, 0.85, i.t))
			var w := font.get_string_size(i.s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
			var p: Vector2 = i.p + Vector2(i.x - w / 2, z * 0.35 - 10.0 * maxf(0.0, i.t - 0.5))
			draw_string_outline(font, p, i.s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, int(7 * unit), Color(0.05, 0.02, 0.05, a))
			draw_string(font, p, i.s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, Color(i.c, a))
