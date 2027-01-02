class_name Fiches
## Bestiaire : ce que le héros note de chaque créature, et les gardiens rares avec l'ensemble qu'ils laissent.

## Vaincus à atteindre pour chaque étoile.
const PALIERS := {
	"monstre": [25, 150, 750, 3000, 12000],
	"gardien": [1, 5, 15, 50, 150],
	"rare": [1, 3, 8, 20, 50],
}
const ETOILE := 0.01                 ## attaque et vie, par étoile
const ETOILE_JADE := 20              ## fois le rang de l'étoile
const PLUS := 0.15                   ## une pièce d'ensemble : sa force au niveau 1
const PLUS_NIVEAU := 0.03            ## puis par niveau
const NIVEAU_MAX := 10
const RARE_STAGE := 12               ## première étape où il en passe
const RARE_TIME := 45.0
const RARE_HP := 28.0
const RARE_PREMIER := 180.0          ## secondes de jeu avant le premier
const RARE_ATTENTE := [540.0, 840.0]
const PIECES := [["masque", "Masque", "atk"], ["gants", "Gants", "critp"], ["bottes", "Bottes", "hp"]]

## Un par paysage. noir, milieu, clair : ses couleurs ; deux : bonus à deux pièces ; don : pouvoir à trois pièces,
## de force v au niveau 1, p de plus par niveau de la pièce la plus faible.
const RARES := {
	"montagne": {"kind": "ours", "name": "Ours d'or", "de": "de l'ours d'or", "color": Color("ffce5a"),
		"noir": Color("2a1406"), "milieu": Color("dc9a24"), "clair": Color("fff0a8"),
		"deux": {"hp": 0.5}, "pouvoir": "Peau d'or", "don": "Sous la moitié de ta vie, tu encaisses %s de dégâts en moins.", "v": 0.4, "p": 0.03, "u": "%",
		"note": "Il dort sous la neige avec l'or qu'on lui a laissé. Le réveiller coûte plus cher que l'or."},
	"bambous": {"kind": "mante", "name": "Mante de nacre", "de": "de la mante de nacre", "color": Color("ffc8e4"),
		"noir": Color("2c1838"), "milieu": Color("c088b8"), "clair": Color("fffaff"),
		"deux": {"spd": 0.15}, "pouvoir": "Frénésie", "don": "Chaque ennemi vaincu accélère tes coups de %s pendant 4 s, dix fois au plus.", "v": 0.03, "p": 0.005, "u": "%",
		"note": "Elle a mué une fois de trop. On voit la lune à travers ses faux."},
	"temple": {"kind": "juge", "name": "Juge des noyés", "de": "du juge des noyés", "color": Color("6ae8f0"),
		"noir": Color("04182c"), "milieu": Color("1c8098"), "clair": Color("d0fff8"),
		"deux": {"tech": 0.3}, "pouvoir": "Sursis", "don": "Un pouvoir lancé a %s de chances d'être prêt aussitôt.", "v": 0.15, "p": 0.02, "u": "%",
		"note": "Il juge ceux que la rivière a pris. Personne n'a jamais été acquitté."},
	"tombeau": {"kind": "empereur", "name": "Empereur de jade", "de": "de l'empereur de jade", "color": Color("6ae89a"),
		"noir": Color("04201a"), "milieu": Color("2a9a5c"), "clair": Color("e0ffd8"),
		"deux": {"or": 0.6}, "pouvoir": "Garde d'argile", "don": "Toutes les 5 s, un soldat d'argile frappe pour %s fois ton attaque.", "v": 4.0, "p": 1.0, "u": "",
		"note": "Son tombeau était vide. Ses soldats le cherchaient, lui cherchait la sortie."},
	"braises": {"kind": "dragon", "name": "Dragon de nuit", "de": "du dragon de nuit", "color": Color("c08aff"),
		"noir": Color("10061e"), "milieu": Color("6a34c0"), "clair": Color("f0d8ff"),
		"deux": {"atk": 0.5}, "pouvoir": "Sang brûlant", "don": "Tes coups d'arme enflamment : %s fois ton attaque deux fois par seconde.", "v": 0.5, "p": 0.1, "u": "",
		"note": "Son feu n'éclaire pas. On le sent avant de le voir."},
}

const NOTES := {
	"loup": "Il suit les voyageurs trois jours avant de mordre. Le quatrième, il a toujours faim.",
	"sanglier": "Il gratte le sol, puis charge tout droit. Son casque appartenait à quelqu'un.",
	"singe": "Il vole les gourdes et les rend vides. Son bâton, lui, n'a pas été volé.",
	"faucon": "Il plonge de si haut qu'on l'entend après. Regarde ton ombre, pas le ciel.",
	"buffle": "Têtu, lourd, patient. Il encaisse mieux que les autres et le sait.",
	"leopard": "La plus rapide des bambous. Elle ne laisse de traces que quand elle le veut.",
	"bambou": "Une forêt coupée trop tôt s'est relevée. Ses bras portent plus loin qu'on ne croit.",
	"crapaud": "Brigand de père en fils. Il rançonne le pont, même quand il n'y a plus de pont.",
	"araignee": "Sa toile colle aux mains : le coup suivant tarde. Elle compte là-dessus.",
	"renarde": "Trois queues, trois vies, trois noms. Elle répond quand on se trompe.",
	"mariee": "La noce n'a pas eu lieu. Elle attend encore, et tu es en retard.",
	"poupee": "Pliée pour brûler avec les morts. Déchirée, elle se bat en deux moitiés.",
	"jiangshi": "Il avance par bonds, les bras tendus. Le talisman sur son front ne tient plus.",
	"corbeau": "Il prêche aux tombes. Ses plumes volent plus droit que ses paroles.",
	"loup_spectre": "Mort de froid, il chasse encore en meute. La meute aussi est morte.",
	"terracotta": "Huit mille ont été cuits. Un seul avait un nom, et il l'a oublié.",
	"scorpion": "L'or de sa carapace est vrai. Son venin aussi : il pique longtemps après le coup.",
	"goule": "Elle était maigre de son vivant. Cela ne s'est pas arrangé.",
	"lion": "Il garde la porte. Quand il se change en pierre, attends qu'il s'ennuie.",
	"yaksha_braise": "Un démon de la forêt qui a aimé l'incendie. Il frappe lourd et tombe tard.",
	"salamandre": "Elle dort dans les foyers. Éteindre le feu la réveille, l'attiser aussi.",
	"buffle_braise": "Un buffle noir passé par le volcan. Il en est ressorti plus calme, et plus chaud.",
	"golem": "La lave a pris la forme de ce qu'elle a avalé. Quand il frappe le sol, le sol répond.",
	"taureau": "Il règne sur la montagne parce que personne n'est resté pour dire non.",
	"ours": "Il pèse autant que la colline où il dort. Quand il se dresse, la colline manque.",
	"dragon_jade": "Il coule entre les bambous comme une rivière. Les rivières lui obéissent.",
	"mante": "Trois faux, toujours trois. Compte-les, et ne reste pas pour la dernière.",
	"taureau_os": "Le Roi Taureau, sans ce qui le ralentissait. Les os poussent là où il regarde.",
	"juge": "Il lit la sentence avant le procès. C'est plus rapide, et jamais faux.",
	"empereur": "Debout, soldats. Il l'a dit une fois, il y a mille ans, et ils se lèvent encore.",
	"dragon": "Il a soif depuis que la montagne brûle. Il souffle pour s'en plaindre.",
	"cendres": "Tout ce qui a brûlé ici lui appartient. Il vient compter ce qui reste.",
}


## Les créatures dans l'ordre du voyage : [titre, clés]. Une créature de deux paysages n'est écrite qu'une fois.
static func pages() -> Array:
	var l := []
	var vu := []
	for c: Dictionary in Data.CHAPTERS:
		var p := []
		for k: String in c.mobs + c.boss:
			if not vu.has(k):
				vu.append(k)
				p.append(k)
		p.append("rare_" + str(c.ground))
		l.append([c.name, p])
	return l


static func toutes() -> Array:
	var l := []
	for p: Array in pages():
		l += p[1]
	return l


static func genre(k: String) -> String: return "rare" if k.begins_with("rare_") else "gardien" if Data.ENEMIES[k].hp > 9.0 else "monstre"
static func espece(k: String) -> String: return RARES[k.trim_prefix("rare_")].kind if k.begins_with("rare_") else k
static func nom(k: String) -> String: return RARES[k.trim_prefix("rare_")].name if k.begins_with("rare_") else Data.ENEMIES[k].name
static func note(k: String) -> String: return RARES[k.trim_prefix("rare_")].note if k.begins_with("rare_") else NOTES[k]


static func lieux(k: String) -> String:
	var l := PackedStringArray()
	for c: Dictionary in Data.CHAPTERS:
		if k == "rare_" + str(c.ground) or k in c.mobs or k in c.boss:
			l.append(c.name)
	return ", ".join(l)


static func etoiles(k: String, n: float) -> int: return PALIERS[genre(k)].filter(func(p: int) -> bool: return n >= p).size()


## Couleurs d'un gardien rare sur sa silhouette (shaders/actor.gdshader).
static func habille(m: ShaderMaterial, rare: String) -> void:
	m.set_shader_parameter("rare", 0.86)
	for k: String in ["noir", "milieu", "clair"]:
		var c: Color = RARES[rare][k]
		m.set_shader_parameter("r_" + k, Vector3(c.r, c.g, c.b))
