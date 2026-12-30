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
| Exporter les dessins Aseprite vers le jeu | `ASEPRITE=/chemin/aseprite bash tools/export.sh` |
| Redessiner sol, effets et cadres | `BRUSH_FONT=MaShanZheng-Regular.ttf python3 tools/fx.py` |

Les personnages, le décor posé et les icônes sont des fichiers Aseprite dans `art/` : un calque par partie du corps, une étiquette par animation (`idle`, `run`, `attack`, `cast`, `walk`). Pour les retoucher : ouvrir le fichier, dessiner, enregistrer, puis lancer `tools/export.sh`. Garder la taille de l'image et le nombre d'images par animation, car le jeu s'y fie. `art/dessin/` contient les scripts Aseprite qui ont tracé la première version ; les relancer (`go.sh`) écrase les retouches faites à la main.

`tools/fx.py` demande `pillow`, `numpy`, `scipy`, et pour les caractères au pinceau la police
[Ma Shan Zheng](https://github.com/google/fonts/tree/main/ofl/mashanzheng) (OFL).

## Crédits

Toutes les images sont originales, produites par `art/` et `tools/`. Police de l'interface : Jersey 15 (OFL, voir `assets/fonts/OFL.txt`).
