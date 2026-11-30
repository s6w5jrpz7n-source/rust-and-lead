extends Node2D
## Die Spielansicht des Adventures — gemaltes Bühnenbild, Figur davor, Punkt und Klick.
##
## ## Die Bedienung ist die von Baphomets Fluch
##
## | Eingabe | was passiert |
## |---|---|
## | Linksklick auf Boden    | die Figur geht dorthin |
## | Linksklick auf Hotspot  | die Figur geht hin und **benutzt** (reden / nehmen / benutzen) |
## | Rechtsklick auf Hotspot | **ansehen** — die Figur sagt, was sie sieht, ohne hinzugehen |
## | Maus an den oberen Rand | die Inventarleiste fährt herunter |
## | Gegenstand anklicken    | er liegt „in der Hand"; der nächste Klick wendet ihn an |
## | Rechtsklick ins Leere   | Gegenstand aus der Hand legen |
##
## Auf dem Telefon gibt es keine zwei Maustasten, also: **Tippen = benutzen, Halten = ansehen**,
## und ein Wisch von oben öffnet das Inventar. Das ist dieselbe Bedienung, nur mit dem einen
## Finger, den man hat — und nicht ein zweites, schlechteres Bedienkonzept daneben.
##
## ## Was hier NICHT passiert
##
## Keine Spiellogik. Welche Wirkung ein Klick hat, steht in `MissionDaten`; ob ein Hotspot da
## ist, entscheidet `Welt`; wohin die Figur geht, rechnet `OrtDaten`. Diese Datei setzt
## zusammen und zeichnet. Das ist der Grund, warum die Testsuite ein ganzes Kapitel durch-
## spielen kann, ohne je eine Szene zu laden.
##
## ## Der Platzhalter-Hintergrund
##
## Solange für einen Ort kein gemaltes Bild da ist, zeichnet `_zeichne_buehne()` eines aus dem
## Farbkeil: Himmel, Ferne, Boden, eine Horizontlinie und Kästen an den Stellen der Hotspots.
## Das ist absichtlich kein hübscher Platzhalter — man soll sofort sehen, dass hier ein Bild
## fehlt. Aber es ist **spielbar**: Alle Rätsel, alle Wege, alle Gespräche funktionieren damit,
## und die Bilder können nachgeliefert werden, ohne dass eine Zeile Logik sich ändert.

const OrtDaten = preload("res://scripts/OrtDaten.gd")
const Schrift = preload("res://scripts/Schrift.gd")
const MissionDaten = preload("res://scripts/MissionDaten.gd")
const GespraechDaten = preload("res://scripts/GespraechDaten.gd")
const KapitelDaten = preload("res://scripts/KapitelDaten.gd")
const Palette = preload("res://scripts/Palette.gd")
const Welt = preload("res://scripts/Welt.gd")
const Sinnbild = preload("res://scripts/Sinnbild.gd")

# ── Masse ─────────────────────────────────────────────────────────────────────

## Wie schnell die Figur läuft, in Pixeln je Sekunde bei Massstab 1.0.
##
## 210 px/s heisst: Die Figur durchquert das Bild in gut sechs Sekunden. Baphomets Fluch ist
## dort langsamer, und das war schon 1996 der meistgenannte Kritikpunkt. Ein Doppelklick auf
## einen Ausgang springt deshalb sofort — genau wie dort nachgerüstet.
const TEMPO: float = 210.0

## Wie nah die Figur an ein Ziel kommen muss, damit es als erreicht gilt.
const NAH_GENUG: float = 6.0

## Höhe der Inventarleiste und wie weit oben die Maus sein muss, damit sie herunterfährt.
const LEISTE_HOEHE: float = 92.0
const LEISTE_FANG: float = 26.0

## Wie lange ein Druck dauern muss, um als „ansehen" zu gelten (Telefon).
const HALTEN_SEK: float = 0.45

## Wie hoch die stehende Figur bei Massstab 1.0 gezeichnet wird.
const FIGUR_HOEHE_SOLL: float = OrtDaten.FIGUR_HOEHE

## Die gehende Figur ist etwas kleiner als die stehende -- im Schritt senkt sich der Kopf.
##
## Drei Prozent, und nicht die ZEHN, die sich aus den rohen Bildhoehen ergaeben: Das Standbild
## ist 286 px hoch, die beiden Gehbilder 256 und 261. Mit einem gemeinsamen Faktor aus der
## Standhoehe schrumpfte die Figur beim Losgehen um ein Zehntel und wuchs beim Stehenbleiben
## zurueck -- bei jedem Schritt, den der Spieler macht. Jede Haltung bekommt deshalb ihren
## eigenen Faktor auf eine gemeinsame Zielhoehe.
const GANG_HOEHE: float = 0.97

## Wie weit die Figur laeuft, bis die naechste Schrittphase dran ist -- bei Groesse 1.
##
## Der Takt haengt an der STRECKE, nicht an der Uhr. Sonst staksen Figuren, die langsam
## laufen, und rennen im Stand, sobald man sie anhaelt. Mit der Tiefe waechst er mit: Wer
## vorne im Bild doppelt so gross gezeichnet wird, hat auch doppelt so lange Beine.
const SCHRITT_PX: float = 52.0

## Wie lange ein Satz mindestens steht, und wie viel Zeit je Zeichen dazukommt.
const SATZ_MIN: float = 1.4
const SATZ_JE_ZEICHEN: float = 0.045

signal gespraech_gewuenscht(baum: String)
signal tagebuch_gewuenscht
signal kapitel_schluss(nummer: int)
signal ort_betreten(kennung: String)

# ── Zustand ───────────────────────────────────────────────────────────────────

var _ort: String = ""
var _figur_pos: Vector2 = Vector2.ZERO
var _ziel: Vector2 = Vector2.ZERO
var _geht: bool = false

## Was getan wird, sobald die Figur angekommen ist: ["punkt_kennung", "benutzen"|"reden"|...]
var _auftrag: Array = []

## Der Gegenstand „in der Hand" — Baphomets Fluch nennt das den aufgenommenen Gegenstand.
var _in_hand: String = ""

## Die Sätze, die gerade angesagt werden, und wie lange der aktuelle noch steht.
var _saetze: Array = []
var _satz_rest: float = 0.0

var _leiste_offen: bool = false
var _leiste_y: float = -LEISTE_HOEHE
var _maus: Vector2 = Vector2.ZERO
var _unter_maus: String = ""
var _druck_seit: float = -1.0
var _druck_wo: Vector2 = Vector2.ZERO

var _hintergrund: Texture2D = null

## Die Vordergrundebene, falls es eine gibt.
##
## Ein gemalter Ort in dieser Bauform hat fast immer etwas, das angeschnitten am Bildrand
## steht -- einen Balken, einen Torbogen, den Anbindepfosten auf dem Stadtplatz. Erst das
## macht aus einem Bild einen Raum. Technisch ist es ein Problem: Die Figur wird ueber den
## Hintergrund gezeichnet, liefe also VOR dem Pfosten statt dahinter.
##
## Die Loesung ist eine zweite, freigestellte Ebene, die NACH der Figur kommt. Solange es
## keine gibt, spart die begehbare Flaeche den Vordergrund aus -- das geht, kostet aber
## Bildflaeche und sieht nie so gut aus.
var _vordergrund: Texture2D = null

## Geladene Sprites, nach Pfad. Ohne den Zwischenspeicher laedt jedes Bild bei jedem
## `queue_redraw` neu -- und das sind bei einer laufenden Figur sechzig Mal in der Sekunde.
var _sprites: Dictionary = {}

## Die Figur in drei Haltungen, oder leer.
##
## Der Massstab kommt aus der STEHENDEN Haltung und gilt fuer alle drei. Jede einzeln auf
## `FIGUR_HOEHE` zu ziehen waere falsch: Die Laufbilder sind im Schritt ein paar Prozent
## niedriger als das Standbild, und genau so gehoert es sich -- wer sie alle gleich hoch
## macht, laesst die Figur beim Stehenbleiben wachsen.
## Das Standbild und die beiden Gangreihen. Eine Reihe ist eine Liste von Phasen,
## jede {bild, faktor, spiegel}.
var _stand: Dictionary = {}
var _gang: Dictionary = {}
## Wie weit die Figur insgesamt gelaufen ist. Daraus kommt die Schrittphase.
var _schrittweg: float = 0.0
var _figur_faktor: float = 1.0

## Woher der Massstab kommt. Steht die Datei nicht da, bleibt es bei der Silhouette.
const FIGUR_ORDNER: String = "res://assets/figuren/"


func _ready() -> void:
	_figuren_laden()
	set_process(true)
	set_process_unhandled_input(true)
	betreten(GameState.ort if GameState.ort != "" else "kippe")


## Die drei Haltungen einmalig laden.
## Die Haltungen laden -- und aus zwei Bildern vier Schrittphasen machen.
##
## Geliefert wurden drei Bilder: stehend von vorn, gehend nach links, gehend nach rechts.
## Das sind RICHTUNGEN, keine Phasen. Beim Laufen stand deshalb ein einziges, eingefrorenes
## Bild auf dem Schirm und rutschte ueber den Boden.
##
## Die beiden Gehbilder zeigen aber verschiedene Schritte: Bei einem fuehrt das nahe Bein,
## beim anderen das ferne. Spiegelt man das rechte Bild, bekommt man eine nach LINKS gehende
## Figur im anderen Schritt -- und damit einen Zweitakt je Richtung, ohne eine einzige neue
## Zeichnung. Zwei Kontaktphasen sind kein voller Zyklus (es fehlt die Durchgangsphase, in
## der die Beine beieinander stehen), aber sie lesen sich als Gehen, und ein stehendes Bild
## tut das nicht.
##
## Liegen mehr Bilder da -- `held_walk_left_2.webp`, `_3`, ... --, werden die genommen und
## der Spiegeltrick bleibt aussen vor. Dafuer ist er gedacht: als Brueckenloesung, die sich
## selbst abschaltet.
func _figuren_laden() -> void:
	var steht: Texture2D = _bild_oder_null(FIGUR_ORDNER + "held_stand.webp")
	if steht != null and steht.get_height() > 0:
		_stand = {"bild": steht, "faktor": FIGUR_HOEHE_SOLL / float(steht.get_height()),
			"spiegel": false}
		_figur_faktor = float(_stand["faktor"])

	var links: Array = _phasen("walk_left")
	var rechts: Array = _phasen("walk_right")
	if links.size() == 1 and rechts.size() == 1:
		_gang["links"] = [links[0], _gespiegelt(rechts[0])]
		_gang["rechts"] = [rechts[0], _gespiegelt(links[0])]
	else:
		_gang["links"] = links
		_gang["rechts"] = rechts


func _bild_oder_null(pfad: String) -> Texture2D:
	return (load(pfad) as Texture2D) if ResourceLoader.exists(pfad) else null


## Alle Phasen einer Richtung: `held_walk_left.webp`, dann `_2`, `_3`, ... bis keine mehr da ist.
func _phasen(name: String) -> Array:
	var raus: Array = []
	var n: int = 1
	while true:
		var zusatz: String = "" if n == 1 else "_%d" % n
		var t: Texture2D = _bild_oder_null(FIGUR_ORDNER + "held_" + name + zusatz + ".webp")
		if t == null or t.get_height() <= 0:
			break
		raus.append({"bild": t, "spiegel": false,
			"faktor": FIGUR_HOEHE_SOLL * GANG_HOEHE / float(t.get_height())})
		n += 1
	return raus


func _gespiegelt(phase: Dictionary) -> Dictionary:
	var kopie: Dictionary = phase.duplicate()
	kopie["spiegel"] = not bool(phase.get("spiegel", false))
	return kopie


## Welche Haltung gerade gezeichnet wird.
func _figur_jetzt() -> Dictionary:
	if not _geht:
		return _stand
	var reihe: Array = _gang.get("links" if _ziel.x < _figur_pos.x else "rechts", []) as Array
	if reihe.is_empty():
		return _stand
	var laenge: float = maxf(8.0, SCHRITT_PX * OrtDaten.groesse_bei(_ort, _figur_pos.y))
	return reihe[int(_schrittweg / laenge) % reihe.size()]


# ── Ort betreten ──────────────────────────────────────────────────────────────

## Einen Ort laden. `von` ist der Name der Ankunft (siehe `OrtDaten.ankunft`).
func betreten(kennung: String, von: String = "") -> void:
	if OrtDaten.ort(kennung).is_empty():
		push_warning("Ort unbekannt: %s" % kennung)
		return
	var erstes_mal: bool = Welt.betreten(kennung)
	_ort = kennung
	_auftrag = []
	_geht = false
	# Angefangene Saetze gehoeren zum alten Ort. Wer eine Tuer benutzt, waehrend die Figur noch
	# etwas sagt, bekaeme sonst im neuen Raum den Satz aus dem alten vorgelesen -- beim ersten
	# Bildschirmfoto prompt passiert: Auf dem Stadtplatz stand "Die Schrottkippe".
	_saetze = []
	_satz_rest = 0.0
	_in_hand = ""
	_figur_pos = OrtDaten.ankunft(kennung, von) if von != "" \
		else (OrtDaten.ort(kennung).get("start", OrtDaten.RAHMEN * 0.5) as Vector2)
	_ziel = _figur_pos
	_hintergrund = _bild_laden(kennung)
	_vordergrund = _bild_laden(kennung, "bild_vorn")
	if erstes_mal:
		sagen([str(OrtDaten.ort(kennung).get("name", kennung))])
	_missionen_pruefen()
	queue_redraw()
	# Zuletzt melden, nicht zuerst: Wer darauf hoert, darf davon ausgehen, dass der Ort
	# fertig aufgebaut ist -- sonst startet die Schlussszene in einen halben Raum hinein.
	ort_betreten.emit(kennung)


## Das gemalte Bild eines Ortes, oder `null`.
##
## `ResourceLoader.exists` und nicht `load()` im try: Ein fehlendes Bild ist der Normalfall,
## solange nicht alle Orte gemalt sind, und `load()` schreibt dann bei jedem Ortswechsel eine
## Fehlerzeile ins Protokoll. Ein Protokoll voller erwarteter Fehler ist ein Protokoll, in dem
## man die unerwarteten nicht mehr sieht.
func _bild_laden(kennung: String, feld: String = "bild") -> Texture2D:
	var pfad: String = str(OrtDaten.ort(kennung).get(feld, ""))
	# Ein Ort darf einen zweiten Hintergrund haben, den eine Flagge einschaltet. Gebraucht
	# fuer den Salonwaggon: heil und zerschlagen, aus derselben Kameraposition. Zwei Orte
	# daraus zu machen waere einfacher und falsch -- dann waere der Einschlag ein
	# Szenenwechsel, und die Figur stuende ploetzlich woanders.
	if feld == "bild":
		var tausch: Dictionary = OrtDaten.ort(kennung).get("bild_wenn", {}) as Dictionary
		if not tausch.is_empty() and Welt.flagge(str(tausch.get("flagge", ""))):
			pfad = str(tausch.get("bild", pfad))
	if pfad == "" or not ResourceLoader.exists(pfad):
		return null
	return load(pfad) as Texture2D


# ── Sprechen ──────────────────────────────────────────────────────────────────

## Sätze nacheinander ansagen. Ein leerer Text sagt nichts — das ist kein Sonderfall, sondern
## der Normalfall bei Wirkungen, die nur Flaggen setzen.
func sagen(texte: Array) -> void:
	for t in texte:
		if str(t).strip_edges() != "":
			_saetze.append(str(t))
	if _satz_rest <= 0.0:
		_naechster_satz()


## Den Hintergrund neu laden.
##
## Gebraucht fuer `bild_wenn`: Setzt ein Gespraech die Flagge, die den zweiten Hintergrund
## einschaltet, haengt sonst bis zum naechsten Ortswechsel das alte Bild da -- und das
## waere im Salonwaggon der heile Spiegel, nachdem er zerbrochen ist.
func bild_auffrischen() -> void:
	_hintergrund = _bild_laden(_ort)
	_vordergrund = _bild_laden(_ort, "bild_vorn")
	queue_redraw()


## Alles Gesagte abbrechen -- wird gebraucht, wenn eine andere Ansicht nach vorn kommt.
func verstummen() -> void:
	_saetze = []
	_satz_rest = 0.0
	queue_redraw()


func _naechster_satz() -> void:
	if _saetze.is_empty():
		_satz_rest = 0.0
		return
	var t: String = str(_saetze[0])
	_satz_rest = SATZ_MIN + float(t.length()) * SATZ_JE_ZEICHEN
	queue_redraw()


func _satz_jetzt() -> String:
	return str(_saetze[0]) if not _saetze.is_empty() else ""


## Den laufenden Satz abbrechen und den nächsten zeigen. Jeder Klick tut das — in einem
## Adventure wartet niemand gern auf Text, den er schon gelesen hat.
func satz_weiter() -> bool:
	if _saetze.is_empty():
		return false
	_saetze.remove_at(0)
	_naechster_satz()
	queue_redraw()
	return true


# ── Takt ──────────────────────────────────────────────────────────────────────

func _process(delta: float) -> void:
	if _satz_rest > 0.0:
		_satz_rest -= delta
		if _satz_rest <= 0.0:
			if not _saetze.is_empty():
				_saetze.remove_at(0)
			_naechster_satz()
			queue_redraw()

	if _druck_seit >= 0.0:
		_druck_seit += delta
		if _druck_seit >= HALTEN_SEK:
			_ansehen_an(_druck_wo)
			_druck_seit = -1.0

	var ziel_y: float = 0.0 if _leiste_offen else -LEISTE_HOEHE
	if not is_equal_approx(_leiste_y, ziel_y):
		_leiste_y = move_toward(_leiste_y, ziel_y, LEISTE_HOEHE * 4.0 * delta)
		queue_redraw()

	if _geht:
		_laufen(delta)


func _laufen(delta: float) -> void:
	var schritt: float = TEMPO * delta
	var weg: Vector2 = _ziel - _figur_pos
	if weg.length() <= maxf(schritt, NAH_GENUG):
		_figur_pos = _ziel
		_geht = false
		_angekommen()
	else:
		var neu: Vector2 = _figur_pos + weg.normalized() * schritt
		if not OrtDaten.begehbar(_ort, neu):
			# An der Kante entlangrutschen statt stehenzubleiben. Ohne das bleibt die Figur an
			# jeder Ecke zweier Rechtecke hängen, und der Spieler hält das für einen Absturz.
			var nur_x: Vector2 = Vector2(neu.x, _figur_pos.y)
			var nur_y: Vector2 = Vector2(_figur_pos.x, neu.y)
			if OrtDaten.begehbar(_ort, nur_x):
				neu = nur_x
			elif OrtDaten.begehbar(_ort, nur_y):
				neu = nur_y
			else:
				neu = OrtDaten.naechster_punkt(_ort, neu)
		# Die TATSAECHLICH zurueckgelegte Strecke zaehlen, nicht die beabsichtigte: Wer an
		# einer Kante entlangrutscht, kommt weniger weit, und seine Beine sollen sich dann
		# auch langsamer bewegen.
		_schrittweg += _figur_pos.distance_to(neu)
		_figur_pos = neu
	queue_redraw()


func _angekommen() -> void:
	if _auftrag.size() < 2:
		return
	var punkt: String = str(_auftrag[0])
	var was: String = str(_auftrag[1])
	_auftrag = []
	_ausfuehren(punkt, was)


# ── Eingabe ───────────────────────────────────────────────────────────────────

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_maus = (e as InputEventMouseMotion).position
		_leiste_offen = _leiste_offen or _maus.y <= LEISTE_FANG
		if _leiste_offen and _maus.y > LEISTE_HOEHE + 30.0:
			_leiste_offen = false
		var vorher: String = _unter_maus
		_unter_maus = OrtDaten.punkt_bei(_ort, _maus, Welt.sicht_pruefer())
		if vorher != _unter_maus:
			queue_redraw()
		return

	if e is InputEventMouseButton:
		var mb: InputEventMouseButton = e as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_druck_seit = 0.0
				_druck_wo = mb.position
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				_ansehen_an(mb.position)
		else:
			if mb.button_index == MOUSE_BUTTON_LEFT and _druck_seit >= 0.0:
				_druck_seit = -1.0
				_benutzen_an(mb.position)


## Linksklick: benutzen, hingehen, oder Gegenstand anwenden.
func _benutzen_an(wo: Vector2) -> void:
	if satz_weiter():
		return

	# In der Leiste?
	if _leiste_y > -LEISTE_HOEHE + 1.0 and wo.y <= _leiste_y + LEISTE_HOEHE:
		_leiste_klick(wo)
		return

	var punkt: String = OrtDaten.punkt_bei(_ort, wo, Welt.sicht_pruefer())
	if punkt == "":
		if _in_hand != "":
			_in_hand = ""   # Gegenstand weglegen
			queue_redraw()
			return
		_hingehen(OrtDaten.naechster_punkt(_ort, wo))
		return

	_auftrag = [punkt, "benutzen"]
	_hingehen(OrtDaten.hingehen(_ort, punkt))


## Rechtsklick / Halten: ansehen. Ohne hinzugehen — man kann von weitem hinsehen, und das ist
## der Grund, warum „Ansehen" in diesen Spielen nie nervt.
func _ansehen_an(wo: Vector2) -> void:
	var punkt: String = OrtDaten.punkt_bei(_ort, wo, Welt.sicht_pruefer())
	if punkt == "":
		if _in_hand != "":
			var g: Dictionary = MissionDaten.gegenstand(_in_hand)
			sagen([str(g.get("text", ""))])
		return
	var p: Dictionary = OrtDaten.punkte_alle(_ort).get(punkt, {}) as Dictionary
	sagen([str(p.get("ansehen", "Da ist nichts, was mir etwas sagt."))])


func _hingehen(ziel: Vector2) -> void:
	_ziel = OrtDaten.naechster_punkt(_ort, ziel)
	_geht = _figur_pos.distance_to(_ziel) > NAH_GENUG
	if not _geht:
		_angekommen()


# ── Ausführen ─────────────────────────────────────────────────────────────────

## Was an einem Hotspot passiert, wenn man ihn benutzt.
##
## Die Reihenfolge ist Absicht und sie ist die von Baphomets Fluch: **Erst der Gegenstand in
## der Hand, dann reden, dann nehmen, dann benutzen.** Wer eine Walze in der Hand hat und auf
## Silas klickt, will sie ihm geben und nicht mit ihm plaudern.
func _ausfuehren(punkt: String, _was: String) -> void:
	var p: Dictionary = OrtDaten.punkte_alle(_ort).get(punkt, {}) as Dictionary
	if p.is_empty():
		return

	# 1. Gegenstand anwenden
	if _in_hand != "":
		var womit: String = _in_hand
		_in_hand = ""
		if MissionDaten.kombinierbar(womit, punkt):
			# `benutzen_mit` geht vor: Silas nimmt eine Musikwalze anders entgegen als eine
			# Konzernrolle, und beides an denselben Hotspot zu haengen hiesse, eines von
			# beidem waere das falsche.
			var je_ding: Dictionary = p.get("benutzen_mit", {}) as Dictionary
			var wirkung: String = str(je_ding.get(womit, p.get("benutzen", "")))
			_wirkung_zeigen(Welt.wirken(wirkung))
		else:
			sagen([_passt_nicht(womit, str(p.get("name", "das")))])
		queue_redraw()
		return

	# 2. Ausgang
	if p.has("ziel"):
		if p.has("sperre") and not Welt.flagge(str(p.get("frei", ""))):
			sagen([str(p["sperre"])])
			return
		betreten(str(p["ziel"]), str(p.get("dort", "")))
		return

	# 3. Reden
	if p.has("reden"):
		gespraech_gewuenscht.emit(str(p["reden"]))
		return

	# 4. Nehmen
	if p.has("nehmen"):
		var g: String = str(p["nehmen"])
		if Welt.nehmen(g):
			var name: String = str(MissionDaten.gegenstand(g).get("name", g))
			sagen(["%s — eingesteckt." % name])
			GameState.add_xp(10)
		_missionen_pruefen()
		queue_redraw()
		return

	# 5. Benutzen
	if p.has("benutzen"):
		_wirkung_zeigen(Welt.wirken(str(p["benutzen"])))
		return

	# 6. Nichts davon: dann wenigstens hinsehen, statt stumm zu bleiben.
	sagen([str(p.get("ansehen", "Damit kann ich nichts anfangen."))])


func _wirkung_zeigen(text: String) -> void:
	if text != "":
		sagen([text])
	_missionen_pruefen()
	queue_redraw()


## Ein abschlägiger Satz, der nach Figur klingt und nicht nach Fehlermeldung.
##
## „Das funktioniert nicht" ist der Satz, an dem man ein lieblos gebautes Adventure erkennt.
## Drei Varianten reichen, damit es nicht nach Automat klingt; welche kommt, hängt an der Länge
## des Namens, also ist es bei gleicher Eingabe immer derselbe Satz — ein Spieler, der zweimal
## dasselbe probiert, soll nicht glauben, beim zweiten Mal sei etwas anderes passiert.
func _passt_nicht(womit: String, woran: String) -> String:
	var name: String = str(MissionDaten.gegenstand(womit).get("name", womit))
	match name.length() % 3:
		0: return "%s und %s — daraus wird nichts." % [name, woran]
		1: return "Ich sehe nicht, was %s hier helfen soll." % name
		_: return "Nein. %s gehört nicht an %s." % [name, woran]


func _missionen_pruefen() -> void:
	for fertig in Welt.missionen_pruefen():
		var m: Dictionary = MissionDaten.mission(str(fertig))
		sagen(["Erledigt: %s" % str(m.get("titel", fertig))])
	var k: int = GameState.current_chapter
	if KapitelDaten.schluss_frei(k, func(id: String) -> bool: return Welt.mission_fertig(id)):
		if not Welt.flagge("schluss_%d_angesagt" % k):
			Welt.flagge_setzen("schluss_%d_angesagt" % k)
			var s: Dictionary = KapitelDaten.schluss(k)
			var ort_name: String = str(OrtDaten.ort(str(s.get("ort", ""))).get("name", ""))
			sagen(["Alles getan, was zu tun war. %s wartet." % ort_name])
			kapitel_schluss.emit(k)


# ── Inventarleiste ────────────────────────────────────────────────────────────

func _leiste_klick(wo: Vector2) -> void:
	var i: int = int(floorf((wo.x - 20.0) / 76.0))
	if i < 0 or i >= GameState.beutel.size():
		return
	var g: String = str(GameState.beutel[i])
	if _in_hand == g:
		_in_hand = ""
	elif _in_hand != "":
		# Gegenstand auf Gegenstand. Das ist die zweite Haelfte des Raetselsystems: Was man
		# findet, ist oft erst zusammen mit etwas anderem zu gebrauchen.
		var text: String = Welt.verbinden(_in_hand, g)
		if text != "":
			sagen([text])
			_missionen_pruefen()
		else:
			sagen([_passt_nicht(_in_hand, str(MissionDaten.gegenstand(g).get("name", g)))])
		_in_hand = ""
	else:
		_in_hand = g
	queue_redraw()


# ── Zeichnen ──────────────────────────────────────────────────────────────────

func _draw() -> void:
	_zeichne_buehne()
	_zeichne_bevoelkerung()
	if _vordergrund != null:
		draw_texture_rect(_vordergrund, Rect2(Vector2.ZERO, OrtDaten.RAHMEN), false)
	_zeichne_hotspot_name()
	_zeichne_satz()
	_zeichne_leiste()


func _zeichne_buehne() -> void:
	var r: Vector2 = OrtDaten.RAHMEN
	if _hintergrund != null:
		draw_texture_rect(_hintergrund, Rect2(Vector2.ZERO, r), false)
		return

	# Platzhalter aus dem Farbkeil.
	var f: Array = OrtDaten.ort(_ort).get("farben", []) as Array
	var himmel: Color = (f[0] as Color) if f.size() > 0 else Palette.DUNST
	var ferne: Color = (f[1] as Color) if f.size() > 1 else Palette.ALTKUPFER
	var boden: Color = (f[2] as Color) if f.size() > 2 else Palette.ROSTERDE
	var horizont: float = OrtDaten.BUEHNE_HORIZONT

	# Himmel als Verlauf in acht Bändern — kein Shader, keine Textur, und es sieht trotzdem
	# nach Dunst aus statt nach Farbfläche.
	for i in range(8):
		var a: float = float(i) / 8.0
		draw_rect(Rect2(0.0, horizont * a, r.x, horizont / 8.0 + 1.0),
			himmel.lerp(ferne, a))
	draw_rect(Rect2(0.0, horizont, r.x, r.y - horizont), boden)
	draw_line(Vector2(0.0, horizont), Vector2(r.x, horizont), Palette.OELSCHWARZ, 2.0)

	# Die Hotspots als Kästen — sichtbar, damit man ohne gemaltes Bild spielen kann.
	for k in OrtDaten.punkte_alle(_ort):
		var p: Dictionary = OrtDaten.punkte_alle(_ort)[k] as Dictionary
		if not Welt.sichtbar(p):
			continue
		var rect: Rect2 = p.get("rect", Rect2()) as Rect2
		var ist_tuer: bool = p.has("ziel")
		var farbe: Color = Palette.MESSING if ist_tuer else Palette.LEDER
		draw_rect(rect, Color(farbe.r, farbe.g, farbe.b, 0.35), true)
		draw_rect(rect, farbe, false, 2.0)


## Die Figur als Silhouette: Mantel, Hut, Beine.
##
## Kein Platzhalter-Rechteck. Eine Gestalt mit Hut liest sich auf den ersten Blick als Mensch,
## und man sieht sofort, ob Grösse und Standpunkt stimmen — ein Rechteck zeigt das nicht.
## Alles, was auf dem Boden steht, in der richtigen Reihenfolge zeichnen.
##
## **Sortiert wird nach dem Fusspunkt, nicht nach der Reihenfolge in der Tabelle.** Das ist
## der ganze Trick an dieser Bauform: Wer weiter vorn steht, verdeckt den, der weiter hinten
## steht. Ohne das laeuft der Held durch Mabel hindurch -- oder, schlimmer, sie durch ihn,
## je nachdem wie die Tabelle gerade sortiert ist.
func _zeichne_bevoelkerung() -> void:
	var liste: Array = []
	for eintrag in OrtDaten.sprites(_ort, Welt.sicht_pruefer()):
		liste.append(eintrag)
	liste.append({"kennung": "", "held": true, "fuss": _figur_pos})
	liste.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return (a["fuss"] as Vector2).y < (b["fuss"] as Vector2).y)

	for e in liste:
		var eintrag: Dictionary = e as Dictionary
		if bool(eintrag.get("held", false)):
			_zeichne_figur()
		else:
			_zeichne_sprite(eintrag)


## Ein Sprite zeichnen -- Person oder Gegenstand.
##
## Eine Person wird wie der Held in der Tiefe skaliert, damit Mabel hinter der Theke kleiner
## ist als der Held davor. Ein Gegenstand fuellt sein Rechteck: Das steht schon an der
## richtigen Stelle im gemalten Bild und braucht keine zweite Rechnung.
func _zeichne_sprite(eintrag: Dictionary) -> void:
	var bild: Texture2D = _sprite_laden(str(eintrag["bild"]))
	if bild == null or bild.get_height() <= 0:
		return
	var fuss: Vector2 = eintrag["fuss"] as Vector2

	if bool(eintrag.get("person", false)):
		# Dasselbe Feld, in das auch geklickt wird. Die Formel steht EINMAL, in
		# `OrtDaten.feld()` -- vorher stand sie hier und das anklickbare Rechteck daneben
		# in den Daten, und die beiden liefen auseinander.
		var gemalt: Rect2 = eintrag["feld"] as Rect2
		draw_set_transform(fuss, 0.0, Vector2(1.0, 0.26))
		draw_circle(Vector2.ZERO, gemalt.size.x * 0.40, Color(0.0, 0.0, 0.0, 0.28))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_texture_rect(bild, gemalt, false)
		return

	# Gegenstand: ins Rechteck, Seitenverhaeltnis behalten, unten mittig verankert.
	var r: Rect2 = eintrag["rect"] as Rect2
	var verhaeltnis: float = float(bild.get_width()) / float(bild.get_height())
	var h2: float = r.size.y
	var b2: float = h2 * verhaeltnis
	if b2 > r.size.x:
		b2 = r.size.x
		h2 = b2 / verhaeltnis
	draw_texture_rect(bild, Rect2(
		Vector2(r.position.x + (r.size.x - b2) * 0.5, r.end.y - h2),
		Vector2(b2, h2)), false)


## Ein Sprite laden und merken. Fehlt die Datei, bleibt es bei `null` und es wird nichts
## gezeichnet -- der Hotspot bleibt anklickbar, nur unsichtbar.
func _sprite_laden(pfad: String) -> Texture2D:
	if _sprites.has(pfad):
		return _sprites[pfad] as Texture2D
	var t: Texture2D = null
	if pfad != "" and ResourceLoader.exists(pfad):
		t = load(pfad) as Texture2D
	_sprites[pfad] = t
	return t


func _zeichne_figur() -> void:
	var m: float = OrtDaten.groesse_bei(_ort, _figur_pos.y)

	# Gemalte Figur, wenn es sie gibt.
	var jetzt: Dictionary = _figur_jetzt()
	var bild: Texture2D = jetzt.get("bild", null) as Texture2D
	if bild != null:
		var faktor: float = float(jetzt.get("faktor", _figur_faktor))
		var breite: float = float(bild.get_width()) * faktor * m
		var hoehe: float = float(bild.get_height()) * faktor * m
		# Schatten zuerst, sonst liegt er auf den Stiefeln.
		draw_set_transform(_figur_pos, 0.0, Vector2(1.0, 0.26))
		draw_circle(Vector2.ZERO, breite * 0.42, Color(0.0, 0.0, 0.0, 0.30))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Gewichtsverlagerung: gut ein Prozent Stauchung ueber den Schritt, am FUSS verankert.
		#
		# Nicht am Kopf wippen, sondern unten stauchen -- ein Wippen hebt die Stiefel vom
		# Boden, und bei zwei Kontaktphasen steht immer mindestens ein Fuss auf. Ein Prozent
		# klingt nach nichts und ist genau der Unterschied zwischen "laeuft" und "wird
		# geschoben".
		var stauch: float = 1.0
		if _geht:
			var takt: float = maxf(8.0, SCHRITT_PX * m)
			stauch = 1.0 - 0.014 * absf(sin(_schrittweg / takt * PI))
		var sx: float = -1.0 if bool(jetzt.get("spiegel", false)) else 1.0

		# Verankert an den Fuessen, mittig -- `_figur_pos` ist der Standpunkt, nicht die Mitte.
		draw_set_transform(_figur_pos, 0.0, Vector2(sx, stauch))
		draw_texture_rect(bild, Rect2(Vector2(-breite * 0.5, -hoehe), Vector2(breite, hoehe)), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return

	var h: float = OrtDaten.FIGUR_HOEHE * m
	var b: float = h * 0.34
	var fuss: Vector2 = _figur_pos
	var grund: Color = (OrtDaten.ort(_ort).get("farben", [Palette.ROSTERDE]) as Array)[-1] as Color
	var farbe: Color = Palette.abheben(Palette.OELSCHWARZ, grund)

	# Mantel
	var mantel: PackedVector2Array = PackedVector2Array([
		fuss + Vector2(-b * 0.5, 0.0),
		fuss + Vector2(-b * 0.62, -h * 0.52),
		fuss + Vector2(-b * 0.38, -h * 0.74),
		fuss + Vector2(b * 0.38, -h * 0.74),
		fuss + Vector2(b * 0.62, -h * 0.52),
		fuss + Vector2(b * 0.5, 0.0),
	])
	draw_colored_polygon(mantel, farbe)
	# Kopf
	draw_circle(fuss + Vector2(0.0, -h * 0.82), h * 0.085, farbe)
	# Hutkrempe
	draw_line(fuss + Vector2(-b * 0.75, -h * 0.87), fuss + Vector2(b * 0.75, -h * 0.87),
		farbe, maxf(3.0, h * 0.035))
	# Schatten am Boden — ohne ihn schwebt die Figur, und das sieht man sofort.
	draw_set_transform(fuss, 0.0, Vector2(1.0, 0.28))
	draw_circle(Vector2.ZERO, b * 0.72, Color(0.0, 0.0, 0.0, 0.32))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _zeichne_hotspot_name() -> void:
	if _unter_maus == "":
		return
	var p: Dictionary = OrtDaten.punkte_alle(_ort).get(_unter_maus, {}) as Dictionary
	var text: String = str(p.get("name", ""))
	if _in_hand != "":
		text = "%s an %s" % [str(MissionDaten.gegenstand(_in_hand).get("name", _in_hand)), text]
	var schrift: Font = Schrift.schrift()
	var breite: float = schrift.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var wo: Vector2 = _maus + Vector2(-breite * 0.5, -18.0)
	wo.x = clampf(wo.x, 8.0, OrtDaten.RAHMEN.x - breite - 8.0)
	_schrift_mit_umriss(schrift, wo, text, 18, Palette.SANDLICHT)


func _zeichne_satz() -> void:
	var t: String = _satz_jetzt()
	if t == "":
		return
	var r: Vector2 = OrtDaten.RAHMEN
	var schrift: Font = Schrift.schrift()
	var kasten: Rect2 = Rect2(60.0, r.y - 132.0, r.x - 120.0, 108.0)
	draw_rect(kasten, Color(Palette.TAFEL.r, Palette.TAFEL.g, Palette.TAFEL.b,
		Palette.TAFEL_DECKUNG), true)
	draw_rect(kasten, Palette.RAHMEN, false, 2.0)
	draw_multiline_string(schrift, kasten.position + Vector2(18.0, 30.0), t,
		HORIZONTAL_ALIGNMENT_LEFT, kasten.size.x - 36.0, 20, 4, Palette.SCHRIFT)


func _zeichne_leiste() -> void:
	if _leiste_y <= -LEISTE_HOEHE + 0.5:
		return
	var r: Vector2 = OrtDaten.RAHMEN
	draw_rect(Rect2(0.0, _leiste_y, r.x, LEISTE_HOEHE),
		Color(Palette.TAFEL.r, Palette.TAFEL.g, Palette.TAFEL.b, 0.94), true)
	draw_line(Vector2(0.0, _leiste_y + LEISTE_HOEHE), Vector2(r.x, _leiste_y + LEISTE_HOEHE),
		Palette.RAHMEN, 2.0)
	var schrift: Font = Schrift.schrift()
	if GameState.beutel.is_empty():
		draw_string(schrift, Vector2(20.0, _leiste_y + LEISTE_HOEHE * 0.58),
			"Nichts dabei.", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Palette.SCHRIFT_MATT)
		return
	for i in range(GameState.beutel.size()):
		var g: String = str(GameState.beutel[i])
		var feld: Rect2 = Rect2(20.0 + float(i) * 76.0, _leiste_y + 12.0, 68.0, 68.0)
		var gewaehlt: bool = (g == _in_hand)
		draw_rect(feld, Color(Palette.LEDER.r, Palette.LEDER.g, Palette.LEDER.b,
			0.5 if gewaehlt else 0.25), true)
		draw_rect(feld, Palette.SANDLICHT if gewaehlt else Palette.RAHMEN, false,
			3.0 if gewaehlt else 1.5)
		var bild: Texture2D = _sprite_laden(str(MissionDaten.gegenstand(g).get("bild", "")))
		if bild != null and bild.get_height() > 0:
			var verh: float = float(bild.get_width()) / float(bild.get_height())
			var hh: float = 52.0
			var bb: float = hh * verh
			if bb > 56.0:
				bb = 56.0
				hh = bb / verh
			draw_texture_rect(bild, Rect2(feld.position + (feld.size - Vector2(bb, hh)) * 0.5,
				Vector2(bb, hh)), false)
		else:
			Sinnbild.zeichne(self, "ding:" + g, feld.position + feld.size * 0.5, 44.0,
				Palette.SANDLICHT if gewaehlt else Palette.SAND)


## Schrift mit dunklem Umriss.
##
## Ein Spiel, dessen Hintergründe von Russ bis Sandlicht reichen, hat keine Schriftfarbe, die
## überall lesbar ist. Der Umriss löst das ein für alle Mal und kostet acht Zeichenaufrufe.
func _schrift_mit_umriss(schrift: Font, wo: Vector2, text: String, groesse: int,
		farbe: Color) -> void:
	for dx in [-1.5, 0.0, 1.5]:
		for dy in [-1.5, 0.0, 1.5]:
			if is_zero_approx(dx) and is_zero_approx(dy):
				continue
			draw_string(schrift, wo + Vector2(dx, dy), text, HORIZONTAL_ALIGNMENT_LEFT,
				-1, groesse, Palette.RUSS)
	draw_string(schrift, wo, text, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, farbe)
