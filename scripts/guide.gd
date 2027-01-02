class_name Guide
## Début de partie : les écrans s'ouvrent un à un, et la lanterne présente chacun.
## Un écran est ouvert à son étape, ou dès qu'une mission y envoie : on ne reste jamais bloqué.
## Ce qui a été atteint une fois reste ouvert après une renaissance.

## « dit » vide : ouvert sans un mot, avec la seule marque « Neuf ». Deux lignes au plus par réplique, pour laisser sa place au bouton.
const ECRANS := {
	"entrainement": {"stage": 1}, "quetes": {"stage": 1},
	"equipement": {"stage": 2},
	"invocation": {"stage": 2, "dit": ["Arsenal est ouvert. Le jade y attire ce que d'autres ont perdu.", "Invoque dix objets d'un coup, puis porte le meilleur."]},
	"benedictions": {"stage": 3, "dit": ["Les trois sceaux, en haut à gauche : attaque, or, expérience.", "Cinq minutes chacun, puis ils se rechargent seuls. Touche-les souvent."]},
	"techniques": {"stage": 4, "dit": ["Tes pouvoirs ont leur page, dans Héros. Tu en emportes six au combat."]},
	"presence": {"stage": 5, "dit": ["Reviens chaque jour, il y aura un cadeau pour toi dans le Journal."]},
	"royaume": {"stage": 6, "dit": ["Aventure est ouvert. Une grotte pleine de pièces, une source de jade : trois essais par jour.", "Et une tour. Je n'en ai jamais vu le haut."]},
	"missions": {"stage": 8, "dit": ["Cinq petites missions par jour, et des succès qui ne s'effacent pas."]},
	"percee": {"stage": 9, "dit": ["Il y a un mur entre toi et le rang suivant. Avec assez d'or et de niveaux, il cède.", "Attaque et vie doublées à chaque fois. Cela vaut le coup d'épaule."]},
	"fete": {"stage": 10}, "recit": {"stage": 11},
	"carte": {"stage": 12, "dit": ["J'ai dessiné une carte. Tu peux revenir sur une étape déjà passée."]},
	"talents": {"stage": 13, "dit": ["Chaque niveau te donne un point de talent. Il y en a déjà plusieurs qui attendent."]},
	"heros": {"stage": 14, "dit": ["Ton arme n'est pas la seule. Il y en a huit, et le fer que tu ramasses les rend plus fortes."]},
	"runes": {"stage": 15, "dit": ["Les élites laissent tomber des runes. Pose la première sur ton arme."]},
	"tenues": {"stage": 17, "dit": ["Troupe est ouvert. D'autres voyageurs veulent nous rejoindre.", "Joue celui que tu veux, chacun a son pouvoir."]},
	"compagnons": {"stage": 21, "dit": ["Les petits aussi savent se battre. Un compagnon t'aide au combat et grandit avec toi."]},
	"bestiaire": {"stage": 25, "dit": ["Je note tout ce qu'on croise. Plus une fiche est remplie, plus tu frappes fort."]},
	"ensembles": {"stage": 27, "dit": ["Les gardiens rares portent un masque, des gants, des bottes. Réunis les trois, tu verras."]},
	"expeditions": {"stage": 30, "dit": ["Ceux que tu ne joues pas peuvent partir au loin et rapporter de quoi grandir."]},
	"colosse": {"stage": 35, "dit": ["Un géant passe chaque semaine. Tu as une minute pour lui briser des barres."]},
	"renaissance": {"stage": 90, "dit": ["Ce monde a une fin. À l'étape 100, tu pourras renaître et recommencer plus fort."]},
	"defis": {"stage": 0, "dit": ["Te revoilà au début. Tu peux aussi y revenir les mains liées, et y gagner pour toujours."]},
}
const BEAUCOUP := 2                 ## au-delà, une seule phrase pour tout annoncer

static var libre := false           ## essais et captures : tout est ouvert
static var _mission := {}           ## écran : première mission qui y envoie


static func ouvert(id: String) -> bool:
	if libre or not ECRANS.has(id):
		return true
	if _mission.is_empty():
		for i in range(Data.QUESTS.size() - 1, -1, -1):
			_mission[Data.QUESTS[i].panel] = i
	match id:
		"defis": return Game.defi_open()
		"ensembles": if not Game.parures.is_empty(): return true       # une pièce trouvée avant l'heure
		"renaissance": if Game.births > 0: return true
	return Game.reach() >= ECRANS[id].stage or Game.quest >= _mission.get(id, 1 << 30)


static func section_ouverte(i: int) -> bool: return Drawer.SECTIONS[i].tabs.any(ouvert)
static func neuf(id: String) -> bool: return Game.guide.get(id, 0) == 1
static func section_neuve(i: int) -> bool: return Drawer.SECTIONS[i].tabs.any(neuf)


## Les écrans qui viennent de s'ouvrir, marqués « Neuf » au passage. Ceux du tout premier départ n'ont pas besoin de marque.
static func nouveaux() -> Array:
	if libre:
		return []
	var l := ECRANS.keys().filter(func(id: String) -> bool: return not Game.guide.has(id) and ouvert(id))
	for id: String in l:
		Game.guide[id] = 2 if ECRANS[id].stage == 1 or id == "benedictions" else 1
	return l


## Le prochain écran à s'ouvrir dans une section, "" quand tout y est.
static func prochain(i: int) -> String:
	var l: Array = Drawer.SECTIONS[i].tabs.filter(func(id: String) -> bool: return not ouvert(id))
	l.sort_custom(func(a: String, b: String) -> bool: return _rang(a) < _rang(b))
	return "" if l.is_empty() else l[0]


static func _rang(id: String) -> int: return 9999 if id == "defis" else int(ECRANS[id].stage)
static func quand(id: String) -> String: return "Plus tard" if id == "defis" else "Étape %d" % ECRANS[id].stage
static func avis(id: String) -> String: return "%s : %s" % [Drawer.TITLES[id], "après ta première renaissance" if id == "defis" else "à l'étape %d" % ECRANS[id].stage]


## Ce que dit la lanterne pour ces écrans : [[qui, réplique], ...]
static func paroles(l: Array) -> Array:
	if l.size() > BEAUCOUP:
		return [["L", "Quel chemin ! %d pages se sont ouvertes. Elles portent la marque Neuf." % l.size()]]
	return ECRANS[l[0]].dit.map(func(t: String) -> Array: return ["L", t])
