class_name Data
## Constantes du jeu : chapitres, monstres, techniques, équipement, quêtes.

const KILLS_PER_STAGE := 25
const STAGES_PER_CHAPTER := 5
const BOSS_TIME := 30.0
const MAX_ENEMIES := 16

## boss : gardien du chapitre, à sa dernière étape. Les autres étapes sont gardées par un monstre géant.
## nuit : force du halo de la lanterne ; herbe : couleur des brins soulevés par la course.
const CHAPTERS := [
	{"name": "Sentier de montagne", "ground": "montagne", "mobs": ["loup", "buffle", "singe"], "boss": "taureau", "nuit": 0.0, "herbe": Color("7ccf5a")},
	{"name": "Bambouseraie", "ground": "bambous", "mobs": ["leopard", "crapaud", "renarde"], "boss": "dragon_jade", "nuit": 0.0, "herbe": Color("b4cc60")},
	{"name": "Temple des mariées", "ground": "temple", "mobs": ["mariee", "jiangshi", "loup_spectre"], "boss": "taureau_os", "nuit": 1.0, "herbe": Color("7ba4bc")},
	{"name": "Tombeau d'argile", "ground": "tombeau", "mobs": ["terracotta", "goule", "buffle"], "boss": "taureau", "nuit": 0.0, "herbe": Color("d8b474")},
	{"name": "Mont des braises", "ground": "braises", "mobs": ["yaksha_braise", "buffle_braise", "renarde"], "boss": "dragon", "nuit": 0.7, "herbe": Color("ff8a3a")},
]

const UPGRADES := {
	"atk": {"name": "Attaque", "icon": "arme_4", "cost": 12.0, "growth": 1.09, "stage": 1, "max": 0},
	"hp": {"name": "Vie", "icon": "habit_5", "cost": 12.0, "growth": 1.09, "stage": 1, "max": 0},
	"spd": {"name": "Vitesse d'attaque", "icon": "arme_2", "cost": 40.0, "growth": 1.22, "stage": 2, "max": 50},
	"crit": {"name": "Coup critique", "icon": "arme_5", "cost": 60.0, "growth": 1.16, "stage": 3, "max": 100},
	"rec": {"name": "Récupération", "icon": "pendentif_1", "cost": 30.0, "growth": 1.18, "stage": 4, "max": 60},
}

## power : multiple de l'attaque par impact ; stage : étape de déblocage.
const SPELLS := {
	"feu": {"name": "Pluie de braises", "desc": "Des météores s'abattent sur les ennemis.", "cd": 6.0, "power": 2.6, "stage": 1, "color": Color("ff7a1c")},
	"foudre": {"name": "Arc de foudre", "desc": "Six éclairs frappent au hasard.", "cd": 4.5, "power": 3.2, "stage": 2, "color": Color("ffe14a")},
	"lune": {"name": "Lune tranchante", "desc": "Un croissant géant traverse la mêlée.", "cd": 6.5, "power": 4.2, "stage": 3, "color": Color("ffc23c")},
	"eau": {"name": "Givre dressé", "desc": "Des cristaux jaillissent et gèlent.", "cd": 8.0, "power": 3.0, "stage": 5, "color": Color("3cc8ff")},
	"lames": {"name": "Pluie de lames", "desc": "Des épées de lumière tombent du ciel.", "cd": 7.0, "power": 2.2, "stage": 7, "color": Color("5aa8ff")},
	"ombre": {"name": "Sceau des ombres", "desc": "Un cercle attire et consume.", "cd": 9.5, "power": 0.9, "stage": 9, "color": Color("d23cff")},
}

## Trois héros, un par arme. speed et power se compensent ; spin : frappe tout autour à chaque coup.
const WEAPONS := {
	"jian": {"name": "Épéiste", "desc": "Épée droite : rapide et équilibrée.", "power": 1.0, "speed": 1.0, "reach": 40.0, "size": 1.0, "spin": false},
	"baton": {"name": "Moine", "desc": "Bâton : chaque coup frappe tout autour.", "power": 0.72, "speed": 1.2, "reach": 41.0, "size": 1.0, "spin": true},
	"guandao": {"name": "Guerrier", "desc": "Hallebarde : lente, large et puissante.", "power": 1.75, "speed": 0.62, "reach": 52.0, "size": 1.25, "spin": false},
}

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
	"taureau": {"name": "Roi Taureau", "origin": Vector2(81, 119), "speed": 32.0, "hp": 24.0, "reach": 63.0, "h": 134.0, "shadow": 46.0},
	"taureau_os": {"name": "Taureau d'ivoire", "origin": Vector2(81, 119), "speed": 34.0, "hp": 24.0, "reach": 63.0, "h": 134.0, "shadow": 46.0},
	"dragon": {"name": "Dragon des braises", "origin": Vector2(76, 120), "speed": 34.0, "hp": 24.0, "reach": 65.0, "h": 144.0, "shadow": 54.0},
	"dragon_jade": {"name": "Dragon de jade", "origin": Vector2(76, 120), "speed": 34.0, "hp": 24.0, "reach": 65.0, "h": 144.0, "shadow": 54.0},
}
const ENEMY_ANIMS := {"walk": 8, "attack": 5}
## Un monstre géant : deux fois plus grand, donc de gros pixels.
const GIANT := 2.0
const GIANT_HP := 16.0

## Rangs : chaque percée multiplie attaque et vie.
const RANKS := ["Mortel", "Disciple", "Adepte", "Maître", "Grand maître", "Ermite", "Immortel", "Céleste", "Astre noir"]
const RANK_POWER := 1.4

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

## Quêtes guides, dans l'ordre. dit : phrase de la petite lanterne ; panel : écran ouvert quand on touche une quête inachevée.
const QUESTS := [
	{"text": "Vaincre 15 ennemis", "dit": "Bienvenue. Je porte la lumière, toi l'arme. Commence par éclaircir ce sentier.", "kind": "kill", "n": 15, "jade": 30, "panel": ""},
	{"text": "Attaque au niveau 5", "dit": "L'or ramassé affûte ta lame. Touche Entraîner.", "kind": "atk", "n": 5, "jade": 30, "panel": "entrainement"},
	{"text": "Terminer l'étape 1", "dit": "Un géant garde chaque étape. Trente secondes pour l'abattre.", "kind": "stage", "n": 2, "jade": 60, "panel": ""},
	{"text": "Invoquer 10 équipements", "dit": "Le jade attire les objets perdus. Essaie Invoquer.", "kind": "draw_gear", "n": 10, "jade": 50, "panel": "invocation"},
	{"text": "Porter une arme", "dit": "Une arme dans le sac ne coupe rien. Ouvre Équipement.", "kind": "worn", "n": 1, "jade": 30, "panel": "equipement"},
	{"text": "Vie au niveau 10", "dit": "Les bêtes mordent plus fort par là-haut. Endurcis-toi.", "kind": "hp", "n": 10, "jade": 40, "panel": "entrainement"},
	{"text": "Terminer l'étape 3", "kind": "stage", "n": 4, "jade": 60, "panel": ""},
	{"text": "Invoquer 5 techniques", "dit": "Tes techniques gagnent à être répétées.", "kind": "draw_skill", "n": 5, "jade": 60, "panel": "invocation"},
	{"text": "Réussir une épreuve", "dit": "Un royaume caché s'ouvre trois fois par jour.", "kind": "trial", "n": 1, "jade": 60, "panel": "royaume"},
	{"text": "Atteindre le chapitre 2", "kind": "stage", "n": 6, "jade": 100, "panel": ""},
	{"text": "Réussir une percée", "dit": "Tu es prêt pour le rang suivant. Touche Percée.", "kind": "rank", "n": 1, "jade": 100, "panel": "percee"},
	{"text": "Attaque au niveau 50", "kind": "atk", "n": 50, "jade": 80, "panel": "entrainement"},
	{"text": "Atteindre le chapitre 3", "kind": "stage", "n": 11, "jade": 150, "panel": ""},
]
const REPEAT := {"text": "Vaincre 200 ennemis", "kind": "kill", "n": 200, "jade": 40, "panel": ""}

## Royaume secret : un gardien, trente secondes, trois entrées par jour.
const TRIALS := {
	"or": {"name": "Grotte aux pièces", "boss": "taureau_os", "ground": "tombeau", "desc": "Le gardien couve un trésor."},
	"jade": {"name": "Source de jade", "boss": "dragon_jade", "ground": "temple", "desc": "L'eau y charrie des anneaux."},
}
const TRIES := 3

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
	var i := (stage - 1) % STAGES_PER_CHAPTER
	return c.boss if i == STAGES_PER_CHAPTER - 1 else c.mobs[i % c.mobs.size()]


static func chapter_of(stage: int) -> int: return (stage - 1) / STAGES_PER_CHAPTER
static func chapter(stage: int) -> Dictionary: return CHAPTERS[chapter_of(stage) % CHAPTERS.size()]
