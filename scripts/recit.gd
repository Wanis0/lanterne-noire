class_name Recit
## L'histoire, racontée par la lanterne et par ceux qu'on bat. Une scène s'ouvre quand on dépasse son étape,
## la scène « retour » à la première renaissance.
## Qui parle : "L" la lanterne, "O" l'ombre, "" personne, sinon un gardien de Data.ENEMIES. Le héros ne dit rien.

const SCENES := {
	"1": ["Une lanterne éteinte", [
		["L", "Te voilà debout. Tant mieux, je ne sais pas marcher seule."],
		["L", "Je suis une lanterne. Noire, oui. Je me suis éteinte une nuit, et je ne sais plus laquelle."],
		["L", "Depuis, les morts ne trouvent plus le fleuve. Ils restent ici, et même les bêtes deviennent mauvaises."],
		["L", "Il me reste de quoi éclairer tes pieds. Il y a une lueur, plus haut. Porte-moi jusque-là."]]],
	"10": ["La première braise", [
		["taureau", "Cette montagne est à moi. Tout le monde est parti, et personne n'a dit non."],
		["taureau", "Prends ta braise. Elle me tenait chaud, c'est tout."],
		["L", "Tu as vu ? Il avait un morceau de ma flamme dans la gorge."],
		["L", "Elle ne s'est donc pas perdue. Chacun en a ramassé un bout."]]],
	"20": ["L'ours se souvient", [
		["ours", "Je t'ai déjà vue passer, petite lanterne. Quelqu'un te portait en courant."],
		["L", "En courant ? Qui ?"],
		["ours", "Il faisait nuit. J'ai seulement entendu pleurer."],
		["L", "Les bambous commencent ici. Il paraît qu'on y entend des pas. Avançons, et parle-moi."]]],
	"30": ["Le fleuve est vide", [
		["dragon_jade", "Je descends jusqu'au fleuve des morts. Plus personne ne le traverse."],
		["L", "C'était mon travail. Je marchais devant, ils suivaient la lumière."],
		["dragon_jade", "Un soir, tu n'es pas venue. On t'attendait sur l'autre rive."],
		["L", "Je voudrais demander pardon. Il faudrait d'abord que je me souvienne de quoi."]]],
	"40": ["L'un portait l'autre", [
		["mante", "Deux voyageurs sont entrés dans mes bambous. L'un portait l'autre."],
		["mante", "J'ai laissé passer. Je sais reconnaître ceux qui n'ont plus le temps."],
		["L", "L'un portait l'autre, et l'un des deux me tenait. Cela fait beaucoup de mains."],
		["L", "Tu ne dis rien. Tu ne dis jamais rien. Voilà le temple, essuie tes pieds."]]],
	"50": ["Un taureau sans chair", [
		["taureau_os", "Tu m'as déjà tué, sur la montagne. Ici, cela ne compte pas."],
		["L", "Voilà ce qui arrive quand personne ne les guide. Ils tombent, et ils se relèvent plus loin."],
		["L", "Ce ne sont pas des monstres. Ce sont des gens en retard. Et c'est moi qui les ai mis en retard."]]],
	"60": ["Le registre", [
		["juge", "J'ai ton nom dans mon registre. Pas comme mort. Comme témoin."],
		["juge", "La nuit où la flamme s'est éteinte, vous étiez trois. Une lanterne, toi, et quelqu'un qui devait traverser."],
		["L", "Et que s'est-il passé ?"],
		["juge", "L'audience est suspendue. Le témoin refuse de parler."],
		["L", "Le témoin, c'est toi. Descendons dans ce tombeau. Tu me diras en chemin, ou pas."]]],
	"70": ["Encore lui", [
		["taureau", "Encore toi. Je commençais à me plaire, ici."],
		["L", "Tu es mort sur la montagne. Puis au temple."],
		["taureau", "Mourir, c'est devenu une promenade. Rallume-toi, petite. Je suis fatigué."],
		["L", "Il a dit cela gentiment. C'est le pire."]]],
	"80": ["Debout", [
		["empereur", "Mes soldats se lèvent quand je l'ordonne. Et toi, qui t'ordonne de te lever ?"],
		["L", "Personne. C'est bien ce qui m'inquiète."],
		["empereur", "J'ai voulu garder mon armée pour toujours. Regarde ce que c'est, pour toujours. De la terre cuite."],
		["L", "Il reste le volcan. Ma flamme vient de là. Si quelqu'un sait, c'est le feu."]]],
	"90": ["La soif du dragon", [
		["dragon", "J'ai allumé la première lanterne. Je te reconnais, à ta façon de trembler."],
		["L", "Je ne tremble pas, je vacille. Qui m'a brisée ?"],
		["dragon", "Une flamme ne se brise pas. On souffle dessus. Il suffit d'être tout près."]]],
	"100": ["Un souffle", [
		["cendres", "Tout ce qui brûle finit chez moi. De ta flamme, il me reste la fumée. Respire."],
		["L", "Je me souviens. Le chemin, le fleuve au bout. Quelqu'un devait traverser."],
		["L", "Et toi, tu as soufflé."],
		["L", "Je ne suis pas en colère. Enfin, si. Mais marche : les arbres sont devenus rouges."],
		["L", "Ce n'est pas un autre pays. C'est le même, avec une saison qui n'arrive pas à finir."]]],

	"120": ["L'arbre toujours plein", [
		["ours", "Les feuilles tombent depuis des années, et l'arbre est toujours plein. Je n'arrive plus à m'endormir."],
		["L", "C'est le monde qui n'ose pas passer à la suite. Nous avons laissé quelqu'un au bord du fleuve, et tout s'est arrêté avec."],
		["L", "Dis-moi au moins son nom. Non ? Alors je dirai l'ombre."]]],
	"140": ["Des feuilles reposées", [
		["mante", "Une ombre est passée. Légère. Elle ramassait les feuilles et les reposait sur les branches."],
		["L", "Elle essayait d'arranger les choses. Tu connais quelqu'un qui ferait cela ?"],
		["L", "Ton pas a changé. Je suis au bout de ton bras, je sens tout."]]],
	"160": ["Pièce à conviction", [
		["juge", "Pièce numéro un : un souffle. Pièce numéro deux : une main qui en serre une autre."],
		["juge", "Souffler une lanterne n'est pas un crime. C'est la suite qui remplit mes dossiers."],
		["L", "Tu voulais seulement une nuit de plus. Personne ne t'a dit que la nuit durerait."]]],
	"180": ["Un conseil d'empereur", [
		["empereur", "J'ai bâti une ville sous la terre pour garder ceux que j'aimais. Ils y sont. Ils ne me parlent pas."],
		["L", "On ne dirait pas, mais c'était un conseil."],
		["empereur", "C'était un ordre. Plus personne ne les suit, mais j'en donne encore."]]],
	"200": ["La première neige", [
		["cendres", "L'automne brûle mal. Trop de larmes dedans. Passe, je n'en veux plus."],
		["L", "Les feuilles sont tombées. Toutes, cette fois. Écoute : on n'entend plus rien."],
		["L", "De la neige. Et dans la neige, des pas. Ils vont vers le fleuve, et ils reviennent."]]],

	"220": ["Sous la neige", [
		["ours", "Enfin l'hiver. L'ombre est restée un moment contre moi. Elle avait froid."],
		["L", "Elle a dit quelque chose ?"],
		["ours", "Elle a demandé si tu mangeais bien."],
		["L", "On va s'asseoir une minute. Les monstres attendront. Enfin, non. Mais presque."]]],
	"240": ["Gravé sur un bambou", [
		["mante", "Il y a des mots gravés sur un bambou. J'ai coupé tout autour. Pas celui-là."],
		["L", "C'est écrit : je n'ai pas peur du fleuve, j'ai peur que tu restes au bord."],
		["L", "Je crois que c'est pour toi."]]],
	"260": ["Deux bols", [
		["juge", "L'hiver est une longue audience où personne ne parle. J'ai horreur de cela."],
		["juge", "Je verse au dossier une soupe, froide. Deux bols. L'un n'a pas été touché."],
		["L", "Tu as continué à mettre deux bols."]]],
	"280": ["Mille ans de froid", [
		["empereur", "Mes soldats ont gelé au garde-à-vous. Aucun ne s'est plaint. C'est là que j'ai compris qu'ils n'étaient plus là."],
		["L", "Et qu'as-tu fait ?"],
		["empereur", "J'ai continué à les passer en revue. Ne fais pas comme moi."]]],
	"300": ["La glace craque", [
		["cendres", "Même la glace finit chez moi. Il suffit d'attendre."],
		["L", "Cela gronde, là-dessous. Tu étais triste, et maintenant tu es en colère."],
		["L", "Contre moi, je suppose. Vas-y. Je suis petite, mais j'ai connu pire."]]],

	"320": ["Avant les lanternes", [
		["L", "Tu m'en veux parce que je montrais le chemin. Sans moi, personne ne serait parti. C'est ce que tu crois."],
		["ours", "Ils partaient déjà avant les lanternes. Ils tombaient dans les trous, voilà tout."],
		["L", "Merci. Je crois."]]],
	"340": ["Ce qu'on coupe", [
		["mante", "J'ai voulu couper le tonnerre. Il revenait toujours. Alors j'ai coupé de l'herbe, et cela m'a calmée."],
		["L", "Tu frappes plus fort depuis quelque temps. Je ne dis rien. Je constate."],
		["L", "La foudre tombe sur eux comme sur toi. C'est le problème, avec la colère."]]],
	"360": ["Personne à punir", [
		["juge", "Tu fais appel ? Bien. Contre qui ? Le fleuve ? La maladie ? La lanterne ?"],
		["L", "La lanterne voudrait savoir aussi."],
		["juge", "Je ne trouve pas de coupable. C'est l'affaire la plus triste que j'aie jugée. Et la plus courante."]]],
	"380": ["Huit mille contre une", [
		["empereur", "J'ai envoyé huit mille soldats contre la mort. Elle a attendu qu'ils aient fini."],
		["L", "Et alors ?"],
		["empereur", "Alors rien. Ils avaient de la boue plein les sandales, et elle leur a tenu la porte."]]],
	"400": ["Après la pluie", [
		["cendres", "La colère fait de belles flammes et très peu de braises. Tu as fini ?"],
		["L", "L'orage s'éloigne. Je t'ai dit des choses dures, moi aussi. Pardon."],
		["L", "Regarde la lune. Elle est rouge. Il y a quelqu'un dessous, et cette fois l'ombre ne s'enfuit pas."]]],

	"420": ["Ce que la faim laisse", [
		["ours", "Sans passage, les morts s'usent. Ils oublient, puis ils ont faim."],
		["L", "L'ombre aussi ?"],
		["ours", "Elle a trouvé des baies, et elle les a laissées au petit loup. Pas encore, donc. Mais dépêche-toi."]]],
	"440": ["Face à face", [
		["O", "Tu as maigri."],
		["L", "C'est elle. Je reconnais la voix : elle parlait pour deux."],
		["O", "Ne t'approche pas trop. Certains soirs, je ne sais plus qui tu es. Ce soir, ça va."],
		["mante", "Je ne l'ai pas touchée. Mes faux ont refusé."]]],
	"460": ["Le verdict", [
		["juge", "Coupable d'avoir aimé quelqu'un plus longtemps que prévu."],
		["juge", "La peine : porter la lanterne jusqu'au bout du chemin."],
		["L", "C'est déjà ce que nous faisons."],
		["juge", "Je sais. Mes peines sont toujours justes."]]],
	"480": ["Un nom sur huit mille", [
		["empereur", "J'ai libéré mes soldats ce matin. L'un d'eux m'a dit son nom avant de tomber en poussière."],
		["L", "Alors tu en connais un."],
		["empereur", "C'est plus léger qu'une armée. Va, et dis le sien devant le fleuve."]]],
	"500": ["La dernière braise", [
		["cendres", "Il me reste une braise. Elle ne vient pas de la lanterne. Elle vient de toi."],
		["L", "C'est ton souffle. Celui qui m'a éteinte. Il l'a gardé tout ce temps."],
		["L", "Un souffle éteint une flamme. Il en ranime une aussi, si l'on souffle doucement."],
		["L", "Les couleurs s'en vont. Voici le dernier monde. Il n'est même pas fini : il est encore à l'encre."]]],

	"520": ["Le sens du pinceau", [
		["ours", "Ici, rien n'a d'odeur. On dirait un endroit que quelqu'un essaie d'oublier."],
		["L", "Ou dont quelqu'un essaie de se souvenir. C'est le même trait."]]],
	"540": ["Un bout de route", [
		["mante", "Quelqu'un te suit depuis l'aube. Je me suis écartée, pour une fois."],
		["O", "Je peux marcher un peu avec vous ?"],
		["L", "Elle tient mieux debout que les autres."],
		["O", "C'est qu'on m'a attendue. C'est gentil. C'est très long, aussi."]]],
	"560": ["La signature", [
		["juge", "Je referme le dossier. Il reste une ligne vide, pour le témoin."],
		["O", "Signe. Je te connais, tu vas relire trois fois."],
		["L", "Ton nom est écrit juste à côté du sien. Cela va bien ensemble."]]],
	"580": ["La porte", [
		["empereur", "La sortie de mon tombeau. Je l'ai cherchée mille ans, elle était derrière moi."],
		["empereur", "Après vous. Un empereur sait tenir une porte."],
		["O", "On voit le fleuve, d'ici. Il est moins large que dans mon souvenir."]]],
	"600": ["Rallumer", [
		["cendres", "Pas de cendres aujourd'hui. Aujourd'hui, je regarde."],
		["O", "Tu te rappelles comment on fait ? Tout près, et doucement."],
		["", "Tu souffles. La lanterne se rallume."],
		["L", "Oh. Il y a du monde."],
		["", "Sur tout le chemin, les loups, les mariées, les soldats et le vieux taureau se lèvent. Ils suivent la lumière."],
		["O", "Toi, reste au bord. Tu as encore plein de choses à voir. Tu me les raconteras."],
		["", "L'ombre traverse. Elle ne se retourne qu'une fois."],
		["L", "Il y en aura d'autres. Il y a toujours quelqu'un qui se perd en route."],
		["L", "Le sentier recommence, là-haut. On refait un tour ?"]]],

	"retour": ["Recommencer", [
		["L", "Nous revoilà au début du sentier. Ne fais pas cette tête."],
		["L", "Les braises que tu as rapportées sont toujours là, à l'abri derrière ma vitre."],
		["L", "Un chemin qu'on refait n'est jamais le même. Surtout avec de meilleures chaussures."]]],
}


## Milieu de la tête de chaque gardien sur sa planche de marche.
const TETES := {"taureau": Vector2(97, 65), "ours": Vector2(107, 68), "dragon_jade": Vector2(117, 66), "mante": Vector2(93, 65), "taureau_os": Vector2(97, 66), "juge": Vector2(86, 59), "empereur": Vector2(86, 59), "dragon": Vector2(116, 65), "cendres": Vector2(85, 68)}

static var _images := {}              ## gardées : une image relâchée en plein dessin s'affiche en blanc


static func image(n: String) -> Texture2D:
	if not _images.has(n):
		_images[n] = load("res://assets/%s.png" % n)
	return _images[n]


static func ouverte(k: String) -> bool: return Game.births > 0 if k == "retour" else k == "1" or Game.peak > int(k)
static func ouvertes() -> Array: return SCENES.keys().filter(ouverte)
static func a_lire() -> Array: return ouvertes().filter(func(k: String) -> bool: return not Game.lus.has(k))
static func monde_de(k: String) -> int: return -1 if k == "retour" else Data.monde_of(int(k))
static func nom(q: String) -> String: return {"L": "La lanterne", "O": "L'ombre", "": ""}[q] if q in ["L", "O", ""] else Data.ENEMIES[q].name
static func couleur(q: String) -> Color: return Style.GOLD if q == "L" else Color("b8a8e0") if q == "O" else Color("ffb48a")


## Secondes laissées pour lire une réplique que personne ne touche.
static func lecture(t: String) -> float: return 2.6 + t.length() * 0.06


## Portrait de qui parle, dans un carré de 48 : la lanterne, l'ombre ou la tête d'un gardien.
static func portrait(c: CanvasItem, q: String, p: Vector2, temps: float) -> void:
	c.draw_style_box(Style.box("case"), Rect2(p, Vector2(48, 48)))
	if q == "L":
		var t: Texture2D = image("sprites/lanterne_bulle_idle")
		Style.frame(c, t, 8, int(temps * 8.0) % 8, p + Vector2(24 - t.get_width() / 16, 24 - t.get_height() / 2))
	elif q == "O":
		c.draw_texture(image("ui/portrait_solitaire"), p + Vector2(3, 3), Color(0.38, 0.32, 0.68))
	else:
		var t: Texture2D = image("sprites/%s_walk" % q)
		var w := t.get_width() / 8
		c.draw_texture_rect_region(t, Rect2(p + Vector2(3, 3), Vector2(42, 42)), Rect2(TETES[q] + Vector2(int(temps * 8.0) % 8 * w - 21, -19), Vector2(42, 42)))
