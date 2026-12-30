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
| Monter les trois héros (armes, tenues, animations) | `python3 tools/heros.py && python3 tools/portraits.py` |
| Animer les monstres et leurs variantes | `python3 tools/monstres.py [nom...]` |
| Exporter la petite lanterne depuis Aseprite | `ASEPRITE=/chemin/aseprite bash tools/export.sh` |
| Contrôler une planche de sprites | `python3 tools/controle.py NOMBRE_D_IMAGES planche.png` |
| Repeindre les cinq paysages (sol et horizon) | `python3 tools/decor.py` |
| Refaire les coups d'encre, impacts, griffes | `python3 tools/coups.py` |
| Refaire effets et icônes des techniques | `python3 tools/peinture.py` |
| Voir tous les personnages sur une planche | `python3 tools/planche.py planche.png` |
| Refaire icônes dorées, monnaies, objets, bannières | `node tools/icones.js` |
| Refaire idéogrammes, cercle, icône de l'application | `BRUSH_FONT=MaShanZheng-Regular.ttf python3 tools/fx.py` |

## Dessins

Les personnages partent d'images créées avec [PixelLab](https://www.pixellab.ai), rangées dans `art/source/`. Un fichier `*_walk.png` ou `hero_*.png` contient déjà un mouvement ; les autres sont une seule pose.

- `tools/heros.py` nettoie le héros, redessine son arme et en tire l'épéiste, le moine et le guerrier.
- `tools/monstres.py` anime les monstres (marche, bond, lévitation, attaque) et crée les variantes par changement de palette : loup spectral, buffle et yaksha des braises, taureau d'ivoire, dragon de jade.
- La petite lanterne est un fichier Aseprite dans `art/`, tracé par `art/dessin/`.

Après un changement de taille d'image, reporter les pieds (`origin`) affichés par `tools/monstres.py` dans `scripts/data.gd`.

`tools/fx.py`, `tools/peinture.py`, `tools/decor.py` et `tools/coups.py` demandent `pillow`, `numpy`, `scipy` ; `tools/icones.js` demande Playwright. Caractères au pinceau : police [Ma Shan Zheng](https://github.com/google/fonts/tree/main/ofl/mashanzheng) (OFL).

## Crédits

Personnages générés avec PixelLab à partir de descriptions originales, puis retouchés et animés pour ce jeu. Décors, effets et interface dessinés pour ce jeu. Polices de l'interface : M PLUS Rounded 1c et Knewave (OFL, voir `assets/fonts/OFL.txt`).
