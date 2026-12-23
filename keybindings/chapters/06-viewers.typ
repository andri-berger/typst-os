#import "../template/bauhaus.typ": *

= Viewers

PDF, images, video and audio — the programs yazi opens files with.

#programm("zathura",
  paket: "zathura",
  konfig: "modules/viewers.nix",
  doku: "zathura(1)",
  art: "PDF",
)[
  My configuration only changes the scroll step (50) and zoom step (10 %); colours come from
  Stylix. The keys are the defaults.
]

=== Keys

#tasten(
  "j | k || h | l", [Scroll down / up, left / right.],
  "J | K", [Next / previous page.],
  "g g | G || 12 G", [First / last page, page 12.],
  "Ctrl+d | Ctrl+u", [Half a screen down / up.],
  "Tab", [Table of contents (the PDF's headings; #kombi("Enter") jumps).],
  "/ | ? || n | N", [Search forward / backward, next / previous hit.],
  "Plus | - | =", [Zoom in / out / back to original.],
  "a | s", [Fit the whole page / the page width.],
  "d", [Two pages side by side.],
  "r", [Rotate.],
  "Ctrl+r", [Dark mode (recolour) on / off.],
  "m x | ' x", [Set mark x / jump to it.],
  "f", [Follow a link by number.],
  "R | q", [Reload / quit.],
)

#programm("swayimg",
  paket: "swayimg",
  konfig: "modules/viewers.nix",
  doku: "swayimg(1)",
  art: "Images",
)[
  Installed without a configuration, so it runs with its defaults.
]

=== Keys

#tasten(
  "PgDn | PgUp", [Next / previous image.],
  "Plus | -", [Zoom in / out (also #kombi("Ctrl") + mouse wheel).],
  "Left", [Move the image (all arrows, or drag with the mouse).],
  "Backspace", [Reset zoom and position.],
  "[ | ] || m", [Rotate left / right, flip.],
  "f | s | t", [Full screen / slideshow / info overlay.],
  "Enter", [Switch to the thumbnail gallery (arrows, #kombi("Enter") opens).],
  "Esc", [Quit.],
)

#programm("mpv",
  paket: "mpv",
  konfig: "modules/viewers.nix",
  doku: "mpv(1)",
  art: "Video & audio",
)[
  My configuration only styles the on-screen display; the keys are the defaults.
]

=== Keys

#tasten(
  "Space | p", [Pause / play.],
  "Left | Right", [5 seconds back / forward.],
  "Down | Up", [1 minute back / forward.],
  "[ | ]", [Slower / faster (#kombi("Backspace") resets).],
  "9 | 0 || m", [Volume down / up, mute.],
  "f", [Full screen.],
  "s", [Screenshot.],
  "j | v", [Next subtitle track / subtitles on-off.],
  "o", [Show progress and time.],
  "q | Q", [Quit / quit and remember the position.],
)
