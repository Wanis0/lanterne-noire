class_name Allure
## Assemble le personnage et son arme : le corps, le contour de l'arme, l'arme, puis la main et ce qui passe devant.
## Une arme ou une forme de plus ne demande donc que ses propres planches (tools/heros.py).

const L := 270
const H := 214
static var faites := {}              ## planches déjà assemblées, les plus anciennes d'abord


static func planche(arme: String, forme: int, perso: String, geste: String) -> Texture2D:
	var k := "%s%d/%s/%s" % [arme, forme, perso, geste]
	if faites.has(k):
		return faites[k]
	var corps: Image = load("res://assets/sprites/corps_%s_%s.png" % [perso, geste])
	var lame: Image = load("res://assets/sprites/lame_%s%d_%s.png" % [arme, forme, geste])
	var mains: Array = Poses.MAINS[perso][geste]
	var poignee: Vector2i = Poses.POIGNEES["%s%d" % [arme, forme]][geste]
	var t := Vector2i(lame.get_width() / mains.size(), lame.get_height() / 2)
	var o := Image.create_empty(corps.get_width(), H, false, Image.FORMAT_RGBA8)
	o.blit_rect(corps, Rect2i(0, 0, corps.get_width(), H), Vector2i.ZERO)
	for i in mains.size():
		# image par image : ce qui déborde du cadre ne doit pas tomber chez la voisine
		var f := o.get_region(Rect2i(i * L, 0, L, H))
		var p: Vector2i = mains[i] - poignee
		var bord := Image.create_empty(L, H, false, Image.FORMAT_RGBA8)
		bord.blit_rect(lame, Rect2i(i * t.x, t.y, t.x, t.y), p)
		if forme < 4:                       # contour d'encre : sur le corps seulement ; lumineux : partout
			f.blend_rect_mask(bord, f.duplicate(), Rect2i(0, 0, L, H), Vector2i.ZERO)
		else:
			f.blend_rect(bord, Rect2i(0, 0, L, H), Vector2i.ZERO)
		f.blend_rect(lame, Rect2i(i * t.x, 0, t.x, t.y), p)
		f.blend_rect(corps, Rect2i(i * L, H, L, H), Vector2i.ZERO)
		o.blit_rect(f, Rect2i(0, 0, L, H), Vector2i(i * L, 0))
	o.fix_alpha_edges()
	if faites.size() > 23:
		faites.erase(faites.keys()[0])
	faites[k] = ImageTexture.create_from_image(o)
	return faites[k]
