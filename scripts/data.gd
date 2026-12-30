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

## Armes au choix. speed et power se compensent ; spin : frappe tout autour à chaque coup.
const WEAPONS := {
	"jian": {"name": "Épée", "power": 1.0, "speed": 1.0, "reach": 50.0, "size": 1.0, "slash": "slash", "spin": false},
	"baton": {"name": "Bâton", "power": 0.72, "speed": 1.2, "reach": 52.0, "size": 1.05, "slash": "slash_or", "spin": true},
	"guandao": {"name": "Guandao", "power": 1.75, "speed": 0.62, "reach": 64.0, "size": 1.4, "slash": "slash", "spin": false},
}

## origin : position des pieds dans l'image.
const ENEMIES := {
	"jiangshi": {"name": "Jiangshi", "origin": Vector2(50, 96), "walk": 6, "attack": 4, "speed": 44.0, "hp": 1.0, "reach": 34.0, "h": 50.0, "shadow": 12.0, "stage": 1},
	"renarde": {"name": "Esprit-renard", "origin": Vector2(70, 88), "walk": 6, "attack": 4, "speed": 74.0, "hp": 0.75, "reach": 34.0, "h": 34.0, "shadow": 18.0, "stage": 1},
	"terracotta": {"name": "Guerrier de terre cuite", "origin": Vector2(64, 102), "walk": 8, "attack": 4, "speed": 36.0, "hp": 1.6, "reach": 38.0, "h": 50.0, "shadow": 14.0, "stage": 2},
	"taureau": {"name": "Roi-Démon Taureau", "origin": Vector2(160, 258), "walk": 8, "attack": 5, "speed": 30.0, "hp": 24.0, "reach": 66.0, "h": 112.0, "shadow": 38.0, "stage": 9999},
}
