#import "template/bauhaus.typ": *

#show: dossier.with(
  titel: "Keybindings",
  untertitel: [The keys I use every day — desktop, shell, terminal, editor, viewers, browsers.],
  autor: "Your Name",
  version: "0.1",
)

#inhalt()
#lesehilfe()

#include "chapters/01-desktop.typ"
#include "chapters/02-shell.typ"
#include "chapters/03-terminal.typ"
#include "chapters/04-files.typ"
#include "chapters/05-neovim.typ"
#include "chapters/06-viewers.typ"
#include "chapters/07-browsers.typ"
