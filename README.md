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
| Mesurer le rythme (ou une autre arme : `baton`, `guandao`, `lance`, `hache`, `eventail`, `croissant`, `sabre`) | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- jian 700` |
| Vérifier la progression sans fin | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- infini 2000` |
| Mesurer la progression avec renaissances | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- infini 500 renaissance` |
| Mesurer les dégâts des pouvoirs | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- pouvoirs equipes` (ou `propres`) |
| Contrôler élites, coffres, runes et colosse en combat | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- surprises` |
| Rejouer des absences de 15 min à 24 h | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- absence 31` |
| Contrôler l'interface au doigt | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- ecran` |
| Jouer la défaite | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- jian 90 30` |
| Captures d'écran | `godot --path . --fixed-fps 60 --resolution 1170x2532 res://tests/capture.tscn -- DOSSIER ÉTAPE SECONDES` |
| Photographier chaque pouvoir | la même, suivie de `pouvoirs` ou `propres` et, au besoin, des noms voulus |
| Ramener une image générée à ses vrais pixels | `python3 tools/generation.py image.png art/generes/nom.png` |
| Refaire les personnages et les armes | `python3 tools/heros.py` |
| Refaire sols, horizons, arbres, statues et nuages | `python3 tools/paysages.py` |
| Ajouter un élément de décor depuis une image 1024 | `python3 tools/paysages.py --element nom image.png` |
| Contrôler les mondes, leurs règles et les reliques | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- mondes` |
| Contrôler la fête du week-end, puis le récit | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- fete` (ou `recit`) |
| Contrôler le début de partie guidé | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- guide` |
| Contrôler le bestiaire, les gardiens rares et les ensembles | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- bestiaire` |
| Contrôler le terrain des cinq paysages | `godot --headless --path . --fixed-fps 30 res://tests/sim.tscn -- paysages` |
| Ajouter un personnage depuis une image 1024 | `python3 tools/heros.py --image nom image.png` |
| Refaire les compagnons | `python3 tools/compagnons.py [nom...]` |
| Refaire les monstres chibi | `python3 tools/chibi.py [nom...]` |
| Refaire les monstres d'origine, en pixels fins | `python3 tools/chibi.py originaux` |
| Filmer les deux versions des monstres | `godot --path . --fixed-fps 30 --write-movie film.avi res://tests/versions.tscn -- [chibi]` |
| Exporter la petite lanterne depuis Aseprite | `ASEPRITE=/chemin/aseprite bash tools/export.sh` |
| Contrôler une planche de sprites | `python3 tools/controle.py NOMBRE_D_IMAGES planche.png` |
| Refaire musiques et bruitages | `python3 tools/sons.py [musique\|bruits] [nom...]` (demande `ffmpeg`) |
| Refaire les polices | `python3 tools/police.py` |
| Refaire l'interface (cadres, boutons, rubans, icônes) | `node tools/icones.js && python3 tools/interface.py` |
| Refaire les icônes des pouvoirs, classes, tour, braises | `python3 tools/icones.py` |
| Refaire les effets en pixels | `PIXELFX=/chemin/pixelfx python3 tools/effets.py` |
| Repeindre les modèles lisses dans `art/lisse/` | `python3 tools/decor.py`, `tools/coups.py`, `tools/peinture.py` |
| Voir tous les personnages sur une planche | `python3 tools/planche.py planche.png` |
| Refaire idéogrammes, cercle, icône de l'application | `BRUSH_FONT=MaShanZheng-Regular.ttf python3 tools/fx.py` |

## Une seule grille de pixels

L'interface est dessinée dans une petite image (390 unités de large en portrait, un pixel par unité), agrandie d'un bloc par `scripts/main.gd` : 3 pixels d'écran par unité sur un iPhone 14. Pour garder cette règle :

- une image s'affiche à sa taille d'origine ou à un multiple entier ;
- un texte passe par `Style.write`, `Style.label` ou `Style.button`, avec une des polices de `assets/polices/` ;
- une lueur utilise `shaders/lueur.gdshader`, qui trame les dégradés.

## Son

`tools/sons.py` compose et synthétise tout : aucun enregistrement, aucune banque. Les mélodies sont écrites en degrés de gamme pentatonique dans la table `P`, une par paysage et une pour les gardiens ; leur boucle est sans raccord. `scripts/son.gd` règle le volume de chaque bruit et le temps minimal entre deux.

## Dessins

- `art/generes/` : dessins créés avec le modèle Anima et un LoRA pixel art, ramenés à leurs vrais pixels par `tools/generation.py` : héros, armes tenues, monstres, boss, premiers pouvoirs, menus, et l'ancien équipement (`arme_`, `habit_`, `pendentif_`).
- `tools/chibi.py` réduit chaque dessin à une trentaine de pixels (grosse tête, corps court), l'anime à cette taille, puis ajoute un contour. Les gardiens géants ont leurs planches (`_g`). Après un changement, reporter `origin` et `geant`, affichés par l'outil, dans `scripts/data.gd`.
- `tools/heros.py` anime les personnages jouables en pixels fins, à partir d'un dessin complet `art/generes/perso_<nom>.png` (128x128, profil droit, bras avant tendu). Une pose différente de celle du voyageur se décrit dans la table `R` : pieds, cou, contour du bras avant, épaule, main, parties qui flottent.
- Le corps et l'arme ont chacun leurs planches (`corps_<nom>_<geste>.png`, `lame_<arme><forme>_<geste>.png`, deux rangées : derrière, devant) ; `scripts/allure.gd` les assemble dans le jeu avec les points écrits dans `scripts/poses.gd`.
- Formes d'une arme : 1, 3 et 5 sont des dessins (`tenue_<arme>.png`, `tenue_<arme>3.png`, `tenue_<arme>5.png`) ; 2 est la première dorée, 4 la troisième embrasée. Niveaux, dons et couleurs dans `FORMES` (`scripts/data.gd`).
- Ajouter une arme : un dessin `art/generes/tenue_<arme>.png` (128x128), une ligne dans `ARMES` (`tools/chibi.py` : poignée, angle, échelles), une dans `WEAPONS` (`scripts/data.gd`), une planche `coup_<arme>` et un bruit du même nom, puis `python3 tools/heros.py`.
- Une nouvelle planche d'effet se rend seule, sans refaire les autres : `effets.pixelfx(["nom"])`.
- Ajouter un personnage : `--image nom image.png`, une ligne dans `R`, une dans `SKINS` (`scripts/data.gd`), puis `python3 tools/heros.py`.
- Le héros est posé par `scripts/main.gd` au-dessus du combat : un pixel de son dessin vaut une unité.
- Effets et monstres chibi : un pixel dessiné vaut deux unités (`Actor.PX`). Décor, héros et monstres d'origine : une unité ; les gardiens et les rois sont doublés.
- Monstres : planches `fin_*`, les dessins d'origine sans réduction ; le combat est dessiné à un pixel par unité. Le réglage « Monstres chibi » (`options.chibi`) remet les gros pixels. Pieds et hauteurs dans `scripts/fins.gd`.
- Paysages : `tools/paysages.py` réduit les sols de `art/lisse/decor`, prépare les horizons (`art/generes/vue_<paysage>.png`) et les éléments (`art/generes/decor_<nom>.png`). `scripts/paysage.gd` les place selon la case du terrain, règle le vent, les nuages et la météo ; ajouter un élément demande une image et une ligne dans `ELEMENTS`.
- Icônes : dessins natifs 32x32 `art/generes/obj_*.png` (équipement), `rune_*.png`, `pouvoir_*.png` et `mn_*.png` (menus, monnaies), faits avec Solstice 62M et posés tels quels par `tools/icones.py`.
- Compagnons : dessins natifs 32x32 `art/generes/ami_<nom>.png`, faits avec Solstice 62M. `tools/compagnons.py` en déplace les pattes, les ailes et les queues pour obtenir les planches ; `scripts/ami.gd` les fait suivre et attaquer. Pour en ajouter un : le dessin (fond transparent, profil droit), une ligne dans `R`, une dans `COMPAGNONS` (`scripts/data.gd`) et son attaque dans `scripts/ami.gd`.
- `tools/interface.py` tire les cadres, les boutons et les portraits des mêmes dessins ; `tools/icones.py` passe après lui et pose les icônes.
- `tools/effets.py` rend les planches d'effets de pixelfx et écrit leurs points d'appui dans `scripts/planches.gd`.
- `art/source/` : la petite lanterne, et d'anciens dessins qui ne servent plus.
- La petite lanterne est un fichier Aseprite dans `art/`, tracé par `art/dessin/`.

`tools/fx.py`, `tools/peinture.py`, `tools/decor.py` et `tools/coups.py` demandent `pillow`, `numpy`, `scipy` ; `tools/icones.js` demande Playwright. Caractères au pinceau : police [Ma Shan Zheng](https://github.com/google/fonts/tree/main/ofl/mashanzheng) (OFL).

## Crédits

Personnages et monstres générés avec Anima à partir de descriptions originales, puis réduits, retouchés et animés pour ce jeu. Compagnons et icônes générés avec [Solstice 62M](https://github.com/thalismind/solstice-62m) de Thalis AI (Apache 2.0), puis retouchés et animés pour ce jeu. Décors et interface dessinés pour ce jeu. Une partie des effets et les capitales des polices viennent de [pixelfx](https://github.com/patch-gg/pixelfx), de Patch et Hugo Duprez (MIT, voir `LICENCES.md`).

## Pouvoirs et progression

Tout se règle dans `scripts/data.gd` :

- `SPELLS` : 21 pouvoirs, trois par classe, ouverts par l'étape la plus haute atteinte ; six se portent à la fois. Leur geste est dans `scripts/pouvoirs.gd` (`lance`), les six premiers dans `scripts/battle.gd`.
- `CLASSES` : bonus à deux puis trois pouvoirs de la même classe. `HARMONIE` : bonus pour six classes différentes.
- `WEAPONS` : huit armes, chacune sa façon de frapper (tout autour, en ligne, ramener, repousser, fendre le sol, lancer un croissant). Le coup est dans `Battle._strike`.
- `SIGNATURES` : un pouvoir propre par personnage de `SKINS`, geste dans `Pouvoirs.signature`.
- `TALENTS` : trois branches, un point par niveau ; la dernière case de chaque branche n'a pas de limite.
- `REBIRTH`, `PERKS` : étape minimale et bonus permanents de la renaissance. Objets, pouvoirs, talents, personnages et jade restent.
- `TOWER`, `FLOOR_JADE`, `FLOOR_BIG` : difficulté et gains de la tour, gros lot tous les dix étages.
- `MISSIONS`, `FEATS` : missions du jour et succès, payés en jade.
- `CHAPTERS` : cinq monstres (`mobs`) et deux gardiens (`boss`, chacun son tour) par paysage.
- `ENEMIES` : `acte` est le geste propre d'un monstre (charge, plonge, toile, double, plume, venin, pierre, braise, seisme), `vol` la hauteur à laquelle il vole.
- `ATTAQUES` : l'attaque de chaque gardien, annoncée au sol par un cercle rouge. Gestes et attaques sont joués par `scripts/betes.gd`.
- Ajouter un monstre : son dessin 128 × 128 tourné vers la droite dans `art/generes/`, ses pattes dans `NEUFS` (`tools/chibi.py`), `python3 tools/chibi.py originaux` puis `python3 tools/chibi.py <nom>`, sa fiche dans `ENEMIES`, son nom dans `CHAPTERS`. Contrôle : `tests/sim.tscn -- betes`.
- `ELITES` : monstres à trait particulier, un toutes les 18 à 30 secondes. Leur comportement est dans `scripts/battle.gd` (`_elite_acts`, `_elite_falls`). `CHEST_TIME` : temps pour toucher un coffre avant qu'il s'ouvre seul.
- `RUNES`, `SOCKETS` : douze runes, six places ouvertes par l'étape. Un effet lit sa force avec `Game.rune("nom")`, zéro si la rune n'est pas posée.
- `COMPAGNONS`, `AMI_KILLS` : huit compagnons, un seul à la fois. Il monte de niveau avec les ennemis vaincus ensemble, ou contre du jade.
- `EXPEDITIONS`, `EXPE_SLOTS` : voyages des personnages non joués, comptés à l'horloge, jeu fermé compris.
- `COLOSSES` : un par semaine, une minute, chaque barre vaut dix étapes de plus. Seules les barres nouvelles de la semaine paient.
- `DEFIS` : renaissances sous contrainte, bonus permanents.
- Équipes : `Game.teams`, trois jeux de six pouvoirs. `Game.team_boss` désigne celle qui affronte les gardiens.

## Mondes

- Cinq paysages font un monde : 100 étapes (`WORLD`). Ensuite ils recommencent sous d'autres couleurs, une autre météo et une règle : table `MONDES` de `scripts/data.gd`, règles dans `scripts/mondes.gd`.

| Monde | Étapes | Règle | Relique |
|---|---|---|---|
| Monde des vivants | 1 à 100 | aucune | Bottes du pèlerin : une étape connue demande 10 ennemis de moins |
| Automne sans fin | 101 à 200 | les monstres explosent en mourant | Graine de braise : tes ennemis vaincus explosent sur les autres |
| Hiver blanc | 201 à 300 | une coque de glace avale le premier coup | Manteau de givre : un coup annulé toutes les 10 s |
| Orage éternel | 301 à 400 | la foudre tombe sur tout le monde | Tambour du tonnerre : les critiques appellent la foudre |
| Lune de sang | 401 à 500 | les monstres se soignent en blessant | Coupe écarlate : chaque ennemi vaincu rend 2 % de vie |
| Monde d'encre | 501 à 600 | un mort sur trois se relève | Pinceau du vide : ton ombre répète un coup d'arme sur 6 |

- Après le sixième, le tour recommence : chaque monde prend aussi la règle du suivant, et sa relique monte d'un niveau.
- Le niveau d'une relique se déduit du record (`Game.relic_level`) : rien à sauvegarder, et la renaissance les garde.
- Une règle entame le héros sans jamais l'achever ; aucune ne s'applique dans la tour, les épreuves et le colosse.
- Les couleurs passent par `shaders/teinte.gdshaderinc`, sur le décor seulement : les personnages gardent les leurs.
- Ajouter un monde : sa ligne dans `MONDES`, sa règle dans `scripts/mondes.gd`, `art/generes/relique_<id>.png` (32 × 32) puis `python3 tools/icones.py`. Contrôle : `tests/sim.tscn -- mondes`.

## Menus

Cinq sections en bas, chaque écran à un seul endroit (`SECTIONS` dans `scripts/sheet.gd`) :

| Section | Écrans |
|---|---|
| Héros | Entraîner, Pouvoirs, Talents, Percée, Renaître |
| Arsenal | Équipement, Ensembles, Runes, Armes, Invoquer |
| Troupe | Personnages, Compagnons, Expéditions |
| Aventure | Carte, Épreuves, Colosse, Défis, Bestiaire |
| Journal | Quêtes, Missions, Présence, Fête, Récit |

- Une section se rouvre sur l'écran où on l'avait laissée. La toucher encore la referme. Le titre du panneau dit où l'on est, `ROLES` à quoi sert l'écran.
- À droite du combat (`ATTEND` dans `scripts/ui.gd`), seulement ce qui attend d'être récupéré.
- La flèche du guide (`_cible`) montre la section, puis l'onglet, puis le bouton.
- Nouvel écran : une fonction `_nom()` dans `scripts/sheet.gd`, son nom dans `SECTIONS`, `TITLES` et `ROLES`, son étape dans `ECRANS` (`scripts/guide.gd`).

## Début de partie

`scripts/guide.gd` ouvre les écrans un à un, de l'étape 1 à l'étape 90. Une partie neuve n'en a que deux.

- `ECRANS` : l'étape de chaque écran et ce que dit la lanterne quand il s'ouvre, avec un bouton « Y aller ». Sans `dit`, il s'ouvre avec la seule marque « Neuf ».
- Une mission qui envoie vers un écran l'ouvre aussi : rien ne peut bloquer. Une renaissance ne referme rien.
- Une partie d'avant cette version garde ouvert tout ce qu'elle a atteint, sans annonce. Après un grand bond (absence), une seule phrase annonce tout.
- `Guide.libre = true` ouvre tout, pour les essais et les captures.

## Bestiaire, gardiens rares et ensembles

- **Bestiaire** (`scripts/fiches.gd`) : 37 fiches, une par créature. Cinq étoiles par fiche selon le nombre de vaincus (`PALIERS`) ; chaque étoile donne attaque et vie +1 % et du jade. Les absences comptent.
- **Gardiens rares** : à partir de l'étape 12, il en passe un toutes les neuf à quatorze minutes de combat, celui du paysage où l'on se bat (`RARES`). Ce sont des gardiens du jeu sous d'autres couleurs, teintées par `shaders/actor.gdshader`. Le laisser filer ne coûte rien.
- **Ensembles** : chaque gardien rare laisse les pièces du sien (masque, gants, bottes), une de plus par monde, trois au plus, d'abord celles qui manquent. Deux pièces portées donnent un bonus, trois un pouvoir, aussi fort que la pièce la plus faible. Niveau 10 au plus.

| Paysage | Gardien rare | Deux pièces | Trois pièces |
|---|---|---|---|
| Sentier de montagne | Ours d'or | Vie +50 % | Peau d'or : moins de dégâts sous la moitié de la vie |
| Bambouseraie | Mante de nacre | Vitesse d'attaque +15 % | Frénésie : chaque ennemi vaincu accélère les coups |
| Temple des mariées | Juge des noyés | Pouvoirs +30 % | Sursis : un pouvoir lancé peut être prêt aussitôt |
| Tombeau d'argile | Empereur de jade | Or +60 % | Garde d'argile : un soldat frappe toutes les 5 s |
| Mont des braises | Dragon de nuit | Attaque +50 % | Sang brûlant : les coups d'arme enflamment |

- Une partie d'avant le bestiaire retrouve ses étoiles d'après les ennemis déjà vaincus (`Game._retrouve`), sans jade.
- Ajouter une créature : sa note dans `NOTES`. Contrôle : `tests/sim.tscn -- bestiaire`.

## Récit

- `scripts/recit.gd` : 37 scènes. Le premier monde en a onze (le départ, puis une à chaque gardien), les suivants cinq chacun, à la fin de chaque paysage, et une dernière s'ouvre à la première renaissance. Parlent la lanterne, l'ombre et le gardien qu'on vient de battre ; le héros ne dit rien.
- La scène s'affiche au-dessus de la mission (`_build_boite` dans `scripts/ui.gd`), le combat continue. Elle avance au toucher ou toute seule ; si personne n'a touché l'écran, elle garde un point rouge dans le Registre, onglet Récit, où tout se relit.
- Ajouter une scène : une entrée dans `SCENES`, trois lignes au plus par réplique. Contrôle : `tests/sim.tscn -- recit`.

## Fête du week-end

Samedi et dimanche, à l'heure de l'appareil, à partir de l'étape 10 (`scripts/fetes.gd`). Quatre thèmes tournent d'une semaine à l'autre :

| Thème | Règle du week-end | Lanterne |
|---|---|---|
| Fête des lampions | Trois fois plus de lampions volants | rouge, or |
| Nuit dorée | Deux fois plus de monstres dorés | d'or, expérience |
| Grande chasse | Trois fois plus de gardiens rares | de jade, vie |
| Pluie d'étoiles | Expérience et bestiaire comptent double | d'étoiles, attaque |

- Les lampions se comptent, ils ne se dépensent pas : un par étape environ, davantage avec les élites, les gardiens et les lampions volants qu'on touche (`GAIN`). Les absences comptent, au prorata des heures de fête.
- Dix paliers (`PALIERS`, `CADEAUX`), puis un cadeau tous les 500. Le sixième donne la lanterne du thème, qui colore la petite lanterne du héros ; la regagner la monte d'un niveau, cinq au plus. Toutes comptent, portées ou non.
- Rien ne se perd : les cadeaux non pris restent là toute la semaine, puis sont donnés à l'ouverture de la fête suivante.
- Essais : `Game.jour_force` impose un jour. Contrôle : `tests/sim.tscn -- fete`. Capture : argument `f_jade`, `s_10` pour une scène du récit.

## Absence

Jeu fermé ou téléphone en veille plus de deux minutes : `Game.vigil` rejoue l'absence, 24 heures au plus. Étapes, expérience, percées et entraînement avancent avec les mêmes formules qu'en jeu, vingt fois moins vite (`AWAY_RATE`). Seul l'or trouvé pendant l'absence est dépensé. Le bilan s'affiche au retour, tout est déjà acquis. Réglage « Avancer seul quand le jeu est fermé » : sans lui, seuls l'or et l'expérience tombent.

## Pseudo et profil

Le portrait ouvre le profil (`_profil` dans `scripts/sheet.gd`) : puissance, statistiques, équipement porté, parcours. Le pseudo reste sur l'appareil, dans la sauvegarde. `Game.clean_name` écarte les lettres que les polices du jeu ne savent pas écrire.

## Copie de la partie

Réglages, « Copier le code » : la sauvegarde entière, compressée, avec un contrôle qui refuse un code abîmé (`Game.to_code`, `Game.from_code`). Coller un code demande une confirmation, et la partie remplacée reste récupérable.

## Progression sans fin

- Les montants (or, attaque, vie des monstres) sont gardés en logarithme (`scripts/big.gd`) : aucun plafond. Affichage : A = mille, B = million… Z, puis AA, AB…
- Attaque et vie : +5 % par niveau, x2 tous les 25 niveaux ; chaque percée donne x2, sans dernier rang.
- Vingt étapes par paysage (`STAGES_PER_CHAPTER`), un gardien toutes les dix (`GUARD_EVERY`), un géant aux autres. Renaissance à l'étape 100, au bout des cinq paysages.
- Réglages dans `scripts/data.gd` : `FOE_HP`, `FOE_ATK`, `FOE_GOLD` (pente par étape), `TRAIN` (prix de l'entraînement), `XP_COST`, `XP_POW` (niveaux), `RANK_POWER`, `RANK_COST` (percées), `BRAISE_STAGE`, `BRAISE_POW` (renaissance), `AWAY_RATE` (absence).
- Après un changement, relancer `sim -- jours 60 14` (quatorze jours à une heure par jour, absence comprise) et `sim -- infini 400`. Repères à une heure par jour : les cinq paysages et l'étape 100 au deuxième jour, le dernier pouvoir (étape 240) vers la fin de la deuxième semaine.
- `jours 60 3 - partie.json` écrit la partie simulée, `suite partie.json 500` la joue en vrai : les deux doivent avancer à peu près pareil. `cadence 1.5` mesure les monstres vaincus par seconde à force donnée.
- Sauvegardes d'avant la version 7 : `Game._etale` les ramène à l'étape que le joueur tient encore ; `acquis` garde tout ce qui était débloqué, et l'originale reste dans `sauvegarde_v6.json`.
- Personnages : table `SKINS` de `scripts/data.gd` (nom, effet, condition).
