extends Node
## État du joueur, formules et sauvegarde (autoload « Game »).

signal changed
signal stage_changed

const SAVE := "user://sauvegarde.json"

var save_enabled := true
var gold := 0.0
var stage := 1
var kills := 0
var farming := false        ## vrai après un échec contre le boss
var levels := {"atk": 0, "hp": 0, "spd": 0}
var weapon := "jian"
var _t := 0.0


func _ready() -> void:
	load_game()


func _process(dt: float) -> void:
	_t += dt
	if _t > 10.0:
		_t = 0.0
		save_game()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		save_game()


# --- formules (s = étape - 1, L = niveau) ---
func attack() -> float: return 10.0 * pow(1.07, levels.atk)
func max_hp() -> float: return 100.0 * pow(1.07, levels.hp)
func attack_speed() -> float: return 1.5 * (1.0 + 0.04 * levels.spd) * Data.WEAPONS[weapon].speed
func enemy_hp() -> float: return 30.0 * pow(1.30, stage - 1)
func enemy_atk() -> float: return 3.0 * pow(1.24, stage - 1)
func enemy_gold() -> float: return 6.0 * pow(1.30, stage - 1)
func spell_unlocked(id: String) -> bool: return stage >= Data.SPELLS[id].stage


func stat_text(id: String) -> String:
	match id:
		"atk": return fmt(attack())
		"hp": return fmt(max_hp())
	return ("%.2f/s" % attack_speed()).replace(".", ",")


func cost(id: String, n := 1) -> float:
	var u: Dictionary = Data.UPGRADES[id]
	return ceilf(u.cost * pow(u.growth, levels[id]) * (pow(u.growth, n) - 1.0) / (u.growth - 1.0))


func room(id: String) -> int:
	var m: int = Data.UPGRADES[id].max
	return 1_000_000 if m == 0 else m - int(levels[id])


func affordable(id: String) -> int:
	var u: Dictionary = Data.UPGRADES[id]
	var n := int(floor(log(gold * (u.growth - 1.0) / (u.cost * pow(u.growth, levels[id])) + 1.0) / log(u.growth)))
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


func next_stage() -> void:
	stage += 1
	kills = 0
	farming = false
	stage_changed.emit()
	changed.emit()
	save_game()


# --- sauvegarde : fichier temporaire puis renommage, pour survivre à une coupure ---
func save_game() -> void:
	if not save_enabled:
		return
	var f := FileAccess.open(SAVE + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"v": 1, "gold": gold, "stage": stage, "farming": farming, "weapon": weapon, "levels": levels,
		"time": Time.get_unix_time_from_system()}))
	f.close()
	DirAccess.rename_absolute(SAVE + ".tmp", SAVE)


func load_game() -> void:
	if not FileAccess.file_exists(SAVE):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not d is Dictionary:
		return
	gold = maxf(0.0, float(d.get("gold", 0.0)))
	stage = maxi(1, int(d.get("stage", 1)))
	farming = bool(d.get("farming", false))
	var w := str(d.get("weapon", "jian"))
	weapon = w if Data.WEAPONS.has(w) else "jian"
	var l: Variant = d.get("levels", {})
	if l is Dictionary:
		for k: String in levels:
			levels[k] = clampi(int(l.get(k, 0)), 0, 1_000_000)


static func fmt(v: float) -> String:
	if v < 1000.0:
		return str(int(v)) if v >= 100.0 or is_equal_approx(v, roundf(v)) else ("%.1f" % v).replace(".", ",")
	const U := ["", "k", "M", "Md", "Bn", "Bd", "T"]
	var i := int(floor(log(v) / log(1000.0) + 1e-9))
	var m := v / pow(1000.0, i)
	var j := i - U.size()
	var s: String = U[i] if j < 0 else String.chr(97 + (j / 26) % 26) + String.chr(97 + j % 26)
	return (("%.2f" if m < 10.0 else "%.1f" if m < 100.0 else "%.0f") % m).replace(".", ",") + s
