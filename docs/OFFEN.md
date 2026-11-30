# Was offen ist

> Diese Datei ist die **einzige Liste**. Was hier nicht steht, ist erledigt oder war nie
> vereinbart. Sie wird bei jeder Änderung mitgeführt — genau deshalb gibt es sie: Zugesagtes,
> das nur im Gesprächsverlauf steht, geht verloren.

Stand: nach der Umstellung auf das **Punkt-und-Klick-Abenteuer** in der Bauform von
Baphomets Fluch. Beschreibung in `docs/ABENTEUER.md`.

---

## 0 · Das Abenteuer — was als Nächstes dran ist

**Erledigt in dieser Runde:** Bühne, Laufen, Hotspots, Inventar mit Kombinieren, Gespräche mit
Sinnbildern, Tagebuch, Kapitelstruktur, Farbraum ausgemessen und festgeschrieben, Kapitel 1
ausgespielt und als durchspielbar nachgewiesen (2675 Prüfungen grün).

| Was | Zustand |
| :-- | :-- |
| **Hintergrundbilder** (13 Orte) | **alle da und eingemessen.** Kapitel 1–2 (7 Orte) und Kapitel 3–4 (6 Orte, plus der zerschlagene Salonwaggon als Texturtausch). |
| Kapitel 1–4 | **ausgespielt und als durchspielbar nachgewiesen** — vom ersten Bild bis zum Reveal im Spiegel. 3506 Prüfungen. |
| Kapitel 5–12 | nur Gerüst in `KapitelDaten.gd` (Titel, Schlussort). Akt II beginnt mit der Gildenwahl. |
| (alt) Hintergrundbilder Kapitel 1–2 | **da und eingemessen.** Alle 1280×720, also 1:1 zum Spielrahmen. Fläche, Sperren, Tiefe und jeder Hotspot sind am Bild abgemessen (`tools/EinmessProbe.gd`). |
| **Figur** | **da** — stehend, Lauf links, Lauf rechts, freigestellt. Im Spiel eingebaut, Maßstab aus dem Standbild. |
| Portraits `quentin`, `dolores` | **da**, liegen als `assets/ui/portrait_*.webp`. |
| **NPC-Figuren** (6), **Gegenstands-Sprites** (13), **Portraits** (2) | **alle da und eingesetzt.** Jede Figur ist an ihrem Ort eingemessen, die Gegenstände stehen in der Inventarleiste. |
| **Laufzyklus des Helden** | behelfsmaessig. Aus den zwei Gehbildern macht die Engine vier Phasen (das rechte gespiegelt ergibt den anderen Schritt nach links). Es fehlt die Durchgangsphase, in der die Beine beieinander stehen. Fertiger Prompt: `docs/PROMPTS_LAUFZYKLUS.md` -- zusaetzliche Dateien werden automatisch genommen, der Spiegeltrick schaltet sich dann ab. |
| **Symbol und Versionsinfo der .exe** | fehlen. Das setzt `rcedit`, ein Windows-Werkzeug; Godot warnt und exportiert normal weiter. Die .exe trägt bis dahin das Godot-Symbol. |
| **Vordergrund-Freisteller** | fehlen noch. `bild_vorn` ist eingebaut; solange nichts da ist, spart die Lauffläche den angeschnittenen Vordergrund aus. |
| **Vordergrund-Freisteller** | fehlen. `bild_vorn` ist eingebaut; solange nichts da ist, spart die Lauffläche den angeschnittenen Vordergrund aus und kostet Bildfläche. |
| (alt) Hintergrundbilder | ~~fehlen.~~ Das Spiel läuft mit gezeichneten Platzhaltern. Rezeptur in `docs/ABENTEUER.md` §6. **Der ElevenLabs-Verbinder darf zur Zeit keine Bilder erzeugen** („requires additional permissions") — in den Verbinder-Einstellungen auf claude.ai neu verbinden. |
| **Figurengrafik** | fehlt. Dreiviertelansicht, Lauf links/rechts, ~210 px, durchsichtiger Grund. Solange: Silhouette mit Hut. |
| Portraits `quentin`, `dolores` | fehlen (`held`, `mabel`, `silas`, `doc` sind da) |
| Kapitel 2 | Orte und Rätsel stehen teilweise (`vorschacht`), Schlussszene fehlt |
| Kapitel 3–12 | nur Gerüst in `KapitelDaten.gd` (Titel, Schlussort) |
| Vertonung der neuen Zeilen | `python3 docs/build_spiel_stimmen.py` + `azure_tts.py --spiel`; braucht den Azure-Schlüssel |
| Alte Stollen-Fehler (Inventar, „Stollen verlassen" stürzt ab) | betreffen die **Action-Fassung**. Im Abenteuer gibt es diesen Bildschirm nicht mehr. |
| `tools/Durchlauf.gd` | parst nicht (verweist auf Quest `q_stollen`, die es nicht gibt) — bestand schon vorher |

---

> **Eine Korrektur an mir selbst:** In der ersten Fassung dieser Liste stand, die Porträts von
> Mabel, Silas und Doc erschienen in keinem Gespräch. Das war falsch — `DialogBox.show_line()`
> lädt seit Langem `portrait_<giver>`, und sie erscheinen. Nachgesehen statt behauptet ist auch
> beim Aufschreiben die Regel.

---

## 1 · Braucht dich — ich komme hier nicht weiter

| Was | Warum ich es nicht kann | Was du tun müsstest |
| :-- | :-- | :-- |
| **7 Sprachzeilen fehlen** — Silas' zwei Grubenstahl-Sätze (der Text hat sich geändert, also auch der Dateiname) und Wandas fünf | Der Azure-Schlüssel ist dein Passwort und gehört nicht in dieses Repository | `python3 docs/azure_tts.py --spiel`, dann `godot --headless --path godot --editor --quit`. Rendert nur die fehlenden, halbe Minute |
| **Wandas Stimme ist geraten** | Ich habe `de-DE-TanjaNeural` gesetzt, ohne sie je gehört zu haben | Einmal anhören. Passt sie nicht: `STIMMEN` in `docs/build_spiel_stimmen.py`, dann `--rolle wanda --neu` |
| **`npc_wanda.glb` fehlt** — Wanda ist im Spiel eine **graue Kapsel** | Ich kann keine Modelle erzeugen | Prompt steht in `docs/PROMPTS_GEBAEUDE.md`-Machart; Maß 1,7 m |
| **Vier Waffenmodelle** (`gatling`, `voltgun`, `saeure`, `brenner`) | dito | `docs/ASSETS_OFFEN.md`, Priorität 1 |
| **Zwei Gegner** (`klaeffer` 0,8 m, `goliath` 4,0 m) und **`bolzen`** (Blechhund) | dito | `docs/PROMPTS_GEGNER.md` |
| **`chest_boss.glb`** — die Beutekammer sieht aus wie eine gewöhnliche Truhe | dito | `docs/ASSETS_OFFEN.md`, ganz unten |
| **Zwei gelieferte Modelle ohne Rolle** (`figur_ohne_namen`, `figur_mit_animationen`) | Das ist eine Design-Entscheidung, keine technische | Sag, was sie sein sollen — beide sind 1,8 m und animiert |

---

## 2 · Von mir, noch nicht gemacht

> **Das Größte zuerst: Es gibt zwei Oberflächen, und das ist die Ursache, nicht das Symptom.**
>
> „warum ist das nicht das genau gleiche hud wie oben??? das sollte doch universell das gleiche
> sein." — Richtig, und genau daran hängen die meisten Stollen-Meldungen.
>
> `OverworldView` baut seine Oberfläche selbst (rund 400 Zeilen: Balken, Kopfzeile, Minikarte,
> Portrait/Rucksack, Aktionsleiste, Schussknopf mit Trabanten, Zoomknöpfe, Sprechtafel).
> `DungeonView` baut seine eigene — und hatte davon **zwei** Elemente: Knüppel und Abzug.
>
> Jede meiner Reparaturen im Stollen war deshalb ein **Nachbau** dessen, was oben längst
> existiert: erst der Aktionsknopf, dann der Lebensbalken, jetzt der Rucksack-Knopf. Das ist
> dreimal dieselbe Arbeit und dreimal eine neue Stelle, an der etwas fehlen kann. Der nächste
> Wunsch („zeig die Uhrzeit auch unten") wäre der vierte Nachbau.
>
> **Richtig wäre eine Klasse `GameHud`**, die beide Ansichten einhängen — mit Schaltern dafür,
> was der Stollen nicht braucht (Weltkarte, Tageszeit). Dann ist die Oberfläche einmal gebaut,
> einmal getestet und überall gleich. Das ist kein Nachmittag: Es sind zwei große Dateien, und
> die Oberfläche hängt an Dutzenden Feldern von `OverworldView`.
>
> Ich habe es **nicht** angefangen, statt es halb zu tun — ein halb umgezogenes HUD wäre
> schlimmer als zwei ganze. Sag Bescheid, wenn ich damit anfangen soll; es ist die eine
> Änderung, die die Stollen-Meldungen dauerhaft beendet.

| Was | Wo es klemmt |
| :-- | :-- |
| **Fünf Sinnbilder liegen weiter ungenutzt**: `icon_hp`, `icon_xp`, `icon_ammo`, `icon_map`, `icon_backpack`. Gold, Uhr, Auftrag und Trank benutzen ihres jetzt | Bei Leben und Erfahrung habe ich es bewusst gelassen — du wolltest **weniger** in der Kopfzeile, und die Balken sagen es schon. Karte und Rucksack haben ihren Knopf bereits (Minikarte und Porträt) |
| **Der Hund fehlt noch** — das Begleiter-System steht, er braucht nur ein Modell und eine Zeile | Eintrag in `OverworldView.BEGLEITER` (auskommentiert vorhanden) plus `dog.glb`. Rufen, Absetzen auf freiem Grund und Wiederkehr nach dem Tod gelten dann automatisch |
| **Statusmarken** (⚡ Kurzschluss, ☣ Ätzung, ‼ Panzerung durch, ☢ Strahlung) sind Schriftzeichen | ein Bild liest sich schneller als ein Zeichen; Dateien dafür gibt es noch nicht |
| **Praxis und Waffenlager sind Hütten mit Schild**, keine eigenen Modelle | passt fürs Erste, siehe oben unter „braucht dich" |

---

## 2b · Blender über MCP — das habe ich fallen lassen

Ganz am Anfang: „Ich bekomme gerade die Connection mit Blender und Claude nicht hin." / „Über
mcp". Darauf ist nie eine Antwort gekommen, und ich habe es nicht wieder aufgegriffen. Das
gehört zu dem, was du meinst.

Ich kann von hier aus keine MCP-Verbindung zu deinem Blender aufbauen — ich laufe in einem
Container ohne Zugriff auf deinen Rechner. Was ich tun kann: die Einrichtung Klick für Klick
aufschreiben (`blender-mcp` installieren, Add-on aktivieren, Server starten, in Claude Desktop
eintragen), so wie bei Azure und Android. Sag, ob du das willst — dann schreibe ich es.

---

## 3 · Auf Eis, auf deinen Wunsch

* **Hörspiel** — „Das Hörspiel machen wir erst mal nicht weiter. Einfach nur Vertonung des
  Spiels." Die Werkzeuge (`build_hoerspiel_*.py`) bleiben liegen, sie kosten nichts.
* **Hörbuch-PDF** — fertig, liegt als `docs/RUST_AND_LEAD_Hoerbuch.pdf`.

---

## 4 · Erledigt, damit klar ist, was nicht mehr offen ist

Enge Gassen im Ort zugemauert (die Ursache für „bleibt man hängen") · Stollen (Schießen, Ausgang, Animationen, Grubenlampen) · Fähigkeitspunkte beim Aufstieg, auch
rückwirkend für alte Spielstände · Mabels Auftrag nur noch einmal am Tag · Gegner erwachen und
schießen nur noch so weit, wie man sieht · weniger Gegner, langsamerer Nachschub · ✕ in Rucksack
und Läden · Wandas Waffenlager samt Menü · Stufenanforderung je Fundstück · Tag/Nacht doppelt so
lang, zwei Drittel hell · Kopfzeile aufgeräumt, Lebensbalken dünn · Wirte vor ihren Häusern,
Praxis und Waffenlager gebaut · APK-Anleitung (`docs/ANDROID_EXPORT.md`)
