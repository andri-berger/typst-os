# typstOs Konfiguration

![Titelseite, Lesehilfe und Kapitel „Nix & System“ des NixOS-Guide](assets/vorschau.png)

**Das ganze System als Beschreibung, nicht als Abfolge von Befehlen.**

Ein Guide zur eigenen NixOS-Konfiguration, gesetzt mit [Typst](https://typst.app). Er hat
nur ein Thema: den **deklarativen** Weg. Keine Befehle, die man sich merken muss, keine
Dotfiles, die man von Hand pflegt. Es zählt allein, was in der Konfiguration steht, denn
`nixos-rebuild switch` stellt genau diesen Zustand her, reproduzierbar auf jedem Rechner.

## Herzstück: deklarativ

Jedes Werkzeug wird über seine NixOS- bzw. Home-Manager-Optionen beschrieben:

- **Was gesetzt ist:** der echte Ausschnitt aus dem Konfigurations-Repository
- **Was es bedeutet:** jede Option mit Typ, Standardwert und Beschreibung aus der API-Referenz
- **Was möglich wäre:** praxisrelevante Optionen, die sich später ergänzen lassen

Die Befehlszeile tritt nur als Verweis auf: Eine Spalte nennt zu jeder Option die passende
CLI bzw. Manpage, damit sich Details mit `--help` oder `man` nachschlagen lassen. Eingestellt
wird trotzdem nur deklarativ.

Gestaltung nach Bauhaus-Prinzipien: Grundformen, strenges Raster, ein Farbspektrum.

## Aufbau eines Eintrags

| Form | Abschnitt | Inhalt |
|---|---|---|
| ● Kreis | **Deklarativ** (Kern) | Auszug aus dem Repository, mit Datei und Ebene (NixOS / Home Manager) im Reiter |
| ▲ Dreieck | **Optionen** | Jede verwendete Option: Typ, Standardwert, Beschreibung aus der Referenz und die passende CLI bzw. Manpage |
| ■ Quadrat | **Erweiterbar** | Praxisrelevante Optionen, die noch nicht gesetzt sind |

Jedes Programm erhält automatisch eine eigene Farbe aus einem Regenbogen mit 10 Ankerfarben,
in Dokumentreihenfolge aufsteigend. Kommen Programme hinzu, wird die Abstufung feiner.

## Bauen

Voraussetzungen: Typst ≥ 0.13 und die Schriften **Inter** und **JetBrains Mono**.

```sh
typst compile --root . guide.typ     # erzeugt guide.pdf
typst watch   --root . guide.typ     # bei jeder Änderung neu setzen
```

Auf NixOS genügt zum Beispiel:

```nix
environment.systemPackages = [ pkgs.typst ];
fonts.packages = with pkgs; [ inter jetbrains-mono ];
```

Oder ohne Installation: `nix shell nixpkgs#typst -c typst compile --root . guide.typ`

## Struktur

```
guide.typ                 Hauptdokument: Titel, Inhalt, Lesehilfe, Kapitel
kapitel/
  01-flake.typ            Flake, Repository-Aufbau, Nix-Bausteine
  02-system.typ           nix, Auto-Upgrade, Bootloader, systemd, SSH, sudo, Locale
  03-benutzer.typ         Benutzerkonto, Home Manager
  04-dienste.typ          NetworkManager, PipeWire, keyd, udiskie
  05-hardware.typ         Grafik, Akku, Deckel, TLP, Bluetooth, Kernel
  06-erscheinungsbild.typ Stylix, Schriften
  07-mango.typ            Mango, greetd, swaylock, mako
  08-shell.typ            zsh, starship, git, ripgrep, bat, eza, zoxide, fzf
  09-terminal.typ         ghostty, yazi, mpv, zathura, swayimg, wpaperd
  10-neovim.typ           Neovim, lazy.nvim aus Nix, Plugins, tinymist
  11-browser.typ          Firefox, Chromium, Tor Browser, Claude Code
  12-backup.typ           agenix, restic, syncthing
  13-ausbau.typ           Module, die noch fehlen (nix-ld, direnv, podman, …)
template/
  bauhaus.typ             Layout, Farben, Bausteine
  bauhaus.tmTheme         Syntaxfarben für Codeblöcke
```

## Einen Eintrag hinzufügen

```typst
#programm("werkzeug",
  paket: "werkzeug",
  konfig: "programs.werkzeug",
  doku: "werkzeug(1)",
  art: "Kategorie",
)[
  Ein Satz: wofür es da ist.
]

=== Deklarativ

#hm(datei: "modules/cli.nix")[```nix
programs.werkzeug.enable = true;
```]

=== Optionen

#optionen(
  ("programs.werkzeug.enable", "bool", "false",
    [Beschreibung aus der Referenz.], "werkzeug --help"),
)

=== Erweiterbar

#optionen(
  ("programs.werkzeug.settings", "attrs", "{ }",
    [Noch nicht gesetzt, aber nützlich.], "werkzeug(5)"),
)
```

Weitere Bausteine im Template: `#nixos[…]` (Systemebene), `#vorschlag[…]` (Beispielcode, der
noch nicht im Repository steht), `#tabelle(…)`, `#hinweis[…]`.

Ein neues Kapitel beginnt mit `= Titel` in einer eigenen Datei unter `kapitel/` und wird in
`guide.typ` per `#include` eingebunden. Inhaltsverzeichnis, Farbspektrum und Daumenregister
aktualisieren sich von selbst.

## Quellen

- [NixOS-Optionen](https://search.nixos.org/options)
- [Home-Manager-Optionen](https://nix-community.github.io/home-manager/options.xhtml)
- Projektdokumentation von [Stylix](https://nix-community.github.io/stylix/),
  [agenix](https://ryantm.github.io/agenix/) und [mango](https://mangowm.github.io)
- READMEs bzw. `:help` der Neovim-Plugins

Optionsnamen wurden gegen die Referenzen geprüft. Die Beschreibungen sind deutsche
Kurzfassungen der Referenztexte.

## Lizenz

[MIT](LICENSE): Template und Inhalt. Die eingebetteten Schriften Inter und JetBrains Mono
stehen unter der SIL Open Font License.
