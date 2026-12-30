extends Node
## État du joueur, formules et sauvegarde (autoload « Game »).

signal changed
signal stage_changed
signal travelled                     ## le joueur a choisi une autre étape
signal levelled

const SAVE := "user://sauvegarde.json"

var save_enabled := true
var gold := 0.0
var jade := 100.0
var stage := 1
var best := 1
var kills := 0
var farming := false                 ## vrai : on répète l'étape sans appeler le boss
var levels := {"atk": 0, "hp": 0, "spd": 0, "crit": 0, "rec": 0}
var weapon := "jian"
var level := 1
var xp := 0.0
var rank := 0
var gear := {}                       ## "arme_0": {"l": niveau, "n": exemplaires en trop}
var worn := {"arme": -1, "habit": -1, "pendentif": -1}
var skills := {}                     ## id : {"l": niveau, "n": exemplaires}
var auto := true
var quest := 0
var quest_kills := 0
var stats := {"kill": 0, "boss": 0, "draw_gear": 0, "draw_skill": 0, "trial": 0}
var blessings := {}                  ## id : fin de l'effet (heure Unix)
var day := ""
var day_index := 0
var day_taken := false
var tries := {"or": 3, "jade": 3}
var trial_level := {"or": 1, "jade": 1}
var trial := ""                      ## épreuve en cours
var options := {"chiffres": true, "secousses": true, "eco": false}
var offline := {}                    ## gains à annoncer au démarrage
var _t := 0.0


func _ready() -> void:
	load_game()
	new_day()
	apply_options()


func _process(dt: float) -> void:
	_t += dt
	if _t > 10.0:
		_t = 0.0
		new_day()
		save_game()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		save_game()


func now() -> float: return Time.get_unix_time_from_system()


# --- formules ---
func fight_stage() -> int: return stage if trial == "" else 1 + int(trial_level[trial]) * 2
func power() -> float: return pow(Data.RANK_POWER, rank) * (1.0 + 0.02 * (level - 1))
func attack() -> float: return 10.0 * pow(1.07, levels.atk) * power() * (1.0 + gear_bonus("arme")) * (1.5 if blessed("b_atk") else 1.0)
func max_hp() -> float: return 100.0 * pow(1.07, levels.hp) * power() * (1.0 + gear_bonus("habit"))
func attack_speed() -> float: return 1.5 * (1.0 + 0.04 * levels.spd) * Data.WEAPONS[weapon].speed
func crit_chance() -> float: return 0.10 + 0.004 * levels.crit
func crit_power() -> float: return 2.0 + 0.02 * levels.crit
func recovery() -> float: return 0.03 + 0.001 * levels.rec
func gold_mult() -> float: return (1.0 + gear_bonus("pendentif")) * (2.0 if blessed("b_or") else 1.0)
func enemy_hp() -> float: return 38.0 * pow(1.48, fight_stage() - 1)
func enemy_atk() -> float: return 3.0 * pow(1.33, fight_stage() - 1)
func enemy_gold() -> float: return 6.0 * pow(1.30, fight_stage() - 1) * gold_mult()
func spell_unlocked(id: String) -> bool: return best >= Data.SPELLS[id].stage
func skill_level(id: String) -> int: return skills[id].l if skills.has(id) else 1
func skill_mult(id: String) -> float: return 1.0 + 0.15 * (skill_level(id) - 1)
func might() -> float: return attack() * 8.0 * attack_speed() + max_hp()
func xp_need() -> float: return floorf(8.0 * pow(level, 1.35) + 6.0)


func gear_value(slot: String, r: int) -> float:
	var g: Variant = gear.get("%s_%d" % [slot, r])
	return 0.0 if g == null else Data.RARITY_BONUS[r] * (1.0 + 0.15 * (g.l - 1))


## Pièce portée : effet entier. Pièces possédées : 12 % de leur effet.
func gear_bonus(slot: String) -> float:
	var b := 0.0
	for r in 6:
		b += gear_value(slot, r) * (1.0 if worn[slot] == r else 0.12)
	return b


func stat_text(id: String) -> String:
	match id:
		"atk": return fmt(attack())
		"hp": return fmt(max_hp())
		"spd": return ("%.2f par seconde" % attack_speed()).replace(".", ",")
		"crit": return ("%.1f %%, dégâts x%.2f" % [crit_chance() * 100.0, crit_power()]).replace(".", ",")
	return ("%.1f %% de la vie par seconde" % (recovery() * 100.0)).replace(".", ",")


# --- entraînement ---
func cost(id: String, n := 1) -> float:
	var u: Dictionary = Data.UPGRADES[id]
	return ceilf(u.cost * pow(u.growth, levels[id]) * (pow(u.growth, n) - 1.0) / (u.growth - 1.0))


func trained(id: String) -> bool: return best >= Data.UPGRADES[id].stage


func room(id: String) -> int:
	var m: int = Data.UPGRADES[id].max
	return 0 if not trained(id) else 1_000_000 if m == 0 else m - int(levels[id])


func affordable(id: String) -> int:
	var u: Dictionary = Data.UPGRADES[id]
	var n := int(floor(log(gold * (u.growth - 1.0) / (u.cost * pow(u.growth, levels[id])) + 1.0) / log(u.growth)))
	if room(id) == 0:
		return 0
	while n > 0 and cost(id, n) > gold:
		n -= 1
	return clampi(n, 0, room(id))


func buy(id: String, n: int) -> bool:
	n = mini(n, room(id))
	if n < 1 or cost(id, n) > gold:
		return false
	gold -= cost(id, n)
	levels[id] += n
	changed.emit()
	return true


func equip(w: String) -> void:
	weapon = w
	changed.emit()


func add_gold(v: float) -> void:
	gold += v
	changed.emit()


func add_jade(v: float) -> void:
	jade += v
	changed.emit()


func add_xp(v: float) -> void:
	xp += v * (2.0 if blessed("b_xp") else 1.0)
	var up := false
	while xp >= xp_need():
		xp -= xp_need()
		level += 1
		up = true
	if up:
		levelled.emit()


# --- percée ---
func rank_level() -> int: return 10 * (rank + 1)
func rank_cost() -> float: return 1500.0 * pow(11.0, rank)
func can_rank() -> bool: return rank < Data.RANKS.size() - 1 and level >= rank_level() and gold >= rank_cost()


func rank_up() -> bool:
	if not can_rank():
		return false
	gold -= rank_cost()
	rank += 1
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
	for i in n:
		if kind == "gear":
			var o := odds(draw_level(kind))
			var x := randf()
			var r := 0
			while r < 5 and x > o[r]:
				x -= o[r]
				r += 1
			got.append("%s_%d" % [Data.GEAR.keys().pick_random(), r])
			_gain(gear, got[-1])
		else:
			got.append(Data.SPELLS.keys().pick_random())
			_gain(skills, got[-1], 1)
		stats["draw_" + kind] += 1
	changed.emit()
	return got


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
		"stage": return best
		"rank": return rank
		"worn": return int(worn.arme >= 0)
	return int(stats[quest_def().kind])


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
	var d := Time.get_date_string_from_system()
	if d != day:
		day = d
		day_taken = false
		tries = {"or": Data.TRIES, "jade": Data.TRIES}
		changed.emit()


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
	stage += 1
	if stage > best:
		best = stage
		jade += 10
	kills = 0
	farming = false
	stage_changed.emit()
	changed.emit()
	save_game()


func travel(s: int) -> void:
	stage = clampi(s, 1, best)
	kills = 0
	farming = stage < best
	travelled.emit()
	changed.emit()


func trial_reward(id: String) -> float:
	var l: int = trial_level[id]
	return 150.0 * 6.0 * pow(1.30, l * 2) if id == "or" else 25.0 + 5.0 * l


func win_trial() -> float:
	var r := trial_reward(trial) * (gold_mult() if trial == "or" else 1.0)
	stats.trial += 1
	tries[trial] -= 1
	trial_level[trial] += 1
	if trial == "or":
		gold += r
	else:
		jade += r
	trial = ""
	changed.emit()
	return r


func apply_options() -> void:
	Engine.max_fps = 30 if options.eco else 0


# --- sauvegarde : fichier temporaire puis renommage, pour survivre à une coupure ---
const KEYS := ["gold", "jade", "stage", "best", "farming", "weapon", "levels", "level", "xp", "rank", "gear", "worn", "skills", "auto", "quest", "quest_kills", "stats", "blessings", "day", "day_index", "day_taken", "tries", "trial_level", "options"]


func save_game() -> void:
	if not save_enabled:
		return
	var f := FileAccess.open(SAVE + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	var d := {"v": 2, "time": now()}
	for k: String in KEYS:
		d[k] = get(k)
	f.store_string(JSON.stringify(d))
	f.close()
	DirAccess.rename_absolute(SAVE + ".tmp", SAVE)


func load_game() -> void:
	if not FileAccess.file_exists(SAVE):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not d is Dictionary:
		return
	for k: String in KEYS:
		if not d.has(k):
			continue
		var v: Variant = d[k]
		var cur: Variant = get(k)
		if cur is Dictionary:
			if v is Dictionary:
				_merge(cur, v)
		elif cur is String:
			set(k, str(v))
		elif cur is bool:
			set(k, bool(v))
		elif v is float or v is int:
			set(k, int(v) if cur is int else float(v))
	# valeurs hors limites : on ramène dans le jeu plutôt que de planter
	if not is_finite(gold):
		gold = 0.0
	gold = maxf(0.0, gold)
	jade = maxf(0.0, jade)
	stage = maxi(1, stage)
	best = maxi(best, stage)
	level = maxi(1, level)
	rank = clampi(rank, 0, Data.RANKS.size() - 1)
	quest = clampi(quest, 0, Data.QUESTS.size())
	if not Data.WEAPONS.has(weapon):
		weapon = "jian"
	for k: String in levels:
		levels[k] = clampi(int(levels[k]), 0, 1_000_000 if Data.UPGRADES[k].max == 0 else Data.UPGRADES[k].max)
	for k: String in worn:
		worn[k] = clampi(int(worn[k]), -1, 5)
		if worn[k] >= 0 and not gear.has("%s_%d" % [k, worn[k]]):
			worn[k] = -1
	var away := clampf(now() - float(d.get("time", now())), 0.0, 8.0 * 3600.0)
	if away > 120.0:
		offline = {"time": away, "gold": floorf(away * 0.2 * enemy_gold())}


func _merge(cur: Dictionary, v: Dictionary) -> void:
	var open: bool = cur.is_empty()          # gear, skills, blessings : clés libres mais vérifiées
	for k: String in v:
		if v[k] is Dictionary:
			if (k in Data.SPELLS or _is_gear(k)) and v[k].has("l") and v[k].has("n"):
				cur[k] = {"l": maxi(1, int(v[k].l)), "n": maxi(0, int(v[k].n))}
		elif cur.has(k):
			cur[k] = bool(v[k]) if cur[k] is bool else int(v[k])
		elif open and Data.BLESSINGS.has(k):
			cur[k] = float(v[k])


func _is_gear(k: String) -> bool:
	var p := k.rsplit("_", true, 1)
	return p.size() == 2 and Data.GEAR.has(p[0]) and p[1] in ["0", "1", "2", "3", "4", "5"]


func take_offline() -> void:
	add_gold(float(offline.get("gold", 0.0)))
	offline = {}


func wipe() -> void:
	DirAccess.remove_absolute(SAVE)
	save_enabled = false


static func fmt(v: float) -> String:
	if v < 1000.0:
		return str(int(v)) if v >= 100.0 or is_equal_approx(v, roundf(v)) else ("%.1f" % v).replace(".", ",")
	const U := ["", "k", "M", "Md", "Bn", "Bd", "T"]
	var i := int(floor(log(v) / log(1000.0) + 1e-9))
	var m := v / pow(1000.0, i)
	var j := i - U.size()
	var s: String = U[i] if j < 0 else String.chr(97 + (j / 26) % 26) + String.chr(97 + j % 26)
	return (("%.2f" if m < 10.0 else "%.1f" if m < 100.0 else "%.0f") % m).replace(".", ",") + s
