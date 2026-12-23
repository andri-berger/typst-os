#import "../template/bauhaus.typ": *

= Terminal

#programm("ghostty",
  paket: "ghostty",
  konfig: "modules/viewers.nix",
  doku: "ghostty +list-keybinds",
  art: "Terminal",
)[
  Ghostty's defaults plus two own bindings to scroll line by line.
]

=== Keys

==== Text
#tasten(
  "Ctrl+Shift+c | Ctrl+Shift+v", [Copy / paste.],
  "Shift+Insert", [Paste the mouse selection.],
  "Ctrl+Shift+a", [Select everything.],
  "Ctrl+= | Ctrl+- | Ctrl+0", [Text bigger / smaller / reset.],
  "Ctrl+Shift+f || Esc", [Search the scrollback, end the search.],
)

#hinweis[On the Swiss layout `=` sits on #kombi("Shift+0"). The former own binding
#kombi("Ctrl+Shift+0") for zooming in is no longer in the configuration.]

==== Scrolling
#tasten(
  "Ctrl+Shift+k | Ctrl+Shift+j", [One line up / down. #custom],
  "Shift+PgUp | Shift+PgDn", [One page up / down.],
  "Shift+Home | Shift+End", [To the top / bottom.],
)

==== Tabs & splits
#tasten(
  "Ctrl+Shift+t | Ctrl+Shift+w", [New tab / close tab.],
  "Ctrl+Tab | Ctrl+Shift+Tab", [Next / previous tab.],
  "Alt+1…8 | Alt+9", [Tab 1 … 8 / last tab.],
  "Ctrl+Shift+PgUp | Ctrl+Shift+PgDn", [Move the tab left / right.],
  "Ctrl+Shift+o | Ctrl+Shift+e", [Split right / split down.],
  "Ctrl+Alt+Left", [Go to the split in that direction (all arrows).],
  "Super+Ctrl+Shift+Left", [Resize the split (all arrows).],
  "Ctrl+Shift+Enter", [Zoom the current split (toggle).],
)

==== Window
#tasten(
  "Ctrl+Enter", [Full screen.],
  "Ctrl+Shift+n", [New window.],
  "Ctrl+Shift+p", [Command palette (search all actions).],
  "Ctrl+, | Ctrl+Shift+,", [Open the config / reload it.],
  "Ctrl+Shift+q", [Quit Ghostty.],
)
