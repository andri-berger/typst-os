#import "../template/bauhaus.typ": *

= Files

#programm("yazi",
  paket: "yazi",
  konfig: "modules/yazi.nix",
  doku: "~ in yazi",
  art: "File manager",
)[
  Vim-style keys. Start it with `y` from the shell. PDFs open in zathura, videos in mpv,
  images in swayimg, everything else in Neovim.
]

=== Keys

==== Moving
#tasten(
  "h | l", [Parent folder / open folder or file.],
  "j | k || g g | G", [Down / up, top / bottom.],
  "Ctrl+f | Ctrl+b", [Page down / up.],
  "H | L", [Back / forward in folder history.],
  "J | K", [Scroll the preview.],
  "z | Z", [Jump with fzf / zoxide.],
  "g h | g c | g d", [Go to home / config / downloads.],
)

==== Opening & selecting
#tasten(
  "Enter | O", [Open / choose the program to open with.],
  "Space | v", [Mark the file / start a range selection.],
  "g o | g u", [Open a table with DuckDB / in the DuckDB UI. #custom],
)

==== Changing files
#tasten(
  "y | x | p", [Copy / cut / paste (#kombi("P") overwrites).],
  "d | D", [Move to trash / delete permanently.],
  "a | r", [Create (end with `/` for a folder) / rename.],
  "c c | c f", [Copy the path / the file name.],
)

==== Finding
#tasten(
  ".", [Show / hide hidden files.],
  "f | /", [Filter the list / find in this folder (#kombi("n") / #kombi("N") next / previous).],
  "s | S", [Search file names / file contents below this folder.],
)

==== Tabs & more
#tasten(
  "t t || 1…9 || [ | ]", [New tab, go to tab, previous / next tab.],
  ";", [Run a shell command here.],
  "w", [Running tasks (copying, deleting).],
  "F1 | ~", [Help with all keys.],
  "q | Q", [Quit (with `y` the shell follows) / quit without changing folder.],
)
