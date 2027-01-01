extends Node
## Musique, bruitages et vibrations (autoload « Son »). Les fichiers viennent de tools/sons.py.

## Pour chaque bruit : volume en décibels, millisecondes de jeu minimales entre deux, variation de hauteur.
const BRUITS := {
	"coup_jian": [-15, 60, 0.08], "coup_baton": [-13, 60, 0.08], "coup_guandao": [-12, 60, 0.06],
	"coup_lance": [-14, 60, 0.07], "coup_hache": [-11, 60, 0.05], "coup_eventail": [-15, 60, 0.08], "coup_croissant": [-14, 60, 0.07], "coup_sabre": [-14, 60, 0.08],
	"impact": [-14, 70, 0.12], "critique": [-11, 90, 0.08], "mort": [-14, 80, 0.12], "piece": [-23, 70, 0.04],
	"griffe": [-13, 90, 0.08], "chute": [-7, 500, 0.0], "retour": [-12, 500, 0.0],
	"incantation": [-17, 200, 0.0], "feu": [-13, 100, 0.12], "foudre": [-13, 90, 0.1], "lune": [-13, 120, 0.05],
	"lame": [-17, 70, 0.1], "glace": [-11, 300, 0.03], "ombre": [-11, 500, 0.0],
	"gardien": [-8, 1000, 0.0], "victoire": [-10, 1000, 0.0], "echec": [-10, 1000, 0.0],
	"niveau": [-14, 3000, 0.0], "lettre": [-11, 500, 0.0], "percee": [-7, 500, 0.0], "recompense": [-10, 200, 0.0],
	"achat": [-14, 50, 0.03], "toucher": [-19, 40, 0.03], "ouvrir": [-19, 60, 0.0], "fermer": [-19, 60, 0.0],
	"porter": [-13, 80, 0.03], "invocation": [-10, 300, 0.0], "rare": [-9, 300, 0.0],
	"vent": [-14, 700, 0.04], "vague": [-12, 500, 0.03], "seisme": [-11, 160, 0.06], "signature": [-8, 800, 0.0], "soin": [-14, 500, 0.0], "tictac": [-10, 800, 0.0],
}
const VOLUMES := [-80.0, -13.0, -6.0, 0.0]      ## Non, Faible, Moyen, Fort
const VOIX := 16
const FONDU := 1.4

var sons := {}
var voix: Array[AudioStreamPlayer] = []
var dernier := {}
var pistes := {}                                ## une musique par nom ; elle reprend où elle s'était arrêtée
var courante := ""
var horloge := 0.0                              ## en millisecondes


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for b: String in ["Musique", "Bruits"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	var l := AudioEffectHardLimiter.new()
	l.ceiling_db = -1.0
	AudioServer.add_bus_effect(0, l)
	for k: String in BRUITS:
		sons[k] = load("res://assets/sons/%s.wav" % k)
	for i in VOIX:
		var p := AudioStreamPlayer.new()
		p.bus = "Bruits"
		add_child(p)
		voix.append(p)
	regle()


## Applique les volumes choisis dans les réglages.
func regle() -> void:
	for b: Array in [["Musique", "musique", 0.0], ["Bruits", "bruits", 5.0]]:
		var i := AudioServer.get_bus_index(b[0])
		var v := clampi(int(Game.options[b[1]]), 0, 3)
		AudioServer.set_bus_volume_db(i, VOLUMES[v] + b[2])
		AudioServer.set_bus_mute(i, v == 0)


func joue(k: String) -> void:
	var b: Array = BRUITS[k]
	if int(Game.options.bruits) == 0 or horloge - float(dernier.get(k, -9999.0)) < b[1]:
		return
	dernier[k] = horloge
	# une voix libre, sinon celle qui joue depuis le plus longtemps
	var p := voix[0]
	for v in voix:
		if not v.playing:
			p = v
			break
		if v.get_playback_position() > p.get_playback_position():
			p = v
	p.stream = sons[k]
	p.volume_db = b[0]
	p.pitch_scale = 1.0 + randf_range(-b[2], b[2])
	p.play()


## Musique voulue en ce moment ; la précédente s'efface en fondu.
func musique(k: String) -> void:
	if k == courante:
		return
	courante = k
	if not pistes.has(k):
		var p := AudioStreamPlayer.new()
		var s: AudioStreamOggVorbis = load("res://assets/musique/%s.ogg" % k)
		s.loop = true
		p.stream = s
		p.bus = "Musique"
		p.volume_db = -60.0
		add_child(p)
		pistes[k] = p
	var q: AudioStreamPlayer = pistes[k]
	if not q.playing:
		q.play()
	q.stream_paused = false


func _process(dt: float) -> void:
	horloge += dt * 1000.0
	for k: String in pistes:
		var p: AudioStreamPlayer = pistes[k]
		var g := move_toward(db_to_linear(p.volume_db), 1.0 if k == courante else 0.0, dt / FONDU)
		p.volume_db = linear_to_db(maxf(g, 0.001))
		if k != courante and g <= 0.001:
			p.stream_paused = true


func vibre(ms: int, force := 0.6) -> void:
	if Game.options.vibrations and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms, force)
