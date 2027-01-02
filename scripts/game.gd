extends Node
## État du joueur, formules et sauvegarde (autoload « Game »).

signal changed
signal stage_changed
signal palier                         ## un cadeau de fête de plus est prêt
signal etoile(k: String, n: int)     ## une créature gagne sa n-ième étoile au bestiaire
signal travelled                     ## le joueur a choisi une autre étape
signal levelled
signal returned                      ## de retour après une absence, jeu resté ouvert
signal bonded(id: String)            ## le compagnon a gagné un niveau
signal lettered                      ## les coups ont gagné une lettre

const SAVE := "user://sauvegarde.json"
const SAVE_V6 := "user://sauvegarde_v6.json"

var save_enabled := true
var purse := Big.ZERO                ## log de l'or possédé : aucun plafond
var gold: float:
	get: return Big.val(purse)
	set(v): purse = Big.of(v)
var best_hit := Big.ZERO             ## log du plus gros coup porté
var jade := 100.0
var stage := 1
var best := 1
var kills := 0
var farming := false                 ## vrai : on répète l'étape sans appeler le boss
var levels := {"atk": 0, "hp": 0, "spd": 0, "crit": 0, "rec": 0}
var weapon := "jian"
var lames := {}                      ## niveau de chaque arme améliorée
var fer := 0                         ## fer stellaire
var level := 1
var xp := 0.0
var rank := 0
var gear := {}                       ## "arme_0": {"l": niveau, "n": exemplaires en trop}
var worn := {"arme": -1, "habit": -1, "pendentif": -1}
var skins := {"voyage": 1}           ## tenue : niveau
var skin := "voyage"
var amis := {}                       ## compagnon : {"l": niveau, "x": ennemis vaincus ensemble}
var ami := ""                        ## celui qui t'accompagne
var skills := {}                     ## id : {"l": niveau, "n": exemplaires}
var auto := true
var teams := [["feu", "foudre", "lune", "eau", "lames", "ombre"], ["feu", "foudre", "lune", "eau", "lames", "ombre"], ["feu", "foudre", "lune", "eau", "lames", "ombre"]]     ## trois équipes de six pouvoirs, "" pour une case vide
var team := 0
var team_boss := -1                  ## équipe appelée devant les gardiens, -1 : la même
var guard := false                   ## un gardien est là
var loadout: Array:                  ## les six pouvoirs de l'équipe qui joue
	get: return teams[active_team()]
	set(v): teams[active_team()] = v
var runes := {}                      ## id : {"l": niveau, "n": exemplaires en trop}
var socket := ["", "", "", "", "", ""]
var expe := []                       ## départs en cours : {"d": lieu, "s": personnage, "t": heure du retour}
var colosse := {"week": 0, "bars": 0, "record": 0}
var bars := 0                        ## barres brisées dans le combat en cours
var defi := ""                       ## défi en cours
var defis := {"classe": 0, "muet": 0, "oubli": 0, "nu": 0, "verre": 0}     ## niveaux réussis
var won_defi := ""                   ## défi réussi à l'instant, à annoncer
var fiches := {}                     ## bestiaire, créature : vaincus
var etoiles := 0                     ## total des étoiles, déduit de fiches
var parures := {}                    ## pièces d'ensemble, "montagne_0" : {"l": niveau, "n": exemplaires en trop}
var mis := ["", "", ""]              ## ensemble porté à chaque place : masque, gants, bottes
var rare := ""                       ## paysage du gardien rare qu'on combat
var rare_t := 180.0                  ## secondes de jeu avant le prochain
var lus := {}                        ## scènes du récit déjà lues
var fete := {"week": -1, "n": 0, "pris": 0, "vu": false}     ## dernière fête : sa semaine, lampions, cadeaux pris, annonce faite
var lampes := {}                     ## lanternes de fête : niveau
var lampe := ""                      ## celle qui t'accompagne, "" : la noire
var absent := false                  ## on rejoue une absence : les règles de la fête ne jouent pas
var guide := {}                      ## écrans ouverts : 1 pas encore visité, 2 visité
var jour_force := -1                 ## essais : jour imposé, compté depuis 1970
var peak := 1                        ## plus haute étape, renaissances comprises : ce qui est débloqué le reste
var acquis := 0                      ## étape qui valait ce qui était déjà débloqué avant la version 7, voir _etale
var peak_level := 1
var peak_rank := 0
var fresh := false                   ## la dernière étape gagnée est un record
var pseudo := ""                     ## nom choisi par le joueur, "" : pas encore
var played := 0.0                    ## secondes de jeu, comptées depuis « since »
var since := ""
var braises := 0
var births := 0
var perks := {"atk": 0, "hp": 0, "or": 0, "xp": 0, "elan": 0}
var talents := {}                    ## "branche_case" : points placés
var today := {"kill": 0, "boss": 0, "cast": 0, "sign": 0, "buy": 0, "draw": 0, "trial": 0, "floor": 0, "elite": 0, "coffre": 0, "expe": 0}
var today_done := {"kill": false, "boss": false, "cast": false, "sign": false, "buy": false, "draw": false, "trial": false, "floor": false, "elite": false, "coffre": false, "expe": false, "all": false}
var feats := {}                      ## succès : palier déjà reçu
var quest := 0
var quest_kills := 0
var stats := {"kill": 0, "hone": 0, "boss": 0, "draw_gear": 0, "draw_skill": 0, "trial": 0, "cast": 0, "sign": 0, "buy": 0, "draw": 0, "elite": 0, "coffre": 0, "expe": 0, "rare": 0}
var blessings := {}                  ## id : fin de l'effet (heure Unix)
var day := ""
var day_index := 0
var day_taken := false
var tries := {"or": 3, "jade": 3}
var trial_level := {"or": 1, "jade": 1, "tour": 1}     ## « tour » : prochain étage
var trial := ""                      ## épreuve en cours
var options := {"chiffres": true, "secousses": true, "discrets": false, "chibi": false, "eco": false, "vibrations": true, "veille": true, "musique": 2, "bruits": 2}
var offline := {}                    ## bilan de la dernière absence, à montrer (déjà acquis)
var etale := []                      ## étapes avant et après la conversion de la version 7, à montrer une fois
var seen := 0.0                      ## heure de la dernière image : un trou veut dire téléphone en veille
var _t := 0.0
var _new := {}                       ## partie neuve, pour repartir de zéro avant de lire une copie


func _ready() -> void:
	for k: String in KEYS:
		var v: Variant = get(k)
		_new[k] = v.duplicate(true) if v is Dictionary or v is Array else v
	load_game()
	new_day()
	apply_options()
	seen = now()
	if not offline.is_empty():
		save_game()


func _process(dt: float) -> void:
	_t += dt
	played += dt
	var gap := now() - seen
	seen = now()
	if gap > Data.AWAY_MIN:              # le téléphone avait mis le jeu en pause sans le fermer
		vigil(gap)
		new_day()
		save_game()
		returned.emit()
	if _t > 10.0:
		_t = 0.0
		new_day()
		save_game()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		save_game()


func now() -> float: return Time.get_unix_time_from_system()


# --- mondes ---
## Les règles du monde où l'on se bat ; aucune dans les épreuves et la tour.
func regle(id: String) -> bool:
	if trial != "":
		return false
	var w := Data.monde_of(stage)
	var n := Data.MONDES.size()
	return Data.MONDES[w % n].id == id or (w >= n and Data.MONDES[(w + 1) % n].id == id)


## Niveau de la relique du monde i : combien de fois on l'a fini.
func relic_level(i: int) -> int: return (Data.monde_of(peak) - i + Data.MONDES.size() - 1) / Data.MONDES.size()


## Force de la relique, 0 si on ne l'a pas.
func relic(id: String) -> float:
	for i in Data.MONDES.size():
		if Data.MONDES[i].id == id:
			return relic_value(i, relic_level(i)) if relic_level(i) > 0 else 0.0
	return 0.0


func relic_value(i: int, l: int) -> float:
	var d: Dictionary = Data.MONDES[i]
	var v: float = d.v + d.p * (l - 1)
	return v if not d.has("borne") else maxf(d.borne, v) if d.p < 0.0 else minf(d.borne, v)


func relic_text(i: int, l: int) -> String:
	var v := relic_value(i, l)
	return Data.MONDES[i].don % ("%s %%" % num(v * 100.0) if Data.MONDES[i].u == "%" else num(v))


## 2 ou 2,5 : une décimale seulement si elle sert.
func num(v: float) -> String: return (str(roundi(v)) if absf(v - roundf(v)) < 0.05 else "%.1f" % v).replace(".", ",")


## Ennemis à vaincre avant le gardien de l'étape.
func kills_need() -> int: return Data.KILLS_PER_STAGE - (int(relic("vivants")) if stage < peak else 0)


# --- formules : tout ce qui finit par _l est un logarithme (voir Big) ---
func fight_stage() -> int:
	if trial == "":
		return stage
	if trial == "colosse":
		return 10 * (bars + 1)
	return int(trial_level.tour) * 2 + Data.TOWER if trial == "tour" else 1 + int(trial_level[trial]) * 4


func power_l() -> float: return rank * Big.of(Data.RANK_POWER) + Big.of(1.0 + 0.02 * (level - 1))
func attack_l() -> float: return 1.0 + _trained_l("atk") + power_l() + perk_l("atk") + defi_l("atk") + Big.of((1.0 + gear_bonus("arme")) * (1.0 + lame_bonus()) * (1.0 + boost("atk")) * (1.5 if blessed("b_atk") else 1.0))
func hp_l() -> float: return (1.0 if defi == "verre" else 2.0) + defi_l("hp") + _trained_l("hp") + power_l() + perk_l("hp") + Big.of((1.0 + gear_bonus("habit")) * (1.0 + boost("hp")))
func attack_speed() -> float: return 1.5 * (1.0 + 0.04 * levels.spd) * Data.WEAPONS[weapon].speed * (1.0 + boost("spd"))
func crit_chance() -> float: return minf(1.0, 0.10 + 0.004 * levels.crit + boost("crit"))
func crit_power() -> float: return 2.0 + 0.02 * levels.crit + boost("critp")
func recovery() -> float: return 0.03 + 0.001 * levels.rec + boost("rec")
func gold_l() -> float: return Big.of((1.0 + gear_bonus("pendentif")) * (1.0 + boost("or")) * (2.0 if blessed("b_or") else 1.0)) + perk_l("or") + defi_l("or")
func foe_hp_l() -> float: return Big.of(28.0) + (fight_stage() - 1) * Big.of(Data.FOE_HP)
func foe_atk_l() -> float: return Big.of(3.0) + (fight_stage() - 1) * Big.of(Data.FOE_ATK)
func foe_gold_l() -> float: return Big.of(6.0) + gold_l() + (fight_stage() - 1) * Big.of(Data.FOE_GOLD)
func foe_xp() -> float: return (1.0 + Data.FOE_XP * fight_stage()) * xp_mult()
func xp_mult() -> float: return (1.0 + boost("xp")) * (1.0 + Data.PERKS.xp.mul * int(perks.xp)) * Big.val(defi_l("xp")) * (2.0 if blessed("b_xp") else 1.0) * (2.0 if fete_regle("etoile") else 1.0)
func skill_level(id: String) -> int: return skills[id].l if skills.has(id) else 1
func skill_mult(id: String) -> float: return Big.val(defi_l("tech")) * (1.0 + 0.15 * (skill_level(id) - 1)) * (1.0 + boost("tech"))
func might_l() -> float: return Big.add(attack_l() + Big.of(8.0 * attack_speed()), hp_l())
func xp_need() -> float: return floorf(Data.XP_COST * pow(level, Data.XP_POW) + 6.0)
func perk_l(id: String) -> float: return int(perks[id]) * Big.of(Data.PERKS[id].mul)


# --- pouvoirs équipés et classes ---
## Ce qui compte pour débloquer.
func reach() -> int: return maxi(peak, acquis)
func spell_unlocked(id: String) -> bool: return id != "" and reach() >= Data.SPELLS[id].stage
func known() -> Array: return Data.SPELLS.keys().filter(spell_unlocked)
func cooldown(id: String) -> float: return Data.SPELLS[id].cd * maxf(0.4, 1.0 - boost("cd"))
func signature_cd() -> float: return Data.SIGNATURE_CD * maxf(0.4, 1.0 - boost("cd"))
## Le pouvoir propre grandit avec le niveau du personnage.
func signature_mult() -> float: return Big.val(defi_l("tech")) * (1.0 + 0.1 * (int(skins.get(skin, 1)) - 1)) * (1.0 + boost("tech")) * (1.0 + boost("sign"))


## Un pouvoir connu et permis par le défi en cours.
func usable(id: String) -> bool:
	if not spell_unlocked(id) or defi == "muet":
		return false
	if defi == "classe":
		for o: String in loadout:
			if spell_unlocked(o):
				return Data.SPELLS[o].cl == Data.SPELLS[id].cl
	return true


# --- équipes ---
func active_team() -> int: return team_boss if guard and team_boss >= 0 else team


func use_team(i: int) -> void:
	team = clampi(i, 0, teams.size() - 1)
	changed.emit()


func class_count(cl: String) -> int:
	var n := 0
	for id: String in loadout:
		n += int(id != "" and Data.SPELLS[id].cl == cl and usable(id))
	return n


func harmony() -> bool:
	return Data.CLASSES.keys().filter(func(c: String) -> bool: return class_count(c) > 0).size() >= Data.SLOTS


## Met un pouvoir dans une case ; s'il était déjà équipé, les deux cases s'échangent.
func equip_spell(id: String, i: int) -> bool:
	if not spell_unlocked(id) or i < 0 or i >= Data.SLOTS:
		return false
	var old := loadout.find(id)
	if old >= 0:
		loadout[old] = loadout[i]
	loadout[i] = id
	changed.emit()
	return true


func drop_spell(id: String) -> void:
	if loadout.has(id):
		loadout[loadout.find(id)] = ""
		changed.emit()


# --- talents ---
func talent(id: String) -> int: return int(talents.get(id, 0))
func talent_node(id: String) -> Dictionary: return Data.TALENTS[int(id.get_slice("_", 0))].nodes[int(id.get_slice("_", 1))]


func talents_spent() -> int:
	var n := 0
	for id: String in talents:
		n += int(talents[id])
	return n


func talent_points() -> int: return maxi(0, peak_level - 1 - talents_spent())


func talent_open(id: String) -> bool:
	var i := int(id.get_slice("_", 1))
	return i == 0 or talent("%s_%d" % [id.get_slice("_", 0), i - 1]) >= Data.TALENT_STEP


func can_learn(id: String) -> bool:
	var m: int = talent_node(id).max
	return talent_points() > 0 and talent_open(id) and (m == 0 or talent(id) < m)


func learn(id: String) -> bool:
	if not can_learn(id):
		return false
	talents[id] = talent(id) + 1
	changed.emit()
	return true


## Reprend tous les points, sans rien payer.
func forget_talents() -> void:
	talents = {}
	changed.emit()


# --- renaissance ---
func braises_for(b: int) -> int: return int(pow(b / Data.BRAISE_STAGE, Data.BRAISE_POW))
func can_be_reborn() -> bool: return best >= Data.REBIRTH
func perk_cost(id: String) -> int: return Data.PERKS[id].cost + Data.PERKS[id].step * int(perks[id])
func braises_spent() -> int:
	var n := 0
	for id: String in perks:
		for i in int(perks[id]):
			n += Data.PERKS[id].cost + Data.PERKS[id].step * i
	return n


func start_stage() -> int: return 1 if defi != "" else clampi(1 + int(Data.PERKS.elan.mul) * int(perks.elan), 1, maxi(1, int(peak * 0.6)))


func buy_perk(id: String) -> bool:
	if braises < perk_cost(id):
		return false
	braises -= perk_cost(id)
	perks[id] += 1
	changed.emit()
	return true


## Étape, or, entraînement, niveau et rang repartent ; objets, pouvoirs, personnages, talents et jade restent.
func be_reborn() -> int:
	if not can_be_reborn() or trial != "":
		return 0
	var b := braises_for(best)
	braises += b
	births += 1
	for k: String in levels:
		levels[k] = 0
	level = 1
	xp = 0.0
	rank = 0
	stage = start_stage()
	best = stage
	kills = 0
	farming = false
	purse = Big.ZERO if stage == 1 else Big.of(300.0) + foe_gold_l()
	travelled.emit()
	changed.emit()
	save_game()
	return b


# --- défis ---
func defi_goal(id: String) -> int: return 100 + 20 * int(defis[id])
func defi_open() -> bool: return births > 0


## Bonus définitifs gagnés aux défis sur la clé k.
func defi_l(k: String) -> float:
	var l := 0.0
	for id: String in Data.DEFIS:
		if Data.DEFIS[id].k == k:
			l += int(defis[id]) * Big.of(Data.DEFIS[id].mul)
	return l


## Renaît sous contrainte. Renvoie les braises gagnées, 0 si c'est refusé.
func start_defi(id: String) -> int:
	if defi != "" or not defi_open() or not can_be_reborn() or trial != "" or int(defis[id]) >= Data.DEFI_MAX:
		return 0
	defi = id
	return be_reborn()


func quit_defi() -> void:
	defi = ""
	changed.emit()


# --- runes ---
func rune_open(i: int) -> bool: return reach() >= Data.SOCKETS[i]
func rune_level(id: String) -> int: return int(runes[id].l) if runes.has(id) else 0
func rune_need(id: String) -> int: return rune_level(id) + 1
func rune_value(id: String, l: int) -> float: return Data.RUNES[id].v + Data.RUNES[id].p * (maxi(1, l) - 1)
func runes_ready() -> bool: return runes.keys().any(func(id: String) -> bool: return can_carve(id)) or socket.find("") in range(Data.SOCKETS.filter(func(s: int) -> bool: return reach() >= s).size()) and runes.keys().any(func(id: String) -> bool: return not socket.has(id))


## Force d'une rune posée, 0 si elle n'agit pas.
func rune(id: String) -> float:
	var i := socket.find(id)
	return rune_value(id, rune_level(id)) if i >= 0 and defi != "nu" and rune_open(i) else 0.0


func rune_text(id: String, l: int) -> String:
	var v := rune_value(id, l) * (100.0 if Data.RUNES[id].u == "%" else 1.0)
	var t := (str(roundi(v)) if absf(v - roundf(v)) < 0.001 else ("%.2f" % v).trim_suffix("0")).replace(".", ",")
	return Data.RUNES[id].desc % (t + " %" if Data.RUNES[id].u == "%" else t)


## Pose une rune ; déjà posée ailleurs, elle change de place avec celle qui s'y trouve.
func set_rune(id: String, i: int) -> bool:
	if not runes.has(id) or i < 0 or i >= socket.size() or not rune_open(i):
		return false
	var old := socket.find(id)
	if old >= 0:
		socket[old] = socket[i]
	socket[i] = id
	changed.emit()
	return true


func drop_rune(id: String) -> void:
	if socket.has(id):
		socket[socket.find(id)] = ""
		changed.emit()


func can_carve(id: String) -> bool: return runes.has(id) and rune_level(id) < Data.RUNE_MAX and int(runes[id].n) >= rune_need(id)


func carve(id: String) -> bool:
	if not can_carve(id):
		return false
	runes[id].n -= rune_need(id)
	runes[id].l += 1
	changed.emit()
	return true


# --- butin commun aux coffres, aux expéditions et au colosse ---
## Verse n unités et renvoie ce qu'on en dit.
func gift(kind: String, n: float) -> String:
	var t := ""
	match kind:
		"or":
			var l := foe_gold_l() + Big.of(n)
			purse = Big.add(purse, l)
			t = "Or +%s" % Big.text(l)
		"jade":
			jade += roundf(n)
			t = "Jade +%d" % roundi(n)
		"braise":
			braises += maxi(1, roundi(n))
			t = "Braises +%d" % maxi(1, roundi(n))
		"fer":
			fer += maxi(1, roundi(n))
			t = "Fer stellaire +%d" % maxi(1, roundi(n))
		"rune":
			var names := []
			for i in maxi(1, roundi(n)):
				var id: String = Data.RUNES.keys().pick_random()
				_gain(runes, id)
				if not names.has(Data.RUNES[id].name):
					names.append(Data.RUNES[id].name)
			t = "Rune : %s" % names[0] if maxi(1, roundi(n)) == 1 else "Runes +%d" % roundi(n)
		"objet":
			var o := odds(draw_level("gear"))
			for i in maxi(1, roundi(n)):
				_gain(gear, "%s_%d" % [Data.GEAR.keys().pick_random(), _roll(o)])
			t = "Équipement +%d" % maxi(1, roundi(n))
	changed.emit()
	return t


## Contenu d'un coffre : [icône, texte]. double : touché à temps.
func open_chest(double: bool) -> Array:
	var kinds := ["or", "jade", "fer", "objet"] + (["rune"] if rune_open(0) else [])
	var k: String = kinds.pick_random()
	count("coffre")
	return [k, gift(k, {"or": 40.0, "jade": 6.0, "objet": 2.0, "rune": 1.0, "fer": Data.FER.coffre}[k] * (2.0 if double else 1.0))]


# --- expéditions ---
func expe_slots() -> int: return Data.EXPE_SLOTS.filter(func(s: int) -> bool: return reach() >= s).size()
func away(id: String) -> bool: return expe.any(func(e: Dictionary) -> bool: return e.s == id)
func expe_left(i: int) -> float: return maxf(0.0, float(expe[i].t) - now())
func expe_likes(d: String, id: String) -> bool: return Data.EXPEDITIONS[d].aime.any(func(k: String) -> bool: return Data.SKINS[id].boost.has(k))
func expe_free() -> Array: return skins.keys().filter(func(id: String) -> bool: return id != skin and not away(id))


## Quantité rapportée par ce personnage.
func expe_gain(d: String, id: String) -> float:
	var n: float = Data.EXPEDITIONS[d].n * (1.0 + 0.1 * (int(skins.get(id, 1)) - 1)) * (1.5 if expe_likes(d, id) else 1.0)
	return n * (1.0 + reach() / 100.0) if d == "cratere" else n


func send(d: String, id: String) -> bool:
	if expe.size() >= expe_slots() or not expe_free().has(id) or reach() < Data.EXPEDITIONS[d].stage:
		return false
	expe.append({"d": d, "s": id, "t": now() + Data.EXPEDITIONS[d].h * 3600.0})
	count("expe")
	changed.emit()
	save_game()
	return true


## Encaisse un retour : [sorte, texte], vide si l'on revient trop tôt.
func welcome(i: int) -> Array:
	if i < 0 or i >= expe.size() or expe_left(i) > 0.0:
		return []
	var e: Dictionary = expe.pop_at(i)
	var k: String = Data.EXPEDITIONS[e.d].kind
	var r := [k, gift(k, floorf(expe_gain(e.d, e.s) + 0.001))]
	save_game()
	return r


## Rappelle un personnage avant l'heure, sans butin.
func recall(i: int) -> void:
	if i >= 0 and i < expe.size():
		expe.remove_at(i)
		changed.emit()


# --- colosse de la semaine ---
func week() -> int: return (int(_heure_locale() / 86400.0) + 3) / 7
func colosse_kind() -> String: return Data.COLOSSES[week() % Data.COLOSSES.size()]
func colosse_fear() -> String: return Data.CLASSES.keys()[week() % Data.CLASSES.size()]


## Fin du combat : seules les barres nouvelles de la semaine paient.
func end_colosse() -> Dictionary:
	var old := int(colosse.bars)
	var r := {"bars": bars, "best": bars > int(colosse.record), "jade": 0, "rune": 0, "braise": 0}
	if bars > old:
		r.jade = (bars - old) * Data.COLOSSE_JADE
		r.rune = bars / 5 - old / 5
		r.braise = (bars / 10 - old / 10) * 2
		colosse.bars = bars
		colosse.record = maxi(int(colosse.record), bars)
		for k: String in ["jade", "rune", "braise"]:
			if r[k] > 0:
				gift(k, r[k])
	bars = 0
	trial = ""
	changed.emit()
	save_game()
	return r


## Attaque et vie : +5 % par niveau, et un palier x2 tous les 25 niveaux.
func _trained_l(id: String) -> float: return levels[id] * Big.of(1.05) + int(levels[id] / Data.STEP) * Big.of(2.0)
func next_step(id: String) -> int: return (int(levels[id] / Data.STEP) + 1) * Data.STEP


## Garde le plus gros coup ; prévient quand il gagne une lettre.
func record(l: float) -> void:
	if l <= best_hit:
		return
	var up := int(l / 3.0) > int(maxf(0.0, best_hit) / 3.0)
	best_hit = l
	if up:
		lettered.emit()


func gear_value(slot: String, r: int) -> float:
	var g: Variant = gear.get("%s_%d" % [slot, r])
	return 0.0 if g == null else Data.RARITY_BONUS[r] * (1.0 + 0.15 * (g.l - 1))


## Pièce portée : effet entier. Pièces possédées : 12 % de leur effet.
func gear_bonus(slot: String) -> float:
	var b := 0.0
	if defi == "nu":
		return b
	for r in 6:
		b += gear_value(slot, r) * (1.0 if worn[slot] == r else 0.12)
	return b


## Pseudo réduit aux lettres que les polices du jeu savent écrire, douze au plus.
func clean_name(t: String) -> String:
	var s := ""
	for c in t.strip_edges(true, false):
		if s.length() < Data.NAME_MAX and Style.font("cerne").has_char(c.unicode_at(0)) and Style.font("moyen_or").has_char(c.unicode_at(0)) and not (c == " " and s.ends_with(" ")) and c.unicode_at(0) >= 32:
			s += c
	return s


func random_name() -> String:
	while true:
		var s := "%s %s" % [Data.NAME_A.pick_random(), Data.NAME_B.pick_random()]
		if s.length() <= Data.NAME_MAX and s != pseudo:
			return s
	return ""


func rename(t: String) -> bool:
	var s := clean_name(t).strip_edges()
	if s == "":
		return false
	pseudo = s
	changed.emit()
	save_game()
	return true


func stat_text(id: String) -> String:
	match id:
		"atk": return Big.text(attack_l())
		"hp": return Big.text(hp_l())
		"spd": return ("%.2f par seconde" % attack_speed()).replace(".", ",")
		"crit": return ("%.1f %%, dégâts x%.2f" % [crit_chance() * 100.0, crit_power()]).replace(".", ",")
	return ("%.1f %% de la vie par seconde" % (recovery() * 100.0)).replace(".", ",")


# --- personnages : effet entier pour celui qu'on joue, 20 % pour les autres ---
func skin_value(id: String, k: String) -> float: return float(Data.SKINS[id].boost.get(k, 0.0)) * (1.0 + 0.1 * (int(skins.get(id, 1)) - 1))
func skin_cost(id: String) -> float: return 100.0 * int(skins[id])


func boost(k: String) -> float:
	var b := 0.0
	for id: String in skins:
		b += skin_value(id, k) * (1.0 if id == skin else 0.2)
	for id: String in amis:
		b += ami_value(id, k) * (1.0 if id == ami else 0.2)
	for i in forme(weapon):
		b += Data.FORMES[i].boost.get(k, 0.0)
	for id: String in talents if defi != "oubli" else {}:
		var n := talent_node(id)
		if n.k == k:
			b += n.v * int(talents[id])
	for c: String in Data.CLASSES:
		var d: Dictionary = Data.CLASSES[c]
		if d.boost2.has(k) or d.boost3.has(k):
			var n := class_count(c)
			b += (d.boost2.get(k, 0.0) if n >= 2 else 0.0) + (d.boost3.get(k, 0.0) if n >= 3 else 0.0)
	if k == "atk" or k == "hp":
		b += etoiles * Fiches.ETOILE
	b += _parures(k)
	for id: String in lampes:            # toutes comptent, portées ou non
		if Fetes.lampe(id).boost == k:
			b += Fetes.valeur(id, lampes[id])
	if Data.HARMONIE.has(k) and harmony():
		b += Data.HARMONIE[k]
	return b


# --- fête du week-end ---
## Heure de l'appareil, en secondes ; lundi est le jour 0.
func _heure_locale() -> float:
	var t := float(Time.get_unix_time_from_datetime_string(Time.get_datetime_string_from_system()))
	return t if jour_force < 0 else jour_force * 86400.0 + fmod(t, 86400.0)
func jour() -> int: return posmod(int(_heure_locale() / 86400.0) + 3, 7)
func fete_on() -> bool: return jour() >= 5 and reach() >= Fetes.STAGE
func fete_regle(id: String) -> bool: return not absent and trial == "" and fete_on() and Fetes.theme(week()).id == id
func fete_prets() -> int: return Fetes.franchis(fete.n) - int(fete.pris)


## Secondes avant le prochain changement : la fin de la fête, ou son début.
func fete_reste() -> float:
	var d := 7 - jour() if jour() >= 5 else 5 - jour()
	return d * 86400.0 - fmod(_heure_locale(), 86400.0)


## La fête de cette semaine commence ; les cadeaux oubliés de la précédente sont donnés.
func _fete_ouvre(w: int) -> void:
	if int(fete.week) == w:
		return
	while fete_prets() > 0:
		claim_fete()
	fete = {"week": w, "n": 0.0, "pris": 0, "vu": false}


func ramasse(n: float) -> void:
	if not fete_on():
		return
	_fete_ouvre(week())
	var avant := Fetes.franchis(fete.n)
	fete.n += n
	if Fetes.franchis(fete.n) > avant:
		palier.emit()
		changed.emit()


## Le prochain cadeau gagné : [genre, ce qu'on en dit], ou rien.
func claim_fete() -> Array:
	if fete_prets() <= 0:
		return []
	var c := Fetes.cadeau(int(fete.pris))
	fete.pris += 1
	var t := ""
	match c[0]:
		"lampe":
			var id: String = Fetes.theme(int(fete.week)).id
			if int(lampes.get(id, 0)) >= Fetes.NIVEAU_MAX:
				t = gift("jade", 300)
			else:
				lampes[id] = int(lampes.get(id, 0)) + 1
				if lampes[id] == 1:
					lampe = id
				t = Fetes.texte(id, lampes[id])
		"parure":
			var id: String = Fiches.RARES.keys().pick_random()
			t = piece_name(id, _piece(id))
		_:
			t = gift(c[0], c[1])
	changed.emit()
	return [c[0], t]


## Lampions trouvés pendant une absence de « gap » secondes qui s'achève maintenant.
func _lampions_absence(gap: float, vaincus: int) -> void:
	if reach() < Fetes.STAGE:
		return
	var fin := _heure_locale()
	for w: int in [week() - 1, week()]:
		var samedi := (w * 7 + 2) * 86400.0
		var part := clampf((minf(fin, samedi + 2.0 * 86400.0) - maxf(fin - gap, samedi)) / maxf(1.0, gap), 0.0, 1.0)
		if part > 0.0:
			_fete_ouvre(w)
			fete.n += vaincus * Fetes.PAR_ENNEMI * part


# --- bestiaire ---
## Note n créatures vaincues ; une étoile de plus donne du jade.
func observe(k: String, n := 1.0) -> void:
	var was := Fiches.etoiles(k, fiches.get(k, 0.0))
	fiches[k] = float(fiches.get(k, 0.0)) + n
	for i in range(was + 1, Fiches.etoiles(k, fiches[k]) + 1):
		etoiles += 1
		jade += Fiches.ETOILE_JADE * i
		etoile.emit(k, i)


func _compte_etoiles() -> void:
	etoiles = fiches.keys().reduce(func(a: int, k: String) -> int: return a + Fiches.etoiles(k, fiches[k]), 0)


## Partie d'avant le bestiaire : les monstres déjà vaincus sont répartis sur les paysages traversés, sans jade.
func _retrouve() -> void:
	var c := mini(Data.CHAPTERS.size(), Data.chapter_of(peak) + 1)
	for i in c:
		var d: Dictionary = Data.CHAPTERS[i]
		for k: String in d.mobs:
			fiches[k] = float(fiches.get(k, 0.0)) + floorf(float(stats.kill) / c / d.mobs.size())
		for j in d.boss.size():              # un vrai gardien sur dix étapes
			if Data.chapter_of(peak) > i or (peak - 1) % Data.STAGES_PER_CHAPTER >= Data.GUARD_EVERY * (j + 1):
				fiches[d.boss[j]] = float(fiches.get(d.boss[j], 0.0)) + maxf(1.0, floorf(stats.boss / 10.0 / c / 2.0))


# --- ensembles ---
func parure_level(id: String, i: int) -> int: return int(parures["%s_%d" % [id, i]].l) if parures.has("%s_%d" % [id, i]) else 0
func parure_need(id: String, i: int) -> int: return parure_level(id, i) + 1
func parure_value(id: String, i: int) -> float: return 0.0 if parure_level(id, i) == 0 else Fiches.PLUS + Fiches.PLUS_NIVEAU * (parure_level(id, i) - 1)
func parure_count(id: String) -> int: return 0 if defi == "nu" else mis.count(id)


func can_parure(id: String, i: int) -> bool:
	return parure_level(id, i) in range(1, Fiches.NIVEAU_MAX) and int(parures["%s_%d" % [id, i]].n) >= parure_need(id, i)


func raise_parure(id: String, i: int) -> bool:
	if not can_parure(id, i):
		return false
	parures["%s_%d" % [id, i]].n -= parure_need(id, i)
	parures["%s_%d" % [id, i]].l += 1
	changed.emit()
	return true


## Porte une pièce, ou la retire si elle l'est déjà.
func put_parure(id: String, i: int) -> void:
	mis[i] = "" if mis[i] == id else id if parure_level(id, i) > 0 else mis[i]
	changed.emit()


func _parures(k: String) -> float:
	if defi == "nu" or parures.is_empty():
		return 0.0
	var b := 0.0
	for i in Fiches.PIECES.size():
		if Fiches.PIECES[i][2] == k:
			for id: String in Fiches.RARES:          # portée : tout son effet ; possédée : 20 %
				b += parure_value(id, i) * (1.0 if mis[i] == id else 0.2)
	for id: String in Fiches.RARES:
		if Fiches.RARES[id].deux.has(k) and mis.count(id) >= 2:
			b += Fiches.RARES[id].deux[k]
	return b


## Niveau du pouvoir d'un ensemble : celui de sa pièce la plus faible, 0 si elle manque.
func parure_rang(id: String) -> int: return mini(parure_level(id, 0), mini(parure_level(id, 1), parure_level(id, 2)))


## Force du pouvoir de l'ensemble, 0 s'il n'est pas porté en entier.
func parure(id: String) -> float: return don_value(id, parure_rang(id)) if parure_count(id) == 3 else 0.0
func don_value(id: String, l: int) -> float: return Fiches.RARES[id].v + Fiches.RARES[id].p * (maxi(1, l) - 1)


func don_text(id: String, l: int) -> String:
	var v := don_value(id, l)
	return Fiches.RARES[id].don % ("%s %%" % num(v * 100.0) if Fiches.RARES[id].u == "%" else num(v))


## Un gardien rare est vaincu : ses pièces, une de plus par monde, trois au plus. D'abord celles qui manquent.
func rare_falls() -> Array:
	var id := rare
	var got := []
	for n in mini(3, 1 + Data.monde_of(stage)):
		got.append(_piece(id))
	rare = ""
	rare_t = randf_range(Fiches.RARE_ATTENTE[0], Fiches.RARE_ATTENTE[1])
	count("rare")
	changed.emit()
	save_game()
	return got


## Gagne une pièce de cet ensemble, d'abord celles qui manquent ; renvoie laquelle.
func _piece(id: String) -> int:
	var l := range(3).filter(func(i: int) -> bool: return parure_level(id, i) == 0)
	var i: int = (l if not l.is_empty() else range(3)).pick_random()
	_gain(parures, "%s_%d" % [id, i])
	if mis[i] == "":
		mis[i] = id
	return i


func piece_name(id: String, i: int) -> String: return "%s %s" % [Fiches.PIECES[i][1], Fiches.RARES[id].de]


## Où en est la condition : [atteint, demandé].
func skin_progress(id: String) -> Array: return _progress(Data.SKINS[id].need)
func ami_progress(id: String) -> Array: return _progress(Data.COMPAGNONS[id].need)


func _progress(need: Array) -> Array:
	match need[0]:
		"stage": return [reach(), need[1]]
		"rank": return [peak_rank, need[1]]
		"boss": return [int(stats.boss), need[1]]
		"day": return [day_index, need[1]]
		"jade": return [int(jade), need[1]]
		"floor": return [int(trial_level.tour) - 1, need[1]]
		"elite", "coffre": return [int(stats[need[0]]), need[1]]
	return [0, 0]


func skin_ready(id: String) -> bool:
	var p := skin_progress(id)
	return not skins.has(id) and p[0] >= p[1]


func take_skin(id: String) -> bool:
	if not skin_ready(id):
		return false
	if Data.SKINS[id].need[0] == "jade":
		jade -= Data.SKINS[id].need[1]
	skins[id] = 1
	skin = id
	changed.emit()
	return true


func wear_skin(id: String) -> void:
	if skins.has(id) and not away(id):
		skin = id
		changed.emit()


func raise_skin(id: String) -> bool:
	if not skins.has(id) or skins[id] >= Data.SKIN_MAX or jade < skin_cost(id):
		return false
	jade -= skin_cost(id)
	skins[id] += 1
	changed.emit()
	return true


# --- compagnons ---
func ami_level(id: String) -> int: return int(amis[id].l) if amis.has(id) else 1
func ami_value(id: String, k: String) -> float: return float(Data.COMPAGNONS[id].boost.get(k, 0.0)) * (1.0 + 0.1 * (ami_level(id) - 1))
func ami_power(id: String) -> float: return Data.COMPAGNONS[id].power * (1.0 + 0.05 * (ami_level(id) - 1))
func ami_need(id: String) -> int: return Data.AMI_KILLS * ami_level(id)
func ami_cost(id: String) -> int: return 60 * ami_level(id)


func ami_ready(id: String) -> bool:
	var p := ami_progress(id)
	return not amis.has(id) and p[0] >= p[1]


func adopt(id: String) -> bool:
	if not ami_ready(id):
		return false
	if Data.COMPAGNONS[id].need[0] == "jade":
		jade -= Data.COMPAGNONS[id].need[1]
	amis[id] = {"l": 1, "x": 0}
	ami = id
	changed.emit()
	return true


## « » : personne.
func call_ami(id: String) -> void:
	if id == "" or amis.has(id):
		ami = id
		changed.emit()


## Une friandise vaut un niveau.
func treat_ami(id: String) -> bool:
	if not amis.has(id) or ami_level(id) >= Data.AMI_MAX or jade < ami_cost(id):
		return false
	jade -= ami_cost(id)
	amis[id].l += 1
	changed.emit()
	return true


## n ennemis vaincus avec le compagnon du moment.
func bond(n: int) -> void:
	if ami == "" or ami_level(ami) >= Data.AMI_MAX:
		return
	var a: Dictionary = amis[ami]
	a.x += n
	var up := false
	while a.x >= ami_need(ami) and a.l < Data.AMI_MAX:
		a.x -= ami_need(ami)
		a.l += 1
		up = true
	if a.l >= Data.AMI_MAX:
		a.x = 0
	if up:
		bonded.emit(ami)
		changed.emit()


# --- entraînement ---
func cost_l(id: String, n := 1) -> float:
	var u: Dictionary = Data.UPGRADES[id]
	var g := Big.of(u.growth)
	var l: float = Big.of(u.cost * Data.TRAIN / (u.growth - 1.0)) + levels[id] * g + (Big.of(pow(u.growth, n) - 1.0) if n * g < 15.0 else n * g)
	return l if l > 14.0 else Big.of(ceilf(Big.val(l) - 1e-6))


func can_pay(l: float) -> bool: return purse >= l - 1e-12


func trained(id: String) -> bool: return reach() >= Data.UPGRADES[id].stage


func room(id: String) -> int:
	var m: int = Data.UPGRADES[id].max
	return 0 if not trained(id) else 1_000_000 if m == 0 else m - int(levels[id])


func affordable(id: String) -> int:
	if room(id) == 0 or purse <= Big.ZERO:
		return 0
	var u: Dictionary = Data.UPGRADES[id]
	var g := Big.of(u.growth)
	var n := int(Big.add(purse + Big.of((u.growth - 1.0) / u.cost) - levels[id] * g, 0.0) / g)
	while n > 0 and not can_pay(cost_l(id, n)):
		n -= 1
	return clampi(n, 0, room(id))


func buy(id: String, n: int) -> bool:
	n = mini(n, room(id))
	if n < 1 or not can_pay(cost_l(id, n)):
		return false
	purse = Big.sub(purse, cost_l(id, n))
	levels[id] += n
	count("buy", n)
	changed.emit()
	return true


# --- forge : chaque arme a son niveau, et change de forme en chemin ---
func lame_level(id: String) -> int: return int(lames.get(id, 1))
func lame_cost(l: int) -> int: return roundi(5.0 * pow(1.09, l - 1))
func can_hone(id: String) -> bool: return lame_level(id) < Data.LAME_MAX and fer >= lame_cost(lame_level(id))


## De 1 à 5.
func forme(id: String, l := 0) -> int:
	l = l if l > 0 else lame_level(id)
	return Data.FORMES.filter(func(f: Dictionary) -> bool: return l >= f.l).size()


func lame_bonus() -> float:
	var b := 0.0
	for id: String in lames:
		b += Data.LAME_ATK * (lame_level(id) - 1) * (1.0 if id == weapon else 0.2)
	return b


## Améliore l'arme d'un niveau. Vrai si elle change de forme.
func hone(id: String) -> bool:
	if not can_hone(id):
		return false
	var f := forme(id)
	fer -= lame_cost(lame_level(id))
	lames[id] = lame_level(id) + 1
	count("hone")
	changed.emit()
	return forme(id) > f


func equip(w: String) -> void:
	weapon = w
	changed.emit()


func earn(l: float) -> void:
	purse = Big.add(purse, l)
	changed.emit()


func add_jade(v: float) -> void:
	jade += v
	changed.emit()


func add_xp(v: float) -> void:
	xp += v
	var up := false
	while xp >= xp_need():
		xp -= xp_need()
		level += 1
		up = true
	if up:
		peak_level = maxi(peak_level, level)
		levelled.emit()


# --- percée ---
func rank_level() -> int: return 10 * (rank + 1)
func rank_cost_l() -> float: return Big.of(1500.0) + rank * Big.of(Data.RANK_COST)
func can_rank() -> bool: return level >= rank_level() and can_pay(rank_cost_l())


## Neuf rangs, puis les quatre derniers reviennent, numérotés : Ermite 2, Immortel 2...
func rank_name(r: int) -> String:
	var n := Data.RANKS.size()
	return Data.RANKS[r] if r < n else "%s %d" % [Data.RANKS[n - 4 + (r - n) % 4], 2 + (r - n) / 4]


func rank_up() -> bool:
	if not can_rank():
		return false
	purse = Big.sub(purse, rank_cost_l())
	rank += 1
	peak_rank = maxi(peak_rank, rank)
	changed.emit()
	return true


# --- invocations, équipement, techniques ---
func draw_level(kind: String) -> int: return mini(10, 1 + int(stats["draw_" + kind]) / 50)


func odds(lv: int) -> Array:
	var o := []
	var s := 0.0
	for i in 6:
		o.append(Data.RARITY_ODDS[i] * pow(1.0 + 0.22 * (lv - 1), i))
		s += o[i]
	return o.map(func(v: float) -> float: return v / s)


## kind : "gear" ou "skill". Renvoie la liste obtenue, vide si le jade manque.
func summon(kind: String, n: int) -> Array:
	var got := []
	if jade < n * Data.DRAW_COST:
		return got
	jade -= n * Data.DRAW_COST
	count("draw", n)
	var pool := known()
	for i in n:
		if kind == "gear":
			got.append("%s_%d" % [Data.GEAR.keys().pick_random(), _roll(odds(draw_level(kind)))])
			_gain(gear, got[-1])
		else:
			got.append(pool.pick_random())
			_gain(skills, got[-1], 1)
		stats["draw_" + kind] += 1
	changed.emit()
	return got


func _roll(o: Array) -> int:
	var x := randf()
	var r := 0
	while r < 5 and x > o[r]:
		x -= o[r]
		r += 1
	return r


func _gain(d: Dictionary, k: String, first := 0) -> void:
	if d.has(k):
		d[k].n += 1
	else:
		d[k] = {"l": 1, "n": first}


func gear_need(k: String) -> int: return mini(20, 1 + int(gear[k].l))
func skill_need(id: String) -> int: return mini(30, 2 * skill_level(id))


func forge(k: String) -> bool:
	if not gear.has(k) or gear[k].n < gear_need(k):
		return false
	gear[k].n -= gear_need(k)
	gear[k].l += 1
	changed.emit()
	return true


func train_skill(id: String) -> bool:
	if not skills.has(id) or skills[id].n < skill_need(id):
		return false
	skills[id].n -= skill_need(id)
	skills[id].l += 1
	changed.emit()
	return true


func can_fuse() -> bool:
	for k: String in gear:
		if gear[k].n >= 5 and not k.ends_with("_5"):
			return true
	return false


## Cinq exemplaires en trop donnent une pièce de la rareté suivante.
func fuse_all() -> int:
	var made := 0
	for slot: String in Data.GEAR:
		for r in 5:
			var k := "%s_%d" % [slot, r]
			while gear.has(k) and gear[k].n >= 5:
				gear[k].n -= 5
				_gain(gear, "%s_%d" % [slot, r + 1])
				made += 1
	if made:
		changed.emit()
	return made


func best_gear(slot: String) -> int:
	var b := -1
	for r in 6:
		if gear_value(slot, r) > (gear_value(slot, b) if b >= 0 else 0.0):
			b = r
	return b


func wear(slot: String, r: int) -> void:
	if gear.has("%s_%d" % [slot, r]):
		worn[slot] = r
		changed.emit()


# --- quêtes, présence, bénédictions ---
func quest_def() -> Dictionary: return Data.QUESTS[quest] if quest < Data.QUESTS.size() else Data.REPEAT


func quest_progress() -> int:
	match quest_def().kind:
		"kill": return quest_kills
		"atk", "hp": return int(levels[quest_def().kind])
		"stage": return reach()
		"rank": return peak_rank
		"talent": return talents_spent()
		"classe": return Data.CLASSES.keys().map(class_count).max()
		"floor": return int(trial_level.tour) - 1
		"birth": return births
		"rune": return socket.filter(func(s: String) -> bool: return s != "").size()
		"colosse": return int(colosse.record)
		"defi": return _sum(defis)
		"worn": return int(worn.arme >= 0)
		"skin": return skins.size()
		"ami": return amis.size()
	return int(stats[quest_def().kind])


func _sum(d: Dictionary) -> int: return d.values().reduce(func(a: int, b: int) -> int: return a + int(b), 0)
func quest_done() -> bool: return quest_progress() >= int(quest_def().n)


func claim_quest() -> int:
	if not quest_done():
		return 0
	var j: int = quest_def().jade
	quest = mini(quest + 1, Data.QUESTS.size())
	quest_kills = 0
	add_jade(j)
	return j


func new_day() -> void:
	if since == "":
		since = Time.get_date_string_from_system()
	var d := Time.get_date_string_from_system()
	if int(colosse.week) != week():
		colosse.week = week()
		colosse.bars = 0
	if fete_on() and int(fete.week) != week():
		_fete_ouvre(week())
		changed.emit()
	if d != day:
		day = d
		day_taken = false
		tries = {"or": Data.TRIES, "jade": Data.TRIES}
		for k: String in today:
			today[k] = 0
		for k: String in today_done:
			today_done[k] = false
		changed.emit()


## Compte une action pour les succès et les missions du jour.
func count(k: String, n := 1) -> void:
	stats[k] = int(stats.get(k, 0)) + n
	if today.has(k):
		today[k] += n


# --- missions du jour ---
## Cinq missions, les mêmes toute la journée.
func missions() -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = hash(day)
	var l: Array = Data.MISSIONS.keys()
	while l.size() > Data.MISSIONS_DAY:
		l.remove_at(r.randi() % l.size())
	return l


func mission_ready(id: String) -> bool:
	if today_done[id]:
		return false
	return missions().all(func(k: String) -> bool: return today_done[k]) if id == "all" else int(today[id]) >= int(Data.MISSIONS[id].n)


func claim_mission(id: String) -> int:
	if not mission_ready(id):
		return 0
	today_done[id] = true
	var j := Data.MISSIONS_ALL if id == "all" else Data.MISSION_JADE
	add_jade(j)
	return j


# --- succès ---
func feat_value(id: String) -> int:
	match id:
		"stage": return reach()
		"level": return peak_level
		"rank": return peak_rank
		"floor": return int(trial_level.tour) - 1
		"birth": return births
		"rune": return runes.size()
		"colosse": return int(colosse.record)
		"defi": return _sum(defis)
		"fiche": return etoiles
		"spell": return known().size()
		"skin": return skins.size()
		"ami": return amis.size()
	return int(stats.get(id, 0))


## Objectif du palier en cours, 0 quand la suite est finie.
func feat_goal(id: String) -> int:
	var t := int(feats.get(id, 0))
	var g: Array = Data.FEATS[id].goals
	if t < g.size():
		return g[t]
	return 0 if Data.FEATS[id].get("fin", false) else int(g[-1]) << mini(t - g.size() + 1, 40)


func feat_jade(id: String) -> int: return Data.FEAT_JADE * mini(6, int(feats.get(id, 0)) + 1)
func feat_ready(id: String) -> bool: return feat_goal(id) > 0 and feat_value(id) >= feat_goal(id)


func claim_feat(id: String) -> int:
	if not feat_ready(id):
		return 0
	var j := feat_jade(id)
	feats[id] = int(feats.get(id, 0)) + 1
	add_jade(j)
	return j


func gifts() -> bool:
	return missions().any(mission_ready) or mission_ready("all") or Data.FEATS.keys().any(feat_ready)


func claim_day() -> int:
	if day_taken:
		return 0
	day_taken = true
	var j: int = Data.DAILY[day_index % 7]
	day_index += 1
	add_jade(j)
	return j


func blessed(id: String) -> bool: return float(blessings.get(id, 0.0)) > now()
func blessing_left(id: String) -> float: return maxf(0.0, float(blessings.get(id, 0.0)) - now())
func blessing_wait(id: String) -> float: return maxf(0.0, float(blessings.get(id, 0.0)) + Data.BLESSING_WAIT - now())


func bless(id: String) -> bool:
	if blessed(id) or blessing_wait(id) > 0.0:
		return false
	blessings[id] = now() + Data.BLESSING_TIME
	changed.emit()
	return true


# --- étapes et épreuves ---
func next_stage() -> void:
	_advance()
	stage_changed.emit()
	changed.emit()
	save_game()


func _advance() -> void:
	stage += 1
	best = maxi(best, stage)
	fresh = best > peak
	if fresh:
		peak = best
		jade += Data.RECORD_JADE
		if best % Data.WORLD == 1:
			jade += Data.MONDE_JADE
	if defi != "" and best >= defi_goal(defi):
		defis[defi] += 1
		won_defi = defi
		defi = ""
	kills = 0
	farming = false


# --- absence : le jeu continue ---
## Vie de monstre ôtée par seconde, pouvoirs compris en gros.
func pace() -> float:
	var hit := attack_l() + Big.of(1.0 + crit_chance() * (crit_power() - 1.0))
	var arts := 0.0                      # un pouvoir de niveau 1 vaut un sixième de 2,2 coups par seconde
	for id: String in loadout:
		arts += skill_mult(id) if usable(id) else 0.0
	return Big.val(minf(9.0, hit - foe_hp_l())) * (attack_speed() + 2.2 / Data.SLOTS * arts)


## Durée du combat contre le gardien de l'étape, 0 s'il gagnerait. « spare » : marge demandée.
func boss_fight(spare := 1.0) -> float:
	var t := (Data.GIANT_HP if stage % Data.GUARD_EVERY else 24.0) * spare / maxf(pace(), 1e-9)
	var pain := Big.val(minf(9.0, foe_atk_l() - hp_l())) * spare
	return t if t < Data.BOSS_TIME - 2.0 and pain * 1.9 - recovery() < 1.0 / t else 0.0


## Dépense la bourse : percée d'abord, puis l'entraînement le moins cher.
func _invest() -> void:
	while rank_up():
		pass
	for i in 60:
		var c := "atk" if levels.atk <= levels.hp else "hp"
		for id: String in ["spd", "crit", "rec"]:
			if room(id) > 0 and cost_l(id) < cost_l(c):
				c = id
		if not buy(c, maxi(1, affordable(c) / 3)):
			break


## Butin de n monstres vaincus sans témoin ; renvoie l'or trouvé.
func _slay(n: float) -> float:
	var g := foe_gold_l() + Big.of(n)
	purse = Big.add(purse, g)
	add_xp(foe_xp() * n)
	stats.kill += int(n)
	bond(int(n))
	quest_kills += int(n)
	var mobs: Array = Data.chapter(stage).mobs
	for k: String in mobs:
		observe(k, n / mobs.size())
	return g


## Rejoue une absence de « gap » secondes. Seul l'or trouvé pendant ce temps est dépensé, jamais celui du joueur.
## Les missions du jour ne comptent que ce que le joueur a fait lui-même.
func vigil(gap: float) -> void:
	gap = minf(gap, Data.AWAY_MAX)
	var was := {"stage": best, "peak": reach(), "level": level, "rank": rank, "jade": jade, "fer": fer, "boss": int(stats.boss), "kill": int(stats.kill), "levels": levels.duplicate()}
	var mine := purse
	var own := today.duplicate()
	var found := Big.ZERO
	var stuck := false
	set_block_signals(true)
	absent = true
	purse = Big.ZERO
	trial = ""
	guard = false
	if options.veille:
		stage = best
		var t := 0.0
		while t < gap:
			_invest()
			var fight := boss_fight(Data.AWAY_SPARE)
			var rate := clampf(pace() * 2.0, 0.02, Data.AWAY_RATE)
			var need := kills_need() / rate + fight if fight > 0.0 else 120.0
			var dt := minf(need, gap - t)
			found = Big.add(found, _slay(rate * dt))
			t += dt
			stuck = fight <= 0.0
			if not stuck and dt >= need:
				found = Big.add(found, _slay(12.0))
				stats.boss += 1
				observe(Data.guardian(stage))
				_advance()
		kills = 0
		farming = stuck
	else:
		found = _slay(Data.AWAY_GOLD * gap)
	purse = Big.add(purse, mine)
	fer += (int(stats.boss) - was.boss) * Data.FER.boss + (int(stats.kill) - was.kill) / 150
	today = own
	_lampions_absence(gap, int(stats.kill) - was.kill)
	absent = false
	set_block_signals(false)
	offline = {"time": gap, "gold": found, "stuck": stuck, "defi": won_defi, "stage": [was.stage, best], "level": [was.level, level], "rank": [was.rank, rank], "jade": jade - was.jade, "fer": fer - was.fer,
		"boss": int(stats.boss) - was.boss, "kill": int(stats.kill) - was.kill, "atk": levels.atk - was.levels.atk, "hp": levels.hp - was.levels.hp,
		"spells": Data.SPELLS.keys().filter(func(id: String) -> bool: return Data.SPELLS[id].stage > was.peak and Data.SPELLS[id].stage <= reach())}
	won_defi = ""
	if options.veille:
		travelled.emit()
	changed.emit()


func travel(s: int) -> void:
	stage = clampi(s, 1, best)
	kills = 0
	farming = stage < best
	travelled.emit()
	changed.emit()


## Une épreuve se paie d'une entrée ; la tour est toujours ouverte.
func can_enter(id: String) -> bool: return id in ["tour", "colosse"] or int(tries[id]) > 0


## Ce que rapporte l'étage f : [jade, braises].
func floor_reward(f: int) -> Array: return [Data.FLOOR_JADE + (Data.FLOOR_BIG if f % 10 == 0 else 0), 1 + f / 10 if f % 10 == 0 else 0]


func climb() -> Array:
	var r := floor_reward(int(trial_level.tour))
	trial_level.tour += 1
	jade += r[0]
	braises += r[1]
	fer += Data.FER.etage if r[1] > 0 else 0
	count("floor")
	changed.emit()
	return r


func trial_reward_l(id: String) -> float:
	var l: int = trial_level[id]
	return Big.of(900.0) + gold_l() + l * 4 * Big.of(Data.FOE_GOLD) if id == "or" else Big.of(25.0 + 5.0 * l)


## Verse la récompense et renvoie son montant écrit.
func win_trial() -> String:
	var r := trial_reward_l(trial)
	count("trial")
	tries[trial] -= 1
	trial_level[trial] += 1
	if trial == "or":
		purse = Big.add(purse, r)
	else:
		jade += roundf(Big.val(r))
	trial = ""
	changed.emit()
	return Big.text(r)


func apply_options() -> void:
	Engine.max_fps = 30 if options.eco else 0


# --- sauvegarde : fichier temporaire puis renommage, pour survivre à une coupure ---
const KEYS := ["pseudo", "played", "since", "purse", "best_hit", "skins", "skin", "amis", "ami", "jade", "stage", "best", "farming", "weapon", "lames", "fer", "levels", "level", "xp", "rank", "gear", "worn", "skills", "auto", "quest", "quest_kills", "stats", "blessings", "day", "day_index", "day_taken", "tries", "trial_level", "options", "teams", "team", "team_boss", "runes", "socket", "expe", "colosse", "defi", "defis", "peak", "acquis", "peak_level", "peak_rank", "braises", "births", "perks", "talents", "today", "today_done", "feats", "fiches", "parures", "mis", "rare_t", "lus", "fete", "lampes", "lampe", "guide"]


func save_game() -> void:
	if not save_enabled:
		return
	_write(SAVE, JSON.stringify(_state()))


func _state() -> Dictionary:
	var d := {"v": 7, "time": now()}
	for k: String in KEYS:
		d[k] = get(k)
	return d


func _write(path: String, t: String) -> void:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(t)
	f.close()
	DirAccess.rename_absolute(path + ".tmp", path)


# --- copie de la partie : un code à garder ailleurs ou à porter sur un autre appareil ---
const CODE := "LN1"
const BEFORE := "user://sauvegarde_avant.json"     ## la partie remplacée par une copie


func to_code() -> String:
	var raw := JSON.stringify(_state()).to_utf8_buffer()
	var t := Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_DEFLATE))
	return "%s.%s.%s" % [CODE, t, t.md5_text().left(8)]


## Lit un code sans rien changer : la partie qu'il contient, ou un dictionnaire vide.
func from_code(t: String) -> Dictionary:
	for c: String in [" ", "\n", "\r", "\t"]:
		t = t.replace(c, "")
	var p := t.split(".")
	if p.size() != 3 or p[0] != CODE or p[1].length() > 400_000 or p[1].md5_text().left(8) != p[2]:
		return {}
	var raw := Marshalls.base64_to_raw(p[1]).decompress_dynamic(4_000_000, FileAccess.COMPRESSION_DEFLATE)
	var j := JSON.new()
	if raw.is_empty() or j.parse(raw.get_string_from_utf8()) != OK or not j.data is Dictionary or not j.data.has("stage"):
		return {}
	return j.data


## Remplace la partie ; l'ancienne reste dans BEFORE.
func replace_with(d: Dictionary) -> void:
	_write(BEFORE, JSON.stringify(_state()))
	_restart(d)


func has_before() -> bool: return FileAccess.file_exists(BEFORE)


func take_back() -> void:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(BEFORE)) if has_before() else null
	if d is Dictionary:
		DirAccess.remove_absolute(BEFORE)
		_restart(d)


func _restart(d: Dictionary) -> void:
	for k: String in KEYS:
		set(k, _new[k].duplicate(true) if _new[k] is Dictionary or _new[k] is Array else _new[k])
	etoiles = 0
	rare = ""
	trial = ""
	kills = 0
	guard = false
	d.time = now()                       # pas de gains d'absence à chaque collage
	restore(d)
	offline = {}
	new_day()
	apply_options()
	save_game()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE):
		return
	var t := FileAccess.get_file_as_string(SAVE)
	var d: Variant = JSON.parse_string(t)
	if d is Dictionary:
		if int(d.get("v", 1)) < 7:       # la conversion ne se défait pas : on garde l'originale à côté
			_write(SAVE_V6, t)
		restore(d)


## Une liste de n clés connues de « book », chacune une seule fois, "" pour le reste.
func _slots(v: Variant, book: Dictionary, n: int) -> Array:
	var l := []
	for i in n:
		var id := str(v[i]) if v is Array and i < v.size() else ""
		l.append(id if book.has(id) and not l.has(id) else "")
	return l


## Relit une partie, en écartant tout ce qui n'a pas la bonne forme.
func restore(d: Dictionary) -> void:
	if d.has("loadout") and not d.has("teams"):      # avant la version 5 : une seule équipe
		var one := _slots(d.loadout, Data.SPELLS, Data.SLOTS)
		teams = [one, one.duplicate(), one.duplicate()]
	for k: String in KEYS:
		if not d.has(k):
			continue
		var v: Variant = d[k]
		var cur: Variant = get(k)
		if cur is Dictionary:
			if k == "skins" and v is Dictionary:
				for id: String in v:
					if Data.SKINS.has(id):
						skins[id] = clampi(int(v[id]), 1, Data.SKIN_MAX)
			elif k == "lames" and v is Dictionary:
				for id: String in v:
					if Data.WEAPONS.has(id):
						lames[id] = clampi(int(v[id]), 1, Data.LAME_MAX)
			elif k == "amis" and v is Dictionary:
				for id: String in v:
					if Data.COMPAGNONS.has(id) and v[id] is Dictionary:
						amis[id] = {"l": clampi(int(v[id].get("l", 1)), 1, Data.AMI_MAX), "x": maxi(0, int(v[id].get("x", 0)))}
			elif k == "talents" and v is Dictionary:
				for id: String in v:
					var p := id.split("_")
					if p.size() == 2 and p[0].is_valid_int() and p[1].is_valid_int() and int(p[0]) in range(Data.TALENTS.size()) and int(p[1]) in range(5):
						var m: int = talent_node(id).max
						talents[id] = clampi(int(v[id]), 0, m if m > 0 else 1_000_000)
			elif k == "fiches" and v is Dictionary:
				for id: String in v:
					if id in Fiches.toutes() and (v[id] is float or v[id] is int):
						fiches[id] = clampf(float(v[id]), 0.0, 1e12)
			elif k == "parures" and v is Dictionary:
				for id: String in v:
					if id.get_slice("_", 0) in Fiches.RARES and id.get_slice("_", 1) in ["0", "1", "2"] and id.count("_") == 1 and v[id] is Dictionary:
						parures[id] = {"l": clampi(int(v[id].get("l", 1)), 1, Fiches.NIVEAU_MAX), "n": maxi(0, int(v[id].get("n", 0)))}
			elif k == "lus" and v is Dictionary:
				for id: String in v:
					if Recit.SCENES.has(id):
						lus[id] = true
			elif k == "guide" and v is Dictionary:
				for id: String in v:
					if Guide.ECRANS.has(id) and (v[id] is float or v[id] is int):
						guide[id] = clampi(int(v[id]), 1, 2)
			elif k == "lampes" and v is Dictionary:
				for id: String in v:
					if not Fetes.lampe(id).is_empty() and (v[id] is float or v[id] is int):
						lampes[id] = clampi(int(v[id]), 1, Fetes.NIVEAU_MAX)
			elif k == "feats" and v is Dictionary:
				for id: String in v:
					if Data.FEATS.has(id):
						feats[id] = maxi(0, int(v[id]))
			elif v is Dictionary:
				_merge(cur, v)
		elif cur is Array:
			if not v is Array:
				continue
			match k:
				"teams":
					for i in teams.size():
						if i < v.size():
							teams[i] = _slots(v[i], Data.SPELLS, Data.SLOTS)
				"mis":
					for i in mis.size():
						mis[i] = str(v[i]) if i < v.size() and Fiches.RARES.has(str(v[i])) else ""
				"socket":
					socket = _slots(v, Data.RUNES, Data.SOCKETS.size())
				"expe":
					expe = v.filter(func(e: Variant) -> bool: return e is Dictionary and Data.EXPEDITIONS.has(e.get("d")) and Data.SKINS.has(e.get("s")) and (e.get("t") is float or e.get("t") is int)).slice(0, Data.EXPE_SLOTS.size())
		elif cur is String:
			set(k, str(v))
		elif cur is bool:
			set(k, bool(v))
		elif v is float or v is int:
			set(k, int(v) if cur is int else float(v))
	# valeurs hors limites : on ramène dans le jeu plutôt que de planter
	if not d.has("purse"):               # versions 1 et 2 : l'or était écrit en clair
		var g := float(d.get("gold", 0.0))
		gold = g if is_finite(g) else 0.0
	if not skins.has(skin):
		skin = "voyage"
	for k: String in ["musique", "bruits"]:
		options[k] = clampi(int(options[k]), 0, 3)
	pseudo = clean_name(pseudo)
	played = maxf(0.0, played)
	jade = maxf(0.0, jade)
	stage = maxi(1, stage)
	best = maxi(best, stage)
	level = maxi(1, level)
	rank = maxi(0, rank)
	if int(d.get("v", 1)) < 4:           # deux quêtes ajoutées au milieu de la liste
		quest += int(quest >= 11) + int(quest >= 14)
	if int(d.get("v", 1)) < 5:           # quatre autres : expédition, rune, colosse, défi
		quest += int(quest >= 15) + int(quest >= 17) + int(quest >= 21) + int(quest >= 23)
	if int(d.get("v", 1)) < 6:           # une autre : le compagnon
		quest += int(quest >= 15)
	quest = clampi(quest, 0, Data.QUESTS.size())
	if not amis.has(ami):
		ami = ""
	team = clampi(team, 0, teams.size() - 1)
	team_boss = clampi(team_boss, -1, teams.size() - 1)
	for i in socket.size():
		if not runes.has(socket[i]):
			socket[i] = ""
	for id: String in runes.keys():
		if not Data.RUNES.has(id):
			runes.erase(id)
			continue
		runes[id].l = mini(int(runes[id].l), Data.RUNE_MAX)
	var gone := [skin]                   # un départ par personnage, jamais celui qu'on joue
	expe = expe.filter(func(e: Dictionary) -> bool:
		if gone.has(e.s) or not skins.has(e.s):
			return false
		gone.append(e.s)
		e.t = minf(float(e.t), now() + Data.EXPEDITIONS[e.d].h * 3600.0)
		return true)
	if not Data.DEFIS.has(defi):
		defi = ""
	for k: String in defis:
		defis[k] = clampi(int(defis[k]), 0, Data.DEFI_MAX)
	for k: String in colosse:
		colosse[k] = maxi(0, int(colosse[k]))
	peak = maxi(peak, best)
	peak_level = maxi(peak_level, level)
	peak_rank = maxi(peak_rank, rank)
	if not d.has("guide"):               # partie d'avant le guide : ce qu'elle a atteint est déjà connu
		for id: String in Guide.ECRANS:
			if Guide.ouvert(id):
				guide[id] = 2
	braises = maxi(0, braises)
	fer = maxi(0, fer)
	for k: String in perks:
		perks[k] = maxi(0, int(perks[k]))
	for k: String in trial_level:
		trial_level[k] = maxi(1, int(trial_level[k]))
	if talents_spent() > peak_level - 1:
		talents = {}
	if not Data.WEAPONS.has(weapon):
		weapon = "jian"
	for k: String in levels:
		levels[k] = clampi(int(levels[k]), 0, 1_000_000 if Data.UPGRADES[k].max == 0 else Data.UPGRADES[k].max)
	for k: String in worn:
		worn[k] = clampi(int(worn[k]), -1, 5)
		if worn[k] >= 0 and not gear.has("%s_%d" % [k, worn[k]]):
			worn[k] = -1
	if int(d.get("v", 1)) < 7:
		_etale()
	for i in mis.size():
		if mis[i] != "" and parure_level(mis[i], i) == 0:
			mis[i] = ""
	if not lampes.has(lampe):
		lampe = ""
	fete.n = clampi(int(fete.n), 0, 1_000_000)
	fete.pris = clampi(int(fete.pris), 0, Fetes.franchis(fete.n))
	rare_t = clampf(rare_t, 5.0, Fiches.RARE_ATTENTE[1])
	if not d.has("fiches"):
		_retrouve()
	_compte_etoiles()
	var gap := now() - float(d.get("time", now()))
	if gap > Data.AWAY_MIN:
		vigil(gap)


## Version 7 : vingt étapes par paysage au lieu de cinq, et une pente plus raide. Ce qui était débloqué le reste (acquis) ;
## la partie reprend à la plus haute étape que ce joueur tiendrait, avec l'entraînement que l'or de cette étape peut payer.
func _etale() -> void:
	var was := peak
	for a: Array in Data.ANCIEN:
		if was >= a[0]:
			acquis = a[1]
	stats.boss = int(stats.boss) * 3
	var own := levels.duplicate()
	var mine := purse
	var s := 1
	var lost := 0
	while lost < 10:                     # quelques étapes d'écart : un gardien est plus dur que le géant d'après
		stage = s + lost + 1
		_entraine(own)
		if boss_fight(Data.AWAY_SPARE) > 0.0:
			s = stage
			lost = 0
		else:
			lost += 1
	stage = s
	best = s
	peak = s
	kills = 0
	farming = false
	_entraine(own)
	purse = minf(mine, foe_gold_l() + Big.of(200.0))
	best_hit = minf(best_hit, attack_l() + Big.of(20.0))
	trial_level.tour = mini(trial_level.tour, maxi(1, (s - Data.TOWER) / 2))
	for id: String in Data.TRIALS:
		trial_level[id] = mini(trial_level[id], maxi(1, s / 4))
	colosse.record = mini(colosse.record, maxi(1, s / 10))
	etale = [was, s]


## Ramène l'attaque et la vie à ce que 300 monstres de l'étape paient, sans jamais dépasser ce qu'elles étaient.
func _entraine(own: Dictionary) -> void:
	for id: String in ["atk", "hp"]:
		var u: Dictionary = Data.UPGRADES[id]
		var n := int((foe_gold_l() + Big.of(300.0) - Big.of(u.cost * Data.TRAIN)) / Big.of(u.growth))
		levels[id] = clampi(n, 0, int(own[id]))


func _merge(cur: Dictionary, v: Dictionary) -> void:
	var open: bool = cur.is_empty()          # gear, skills, blessings : clés libres mais vérifiées
	for k: String in v:
		if v[k] is Dictionary:
			if (k in Data.SPELLS or k in Data.RUNES or _is_gear(k)) and v[k].has("l") and v[k].has("n"):
				cur[k] = {"l": maxi(1, int(v[k].l)), "n": maxi(0, int(v[k].n))}
		elif cur.has(k):
			cur[k] = bool(v[k]) if cur[k] is bool else int(v[k])
		elif open and Data.BLESSINGS.has(k):
			cur[k] = float(v[k])


func _is_gear(k: String) -> bool:
	var p := k.rsplit("_", true, 1)
	return p.size() == 2 and Data.GEAR.has(p[0]) and p[1] in ["0", "1", "2", "3", "4", "5"]


func wipe() -> void:
	DirAccess.remove_absolute(SAVE)
	save_enabled = false


static func fmt(v: float) -> String: return Big.text(Big.of(v))
