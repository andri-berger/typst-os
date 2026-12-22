#import "template/bauhaus.typ": *

#show: dossier.with(
  titel: "NixOS Guide",
  untertitel: [My own configuration, option by option — declarative, from the API reference.],
  autor: "Your Name",
  version: "0.1",
)

#inhalt()
#lesehilfe()

#include "chapters/01-flake.typ"
#include "chapters/02-system.typ"
#include "chapters/03-users.typ"
#include "chapters/04-services.typ"
#include "chapters/05-hardware.typ"
#include "chapters/06-appearance.typ"
#include "chapters/07-mango.typ"
#include "chapters/08-shell.typ"
#include "chapters/09-terminal.typ"
#include "chapters/10-neovim.typ"
#include "chapters/11-browsers.typ"
#include "chapters/12-backup.typ"
#include "chapters/13-extensions.typ"
