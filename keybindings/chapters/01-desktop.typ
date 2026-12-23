#import "../template/bauhaus.typ": *

= Desktop

The Mango session: windows, tags, monitors, apps and power — plus the lock screen and
notifications, which are bound in the same file.

#programm("mango",
  paket: "mango",
  konfig: "modules/mango.nix",
  doku: "mangowm.github.io",
  art: "Wayland compositor",
)[
  Tiling layout: one main window on the left, the rest stacked on the right; new windows go to
  the stack. Focus follows the mouse. Every binding below is my own.
]

=== Keys

==== Tags (workspaces)
#tasten(
  "Super+1…0", [Go to tag 1 … 10. #custom],
  "Super+Alt+1…0", [Move the window to tag 1 … 10. #custom],
)

#hinweis[thinktop: tags 1–5 live on the left screen (HDMI-A-1), 6–10 on the right one (HDMI-A-2),
and switching also moves the focus there. thinkpad: every screen has its own tags 1–10.]

==== Windows
#tasten(
  "Super+q", [Close the window. #custom],
  "Super+w", [Maximise the window (toggle). #custom],
  "Super+a | Super+s", [Focus previous / next window. #custom],
  "Super+d | Super+f", [Swap the window with the previous / next one. #custom],
  "Super+e | Super+r", [Cycle the layout: main window left, right, top, centre. #custom],
)

==== Monitors
#tasten(
  "Super+g | Super+h", [Focus the left / right screen. #custom],
  "Super+Shift+g | Super+Shift+h", [Move the window to the left / right screen. #custom],
)

==== Apps
#tasten(
  "Super+y", [Ghostty (terminal). #custom],
  "Super+x", [Firefox. #custom],
  "Super+c", [Chromium. #custom],
  "Super+v", [Tor Browser. #custom],
)

==== Power & tools
#tasten(
  "Super+Shift+9", [Screenshot of the whole screen, saved to the home folder. #custom],
  "Super+Shift+7 | 8 | 0", [My scripts: notifications / timer / redori. #custom],
  "Super+Shift+6", [Suspend. #custom],
  "Super+Shift+3 | 4 | 5", [Hibernate / hybrid sleep / suspend then hibernate. #custom],
  "Super+Shift+1 | 2", [Reboot / power off — no confirmation. #custom],
)

==== Sound & light
#tasten(
  "Super+Up | Super+Down", [Volume up / down in 5 % steps (for keyboards without volume keys). #custom],
  [#taste("Volume up") #taste("Volume down") #taste("Mute")], [As labelled, 5 % steps; also work on the lock screen. #custom],
  [#taste("Mic mute")], [Microphone on / off. #custom],
  [#taste("Brightness up") #taste("Brightness down")], [Screen brighter / darker in 5 % steps. #custom],
)

#programm("swaylock",
  paket: "swaylock",
  konfig: "modules/mango.nix",
  doku: "swaylock(1)",
  art: "Lock screen",
)[
  Replaces hyprlock. Colours from Stylix.
]

=== Keys

#tasten(
  "Super+l", [Lock the screen. #custom],
  "Enter", [On the lock screen: type the password, then unlock.],
  "Esc | Ctrl+u", [Clear the input.],
)

#programm("mako",
  paket: "mako",
  konfig: "modules/mango.nix",
  doku: "makoctl(1)",
  art: "Notifications",
)[
  Notifications appear top right; critical ones stay until dismissed.
]

=== Keys

#tasten(
  "Super+n", [Dismiss the newest notification. #custom],
  "Super+Shift+n", [Bring back the last dismissed one. #custom],
  "Super+b", [Do not disturb on / off. #custom],
)
