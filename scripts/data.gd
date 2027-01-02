class_name Data
## Constantes du jeu : chapitres, monstres, techniques, équipement, quêtes.

const KILLS_PER_STAGE := 25
const STAGES_PER_CHAPTER := 20
const GUARD_EVERY := 10              ## un gardien à mi-chemin du paysage, l'autre au bout ; un géant garde les autres étapes
const BOSS_TIME := 30.0
const MAX_ENEMIES := 16

## Progression sans fin. Par étape : vie et attaque des monstres, or qu'ils laissent.
## L'entraînement payé avec cet or fait gagner environ x1,22 d'attaque par étape : chaque étape demande un peu plus de temps
## que la précédente. La percée comble l'écart, et l'expérience qu'elle demande vient toujours : aucun mur n'est définitif.
## Repères pour une heure de jeu par jour : les cinq paysages en un à deux jours, la renaissance possible dès le deuxième,
## le dernier pouvoir vers la fin de la deuxième semaine. Mesurés par tests/sim.gd, « jours » et « infini ».
const FOE_HP := 1.48
const FOE_ATK := 1.45
const FOE_GOLD := 1.25
const XP_COST := 20.0                ## expérience du niveau n : XP_COST x n^XP_POW
const XP_POW := 1.35
const TRAIN := 4.0                   ## prix de tout l'entraînement
const FOE_XP := 0.05                 ## expérience en plus par étape
## Absence : au-delà de AWAY_MIN secondes, le jeu a continué seul, AWAY_MAX au plus, à AWAY_RATE monstres par seconde
## (vingt à trente fois moins qu'en jouant). AWAY_GOLD : la même chose quand le joueur ne veut que de l'or.
const AWAY_MIN := 120.0
const AWAY_MAX := 24.0 * 3600.0
const AWAY_RATE := 0.15
const AWAY_SPARE := 1.05             ## marge demandée devant un gardien pour le passer sans témoin
const AWAY_GOLD := 0.2
const STEP := 25                     ## palier d'entraînement : x2

## boss : les deux gardiens du paysage, à mi-chemin puis à la dernière étape.
## nuit : force du halo de la lanterne ; herbe : couleur des brins soulevés par la course.
const CHAPTERS := [
	{"name": "Sentier de montagne", "ground": "montagne", "mobs": ["loup", "sanglier", "singe", "faucon", "buffle"], "boss": ["taureau", "ours"], "nuit": 0.0, "herbe": Color("7ccf5a")},
	{"name": "Bambouseraie", "ground": "bambous", "mobs": ["leopard", "bambou", "crapaud", "araignee", "renarde"], "boss": ["dragon_jade", "mante"], "nuit": 0.0, "herbe": Color("b4cc60")},
	{"name": "Temple des mariées", "ground": "temple", "mobs": ["mariee", "poupee", "jiangshi", "corbeau", "loup_spectre"], "boss": ["taureau_os", "juge"], "nuit": 1.0, "herbe": Color("7ba4bc")},
	{"name": "Tombeau d'argile", "ground": "tombeau", "mobs": ["terracotta", "scorpion", "goule", "lion", "buffle"], "boss": ["taureau", "empereur"], "nuit": 0.0, "herbe": Color("d8b474")},
	{"name": "Mont des braises", "ground": "braises", "mobs": ["yaksha_braise", "salamandre", "buffle_braise", "golem", "renarde"], "boss": ["dragon", "cendres"], "nuit": 0.7, "herbe": Color("ff8a3a")},
]

## Mondes : les cinq paysages recommencent toutes les WORLD étapes, sous d'autres couleurs et avec une règle.
## Après le dernier, on refait le tour : chaque monde garde sa règle et prend aussi celle du suivant.
## Finir un monde donne sa relique, qui retourne la règle à l'avantage du héros ; la finir encore la renforce.
## v, p : force de la relique au niveau 1, puis par niveau, jusqu'à borne ; u : unité écrite (« % » : fraction).
## teinte : réglages de shaders/teinte.gdshaderinc, pour le décor seulement ; nuages et grains : comme Paysage.TEMPS.
const WORLD := 100
const MONDES := [
	{"id": "vivants", "name": "Monde des vivants", "regle": "Aucune règle. C'est ici que tout commence.", "color": Color("8fe08a"),
		"relique": "Bottes du pèlerin", "don": "Une étape déjà connue demande %s ennemis de moins.", "v": 10.0, "p": 2.0, "borne": 20.0, "u": ""},
	{"id": "automne", "name": "Automne sans fin", "regle": "Les monstres explosent en mourant.", "color": Color("ffa03c"),
		"relique": "Graine de braise", "don": "Tes ennemis vaincus explosent : %s fois ton attaque autour d'eux.", "v": 0.8, "p": 0.3, "u": "",
		"teinte": {"feuille": Vector3(1.42, 0.80, 0.34), "feuillage": 1.0, "noir": Vector3(0.12, 0.04, 0.08), "milieu": Vector3(0.66, 0.32, 0.16), "clair": Vector3(1.0, 0.86, 0.55), "mele": 0.36},
		"nuages": Color(0.25, 0.06, 0.02, 0.13), "va": Vector2(20, 6), "grains": [70, ["ff9a30", "e8582a", "ffcc50"], "feuille", 34.0, 44.0, false]},
	{"id": "hiver", "name": "Hiver blanc", "regle": "Une coque de glace avale le premier coup.", "color": Color("a8dcff"),
		"relique": "Manteau de givre", "don": "Il annule un coup reçu toutes les %s secondes.", "v": 10.0, "p": -1.0, "borne": 4.0, "u": "",
		"teinte": {"noir": Vector3(0.07, 0.11, 0.24), "milieu": Vector3(0.70, 0.81, 0.94), "clair": Vector3(1.0, 1.0, 1.0), "mele": 0.80, "coiffe": 4.0},
		"nuages": Color(0.16, 0.26, 0.46, 0.12), "va": Vector2(-16, 5), "grains": [130, ["ffffff", "e4f0ff", "c4dcf8"], "flocon", 38.0, -22.0, false]},
	{"id": "orage", "name": "Orage éternel", "regle": "La foudre tombe, sur eux comme sur toi.", "color": Color("ffe14a"),
		"relique": "Tambour du tonnerre", "don": "Tes critiques appellent la foudre : %s fois ton attaque.", "v": 2.0, "p": 0.6, "u": "",
		"teinte": {"sature": 0.55, "noir": Vector3(0.02, 0.03, 0.10), "milieu": Vector3(0.29, 0.33, 0.52), "clair": Vector3(0.72, 0.78, 0.92), "mele": 0.58},
		"nuages": Color(0.02, 0.02, 0.10, 0.24), "va": Vector2(46, 10), "grains": [150, ["a8c0e8", "7c98cc", "d0e0ff"], "pluie", 420.0, -110.0, false]},
	{"id": "sang", "name": "Lune de sang", "regle": "Les monstres se soignent en te blessant.", "color": Color("ff5a6a"),
		"relique": "Coupe écarlate", "don": "Chaque ennemi vaincu te rend %s de ta vie.", "v": 0.02, "p": 0.005, "borne": 0.05, "u": "%",
		"teinte": {"noir": Vector3(0.09, 0.01, 0.07), "milieu": Vector3(0.62, 0.10, 0.18), "clair": Vector3(1.0, 0.66, 0.60), "mele": 0.84},
		"nuages": Color(0.30, 0.0, 0.06, 0.18), "va": Vector2(-8, 3), "grains": [70, ["ff4a5a", "ff8a80", "c01838"], "petale", 24.0, 20.0, false]},
	{"id": "encre", "name": "Monde d'encre", "regle": "Un mort sur trois se relève en ombre.", "color": Color("d8d0c0"),
		"relique": "Pinceau du vide", "don": "Ton ombre répète un coup d'arme sur %s.", "v": 6.0, "p": -1.0, "borne": 2.0, "u": "",
		"teinte": {"noir": Vector3(0.05, 0.05, 0.08), "milieu": Vector3(0.50, 0.48, 0.45), "clair": Vector3(0.97, 0.94, 0.86), "mele": 0.95},
		"nuages": Color(0.05, 0.05, 0.08, 0.16), "va": Vector2(6, 2), "grains": [46, ["16141c", "3a3640", "26222c"], "luciole", 16.0, 12.0, false]},
]
const MONDE_JADE := 300              ## à la première arrivée dans un monde

const UPGRADES := {
	"atk": {"name": "Attaque", "icon": "arme_4", "cost": 12.0, "growth": 1.09, "stage": 1, "max": 0},
	"hp": {"name": "Vie", "icon": "habit_5", "cost": 12.0, "growth": 1.09, "stage": 1, "max": 0},
	"spd": {"name": "Vitesse d'attaque", "icon": "arme_2", "cost": 40.0, "growth": 1.22, "stage": 3, "max": 50},
	"crit": {"name": "Coup critique", "icon": "arme_5", "cost": 60.0, "growth": 1.16, "stage": 6, "max": 100},
	"rec": {"name": "Récupération", "icon": "pendentif_1", "cost": 30.0, "growth": 1.18, "stage": 9, "max": 60},
}

## Pseudo : longueur permise et mots tirés au hasard.
const NAME_MAX := 12
const NAME_A := ["Lame", "Ombre", "Brume", "Lune", "Tigre", "Grue", "Renard", "Jade", "Encre", "Pluie", "Braise", "Loup"]
const NAME_B := ["Rouge", "Pâle", "Sage", "Agile", "Calme", "Libre", "Jaune", "Fauve", "Rapide"]

## Sept familles de pouvoirs. Deux pouvoirs équipés d'une même classe donnent « deux », trois ajoutent « trois ».
## boost : même clés que BOOSTS ; les effets sans boost (brûlure, gel, arc, exécution) sont joués par battle.gd.
const CLASSES := {
	"feu": {"name": "Feu", "color": Color("ff7a1c"), "glyph": "feu", "deux": "Attaque +25 %", "trois": "Tes pouvoirs enflamment : brûlure de 3 s", "boost2": {"atk": 0.25}, "boost3": {}},
	"givre": {"name": "Givre", "color": Color("3cc8ff"), "glyph": "eau", "deux": "Vie +40 %", "trois": "Tes pouvoirs gèlent une fois sur quatre, dégâts x1,5 aux ennemis gelés", "boost2": {"hp": 0.40}, "boost3": {}},
	"foudre": {"name": "Foudre", "color": Color("ffe14a"), "glyph": "foudre", "deux": "Vitesse d'attaque +15 %", "trois": "Tes critiques lancent un arc sur l'ennemi voisin", "boost2": {"spd": 0.15}, "boost3": {}},
	"astre": {"name": "Astres", "color": Color("ffc23c"), "glyph": "lune", "deux": "Dégâts des pouvoirs +30 %", "trois": "Recharge des pouvoirs -20 %", "boost2": {"tech": 0.30}, "boost3": {"cd": 0.20}},
	"acier": {"name": "Acier", "color": Color("5aa8ff"), "glyph": "lames", "deux": "Chance de critique +8 %", "trois": "Dégâts critiques +80 %", "boost2": {"crit": 0.08}, "boost3": {"critp": 0.80}},
	"bois": {"name": "Bois", "color": Color("84dc5c"), "glyph": "bois", "deux": "Récupération +2 % de la vie par seconde", "trois": "Or +60 %", "boost2": {"rec": 0.02}, "boost3": {"or": 0.60}},
	"ombre": {"name": "Ombre", "color": Color("d23cff"), "glyph": "ombre", "deux": "Dégâts aux gardiens +25 %", "trois": "Achève les ennemis sous 20 % de vie", "boost2": {"boss": 0.25}, "boost3": {}},
}
## Six pouvoirs de six classes différentes.
const HARMONIE := {"atk": 0.20, "hp": 0.20}
const HARMONIE_TEXT := "Harmonie : six classes, Attaque et Vie +20 %"
const SLOTS := 6

## Pouvoirs. power : multiple de l'attaque par impact ; stage : étape de déblocage ; cl : classe.
const SPELLS := {
	"feu": {"name": "Pluie de braises", "desc": "Des météores s'abattent sur les ennemis.", "cd": 6.0, "power": 1.9, "stage": 1, "cl": "feu"},
	"tornade": {"name": "Tornade ardente", "desc": "Une colonne de feu poursuit les ennemis.", "cd": 9.0, "power": 1.4, "stage": 28, "cl": "feu"},
	"pilier": {"name": "Colonnes de flammes", "desc": "Le sol crache cinq piliers de feu.", "cd": 9.0, "power": 8.0, "stage": 85, "cl": "feu"},
	"eau": {"name": "Givre dressé", "desc": "Des cristaux jaillissent et gèlent.", "cd": 8.0, "power": 2.2, "stage": 7, "cl": "givre"},
	"vague": {"name": "Grande vague", "desc": "Deux vagues partent du héros et emportent tout.", "cd": 7.5, "power": 5.8, "stage": 42, "cl": "givre"},
	"blizzard": {"name": "Blizzard", "desc": "Une tempête de neige tourne autour du héros.", "cd": 10.0, "power": 1.0, "stage": 110, "cl": "givre"},
	"foudre": {"name": "Arc de foudre", "desc": "Six éclairs frappent au hasard.", "cd": 4.5, "power": 2.3, "stage": 2, "cl": "foudre"},
	"boule": {"name": "Perles d'orage", "desc": "Trois orbes chargés rebondissent d'ennemi en ennemi.", "cd": 7.5, "power": 0.7, "stage": 35, "cl": "foudre"},
	"orage": {"name": "Nuée d'orage", "desc": "Un nuage noir foudroie tout ce qui passe dessous.", "cd": 10.0, "power": 3.3, "stage": 95, "cl": "foudre"},
	"lune": {"name": "Lune tranchante", "desc": "Un croissant géant traverse la mêlée.", "cd": 6.5, "power": 3.1, "stage": 4, "cl": "astre"},
	"etoiles": {"name": "Chute d'étoiles", "desc": "Des étoiles filantes criblent le terrain.", "cd": 8.0, "power": 2.0, "stage": 50, "cl": "astre"},
	"soleil": {"name": "Soleil levant", "desc": "Un soleil s'ouvre et brûle en trois vagues.", "cd": 9.5, "power": 4.0, "stage": 130, "cl": "astre"},
	"lames": {"name": "Pluie de lames", "desc": "Des épées de lumière tombent du ciel.", "cd": 7.0, "power": 1.6, "stage": 11, "cl": "acier"},
	"dagues": {"name": "Danse des dagues", "desc": "Le héros bondit d'ennemi en ennemi.", "cd": 7.5, "power": 3.5, "stage": 66, "cl": "acier"},
	"faux": {"name": "Grande faucheuse", "desc": "Deux coups de faux balaient tout autour.", "cd": 7.0, "power": 4.2, "stage": 190, "cl": "acier"},
	"feuilles": {"name": "Danse des feuilles", "desc": "Trois tourbillons de feuilles coupantes.", "cd": 7.5, "power": 0.5, "stage": 22, "cl": "bois"},
	"ronces": {"name": "Ronces vives", "desc": "Des épines percent le sol et retiennent.", "cd": 8.0, "power": 7.0, "stage": 75, "cl": "bois"},
	"lotus": {"name": "Lotus de vie", "desc": "Une fleur soigne le héros et repousse les ennemis.", "cd": 12.0, "power": 6.5, "stage": 240, "cl": "bois"},
	"ombre": {"name": "Sceau des ombres", "desc": "Un cercle attire et consume.", "cd": 9.5, "power": 0.65, "stage": 16, "cl": "ombre"},
	"mains": {"name": "Mains du puits", "desc": "Des bras sortent du sol et broient.", "cd": 8.5, "power": 1.8, "stage": 58, "cl": "ombre"},
	"cranes": {"name": "Crânes errants", "desc": "Un feu follet et ses crânes hantent la mêlée.", "cd": 9.0, "power": 0.65, "stage": 155, "cl": "ombre"},
}

## Pouvoir propre à chaque personnage : il se charge tout seul, en plus des six équipés. Joué par pouvoirs.gd.
## force : mise à niveau d'un personnage à l'autre, mesurée par tests/sim.gd (« pouvoirs »).
const SIGNATURE_CD := 20.0
const SIGNATURES := {
	"voyage": {"name": "Éveil de la lanterne", "desc": "La lanterne éclate en soleil et repousse la nuit.", "force": 0.75, "color": Color("ffc23c")},
	"bambou": {"name": "Forêt soudaine", "desc": "Une bambouseraie de pointes jaillit tout autour.", "force": 1.75, "color": Color("84dc5c")},
	"boxeur": {"name": "Mille poings", "desc": "Vingt coups de poing pleuvent sur la mêlée.", "force": 1.3, "color": Color("ff9a5a")},
	"jade": {"name": "Écaille de jade", "desc": "Soigne la moitié de la vie et protège six secondes.", "force": 1.1, "color": Color("5af0b4")},
	"solitaire": {"name": "Meute fantôme", "desc": "Une meute invisible lacère tous les ennemis.", "force": 0.73, "color": Color("b4c8ff")},
	"renard": {"name": "Flammes de renard", "desc": "Sept feux follets partent en chasse.", "force": 0.38, "color": Color("5af0e6")},
	"duelliste": {"name": "Rose écarlate", "desc": "Huit croissants rouges s'ouvrent comme une fleur.", "force": 0.9, "color": Color("ff4a5a")},
	"nuit": {"name": "Pas de l'ombre", "desc": "Disparaît et frappe huit fois dans le dos.", "force": 1.4, "color": Color("9a6aff")},
	"pretresse": {"name": "Neuf queues", "desc": "Neuf queues de feu fouettent dans toutes les directions.", "force": 0.95, "color": Color("ffb45a")},
	"braise": {"name": "Éruption", "desc": "Un anneau de piliers de feu s'ouvre autour du héros.", "force": 1.7, "color": Color("ff6a1c")},
	"bretteuse": {"name": "Coupe noire", "desc": "Une seule coupe, immense, de chaque côté.", "force": 0.8, "color": Color("c8a0ff")},
	"kunoichi": {"name": "Averse violette", "desc": "Trente lames violettes tombent d'un coup.", "force": 1.15, "color": Color("c86aff")},
	"lune": {"name": "Clair de lune", "desc": "Des rayons de lune soignent et transpercent.", "force": 1.8, "color": Color("a0c8ff")},
	"garde": {"name": "Rempart impérial", "desc": "Le sol tremble. Bouclier et attaque x1,5.", "force": 0.95, "color": Color("ffd25a")},
	"espionne": {"name": "Minuit pile", "desc": "Le temps s'arrête : tout gèle, puis tout tombe.", "force": 1.15, "color": Color("e07aff")},
	"marchand": {"name": "Pluie de lingots", "desc": "L'or tombe du ciel. Gains x3 pendant huit secondes.", "force": 1.1, "color": Color("ffd23a")},
	"dragon": {"name": "Météores d'or", "desc": "Douze météores et un feu d'artifice.", "force": 0.87, "color": Color("ffc83c")},
	"general": {"name": "Marche des armées", "desc": "La terre se soulève en lignes de lances.", "force": 1.9, "color": Color("e0a050")},
	"oni": {"name": "Massue de l'enfer", "desc": "Trois séismes, puis la rage : frappe deux fois plus vite.", "force": 0.54, "color": Color("ff3a2a")},
	"selene": {"name": "Éclipse", "desc": "La lune noire attire tout, puis se rouvre.", "force": 0.86, "color": Color("d08aff")},
	"long": {"name": "Souffle du dragon", "desc": "Un torrent de feu balaie tout le cercle.", "force": 0.53, "color": Color("ff8a2a")},
	"moine": {"name": "Cent huit perles", "desc": "Deux cercles de perles tournent et broient la mêlée.", "force": 0.16, "color": Color("ffb03c")},
	"archere": {"name": "Volée du couchant", "desc": "Trois volées de flèches percent tout, puis une dernière tout autour.", "force": 0.4, "color": Color("a4e07a")},
	"flamme": {"name": "Danse du brasier", "desc": "Quatre tornades de feu s'écartent en tournant.", "force": 0.6, "color": Color("ff5a3a")},
	"samourai": {"name": "Cinq traversées", "desc": "Cinq charges éclair. Tout ce qui est sur la ligne est tranché.", "force": 0.65, "color": Color("ffd75a")},
	"opera": {"name": "Cinq visages", "desc": "Feu, givre, foudre, ombre, puis le visage blanc qui soigne.", "force": 0.7, "color": Color("ff5a6a")},
	"forgeron": {"name": "Enclume du ciel", "desc": "Une enclume tombe et sonne trois fois. Attaque x1,5.", "force": 0.42, "color": Color("ff9a3a")},
}

## Arbre de talents : un point par niveau de personnage. Chaque branche se descend ; la dernière case n'a pas de fin.
## v : gain par point ; k : clé de BOOSTS.
const TALENTS := [
	{"name": "Lame", "color": Color("ff8a5a"), "nodes": [
		{"name": "Tranchant", "icon": "obj_arme_0", "k": "atk", "v": 0.05, "max": 10},
		{"name": "Coup sûr", "icon": "obj_arme_5", "k": "crit", "v": 0.01, "max": 8},
		{"name": "Main leste", "icon": "obj_arme_2", "k": "spd", "v": 0.03, "max": 8},
		{"name": "Point vital", "icon": "obj_arme_3", "k": "critp", "v": 0.10, "max": 10},
		{"name": "Maître d'armes", "icon": "obj_arme_4", "k": "atk", "v": 0.10, "max": 0}]},
	{"name": "Esprit", "color": Color("7ab4ff"), "nodes": [
		{"name": "Souffle long", "icon": "ic_techniques", "k": "tech", "v": 0.05, "max": 10},
		{"name": "Peau de jade", "icon": "obj_habit_1", "k": "hp", "v": 0.06, "max": 10},
		{"name": "Esprit vif", "icon": "horloge", "k": "cd", "v": 0.02, "max": 8},
		{"name": "Vraie nature", "icon": "ic_tenues", "k": "sign", "v": 0.10, "max": 10},
		{"name": "Maître des arts", "icon": "ic_invocation", "k": "tech", "v": 0.10, "max": 0}]},
	{"name": "Fortune", "color": Color("ffd25a"), "nodes": [
		{"name": "Main d'or", "icon": "or", "k": "or", "v": 0.08, "max": 10},
		{"name": "Sagesse", "icon": "tome", "k": "xp", "v": 0.05, "max": 10},
		{"name": "Vigueur", "icon": "obj_pendentif_1", "k": "rec", "v": 0.003, "max": 8},
		{"name": "Chasseur de rois", "icon": "pt_crane", "k": "boss", "v": 0.06, "max": 10},
		{"name": "Bonne étoile", "icon": "obj_pendentif_4", "k": "or", "v": 0.12, "max": 0}]},
]
const TALENT_STEP := 3               ## points à placer dans une case pour ouvrir la suivante

## Renaissance : on repart de l'étape 1 avec des braises, qui achètent des bonus définitifs. mul : effet par niveau (voir Game.perk_l).
const REBIRTH := 100
const BRAISE_STAGE := 12.0           ## braises : (étape / BRAISE_STAGE)^BRAISE_POW
const BRAISE_POW := 1.7
const RECORD_JADE := 5               ## par étape jamais atteinte
const PERKS := {
	"atk": {"name": "Ardeur", "desc": "Attaque x1,5", "icon": "obj_arme_4", "mul": 1.5, "cost": 1, "step": 1, "max": 0},
	"hp": {"name": "Endurance", "desc": "Vie x1,5", "icon": "obj_habit_5", "mul": 1.5, "cost": 1, "step": 1, "max": 0},
	"or": {"name": "Prospérité", "desc": "Or x1,6", "icon": "or", "mul": 1.6, "cost": 1, "step": 1, "max": 0},
	"xp": {"name": "Mémoire", "desc": "Expérience +30 %", "icon": "tome", "mul": 0.3, "cost": 2, "step": 1, "max": 0},
	"elan": {"name": "Élan", "desc": "Départ 10 étapes plus loin", "icon": "pt_avancer", "mul": 10.0, "cost": 3, "step": 2, "max": 0},
}

## Une arme, une façon de frapper. speed et power se compensent ; spin : frappe tout autour à chaque coup.
## ligne : portée d'un coup qui transperce ; tire : ramène l'ennemi ; choc : dégâts au sol au 3e coup ; onde : croissant lancé au 3e coup.
## fx : planche du coup, « coup_<arme> » sinon ; recul : force qui repousse.
const WEAPONS := {
	"jian": {"name": "Épéiste", "desc": "Épée droite : rapide et équilibrée.", "power": 1.0, "speed": 1.0, "reach": 40.0, "size": 1.0, "spin": false},
	"baton": {"name": "Moine", "desc": "Bâton : chaque coup frappe tout autour.", "power": 0.72, "speed": 1.2, "reach": 41.0, "size": 1.0, "spin": true},
	"guandao": {"name": "Guerrier", "desc": "Hallebarde : lente, large et puissante.", "power": 1.75, "speed": 0.62, "reach": 52.0, "size": 1.25, "spin": false},
	"lance": {"name": "Lancier", "desc": "Lance : frappe de loin et transperce toute une file.", "power": 1.15, "speed": 0.95, "reach": 72.0, "size": 1.0, "spin": false, "ligne": 150.0},
	"hache": {"name": "Ravageur", "desc": "Hache runique : très lente, énorme. Le 3e coup fend le sol.", "power": 2.2, "speed": 0.46, "reach": 46.0, "size": 2.0, "spin": false, "choc": 1.5},
	"eventail": {"name": "Danseur", "desc": "Éventail de fer : très rapide, touche autour et repousse.", "power": 0.52, "speed": 1.65, "reach": 41.0, "size": 0.7, "spin": true, "recul": 1.7},
	"croissant": {"name": "Faucheur", "desc": "Croissant de lune : accroche les ennemis et les ramène.", "power": 1.1, "speed": 0.92, "reach": 50.0, "size": 1.0, "spin": false, "tire": true, "fx": "faux"},
	"sabre": {"name": "Sabreur", "desc": "Sabre à garde de lune : le 3e coup lance un croissant.", "power": 0.85, "speed": 1.08, "reach": 42.0, "size": 1.0, "spin": false, "onde": 1.1},
}

## Amélioration d'une arme au fer stellaire. Le dessin de l'arme change à chaque forme ; ses dons s'ajoutent, pour l'arme tenue.
const LAME_MAX := 50
const LAME_ATK := 0.05               ## attaque par niveau ; un cinquième pour les armes laissées de côté
const FER := {"elite": 1, "boss": 3, "coffre": 4, "etage": 10}
const FORMES := [
	{"l": 1, "name": "Simple", "desc": "", "color": Color.WHITE, "boost": {}},
	{"l": 10, "name": "Dorée", "desc": "Vitesse +10 %", "color": Color("ffd76a"), "boost": {"spd": 0.10}},
	{"l": 20, "name": "Runique", "desc": "Chances de critique +10 %", "color": Color("7ae8ff"), "boost": {"crit": 0.10}},
	{"l": 35, "name": "Ardente", "desc": "Le 3e coup explose", "color": Color("ff9a4a"), "boost": {}},
	{"l": 50, "name": "Céleste", "desc": "Le 3e coup lance un croissant d'or", "color": Color("ffe88a"), "boost": {"critp": 0.50}},
]

## origin : position des pieds dans l'image ; h : hauteur ; reach : distance d'attaque ; geant : pieds dans la grande planche.
const ENEMIES := {
	"loup": {"name": "Loup des crêtes", "origin": Vector2(29, 45), "geant": Vector2(60, 90), "speed": 62.0, "hp": 1.0, "reach": 31.0, "h": 40.0, "shadow": 27.0},
	"loup_spectre": {"name": "Loup spectral", "origin": Vector2(29, 45), "geant": Vector2(60, 90), "speed": 66.0, "hp": 1.0, "reach": 31.0, "h": 40.0, "shadow": 27.0},
	"buffle": {"name": "Buffle noir", "origin": Vector2(29, 47), "geant": Vector2(58, 92), "speed": 40.0, "hp": 1.7, "reach": 38.0, "h": 44.0, "shadow": 33.0},
	"buffle_braise": {"name": "Buffle de braise", "origin": Vector2(29, 47), "geant": Vector2(58, 92), "speed": 42.0, "hp": 1.7, "reach": 38.0, "h": 44.0, "shadow": 33.0},
	"leopard": {"name": "Panthère des neiges", "origin": Vector2(30, 48), "geant": Vector2(60, 94), "speed": 72.0, "hp": 1.1, "reach": 37.0, "h": 40.0, "shadow": 34.0},
	"renarde": {"name": "Renarde à trois queues", "origin": Vector2(31, 48), "geant": Vector2(63, 96), "speed": 74.0, "hp": 0.9, "reach": 31.0, "h": 52.0, "shadow": 24.0},
	"singe": {"name": "Singe des rochers", "origin": Vector2(33, 50), "geant": Vector2(64, 99), "speed": 54.0, "hp": 1.2, "reach": 31.0, "h": 60.0, "shadow": 19.0},
	"crapaud": {"name": "Crapaud bandit", "origin": Vector2(31, 50), "geant": Vector2(57, 99), "speed": 46.0, "hp": 1.2, "reach": 30.0, "h": 54.0, "shadow": 23.0},
	"goule": {"name": "Goule", "origin": Vector2(30, 49), "geant": Vector2(62, 98), "speed": 56.0, "hp": 0.9, "reach": 29.0, "h": 58.0, "shadow": 18.0},
	"jiangshi": {"name": "Jiangshi", "origin": Vector2(31, 51), "geant": Vector2(63, 102), "speed": 46.0, "hp": 1.3, "reach": 30.0, "h": 60.0, "shadow": 15.0},
	"mariee": {"name": "Mariée fantôme", "origin": Vector2(30, 51), "geant": Vector2(62, 101), "speed": 46.0, "hp": 1.0, "reach": 30.0, "h": 66.0, "shadow": 19.0},
	"terracotta": {"name": "Soldat d'argile", "origin": Vector2(29, 51), "geant": Vector2(59, 101), "speed": 40.0, "hp": 1.6, "reach": 35.0, "h": 66.0, "shadow": 19.0},
	"yaksha": {"name": "Yaksha", "origin": Vector2(37, 64), "geant": Vector2(77, 126), "speed": 42.0, "hp": 2.0, "reach": 37.0, "h": 62.0, "shadow": 23.0},
	"yaksha_braise": {"name": "Yaksha des braises", "origin": Vector2(37, 64), "geant": Vector2(77, 126), "speed": 42.0, "hp": 2.0, "reach": 37.0, "h": 62.0, "shadow": 23.0},
	"sanglier": {"name": "Sanglier cuirassé", "origin": Vector2(30, 48), "geant": Vector2(62, 95), "speed": 58.0, "hp": 1.4, "reach": 34.0, "h": 50.0, "shadow": 28.0, "acte": "charge"},
	"faucon": {"name": "Faucon des cimes", "origin": Vector2(36, 50), "geant": Vector2(71, 98), "speed": 70.0, "hp": 0.9, "reach": 30.0, "h": 64.0, "shadow": 18.0, "acte": "plonge", "vol": 26.0},
	"bambou": {"name": "Esprit du bambou", "origin": Vector2(31, 49), "geant": Vector2(63, 97), "speed": 44.0, "hp": 1.2, "reach": 46.0, "h": 56.0, "shadow": 22.0},
	"araignee": {"name": "Araignée des fourrés", "origin": Vector2(30, 50), "geant": Vector2(62, 98), "speed": 50.0, "hp": 1.2, "reach": 34.0, "h": 54.0, "shadow": 30.0, "acte": "toile"},
	"poupee": {"name": "Poupée de papier", "origin": Vector2(30, 49), "geant": Vector2(62, 97), "speed": 52.0, "hp": 0.8, "reach": 30.0, "h": 56.0, "shadow": 20.0, "acte": "double"},
	"corbeau": {"name": "Moine corbeau", "origin": Vector2(33, 49), "geant": Vector2(63, 97), "speed": 46.0, "hp": 1.1, "reach": 38.0, "h": 60.0, "shadow": 20.0, "acte": "plume"},
	"scorpion": {"name": "Scorpion doré", "origin": Vector2(34, 48), "geant": Vector2(70, 95), "speed": 50.0, "hp": 1.3, "reach": 36.0, "h": 50.0, "shadow": 30.0, "acte": "venin"},
	"lion": {"name": "Lion gardien", "origin": Vector2(33, 48), "geant": Vector2(66, 96), "speed": 44.0, "hp": 1.9, "reach": 34.0, "h": 54.0, "shadow": 27.0, "acte": "pierre"},
	"salamandre": {"name": "Salamandre", "origin": Vector2(34, 47), "geant": Vector2(68, 93), "speed": 56.0, "hp": 1.1, "reach": 34.0, "h": 40.0, "shadow": 28.0, "acte": "braise"},
	"golem": {"name": "Golem de lave", "origin": Vector2(33, 48), "geant": Vector2(67, 95), "speed": 36.0, "hp": 2.2, "reach": 36.0, "h": 58.0, "shadow": 28.0, "acte": "seisme"},
	"ours": {"name": "Ours de la montagne", "origin": Vector2(76, 118), "speed": 32.0, "hp": 24.0, "reach": 63.0, "h": 134.0, "shadow": 50.0},
	"mante": {"name": "Reine mante", "origin": Vector2(77, 119), "speed": 36.0, "hp": 24.0, "reach": 64.0, "h": 134.0, "shadow": 44.0},
	"juge": {"name": "Juge des enfers", "origin": Vector2(82, 119), "speed": 32.0, "hp": 24.0, "reach": 64.0, "h": 138.0, "shadow": 46.0},
	"empereur": {"name": "Empereur d'argile", "origin": Vector2(83, 122), "speed": 32.0, "hp": 24.0, "reach": 65.0, "h": 140.0, "shadow": 48.0},
	"cendres": {"name": "Seigneur des cendres", "origin": Vector2(77, 123), "speed": 33.0, "hp": 24.0, "reach": 65.0, "h": 140.0, "shadow": 48.0},
	"taureau": {"name": "Roi Taureau", "origin": Vector2(81, 119), "speed": 32.0, "hp": 24.0, "reach": 63.0, "h": 134.0, "shadow": 46.0},
	"taureau_os": {"name": "Taureau d'ivoire", "origin": Vector2(81, 119), "speed": 34.0, "hp": 24.0, "reach": 63.0, "h": 134.0, "shadow": 46.0},
	"dragon": {"name": "Dragon des braises", "origin": Vector2(76, 120), "speed": 34.0, "hp": 24.0, "reach": 65.0, "h": 144.0, "shadow": 54.0},
	"dragon_jade": {"name": "Dragon de jade", "origin": Vector2(76, 120), "speed": 34.0, "hp": 24.0, "reach": 65.0, "h": 144.0, "shadow": 54.0},
}
## Attaque propre à chaque gardien, annoncée puis jouée par betes.gd. t : secondes pendant lesquelles il ne fait rien d'autre.
const ATTAQUES := {
	"taureau": {"name": "Charge du roi", "t": 1.3, "color": Color("ff8a5a")},
	"taureau_os": {"name": "Forêt d'os", "t": 1.3, "color": Color("fff0c8")},
	"dragon": {"name": "Torrent de feu", "t": 1.7, "color": Color("ff9a3a")},
	"dragon_jade": {"name": "Vague de jade", "t": 1.2, "color": Color("7af0b4")},
	"ours": {"name": "Poids de la montagne", "t": 1.4, "color": Color("e0c08a")},
	"mante": {"name": "Trois faux", "t": 1.6, "color": Color("a4f07a")},
	"juge": {"name": "Sentence", "t": 1.3, "color": Color("ff6a9a")},
	"empereur": {"name": "Debout, soldats", "t": 1.0, "color": Color("ffc06a")},
	"cendres": {"name": "Pluie de cendres", "t": 1.6, "color": Color("ff7a4a")},
}
const ENEMY_ANIMS := {"walk": 8, "attack": 5}
## Un monstre géant : deux fois plus grand, donc de gros pixels.
const GIANT := 2.0
const GIANT_HP := 16.0

## Rangs : chaque percée multiplie attaque et vie.
const RANKS := ["Mortel", "Disciple", "Adepte", "Maître", "Grand maître", "Ermite", "Immortel", "Céleste", "Astre noir"]
const RANK_POWER := 2.0
const RANK_COST := 2.0

## Équipement : trois pièces, six raretés.
const RARITY := ["Commun", "Raffiné", "Rare", "Épique", "Légendaire", "Mythique"]
const RARITY_COLOR := [Color("c9ced6"), Color("8fe08a"), Color("7fc0ff"), Color("cf9cff"), Color("ffc860"), Color("ff8a78")]
const RARITY_ODDS := [60.0, 28.0, 9.0, 2.5, 0.45, 0.05]
const RARITY_BONUS := [0.10, 0.25, 0.55, 1.2, 2.6, 5.5]
const GEAR := {
	"arme": {"name": "Arme", "stat": "Attaque", "items": ["Lame émoussée", "Lame de bambou", "Lame de rivière", "Lame d'orage", "Lame solaire", "Lame du phénix"]},
	"habit": {"name": "Habit", "stat": "Vie", "items": ["Tunique usée", "Tunique de lin", "Robe d'azur", "Robe de brume", "Robe dorée", "Robe écarlate"]},
	"pendentif": {"name": "Pendentif", "stat": "Or", "items": ["Anneau de pierre", "Anneau de jade", "Anneau d'eau", "Anneau de nuit", "Anneau solaire", "Anneau de sang"]},
}
const DRAW_COST := 10

## Runes : six places, deux par pièce d'équipement, ouvertes par l'étape la plus haute. Chacune change le combat (voir battle.gd).
## v : force au niveau 1, p : gain par niveau ; u : unité écrite (« % » : fraction).
const SOCKETS := [15, 28, 55, 90, 130, 180]
const RUNE_MAX := 10
const RUNES := {
	"echo": {"name": "Écho", "desc": "%s de chances qu'un pouvoir se relance aussitôt.", "v": 0.10, "p": 0.02, "u": "%", "color": Color("c86aff")},
	"sang": {"name": "Sang", "desc": "Tes critiques te rendent %s de ta vie.", "v": 0.010, "p": 0.002, "u": "%", "color": Color("ff4a5a")},
	"epine": {"name": "Épines", "desc": "Qui te frappe reçoit %s fois ton attaque.", "v": 2.0, "p": 0.5, "u": "", "color": Color("84dc5c")},
	"meteore": {"name": "Météore", "desc": "Un coup d'arme sur douze appelle un météore de %s fois ton attaque.", "v": 4.0, "p": 1.0, "u": "", "color": Color("ff7a1c")},
	"phenix": {"name": "Phénix", "desc": "Un coup mortel te laisse à mi-vie, une fois toutes les %s s.", "v": 90.0, "p": -6.0, "u": "", "color": Color("ffb03a")},
	"hate": {"name": "Hâte", "desc": "Chaque ennemi vaincu avance tes pouvoirs de %s s.", "v": 0.10, "p": 0.02, "u": "", "color": Color("5af0e6")},
	"moisson": {"name": "Moisson", "desc": "%s de chances qu'un ennemi laisse dix fois plus d'or.", "v": 0.04, "p": 0.005, "u": "%", "color": Color("ffd23a")},
	"geant": {"name": "Tueur de géants", "desc": "Dégâts +%s aux gardiens et aux élites.", "v": 0.25, "p": 0.05, "u": "%", "color": Color("e0a050")},
	"orage": {"name": "Éclair dormant", "desc": "Toutes les quatre secondes, un éclair de %s fois ton attaque.", "v": 6.0, "p": 1.5, "u": "", "color": Color("ffe14a")},
	"miroir": {"name": "Miroir", "desc": "%s de chances d'annuler un coup reçu.", "v": 0.12, "p": 0.02, "u": "%", "color": Color("b4c8ff")},
	"fracas": {"name": "Fracas", "desc": "Un coup d'arme sur trois fait trembler le sol : %s fois ton attaque.", "v": 1.5, "p": 0.3, "u": "", "color": Color("c08a5a")},
	"aube": {"name": "Aube", "desc": "Devant un gardien, tes pouvoirs sont prêts et ton attaque passe à x1,5 pendant %s s.", "v": 4.0, "p": 1.0, "u": "", "color": Color("fff4bc")},
}

## Élites : un monstre à trait. hp, speed, or : multiples d'un monstre ordinaire.
const ELITES := {
	"rapide": {"name": "Rapide", "hp": 4.0, "speed": 1.9, "or": 6.0, "color": Color("5af0e6")},
	"blinde": {"name": "Blindé", "hp": 10.0, "speed": 0.7, "or": 8.0, "color": Color("9ab4e0")},
	"explosif": {"name": "Explosif", "hp": 5.0, "speed": 1.1, "or": 6.0, "color": Color("ff7a1c")},
	"soigneur": {"name": "Guérisseur", "hp": 6.0, "speed": 0.9, "or": 6.0, "color": Color("84f06a")},
	"dore": {"name": "Doré", "hp": 7.0, "speed": 1.25, "or": 25.0, "color": Color("ffd23a")},
}
const ELITE_STAGE := 6               ## première étape où l'on en croise
const ELITE_JADE := 1
const ELITE_RUNE := 0.12             ## chance de laisser une rune, une fois la première place ouverte
const DORE_TIME := 14.0              ## le monstre doré fuit, puis disparaît
const CHEST_TIME := 10.0             ## le coffre s'ouvre seul après ce délai ; touché avant, il donne le double

## Expéditions : un personnage qu'on ne joue pas part quelques heures. n : quantité rapportée ; aime : effets de personnage qui donnent +50 %.
const EXPEDITIONS := {
	"marche": {"name": "Route des marchands", "h": 1, "kind": "or", "n": 900.0, "aime": ["or", "xp"], "icon": "or", "stage": 1},
	"ruines": {"name": "Ruines noyées", "h": 2, "kind": "objet", "n": 6.0, "aime": ["spd", "atk"], "icon": "obj_arme_3", "stage": 1},
	"source": {"name": "Haute source", "h": 4, "kind": "jade", "n": 60.0, "aime": ["hp", "or"], "icon": "jade", "stage": 1},
	"stele": {"name": "Stèles perdues", "h": 4, "kind": "rune", "n": 2.0, "aime": ["crit", "critp", "tech"], "icon": "rune", "stage": 15},
	"cratere": {"name": "Cratère endormi", "h": 8, "kind": "braise", "n": 2.0, "aime": ["atk", "tech"], "icon": "braise", "stage": 100},
}
const EXPE_SLOTS := [1, 1, 60, 150]   ## étape qui ouvre chaque départ

## Colosse de la semaine : une minute, des barres de vie qui se suivent. La barre n vaut un gardien de l'étape 10n.
const COLOSSES := ["taureau", "mante", "dragon_jade", "ours", "taureau_os", "juge", "dragon", "cendres", "empereur"]
const COLOSSE_TIME := 60.0
const COLOSSE_JADE := 10             ## par barre nouvelle dans la semaine
const COLOSSE_WEAK := 0.35           ## dégâts en plus par pouvoir équipé de la classe qu'il craint

## Défis : une renaissance sous contrainte. Réussi, il donne un bonus définitif, multiplié à chaque niveau.
const DEFIS := {
	"classe": {"name": "Voie unique", "desc": "Seule la classe de ton premier pouvoir agit.", "k": "tech", "mul": 1.25, "gain": "Dégâts des pouvoirs x1,25", "icon": "ic_techniques"},
	"muet": {"name": "Silence", "desc": "Aucun pouvoir, seulement ton arme.", "k": "atk", "mul": 1.4, "gain": "Attaque x1,4", "icon": "obj_arme_4"},
	"oubli": {"name": "Oubli", "desc": "Tes talents ne comptent plus.", "k": "xp", "mul": 1.25, "gain": "Expérience x1,25", "icon": "ic_talents"},
	"nu": {"name": "Dépouillement", "desc": "Ni équipement ni runes.", "k": "or", "mul": 1.6, "gain": "Or x1,6", "icon": "ic_equipement"},
	"verre": {"name": "Peau de verre", "desc": "Ta vie est divisée par dix.", "k": "hp", "mul": 1.6, "gain": "Vie x1,6", "icon": "obj_habit_0"},
}
const DEFI_MAX := 10

## Tenues : un effet chacune, à gagner en jouant. need : [condition, valeur] ; « jade » se paie.
const SKINS := {
	"voyage": {"name": "Tenue de voyage", "boost": {"xp": 0.10}, "need": ["", 0]},
	"bambou": {"name": "Chapeau de bambou", "boost": {"or": 0.50}, "need": ["stage", 10]},
	"boxeur": {"name": "Boxeur de rue", "boost": {"spd": 0.15, "crit": 0.05}, "need": ["stage", 31]},
	"jade": {"name": "Vagabond de jade", "boost": {"hp": 0.80}, "need": ["day", 3]},
	"solitaire": {"name": "Loup solitaire", "boost": {"atk": 0.40}, "need": ["boss", 40]},
	"renard": {"name": "Masque de renard", "boost": {"spd": 0.20}, "need": ["jade", 600]},
	"duelliste": {"name": "Duelliste écarlate", "boost": {"critp": 0.70}, "need": ["jade", 1000]},
	"nuit": {"name": "Voile de nuit", "boost": {"crit": 0.10, "critp": 0.50}, "need": ["boss", 90]},
	"pretresse": {"name": "Prêtresse renarde", "boost": {"xp": 0.50, "or": 0.50}, "need": ["day", 7]},
	"braise": {"name": "Cornes de braise", "boost": {"atk": 0.60}, "need": ["rank", 4]},
	"bretteuse": {"name": "Bretteuse au carré noir", "boost": {"atk": 0.50, "spd": 0.10}, "need": ["jade", 1600]},
	"kunoichi": {"name": "Lame violette", "boost": {"crit": 0.10, "critp": 0.80}, "need": ["stage", 71]},
	"lune": {"name": "Robe lunaire", "boost": {"tech": 0.80}, "need": ["jade", 2500]},
	"garde": {"name": "Garde impérial", "boost": {"hp": 1.50}, "need": ["rank", 6]},
	"espionne": {"name": "Espionne de minuit", "boost": {"spd": 0.20, "crit": 0.12}, "need": ["boss", 180]},
	"marchand": {"name": "Prince marchand", "boost": {"or": 1.50}, "need": ["jade", 3500]},
	"dragon": {"name": "Dragon d'or", "boost": {"atk": 1.0, "hp": 1.0, "or": 1.0}, "need": ["stage", 151]},
	"general": {"name": "Vieux général", "boost": {"atk": 0.90, "hp": 0.90}, "need": ["boss", 400]},
	"oni": {"name": "Oni rouge", "boost": {"atk": 1.40}, "need": ["rank", 8]},
	"selene": {"name": "Prêtresse de la lune", "boost": {"tech": 1.50}, "need": ["jade", 6000]},
	"long": {"name": "Roi-dragon", "boost": {"atk": 1.50, "hp": 1.50, "or": 1.0}, "need": ["stage", 301]},
	"moine": {"name": "Moine aux perles", "boost": {"hp": 0.40, "rec": 0.01}, "need": ["coffre", 10]},
	"archere": {"name": "Archère des bois", "boost": {"crit": 0.08, "spd": 0.10}, "need": ["elite", 30]},
	"flamme": {"name": "Mage de flamme", "boost": {"tech": 0.50, "cd": 0.05}, "need": ["floor", 15]},
	"samourai": {"name": "Samouraï à la lune d'or", "boost": {"atk": 0.60, "critp": 0.50}, "need": ["elite", 100]},
	"opera": {"name": "Masque d'opéra", "boost": {"sign": 1.00, "or": 0.50}, "need": ["floor", 40]},
	"forgeron": {"name": "Forgeron", "boost": {"atk": 0.70, "boss": 0.50}, "need": ["coffre", 80]},
}
const SKIN_MAX := 30
const BOOSTS := {"atk": "Attaque", "hp": "Vie", "or": "Or", "xp": "Expérience", "spd": "Vitesse d'attaque", "crit": "Chance de critique", "critp": "Dégâts critiques", "tech": "Dégâts des pouvoirs", "cd": "Recharge des pouvoirs", "sign": "Pouvoir propre", "rec": "Récupération", "boss": "Dégâts aux gardiens"}
const NEEDS := {"stage": "Atteindre l'étape %d", "rank": "Réussir %d percées", "boss": "Vaincre %d gardiens", "day": "Prendre %d cadeaux du jour", "jade": "Échanger %d jade", "elite": "Vaincre %d élites", "coffre": "Ouvrir %d coffres", "floor": "Gravir %d étages de la tour"}

## Compagnons : boost comme un personnage (plein effet à tes côtés, 20 % sinon), attaque propre toutes les « cd » secondes.
## vol : hauteur au-dessus du sol, 0 pour ceux qui marchent ; corps : ils vont frapper eux-mêmes.
const COMPAGNONS := {
	"chat": {"name": "Chat de minuit", "boost": {"crit": 0.05}, "need": ["stage", 5], "cd": 2.4, "power": 1.1, "vol": 0.0, "corps": true, "act": "Griffes", "desc": "Bondit sur un ennemi et le griffe deux fois.", "color": Color("ffd23a")},
	"lanterne": {"name": "Lanterne rouge", "boost": {"or": 0.40}, "need": ["coffre", 3], "cd": 3.6, "power": 1.2, "vol": 44.0, "corps": false, "act": "Braises", "desc": "Crache une flamme. Les ennemis touchés brûlent.", "color": Color("ff8a3a")},
	"panda": {"name": "Panda au foulard", "boost": {"hp": 0.60}, "need": ["day", 2], "cd": 5.0, "power": 1.5, "vol": 0.0, "corps": true, "act": "Coup de ventre", "desc": "Saute dans la mêlée. Les ennemis proches restent sonnés.", "color": Color("f2c48a")},
	"renard": {"name": "Renard aux mille queues", "boost": {"atk": 0.30}, "need": ["elite", 15], "cd": 5.5, "power": 0.5, "vol": 0.0, "corps": false, "act": "Feux follets", "desc": "Deux feux follets partent en chasse.", "color": Color("5af0e6")},
	"grue": {"name": "Grue céleste", "boost": {"rec": 0.02}, "need": ["jade", 800], "cd": 7.0, "power": 1.6, "vol": 58.0, "corps": false, "act": "Plumes", "desc": "Te rend 8 % de ta vie. En pleine forme, elle lance ses plumes.", "color": Color("dff4ff")},
	"fantome": {"name": "Petit revenant", "boost": {"tech": 0.50}, "need": ["floor", 10], "cd": 5.5, "power": 1.3, "vol": 38.0, "corps": false, "act": "Frisson", "desc": "Son souffle gèle un petit groupe.", "color": Color("a6ecff")},
	"phenix": {"name": "Phénix", "boost": {"critp": 1.0}, "need": ["boss", 250], "cd": 6.0, "power": 2.4, "vol": 60.0, "corps": false, "act": "Pluie de feu", "desc": "Trois boules de feu tombent du ciel.", "color": Color("ffb030")},
	"dragon": {"name": "Dragonnet de jade", "boost": {"atk": 0.80, "or": 0.50}, "need": ["stage", 125], "cd": 5.0, "power": 3.2, "vol": 50.0, "corps": false, "act": "Souffle de jade", "desc": "Un long souffle traverse tout ce qui se trouve devant lui.", "color": Color("7af0a0")},
}
const AMI_MAX := 30
const AMI_KILLS := 60                ## ennemis à vaincre ensemble, fois le niveau, pour le suivant

## Quêtes guides, dans l'ordre. dit : phrase de la petite lanterne ; panel : écran ouvert quand on touche une quête inachevée.
const QUESTS := [
	{"text": "Vaincre 15 ennemis", "dit": "Bienvenue. Je porte la lumière, toi l'arme. Commence par éclaircir ce sentier.", "kind": "kill", "n": 15, "jade": 30, "panel": ""},
	{"text": "Attaque au niveau 5", "dit": "L'or ramassé affûte ta lame. Touche Entraîner.", "kind": "atk", "n": 5, "jade": 30, "panel": "entrainement"},
	{"text": "Terminer l'étape 1", "dit": "Un géant garde chaque étape. Trente secondes pour l'abattre.", "kind": "stage", "n": 2, "jade": 60, "panel": ""},
	{"text": "Invoquer 10 équipements", "dit": "Le jade attire les objets perdus. Essaie Invoquer.", "kind": "draw_gear", "n": 10, "jade": 50, "panel": "invocation"},
	{"text": "Porter une arme", "dit": "Une arme dans le sac ne coupe rien. Ouvre Équipement.", "kind": "worn", "n": 1, "jade": 30, "panel": "equipement"},
	{"text": "Vie au niveau 10", "dit": "Les bêtes mordent plus fort par là-haut. Endurcis-toi.", "kind": "hp", "n": 10, "jade": 40, "panel": "entrainement"},
	{"text": "Terminer l'étape 5", "kind": "stage", "n": 6, "jade": 60, "panel": ""},
	{"text": "Invoquer 5 pouvoirs", "dit": "Tes pouvoirs gagnent à être répétées.", "kind": "draw_skill", "n": 5, "jade": 60, "panel": "invocation"},
	{"text": "Réussir une épreuve", "dit": "Un royaume caché s'ouvre trois fois par jour.", "kind": "trial", "n": 1, "jade": 60, "panel": "royaume"},
	{"text": "Vaincre le premier gardien", "dit": "Un vrai gardien attend au bout de dix étapes. Il ne ressemble pas aux autres.", "kind": "stage", "n": 11, "jade": 100, "panel": ""},
	{"text": "Réussir une percée", "dit": "Tu es prêt pour le rang suivant. Touche Percée.", "kind": "rank", "n": 1, "jade": 100, "panel": "percee"},
	{"text": "Placer 5 talents", "dit": "Chaque niveau donne un point. Trois branches : Lame, Esprit, Fortune.", "kind": "talent", "n": 5, "jade": 60, "panel": "talents"},
	{"text": "Attaque au niveau 50", "kind": "atk", "n": 50, "jade": 80, "panel": "entrainement"},
	{"text": "Atteindre la Bambouseraie", "kind": "stage", "n": 21, "jade": 150, "panel": ""},
	{"text": "Posséder deux personnages", "dit": "Chaque personnage a son pouvoir. Va voir l'onglet Persos.", "kind": "skin", "n": 2, "jade": 100, "panel": "tenues"},
	{"text": "Adopter un compagnon", "dit": "Quelqu'un te suit depuis un moment. Regarde dans l'onglet Amis.", "kind": "ami", "n": 1, "jade": 100, "panel": "compagnons"},
	{"text": "Envoyer une expédition", "dit": "Ceux que tu ne joues pas s'ennuient. Envoie-les au loin, ils rapporteront.", "kind": "expe", "n": 1, "jade": 80, "panel": "expeditions"},
	{"text": "Équiper deux pouvoirs d'une classe", "dit": "Deux pouvoirs de la même classe s'entraident. Trois, encore plus.", "kind": "classe", "n": 2, "jade": 100, "panel": "techniques"},
	{"text": "Atteindre le Temple des mariées", "kind": "stage", "n": 41, "jade": 200, "panel": ""},
	{"text": "Poser une rune", "dit": "Les élites laissent des runes. Glisses-en une dans ton équipement.", "kind": "rune", "n": 1, "jade": 100, "panel": "runes"},
	{"text": "Réussir cinq percées", "kind": "rank", "n": 5, "jade": 200, "panel": "percee"},
	{"text": "Posséder quatre personnages", "kind": "skin", "n": 4, "jade": 250, "panel": "tenues"},
	{"text": "Posséder dix personnages", "kind": "skin", "n": 10, "jade": 600, "panel": "tenues"},
	{"text": "Atteindre le Tombeau d'argile", "kind": "stage", "n": 61, "jade": 300, "panel": ""},
	{"text": "Briser 5 barres du colosse", "dit": "Un colosse passe chaque semaine. Une minute pour l'entamer.", "kind": "colosse", "n": 5, "jade": 200, "panel": "colosse"},
	{"text": "Gravir 10 étages de la tour", "dit": "La tour n'a pas de toit. Monte tant que tu tiens.", "kind": "floor", "n": 10, "jade": 200, "panel": "royaume"},
	{"text": "Renaître une fois", "dit": "Revenir au début n'est pas perdre : les braises restent.", "kind": "birth", "n": 1, "jade": 400, "panel": "renaissance"},
	{"text": "Réussir un défi", "dit": "Renaître les mains liées rend plus fort pour toujours.", "kind": "defi", "n": 1, "jade": 500, "panel": "defis"},
	{"text": "Atteindre l'Automne sans fin", "dit": "Au bout des cinq paysages, tout recommence sous d'autres couleurs. Et avec d'autres règles.", "kind": "stage", "n": 101, "jade": 500, "panel": ""},
	{"text": "Gravir 50 étages de la tour", "kind": "floor", "n": 50, "jade": 500, "panel": "royaume"},
]
const REPEAT := {"text": "Vaincre 200 ennemis", "kind": "kill", "n": 200, "jade": 40, "panel": ""}

## Royaume secret : un gardien, trente secondes, trois entrées par jour.
const TRIALS := {
	"or": {"name": "Grotte aux pièces", "boss": "taureau_os", "ground": "tombeau", "desc": "Le gardien couve un trésor."},
	"jade": {"name": "Source de jade", "boss": "dragon_jade", "ground": "temple", "desc": "L'eau y charrie des anneaux."},
}
const TRIES := 3
## Tour sans fin : un gardien par étage, sans limite d'essais ; l'étage f vaut l'étape 2f + TOWER.
const TOWER := 10
const FLOOR_JADE := 5
const FLOOR_BIG := 100               ## tous les dix étages, avec des braises

## Missions du jour : cinq tirées au sort parmi celles-ci. Les clés sont celles de Game.today.
const MISSIONS := {
	"kill": {"text": "Vaincre %d ennemis", "n": 400, "icon": "obj_arme_0"},
	"boss": {"text": "Vaincre %d gardiens", "n": 5, "icon": "pt_crane"},
	"cast": {"text": "Lancer %d pouvoirs", "n": 60, "icon": "ic_techniques"},
	"sign": {"text": "Lancer %d fois ton pouvoir propre", "n": 8, "icon": "ic_tenues"},
	"buy": {"text": "Acheter %d niveaux d'entraînement", "n": 30, "icon": "ic_entrainement"},
	"draw": {"text": "Faire %d invocations", "n": 20, "icon": "ic_invocation"},
	"trial": {"text": "Réussir %d épreuves", "n": 3, "icon": "ic_royaume"},
	"floor": {"text": "Gravir %d étages de la tour", "n": 2, "icon": "ic_tour"},
	"elite": {"text": "Vaincre %d élites", "n": 10, "icon": "ic_colosse"},
	"coffre": {"text": "Ouvrir %d coffres", "n": 5, "icon": "coffre"},
	"expe": {"text": "Envoyer %d expéditions", "n": 2, "icon": "ic_expeditions"},
}
const MISSIONS_DAY := 5
const MISSION_JADE := 40
const MISSIONS_ALL := 150

## Succès : une suite d'objectifs, puis le dernier double sans fin (sauf « fin »).
const FEATS := {
	"kill": {"text": "Vaincre %s ennemis", "goals": [100, 1000, 5000, 20000, 50000], "icon": "obj_arme_0"},
	"boss": {"text": "Vaincre %s gardiens", "goals": [25, 100, 300, 1000], "icon": "pt_crane"},
	"stage": {"text": "Atteindre l'étape %s", "goals": [20, 60, 100, 150, 200], "icon": "ic_carte"},
	"level": {"text": "Atteindre le niveau %s", "goals": [10, 25, 50, 100], "icon": "tome"},
	"rank": {"text": "Réussir %s percées", "goals": [1, 3, 6, 10, 15], "icon": "ic_percee"},
	"floor": {"text": "Gravir %s étages de la tour", "goals": [5, 20, 50, 100], "icon": "ic_tour"},
	"birth": {"text": "Renaître %s fois", "goals": [1, 3, 10, 25], "icon": "ic_renaissance"},
	"cast": {"text": "Lancer %s pouvoirs", "goals": [50, 500, 2500, 10000], "icon": "ic_techniques"},
	"sign": {"text": "Lancer %s fois un pouvoir propre", "goals": [10, 100, 500], "icon": "ic_tenues"},
	"draw": {"text": "Faire %s invocations", "goals": [50, 200, 1000], "icon": "ic_invocation"},
	"elite": {"text": "Vaincre %s élites", "goals": [10, 50, 200, 1000], "icon": "ic_colosse"},
	"coffre": {"text": "Ouvrir %s coffres", "goals": [5, 25, 100, 400], "icon": "coffre"},
	"expe": {"text": "Envoyer %s expéditions", "goals": [3, 15, 50, 150], "icon": "ic_expeditions"},
	"hone": {"text": "Améliorer tes armes %s fois", "goals": [5, 25, 49, 150, 392], "icon": "ic_heros"},
	"rune": {"text": "Trouver %s runes différentes", "goals": [3, 6, 9, 12], "icon": "ic_runes", "fin": true},
	"colosse": {"text": "Briser %s barres du colosse en un combat", "goals": [3, 6, 10, 20, 40], "icon": "ic_colosse"},
	"defi": {"text": "Réussir %s défis", "goals": [1, 3, 5, 10, 25], "icon": "ic_defis"},
	"spell": {"text": "Connaître %s pouvoirs", "goals": [6, 10, 15, 21], "icon": "tome", "fin": true},
	"skin": {"text": "Posséder %s personnages", "goals": [3, 6, 10, 15, 21, 27], "icon": "ic_heros", "fin": true},
	"rare": {"text": "Vaincre %s gardiens rares", "goals": [1, 5, 20, 60, 150], "icon": "ic_ensembles"},
	"fiche": {"text": "Gagner %s étoiles au bestiaire", "goals": [10, 30, 60, 100, 140, 185], "icon": "ic_bestiaire", "fin": true},
	"ami": {"text": "Adopter %s compagnons", "goals": [1, 3, 5, 8], "icon": "ic_compagnons", "fin": true},
}
const FEAT_JADE := 50

const BLESSINGS := {
	"b_atk": {"name": "Fureur", "desc": "Attaque x1,5"},
	"b_or": {"name": "Fortune", "desc": "Or x2"},
	"b_xp": {"name": "Éveil", "desc": "Expérience x2"},
}
const BLESSING_TIME := 300.0
const BLESSING_WAIT := 900.0
const DAILY := [60, 80, 100, 120, 150, 180, 300]


static func guardian(stage: int) -> String:
	var c := chapter(stage)
	return c.mobs[(stage - 1) % c.mobs.size()] if stage % GUARD_EVERY else c.boss[(stage / GUARD_EVERY - 1) % c.boss.size()]


static func chapter_of(stage: int) -> int: return (stage - 1) / STAGES_PER_CHAPTER
static func chapter(stage: int) -> Dictionary: return CHAPTERS[chapter_of(stage) % CHAPTERS.size()]
## 0 pour le premier monde, sans fin.
static func monde_of(stage: int) -> int: return (stage - 1) / WORLD
static func monde(stage: int) -> Dictionary: return MONDES[monde_of(stage) % MONDES.size()]


static func monde_name(w: int) -> String:
	var tour := w / MONDES.size()
	return MONDES[w % MONDES.size()].name + (" %d" % (tour + 1) if tour > 0 else "")


static func tint(spell: String) -> Color: return CLASSES[SPELLS[spell].cl].color


## Étapes d'avant la version 7 du jeu (cinq par paysage) et étape qui débloque la même chose aujourd'hui.
const ANCIEN := [[1, 1], [2, 3], [3, 6], [4, 9], [6, 11], [9, 16], [11, 22], [12, 31], [16, 35], [19, 42], [22, 50], [25, 58], [28, 66], [32, 75], [36, 85], [40, 95],
	[45, 110], [50, 130], [56, 155], [62, 190], [70, 240], [201, 301]]
