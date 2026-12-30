# Lanterne Noire

Idle RPG en pixel art, univers wuxia, pour Windows et iOS. Godot 4.5.1, GDScript.

## Récupérer les exécutables

Chaque envoi sur `main` lance le workflow **Compilation** (onglet Actions). Ouvre l'exécution terminée et télécharge :

- `LanterneNoire-Windows` : `LanterneNoire.exe`
- `LanterneNoire-iOS` : `LanterneNoire.ipa`, à ouvrir avec TrollStore

## Développer

| Action | Commande |
|---|---|
| Lancer le jeu | `godot --path .` |
| Contrôles et rythme de jeu | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- jian 300` |
| Jouer la défaite | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- jian 90 30` |
| Captures d'écran | `godot --path . --fixed-fps 60 --resolution 1170x2532 res://tests/capture.tscn -- DOSSIER ÉTAPE SECONDES` |
| Redessiner les personnages | `python3 tools/sprites.py` |
| Redessiner effets, décor, icônes | `BRUSH_FONT=MaShanZheng-Regular.ttf python3 tools/fx.py` |

Les personnages sont décrits dans `tools/hero.py` et `tools/monsters.py`. Les générateurs demandent `pillow`, `numpy`, `scipy`, et pour les caractères au pinceau la police
[Ma Shan Zheng](https://github.com/google/fonts/tree/main/ofl/mashanzheng) (OFL).

## Crédits

Toutes les images sont originales, produites par `tools/`. Police de l'interface : Jersey 15 (OFL, voir `assets/fonts/OFL.txt`).
