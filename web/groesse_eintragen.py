#!/usr/bin/env python3
"""Die Paketgroessen aus dem Web-Export in `spiel.html` eintragen.

Warum ein Skript und kein sed-Einzeiler: `sed "s/'index.pck': [0-9]*/.../"` trifft auch
NULL Ziffern. Es hat deshalb nicht nur die Groesse ersetzt, sondern auch die Teileliste
(`'index.pck':  [...]`) und einen Ausdruck (`'index.pck': GROESSE[...]`) zerschossen --
aus gueltigem JavaScript wurde "Invalid or unexpected token", und die Seite blieb beim
Startknopf stehen, ohne eine Fehlermeldung zu zeigen.

    python3 web/groesse_eintragen.py bauen/web web/spiel.html
"""
import os
import re
import sys


def eintragen(export: str, seite: str) -> None:
    w = os.path.getsize(os.path.join(export, "index.wasm"))
    p = os.path.getsize(os.path.join(export, "index.pck"))
    with open(seite, encoding="utf-8") as f:
        s = f.read()
    neu = ("  var GROESSE = { 'index.wasm': %d, 'index.pck': %d };" % (w, p))
    s2, n = re.subn(r"^  var GROESSE = \{[^}]*\};$", neu, s, count=1, flags=re.M)
    if n != 1:
        sys.exit("Die Zeile mit GROESSE wurde nicht gefunden -- nichts geaendert.")
    with open(seite, "w", encoding="utf-8") as f:
        f.write(s2)
    print("  index.wasm %d Byte, index.pck %d Byte eingetragen" % (w, p))


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("Aufruf: groesse_eintragen.py <bauen/web> <web/spiel.html>")
    eintragen(sys.argv[1], sys.argv[2])
