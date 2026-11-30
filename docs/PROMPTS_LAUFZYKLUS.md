# Prompts: ein richtiger Laufzyklus für den Helden

## Warum das hier liegt

Geliefert waren drei Bilder: `held_stand`, `held_walk_left`, `held_walk_right`. Das sind
**Richtungen, keine Phasen** — beim Laufen stand deshalb ein einziges, eingefrorenes Bild auf
dem Schirm und rutschte über den Boden.

Als Übergang macht die Engine aus den zwei Gehbildern vier: Spiegelt man das rechte, bekommt
man eine nach links gehende Figur im *anderen* Schritt. Zwei Kontaktphasen je Richtung lesen
sich als Gehen — aber es fehlt die **Durchgangsphase**, in der die Beine beieinander stehen
und der Körper am höchsten ist. Ohne sie wirkt der Gang steif, weil der Held zwischen zwei
Grätschen hin- und herspringt, statt durch die Mitte zu gehen.

## Was die Engine erwartet

Sie sucht `held_walk_left.webp`, dann `held_walk_left_2.webp`, `_3`, `_4` … bis keine mehr
da ist, und dasselbe für `held_walk_right`. **Sobald mehr als ein Bild je Richtung liegt,
schaltet sich der Spiegeltrick von selbst ab** und es werden nur noch die echten Phasen
gespielt. Es ist also nichts umzustellen: Dateien hinlegen genügt.

Vier Phasen je Richtung reichen für einen sauberen Zyklus:

| Datei | Phase |
| :-- | :-- |
| `held_walk_left.webp` | Kontakt — linkes Bein vorn aufgesetzt, rechtes hinten gestreckt |
| `held_walk_left_2.webp` | **Durchgang** — Beine beieinander, Standbein gestreckt, Körper am höchsten |
| `held_walk_left_3.webp` | Kontakt — rechtes Bein vorn, linkes hinten (Spiegelbild von Phase 1 *in der Pose*, nicht im Bild) |
| `held_walk_left_4.webp` | **Durchgang** — Beine beieinander, anderes Standbein |

Dasselbe mit `held_walk_right`.

---

## Der Prompt für ChatGPT

> Ich brauche einen Laufzyklus für eine Spielfigur aus einem Point-and-Click-Adventure im
> Stil von *Baphomets Fluch*: gemalte Figur, freigestellt, Seitenansicht.
>
> **Die Figur:** Ein Revolvermann in einem langen, abgetragenen braunen Ledermantel,
> breitkrempiger Hut, Stiefel, kurzer Bart. Sein **rechter Unterarm ist eine Prothese aus
> poliertem Messing und Stahl** mit sichtbaren Gelenken und einer kleinen Glasröhre — das ist
> sein Erkennungszeichen und muss in **jedem** Bild gleich aussehen. Steampunk-Western,
> staubig, Farben in warmem Rost und Sand (von sehr dunklem Braun `#090201` bis hellem Sand
> `#e2bf91`), kein Blau, kein Grün, kein Grau.
>
> **Was ich brauche:** Acht Einzelbilder eines Gehzyklus, vier nach **links** gehend und vier
> nach **rechts** gehend, exakte Seitenansicht (reines Profil, kein Dreiviertel).
>
> Die vier Phasen je Richtung, in dieser Reihenfolge:
> 1. **Kontakt** — vorderer Fuß setzt mit der Ferse auf, hinteres Bein gestreckt, Mantel
>    schwingt nach hinten
> 2. **Durchgang** — Beine beieinander, Standbein durchgedrückt, Körper am höchsten Punkt,
>    Mantel hängt fast senkrecht
> 3. **Kontakt** — wie 1, aber mit dem **anderen** Bein vorn
> 4. **Durchgang** — wie 2, auf dem anderen Standbein
>
> **Technisch, und das ist das Wichtigste:**
> - Jedes Bild **einzeln** als PNG mit **echtem transparentem Hintergrund** (Alphakanal),
>   kein Weiß, kein Schachbrett, kein Magenta.
> - **Gleiche Bildhöhe und gleiche Figurhöhe in allen acht Bildern.** Die Figur muss in jedem
>   Bild gleich groß sein und auf derselben Grundlinie stehen — der tiefste Punkt der Stiefel
>   liegt in jedem Bild auf derselben Pixelzeile, ganz unten am Bildrand, ohne Rand darunter.
>   Wenn das nicht stimmt, zuckt die Figur beim Laufen.
> - Die Figur **waagerecht mittig**, und links und rechts nur so viel Platz, wie der weiteste
>   Schritt braucht.
> - Keine Schatten auf dem Boden, keinen Untergrund mitmalen — das macht das Spiel selbst.
> - Höhe ungefähr 500 Pixel.
>
> **Dateinamen, genau so:**
> ```
> held_walk_left.webp      held_walk_right.webp
> held_walk_left_2.webp    held_walk_right_2.webp
> held_walk_left_3.webp    held_walk_right_3.webp
> held_walk_left_4.webp    held_walk_right_4.webp
> ```
> (PNG ist in Ordnung, die Umwandlung mache ich — behalte dann nur die Namen bei und ersetze
> `.webp` durch `.png`.)
>
> **Zum Schluss:** Pack alle acht Dateien in ein einziges **ZIP-Archiv** mit dem Namen
> `held_laufzyklus.zip`, mit genau diesen Dateinamen und ohne Unterordner, und gib mir dieses
> Archiv zum Herunterladen. Einzelne Bilder nacheinander nützen mir nichts.

---

## Wenn das Archiv da ist

```bash
# entpacken, nach webp wandeln (verlustfrei -- harte Alphakanten schmieren sonst)
for f in held_walk_*.png; do
  ffmpeg -loglevel error -i "$f" -c:v libwebp -lossless 1 -compression_level 6 \
    "godot/assets/figuren/${f%.png}.webp"
done
godot --headless --path godot --editor --quit          # importieren
godot --headless --path godot res://tools/SpielProbe.tscn   # prueft den Zyklus nach
```

Die SpielProbe misst den Gang nach: wie viele Haltungen, wie viele Wechsel je Strecke, und ob
die Figur beim Losgehen in der Höhe springt. Steht dort `2 Haltungen`, lag noch der
Spiegeltrick an; mit dem vollen Satz müssen es `4` sein.
