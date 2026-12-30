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
| Contrôler les règles | `godot --headless --path . res://tests/sim.tscn -- regles` |
| Mesurer le rythme (aussi `baton`, `guandao`) | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- jian 700` |
| Jouer la défaite | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- jian 90 30` |
| Captures d'écran | `godot --path . --fixed-fps 60 --resolution 1170x2532 res://tests/capture.tscn -- DOSSIER ÉTAPE SECONDES` |
| Exporter les dessins Aseprite vers le jeu | `ASEPRITE=/chemin/aseprite bash tools/export.sh` |
| Contrôler une planche de sprites | `python3 tools/controle.py NOMBRE_D_IMAGES planche.png` |
| Repeindre les cinq paysages (sol et horizon) | `python3 tools/decor.py` |
| Refaire les coups d'encre, impacts, griffes | `python3 tools/coups.py` |
| Refaire effets et icônes des techniques | `python3 tools/peinture.py` |
| Voir tous les personnages sur une planche | `python3 tools/planche.py planche.png` |
| Refaire icônes dorées, monnaies, objets, bannières | `node tools/icones.js` |
| Refaire idéogrammes, cercle, icône de l'application | `BRUSH_FONT=MaShanZheng-Regular.ttf python3 tools/fx.py` |

## Dessins

Les personnages sont des fichiers Aseprite dans `art/`, avec un calque par partie du corps et une étiquette par animation (`idle`, `run`, `attack`, `cast`, `walk`). Pour les retoucher : ouvrir le fichier, dessiner, enregistrer, puis lancer `tools/export.sh`. Garder la taille de l'image et le nombre d'images par animation, car le jeu s'y fie. `art/dessin/` contient les scripts qui les ont tracés, sur un petit moteur de volumes (`volume.lua` : membres en relief, mèches de poils, plis, écailles) ; relancer `go.sh` écrase les retouches faites à la main.

Règles suivies : palette commune, trois ou quatre tons par matière, lumière en haut à droite, contour sombre d'un pixel, silhouette lisible en noir avant toute couleur, pas de pixel isolé.

`tools/fx.py`, `tools/peinture.py`, `tools/decor.py` et `tools/coups.py` demandent `pillow`, `numpy`, `scipy` ; `tools/icones.js` demande Playwright. Caractères au pinceau : police [Ma Shan Zheng](https://github.com/google/fonts/tree/main/ofl/mashanzheng) (OFL).

## Crédits

Images originales, dessinées pour ce jeu. Polices de l'interface : M PLUS Rounded 1c et Knewave (OFL, voir `assets/fonts/OFL.txt`).
