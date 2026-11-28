extends Node2D
## Gibt die begehbaren Flaechen als JSON aus, damit ein Bildwerkzeug sie ueber das
## Gemaelde legen kann. Die Zahlen kommen aus der Engine, nicht aus einem Textparser --
## sonst prueft man am Ende seine eigene Leseroutine.
const OrtDaten := preload("res://scripts/OrtDaten.gd")

func _ready() -> void:
	var raus: Dictionary = {}
	for ort in OrtDaten.alle():
		var sperren: Array = []
		for r in OrtDaten.sperren(ort):
			var rr: Rect2 = r as Rect2
			sperren.append([rr.position.x, rr.position.y, rr.size.x, rr.size.y])
		var ecken: Array = []
		for v in OrtDaten.flaeche(ort):
			ecken.append([(v as Vector2).x, (v as Vector2).y])
		var o: Dictionary = OrtDaten.ort(ort)
		raus[ort] = {
			"bild": str(o.get("bild", "")),
			"flaeche": ecken,
			"sperren": sperren,
			"start": [(o.get("start", Vector2.ZERO) as Vector2).x, (o.get("start", Vector2.ZERO) as Vector2).y],
		}
	print("JSON:" + JSON.stringify(raus))
	get_tree().quit(0)
