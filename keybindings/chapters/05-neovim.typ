#import "../template/bauhaus.typ": *

= Neovim

Writing Typst in Neovim: moving, editing, numbered paragraphs with references, search and
the live preview. The leader key is #kombi("Space").

#programm("motions",
  paket: "neovim",
  konfig: "modules/nvim/lua/typst-nummern.lua",
  doku: ":help motion.txt",
  art: "Moving the cursor",
)[
  The built-in motions plus paragraph and heading jumps for Typst files.
]

=== Keys

#tasten(
  "h | l", [One character left / right.],
  "j | k", [Next / previous line.],
  "g j | g k", [Next / previous #emph[screen] line inside a long wrapped paragraph line.],
  "g g | G", [First / last line of the file.],
  "0 | $", [Line start / line end.],
  "w | b || W | B", [Next / previous word; with capitals a "word" is everything up to the next space.],
  ") | (", [Start of next / previous sentence.],
  "} | {", [Next / previous paragraph (its first line). #custom],
  "Ctrl+ä | Ctrl+ö", [The same as #kombi("}") / #kombi("{"), without AltGr. #custom],
  "12 Enter | 12 g h", [Paragraph 12 (plain #kombi("Enter") still moves one line down). #custom],
  "] ] | [ [", [Next / previous heading. #custom],
  "Space h", [Search all headings in a list. #custom],
  "Ctrl+o | Ctrl+i", [Back to where you were before a jump / forward again.],
)

#programm("editing",
  paket: "neovim",
  konfig: "modules/nvim/lua/keymaps.lua",
  doku: ":help change.txt",
  art: "Typing & changing",
)[
  Entering text, pasting, undoing and moving lines or whole paragraphs.
]

=== Keys

#tasten(
  "i | a", [Type before / after the cursor.],
  "I | A", [Type at the start / end of the line.],
  "o | O", [New line below / above and type.],
  "p | P", [Paste after / before the cursor.],
  "u | U", [Undo / redo. #custom],
  "Alt+j | Alt+k", [Move the line (or selection) down / up. #custom],
  "Alt+ä | Alt+ö", [Move the paragraph down / up. #custom],
  "Esc", [Clear the search highlight. #custom],
)

#programm("text objects",
  paket: "neovim",
  konfig: "built in",
  doku: ":help text-objects",
  art: "Operator + object",
)[
  An operator (delete, yank, change, select) combined with an object. #kombi("i") means
  #emph[inner] (without spaces), #kombi("a") #emph[around] (with them).
]

=== Keys

#tabelle(("Delete", "Yank", "Change", "Select", "Object"),
  `x`, `yl`, `r x`, `v`, [character],
  `diw`, `yiw`, `ciw`, `viw`, [word],
  `daw`, `yaw`, `caw`, `vaw`, [word with space],
  `dis`, `yis`, `cis`, `vis`, [sentence],
  `das`, `yas`, `cas`, `vas`, [sentence with space],
  `dip`, `yip`, `cip`, `vip`, [paragraph],
  `dap`, `yap`, `cap`, `vap`, [paragraph with blank line],
  `dd`, `yy`, `cc`, `V`, [line],
)

#programm("references",
  paket: "neovim",
  konfig: "modules/nvim/lua/typst-verweise.lua",
  doku: "own module",
  art: "Numbered paragraphs",
)[
  Paragraphs carry numbers; references point to a paragraph by its number. Anchors and
  references are hidden in the text.
]

=== Keys

#tasten(
  "g d", [On a reference: jump to its target paragraph. #custom],
  "g d", [On a target: jump back to the origin; with several origins, opens a list. #custom],
  "2 g d", [On a target: jump to the second origin. #custom],
  "Space b", [List all references to this paragraph (backlinks). #custom],
  "Space r", [Insert a reference at the cursor; asks for the paragraph number. #custom],
  "Space n", [Show / hide the paragraph numbers. #custom],
)

#programm("search",
  paket: "flash.nvim · fzf-lua",
  konfig: "modules/nvim/lua/plugins/",
  doku: ":help flash.nvim · :help fzf-lua",
  art: "Jumping & finding",
)[
  flash jumps to anything visible on screen; fzf-lua finds files and text in the project.
]

=== Keys

#tasten(
  "s", [Type 1–2 letters of the target, then the label letter shown on it.],
  "S", [Select a Tree-sitter node (heading, block, …) by label.],
  "Space f f | Space f r", [Find a file / a recently opened file. #custom],
  "Space f g", [Search text in all files. #custom],
  "Space f b | Space f h", [Open buffers / help pages. #custom],
  "Space f R", [Reopen the last search where you left it. #custom],
)

#programm("tools",
  paket: "yazi.nvim · snacks.nvim · undotree",
  konfig: "modules/nvim/lua/",
  doku: ":help yazi.nvim",
  art: "Helpers",
)[
  File manager, focus mode and the undo history, all inside Neovim.
]

=== Keys

#tasten(
  "Space -", [Open yazi at the current file. #custom],
  "Space c w", [Open yazi in Neovim's working folder. #custom],
  "Ctrl+Up", [Resume the last yazi session. #custom],
  "Space z | Space Z", [Dim everything except the current paragraph / undim. #custom],
  "Space u", [Open the undo tree. #custom],
)

#programm("preview",
  paket: "typst-preview.nvim · tinymist",
  konfig: "modules/nvim/lua/options.lua",
  doku: ":help typst-preview",
  art: "Live preview",
)[
  Opens by itself with a Typst file, in its own Firefox window next to Neovim, and follows the
  cursor line.
]

=== Keys

#tasten(
  "Space v", [Open / close the preview (v = view). #custom],
  "Space p", [Scroll the preview to the cursor. #custom],
)

==== In the preview window
#tasten(
  "t", [Switch between dark (inverted) and original colours.],
  "Ctrl+= | Ctrl+-", [Zoom in / out.],
)
