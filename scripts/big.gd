class_name Big
## Nombres sans plafond : on garde leur logarithme décimal. 3.0 vaut mille, 400.0 dépasse déjà ce qu'un float sait écrire.

const ZERO := -99.0                  ## log de zéro : rien dans la bourse


static func of(v: float) -> float: return log(v) / log(10.0) if v > 0.0 else ZERO
static func val(l: float) -> float: return 0.0 if l <= ZERO else pow(10.0, l)


static func add(a: float, b: float) -> float:
	var m := maxf(a, b)
	var d := minf(a, b) - m
	return m if m <= ZERO or d < -17.0 else m + of(1.0 + pow(10.0, d))


static func sub(a: float, b: float) -> float:
	return ZERO if b >= a - 1e-13 else a if b - a < -17.0 else a + of(1.0 - pow(10.0, b - a))


## Lettres par paquet de trois zéros : A = mille, B = million... Z, puis AA, AB...
static func letters(i: int) -> String:
	var s := ""
	while i > 0:
		s = String.chr(65 + (i - 1) % 26) + s
		i = (i - 1) / 26
	return s


static func text(l: float) -> String:
	if l < 3.0 - 1e-9:
		var v := val(l)
		return str(int(v + 1e-6)) if v >= 100.0 or absf(v - roundf(v)) < 1e-6 else ("%.1f" % v).replace(".", ",")
	var i := int(floorf(l / 3.0 + 1e-9))
	var m := pow(10.0, l - 3.0 * i)
	if m >= 999.5:
		m = 1.0
		i += 1
	return (("%.2f" if m < 9.995 else "%.1f" if m < 99.95 else "%.0f") % m).replace(".", ",") + letters(i)
