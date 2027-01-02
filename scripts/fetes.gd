class_name Fetes
## La fête du week-end, samedi et dimanche : quatre thèmes qui tournent. Les lampions ramassés se comptent, ils ne se dépensent pas.
## Chaque palier donne un cadeau ; le sixième, la lanterne du thème, ou un niveau de plus si on l'a déjà.

const STAGE := 10                    ## première étape où l'on y a droit
const PALIERS := [50, 150, 300, 500, 750, 1000, 1300, 1600, 2000, 2500]
const CADEAUX := [["jade", 100], ["fer", 30], ["rune", 1], ["jade", 200], ["objet", 15], ["lampe", 1], ["braise", 5], ["jade", 300], ["rune", 3], ["parure", 1]]
const ENCORE := 500                  ## après le dernier palier, un cadeau de plus tous les ENCORE lampions, sans fin
const ENCORE_JADE := 60
const NIVEAU_MAX := 5
const PAR_ENNEMI := 0.04             ## lampions par ennemi vaincu : un par étape
const GAIN := {"elite": 2.0, "gardien": 3.0, "rare": 25.0, "vole": 10.0, "echappe": 4.0}
const VOL := 14.0                    ## secondes que met un lampion volant à passer
const ATTENTE := [70.0, 110.0]       ## secondes entre deux

const THEMES := [
	{"id": "rouge", "name": "Fête des lampions", "regle": "Les lampions volants passent trois fois plus souvent.", "lampe": "Lanterne rouge", "color": Color("ff7a5a"),
		"noir": Color("2a0810"), "milieu": Color("d8342c"), "clair": Color("ffe08a"), "boost": "or", "v": 0.3, "p": 0.1, "dit": "Or +%d %%"},
	{"id": "renard", "name": "Nuit dorée", "regle": "Les monstres dorés sortent deux fois plus souvent.", "lampe": "Lanterne d'or", "color": Color("ffce5a"),
		"noir": Color("3a1a06"), "milieu": Color("e0a020"), "clair": Color("fff8c8"), "boost": "xp", "v": 0.3, "p": 0.1, "dit": "Expérience +%d %%"},
	{"id": "jade", "name": "Grande chasse", "regle": "Les gardiens rares passent trois fois plus souvent.", "lampe": "Lanterne de jade", "color": Color("7af0a8"),
		"noir": Color("04241c"), "milieu": Color("2aa868"), "clair": Color("e4ffdc"), "boost": "hp", "v": 0.3, "p": 0.1, "dit": "Vie +%d %%"},
	{"id": "etoile", "name": "Pluie d'étoiles", "regle": "Expérience et bestiaire comptent double.", "lampe": "Lanterne d'étoiles", "color": Color("a8b4ff"),
		"noir": Color("0c0c30"), "milieu": Color("4a58d8"), "clair": Color("f0f4ff"), "boost": "atk", "v": 0.3, "p": 0.1, "dit": "Attaque +%d %%"},
]


static func theme(semaine: int) -> Dictionary: return THEMES[posmod(semaine, THEMES.size())]


static func lampe(id: String) -> Dictionary:
	for t: Dictionary in THEMES:
		if t.id == id:
			return t
	return {}


static func valeur(id: String, l: int) -> float: return lampe(id).v + lampe(id).p * (l - 1)
static func texte(id: String, l: int) -> String: return lampe(id).dit % roundi(valeur(id, l) * 100.0)


## Paliers franchis avec n lampions.
static func franchis(n: float) -> int:
	return PALIERS.filter(func(p: int) -> bool: return n >= p).size() + maxi(0, int((n - PALIERS[-1]) / ENCORE))


static func seuil(i: int) -> int: return PALIERS[i] if i < PALIERS.size() else PALIERS[-1] + ENCORE * (i - PALIERS.size() + 1)
static func cadeau(i: int) -> Array: return CADEAUX[i] if i < CADEAUX.size() else ["jade", ENCORE_JADE]


## Couleurs d'une lanterne sur le dessin de la petite lanterne (shaders/actor.gdshader) ; "" : la sienne.
static func habille(m: ShaderMaterial, id: String) -> void:
	m.set_shader_parameter("rare", 0.0 if id == "" else 0.85)
	for k: String in ["noir", "milieu", "clair"] if id != "" else []:
		var c: Color = lampe(id)[k]
		m.set_shader_parameter("r_" + k, Vector3(c.r, c.g, c.b))
