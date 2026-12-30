class_name Data
## Constantes du jeu : formules, sorts, monstres.

const KILLS_PER_STAGE := 25
const BOSS_TIME := 30.0
const MAX_ENEMIES := 22

const UPGRADES := {
	"atk": {"name": "Flamme", "desc": "Attaque", "icon": "up_atk", "cost": 12.0, "growth": 1.09, "max": 0},
	"hp": {"name": "Vigueur", "desc": "Vie", "icon": "up_vie", "cost": 12.0, "growth": 1.09, "max": 0},
	"spd": {"name": "Souffle", "desc": "Vitesse d'attaque", "icon": "up_vit", "cost": 40.0, "growth": 1.22, "max": 50},
}

## power : multiple de l'attaque par impact ; stage : étape de déblocage.
const SPELLS := {
	"feu": {"name": "Pluie de braises", "cd": 5.5, "power": 2.6, "stage": 1, "color": Color("ff7a1c")},
	"foudre": {"name": "Arc de foudre", "cd": 4.0, "power": 3.2, "stage": 2, "color": Color("ffe14a")},
	"eau": {"name": "Givre dressé", "cd": 7.0, "power": 3.0, "stage": 3, "color": Color("3cc8ff")},
	"ombre": {"name": "Sceau des ombres", "cd": 9.0, "power": 0.9, "stage": 4, "color": Color("d23cff")},
}

## Héros au choix, un par arme. speed et power se compensent ; spin : frappe tout autour à chaque coup.
const WEAPONS := {
	"jian": {"name": "Épéiste", "power": 1.0, "speed": 1.0, "reach": 56.0, "size": 1.2, "slash": "slash", "spin": false},
	"baton": {"name": "Moine", "power": 0.72, "speed": 1.2, "reach": 58.0, "size": 1.25, "slash": "slash_or", "spin": true},
	"guandao": {"name": "Guerrier", "power": 1.75, "speed": 0.62, "reach": 72.0, "size": 1.6, "slash": "slash_red", "spin": false},
}

## origin : position des pieds dans l'image.
const ENEMIES := {
	"squelette": {"name": "Squelette", "origin": Vector2(41, 74), "walk": 6, "attack": 4, "speed": 44.0, "hp": 1.0, "reach": 34.0, "h": 60.0, "shadow": 11.0, "stage": 1, "elite": false},
	"araignee": {"name": "Araignée maudite", "origin": Vector2(55, 54), "walk": 6, "attack": 4, "speed": 70.0, "hp": 0.7, "reach": 36.0, "h": 40.0, "shadow": 14.8, "stage": 1, "elite": false},
	"zombie": {"name": "Mort-vivant", "origin": Vector2(43, 78), "walk": 6, "attack": 4, "speed": 34.0, "hp": 1.4, "reach": 34.0, "h": 64.0, "shadow": 11.0, "stage": 2, "elite": false},
	"adepte": {"name": "Adepte masqué", "origin": Vector2(35, 60), "walk": 6, "attack": 4, "speed": 50.0, "hp": 0.9, "reach": 34.0, "h": 46.0, "shadow": 11.0, "stage": 2, "elite": false},
	"loup": {"name": "Loup infernal", "origin": Vector2(67, 72), "walk": 6, "attack": 4, "speed": 78.0, "hp": 1.6, "reach": 46.0, "h": 58.0, "shadow": 22.5, "stage": 3, "elite": false},
	"oeil": {"name": "Œil errant", "origin": Vector2(44, 66), "walk": 6, "attack": 4, "speed": 56.0, "hp": 0.8, "reach": 38.0, "h": 52.0, "shadow": 11.0, "stage": 4, "elite": false},
	"golem": {"name": "Golem de pierre", "origin": Vector2(49, 74), "walk": 6, "attack": 4, "speed": 30.0, "hp": 2.2, "reach": 38.0, "h": 60.0, "shadow": 13.5, "stage": 5, "elite": false},
	"spectre": {"name": "Dame spectrale", "origin": Vector2(63, 135), "walk": 8, "attack": 4, "speed": 46.0, "hp": 4.0, "reach": 46.0, "h": 113.0, "shadow": 16.7, "stage": 3, "elite": true},
	"renard": {"name": "Renard à neuf queues", "origin": Vector2(144, 148), "walk": 8, "attack": 4, "speed": 60.0, "hp": 7.0, "reach": 66.0, "h": 126.0, "shadow": 41.4, "stage": 5, "elite": true},
	"serpent": {"name": "Serpent des eaux", "origin": Vector2(81, 132), "walk": 8, "attack": 4, "speed": 36.0, "hp": 8.0, "reach": 56.0, "h": 110.0, "shadow": 24.8, "stage": 7, "elite": true},
	"oni": {"name": "Oni cuirassé", "origin": Vector2(101, 128), "walk": 8, "attack": 4, "speed": 34.0, "hp": 9.0, "reach": 56.0, "h": 106.0, "shadow": 30.2, "stage": 9, "elite": true},
	"boss_oni": {"name": "Roi-Démon Oni", "origin": Vector2(111, 214), "walk": 8, "attack": 5, "speed": 30.0, "hp": 24.0, "reach": 72.0, "h": 192.0, "shadow": 41.4, "stage": 9999, "elite": false},
	"boss_fee": {"name": "Immortelle au Halo", "origin": Vector2(92, 197), "walk": 8, "attack": 5, "speed": 34.0, "hp": 24.0, "reach": 72.0, "h": 175.0, "shadow": 29.7, "stage": 9999, "elite": false},
	"boss_general": {"name": "Général Écarlate", "origin": Vector2(120, 220), "walk": 8, "attack": 5, "speed": 38.0, "hp": 24.0, "reach": 72.0, "h": 198.0, "shadow": 38.2, "stage": 9999, "elite": false},
	"boss_dame": {"name": "Dame des Ombres", "origin": Vector2(98, 197), "walk": 8, "attack": 5, "speed": 36.0, "hp": 24.0, "reach": 72.0, "h": 175.0, "shadow": 32.4, "stage": 9999, "elite": false},
	"boss_dragon": {"name": "Dragon d'Azur", "origin": Vector2(109, 212), "walk": 8, "attack": 5, "speed": 32.0, "hp": 24.0, "reach": 76.0, "h": 190.0, "shadow": 37.4, "stage": 9999, "elite": false},
}

## Un boss différent à chaque étape, puis on recommence.
const BOSSES: Array[String] = ["boss_oni", "boss_fee", "boss_general", "boss_dame", "boss_dragon"]


static func boss_of(stage: int) -> String:
	return BOSSES[(stage - 1) % BOSSES.size()]
