class_name Data
## Constantes du jeu : chapitres, monstres, techniques, équipement, quêtes.

const KILLS_PER_STAGE := 30
const STAGES_PER_CHAPTER := 5
const BOSS_TIME := 30.0
const MAX_ENEMIES := 28

const CHAPTERS := [
	{"name": "Village en ruine", "ground": "village", "mobs": ["goule", "crapaud", "lanterne_hantee"], "boss": "taureau"},
	{"name": "Bambouseraie", "ground": "bambous", "mobs": ["ginseng", "renarde", "crapaud"], "boss": "dragon_jade"},
	{"name": "Temple des mariées", "ground": "sanctuaire", "mobs": ["mariee", "jiangshi", "lanterne_hantee"], "boss": "taureau_os"},
	{"name": "Tombeau d'argile", "ground": "tombeau", "mobs": ["terracotta", "goule", "jiangshi"], "boss": "taureau"},
	{"name": "Mont des braises", "ground": "braises", "mobs": ["yaksha", "renarde", "mariee"], "boss": "dragon"},
]

const UPGRADES := {
	"atk": {"name": "Attaque", "icon": "arme_4", "cost": 12.0, "growth": 1.09, "max": 0},
	"hp": {"name": "Vie", "icon": "habit_5", "cost": 12.0, "growth": 1.09, "max": 0},
	"spd": {"name": "Vitesse d'attaque", "icon": "arme_2", "cost": 40.0, "growth": 1.22, "max": 50},
	"crit": {"name": "Coup critique", "icon": "arme_5", "cost": 60.0, "growth": 1.16, "max": 100},
	"rec": {"name": "Récupération", "icon": "pendentif_1", "cost": 30.0, "growth": 1.18, "max": 60},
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
	"jian": {"name": "Épéiste", "desc": "Épée droite : rapide et équilibrée.", "power": 1.0, "speed": 1.0, "reach": 56.0, "size": 1.2, "slash": "slash", "spin": false},
	"baton": {"name": "Moine", "desc": "Bâton : chaque coup frappe tout autour.", "power": 0.72, "speed": 1.2, "reach": 58.0, "size": 1.25, "slash": "slash_or", "spin": true},
	"guandao": {"name": "Guerrier", "desc": "Hallebarde : lente, large et puissante.", "power": 1.75, "speed": 0.62, "reach": 72.0, "size": 1.6, "slash": "slash_red", "spin": false},
}

## origin : position des pieds dans l'image ; bite : attaque sans arc de lame.
const ENEMIES := {
	"goule": {"name": "Goule", "origin": Vector2(40, 68), "walk": 6, "speed": 58.0, "hp": 0.9, "reach": 34.0, "h": 60.0, "shadow": 15.0, "bite": true},
	"crapaud": {"name": "Crapaud bandit", "origin": Vector2(48, 82), "walk": 6, "speed": 48.0, "hp": 1.2, "reach": 38.0, "h": 50.0, "shadow": 18.0, "bite": false},
	"lanterne_hantee": {"name": "Lanterne hantée", "origin": Vector2(46, 76), "walk": 6, "speed": 44.0, "hp": 0.8, "reach": 40.0, "h": 60.0, "shadow": 13.0, "bite": true},
	"ginseng": {"name": "Racine furieuse", "origin": Vector2(44, 64), "walk": 6, "speed": 54.0, "hp": 0.9, "reach": 32.0, "h": 54.0, "shadow": 14.0, "bite": true},
	"renarde": {"name": "Renarde à trois queues", "origin": Vector2(54, 68), "walk": 6, "speed": 84.0, "hp": 0.8, "reach": 40.0, "h": 48.0, "shadow": 20.0, "bite": true},
	"mariee": {"name": "Mariée fantôme", "origin": Vector2(50, 80), "walk": 6, "speed": 46.0, "hp": 1.0, "reach": 40.0, "h": 62.0, "shadow": 14.0, "bite": true},
	"jiangshi": {"name": "Jiangshi", "origin": Vector2(42, 76), "walk": 6, "speed": 46.0, "hp": 1.3, "reach": 36.0, "h": 60.0, "shadow": 15.0, "bite": true},
	"terracotta": {"name": "Soldat d'argile", "origin": Vector2(48, 80), "walk": 8, "speed": 40.0, "hp": 1.6, "reach": 40.0, "h": 60.0, "shadow": 15.0, "bite": false},
	"yaksha": {"name": "Yaksha", "origin": Vector2(60, 102), "walk": 6, "speed": 42.0, "hp": 2.0, "reach": 48.0, "h": 78.0, "shadow": 20.0, "bite": false},
	"taureau": {"name": "Roi Taureau", "origin": Vector2(106, 170), "walk": 8, "speed": 32.0, "hp": 24.0, "reach": 74.0, "h": 150.0, "shadow": 42.0, "bite": false},
	"taureau_os": {"name": "Taureau d'ivoire", "origin": Vector2(106, 170), "walk": 8, "speed": 34.0, "hp": 24.0, "reach": 74.0, "h": 150.0, "shadow": 42.0, "bite": false},
	"dragon": {"name": "Dragon des braises", "origin": Vector2(112, 182), "walk": 8, "speed": 34.0, "hp": 24.0, "reach": 80.0, "h": 160.0, "shadow": 58.0, "bite": true},
	"dragon_jade": {"name": "Dragon de jade", "origin": Vector2(112, 182), "walk": 8, "speed": 34.0, "hp": 24.0, "reach": 80.0, "h": 160.0, "shadow": 58.0, "bite": true},
}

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

## Quêtes guides, dans l'ordre. panel : écran ouvert quand on touche une quête inachevée.
const QUESTS := [
	{"text": "Vaincre 15 ennemis", "kind": "kill", "n": 15, "jade": 30, "panel": ""},
	{"text": "Attaque au niveau 5", "kind": "atk", "n": 5, "jade": 30, "panel": "entrainement"},
	{"text": "Terminer l'étape 1", "kind": "stage", "n": 2, "jade": 60, "panel": ""},
	{"text": "Invoquer 10 équipements", "kind": "draw_gear", "n": 10, "jade": 50, "panel": "invocation"},
	{"text": "Porter une arme", "kind": "worn", "n": 1, "jade": 30, "panel": "equipement"},
	{"text": "Vie au niveau 10", "kind": "hp", "n": 10, "jade": 40, "panel": "entrainement"},
	{"text": "Terminer l'étape 3", "kind": "stage", "n": 4, "jade": 60, "panel": ""},
	{"text": "Invoquer 5 techniques", "kind": "draw_skill", "n": 5, "jade": 60, "panel": "invocation"},
	{"text": "Réussir une épreuve", "kind": "trial", "n": 1, "jade": 60, "panel": "royaume"},
	{"text": "Atteindre le chapitre 2", "kind": "stage", "n": 6, "jade": 100, "panel": ""},
	{"text": "Réussir une percée", "kind": "rank", "n": 1, "jade": 100, "panel": "percee"},
	{"text": "Attaque au niveau 50", "kind": "atk", "n": 50, "jade": 80, "panel": "entrainement"},
	{"text": "Atteindre le chapitre 3", "kind": "stage", "n": 11, "jade": 150, "panel": ""},
]
const REPEAT := {"text": "Vaincre 200 ennemis", "kind": "kill", "n": 200, "jade": 40, "panel": ""}

## Royaume secret : un gardien, trente secondes, trois entrées par jour.
const TRIALS := {
	"or": {"name": "Grotte aux pièces", "boss": "taureau_os", "ground": "tombeau", "desc": "Le gardien couve un trésor."},
	"jade": {"name": "Source de jade", "boss": "dragon_jade", "ground": "sanctuaire", "desc": "L'eau y charrie des anneaux."},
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


static func chapter_of(stage: int) -> int: return (stage - 1) / STAGES_PER_CHAPTER
static func chapter(stage: int) -> Dictionary: return CHAPTERS[chapter_of(stage) % CHAPTERS.size()]
