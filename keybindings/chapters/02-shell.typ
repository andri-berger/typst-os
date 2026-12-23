#import "../template/bauhaus.typ": *

= Shell

zsh with zoxide, fzf, eza, bat and ripgrep — mostly short commands rather than keys.

#programm("zsh",
  paket: "zsh",
  konfig: "modules/cli.nix · modules/yazi.nix",
  doku: "zshzle(1)",
  art: "Shell",
)[
  Home Manager hooks zoxide, fzf, eza and the `y` function for yazi into the shell. eza also
  replaces `ls` (aliases `ls`, `ll`, `la`, `lt`).
]

=== Commands

#befehle(
  `y`, [Open yazi; when you quit, the shell is in the folder you ended in.],
  `z name`, [Jump to the most-used folder matching "name" (zoxide).],
  `zi name`, [Pick from all matching folders in a list (zoxide + fzf).],
  `z -`, [Back to the previous folder.],
  `eza -l --git`, [List files with details and Git status.],
  `eza --tree -L 2`, [Folder tree, two levels deep.],
  `rg word`, [Search "word" in all files below this folder (ripgrep).],
  `rg -i word -t typ`, [Case-insensitive, only in `.typ` files.],
  `bat file`, [Show a file with syntax colours and line numbers (no pager).],
  `fzf`, [Pick a file from everything below this folder.],
  [`vu` · `vd`], [Volume up / down by 5 %. #custom],
)

=== Keys

#tasten(
  "Ctrl+t", [Pick a file and paste its path (fzf).],
  "Alt+c", [Jump into a folder (fzf).],
  "Ctrl+r", [Search the command history (fzf).],
  "Right", [Accept the grey suggestion from history.],
)

#programm("fzf",
  paket: "fzf",
  konfig: "modules/cli.nix",
  doku: "fzf(1)",
  art: "Fuzzy finder",
)[
  Inside any fzf list — also `zi`, #kombi("Ctrl+t"), #kombi("Ctrl+r") and #kombi("Alt+c").
]

=== Keys

#tasten(
  "Up | Down || Ctrl+p | Ctrl+n", [Move up / down.],
  "Tab", [Mark several entries.],
  "Enter", [Accept.],
  "Esc", [Cancel.],
)
