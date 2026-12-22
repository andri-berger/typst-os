#import "template/bauhaus.typ": *

#show: dossier.with(
  titel: "NixOS-Guide",
  untertitel: [Die eigene Konfiguration, Option für Option — deklarativ, aus der API-Referenz.],
  autor: "Dein Name",
  version: "0.1",
)

#inhalt()
#lesehilfe()

#include "kapitel/01-flake.typ"
#include "kapitel/02-system.typ"
#include "kapitel/03-benutzer.typ"
#include "kapitel/04-dienste.typ"
#include "kapitel/05-hardware.typ"
#include "kapitel/06-erscheinungsbild.typ"
#include "kapitel/07-mango.typ"
#include "kapitel/08-shell.typ"
#include "kapitel/09-terminal.typ"
#include "kapitel/10-neovim.typ"
#include "kapitel/11-browser.typ"
#include "kapitel/12-backup.typ"
#include "kapitel/13-ausbau.typ"

