extends Node2D

## Deckt sich das anklickbare Feld einer Figur mit dem, was gezeichnet wird?
##
## Eine Figur wird NICHT in ihr Rechteck gemalt. Sie wird an ihrem Fusspunkt verankert und
## bekommt ihre Hoehe aus der Tiefenstaffelung -- `FIGUR_HOEHE * groesse * groesse_bei(y)` --,
## ihre Breite aus dem Seitenverhaeltnis des Bildes. Das Rechteck `rect` daneben ist von Hand
## eingetragen und hat mit dieser Rechnung nichts zu tun.
##
## Zwei Zahlen, die dasselbe meinen und getrennt gepflegt werden: Das geht schief, und es ging
## schief. In der Schmiede ragte Silas 202 px ueber sein Feld hinaus -- wer ihm an die Brust
## klickte, traf nichts, und die Figur lief stattdessen spazieren. Von aussen sieht das aus,
## als sei die Person unerreichbar.
##
##   godot --headless --path godot res://tools/TrefferProbe.tscn

const OrtDaten := preload("res://scripts/OrtDaten.gd")


func _ready() -> void:
	var schlimm: int = 0
	var veraltet: int = 0
	print("Ort / Figur          gezeichnet              anklickbar              fehlt")
	print("────────────────────────────────────────────────────────────────────────────────")
	var orte: Array = OrtDaten.alle()
	orte.sort()
	for ort in orte:
		for e in OrtDaten.sprites(ort):
			if not bool(e.get("person", false)):
				continue
			var bild: Texture2D = load(str(e["bild"])) as Texture2D
			if bild == null or bild.get_height() <= 0:
				print("  %-18s BILD FEHLT" % [str(e["kennung"])])
				continue
			var fuss: Vector2 = e["fuss"] as Vector2
			var h: float = OrtDaten.FIGUR_HOEHE * float(e["groesse"]) \
				* OrtDaten.groesse_bei(ort, fuss.y)
			var b: float = h * float(bild.get_width()) / float(bild.get_height())
			var gemalt := Rect2(fuss - Vector2(b * 0.5, h), Vector2(b, h))
			# Was WIRKLICH anklickbar ist -- das nimmt `punkt_bei` auch.
			var klick: Rect2 = OrtDaten.feld(ort, OrtDaten.punkte_alle(ort)[str(e["kennung"])])
			# Und was in den Daten steht. Das ist nur noch der Rueckfall fuer ein fehlendes
			# Bild -- aber ein Rueckfall, der luegt, ist schlimmer als keiner.
			var eingetragen: Rect2 = e["rect"] as Rect2

			var anteil: float = _deckung(gemalt, klick)
			var anteil_daten: float = _deckung(gemalt, eingetragen)
			var marke: String = "ok" if anteil >= 95.0 else "<<< KLICKFELD %d%% daneben" % int(100.0 - anteil)
			if anteil < 95.0:
				schlimm += 1
			if anteil_daten < 85.0:
				marke += "   (rect in den Daten %d%% daneben)" % int(100.0 - anteil_daten)
				veraltet += 1
			print("%-10s %-10s  x%4d-%4d y%4d-%4d   x%4d-%4d y%4d-%4d   %s" % [
				ort, str(e["kennung"]),
				int(gemalt.position.x), int(gemalt.end.x), int(gemalt.position.y), int(gemalt.end.y),
				int(klick.position.x), int(klick.end.x), int(klick.position.y), int(klick.end.y), marke])
	print("────────────────────────────────────────────────────────────────────────────────")
	print("  %d Figuren nicht dort anklickbar, wo sie stehen" % schlimm)
	print("  %d veraltete rect-Eintraege (nur Rueckfall, aber sie sollen stimmen)" % veraltet)
	get_tree().quit(1 if schlimm > 0 else 0)


## Wie viel von `a` liegt in `b`?
static func _deckung(a: Rect2, b: Rect2) -> float:
	if a.get_area() <= 0.0:
		return 0.0
	return a.intersection(b).get_area() / a.get_area() * 100.0
