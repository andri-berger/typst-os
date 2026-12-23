#import "../template/bauhaus.typ": *

= Browsers

#programm("firefox · chromium",
  paket: "firefox · chromium",
  konfig: "modules/browsers.nix",
  doku: "built in",
  art: "Web browsers",
)[
  Both share almost all keys. Zoom keys as on the Swiss layout.
]

=== Keys

#tasten(
  "Ctrl+l", [Address bar (type a search or an address).],
  "Ctrl+t | Ctrl+w", [New tab / close tab.],
  "Ctrl+Shift+t", [Reopen the last closed tab.],
  "Ctrl+Tab | Ctrl+Shift+Tab", [Next / previous tab.],
  "Ctrl+1…8 | Ctrl+9", [Tab 1 … 8 / last tab.],
  "Alt+Left | Alt+Right", [Back / forward.],
  "Ctrl+f || Enter | Shift+Enter", [Find on page, next / previous hit.],
  "Ctrl+r | F5", [Reload.],
  "Ctrl+Shift+0 | Ctrl+- | Ctrl+0", [Zoom in / out / reset.],
  "Space | Shift+Space || Home | End", [Page down / up, top / bottom.],
  "Ctrl+d", [Bookmark the page.],
  "Ctrl+h", [History.],
  "F11", [Full screen.],
  "Ctrl+Shift+p | Ctrl+Shift+n", [Private window (Firefox / Chromium).],
)

#programm("vimium",
  paket: "browser extension",
  konfig: "modules/browsers.nix",
  doku: "? in the browser",
  art: "Keyboard browsing",
)[
  Installed in both browsers by policy. Vim keys for the web.
]

=== Keys

#tasten(
  "j | k || d | u", [Scroll down / up, half a page down / up.],
  "g g | G", [Top / bottom.],
  "f | F", [Show link labels; type one to open it here / in a new tab.],
  "H | L", [Back / forward.],
  "J | K", [Previous / next tab.],
  "t | x | X", [New tab / close tab / reopen closed tab.],
  "o | O", [Open an address or bookmark here / in a new tab.],
  "T", [Search open tabs.],
  "/ || n | N", [Find on page, next / previous hit.],
  "y y", [Copy the page address.],
  "g i", [Jump into the first text field.],
  "r", [Reload.],
  "?", [All Vimium keys.],
  "Esc", [Leave a Vimium mode.],
)
