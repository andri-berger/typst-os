#import "../template/bauhaus.typ": *

= Flake & Struktur

Ein Repository, zwei Rechner. Der Flake legt die Eingaben fest und erzeugt für jeden Host
eine NixOS-Konfiguration; die Module sind nach Zuständigkeit getrennt.

#programm("flake",
  paket: "nix (Flakes)",
  konfig: "flake.nix",
  doku: "nix3-flake(1)",
  art: "Einstiegspunkt",
)[
  `flake.nix` beschreibt Eingaben (Abhängigkeiten mit fester Version in `flake.lock`) und
  Ausgaben. Ausgegeben werden zwei `nixosConfigurations` und ein Formatierer.
]

=== Deklarativ

#konfig("flake.nix", marke: "Flake")[```nix
inputs = {
  nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  home-manager = {
    url = "github:nix-community/home-manager/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  agenix = { url = "github:ryantm/agenix"; inputs.nixpkgs.follows = "nixpkgs"; };
  stylix = {
    url = "github:nix-community/stylix/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  # Only for its Home Manager module; the compositor itself comes from nixpkgs.
  mango = { url = "github:mangowm/mango"; inputs.nixpkgs.follows = "nixpkgs"; };
};

outputs = { self, nixpkgs, ... }@inputs:
  let
    mkHost = hostname: nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs hostname; };
      modules = [ ./hosts/${hostname} ];
    };
  in {
    nixosConfigurations = {
      thinkpad = mkHost "thinkpad";
      thinktop = mkHost "thinktop";
    };
    formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
  };
```]

=== Optionen

#optionen(
  ("inputs.<name>.url", "Flake-Referenz", none,
    [Quelle der Eingabe, z. B. `github:besitzer/repo/zweig`. Die genaue Revision steht in `flake.lock`.],
    [`nix flake metadata` · `nix flake update`]),
  ("inputs.<name>.inputs.nixpkgs.follows", "Eingabepfad", none,
    [Ersetzt das nixpkgs der Eingabe durch das eigene — eine einzige nixpkgs-Version im ganzen System.],
    "nix flake metadata"),
  ("nixosConfigurations.<host>", "NixOS-System", none,
    [Ergebnis von `lib.nixosSystem`; Ziel von `--flake .#<host>`.],
    "nixos-rebuild switch --flake .#thinkpad"),
  ("specialArgs", "attrs", none,
    [Zusätzliche Modulargumente; hier `inputs` und `hostname` für alle Module.],
    "nixos-rebuild --flake"),
  ("formatter.<system>", "Paket", none,
    [Formatierer für `nix fmt`; hier nixfmt.],
    "nix fmt"),
)

#programm("Repository",
  paket: "git",
  konfig: "hosts/ · modules/ · secrets/",
  doku: "README.md",
  art: "Modulaufteilung",
)[
  Jeder Host importiert gemeinsame Teile (`hosts/default.nix`, `user.nix`, `services.nix`)
  und die Module, die er braucht. Home-Manager-Module werden über `home-manager.users`
  geladen.
]

=== Deklarativ

#tabelle(("Datei", "Ebene", "Inhalt", "Kapitel"),
  `hosts/default.nix`, [NixOS], [Boot, Nix, Garbage Collection, Auto-Upgrade, systemd, Locale], [Nix & System],
  `hosts/user.nix`, [NixOS], [Benutzer, Home Manager, zsh als Login-Shell], [Benutzer],
  `hosts/services.nix`, [NixOS + HM], [NetworkManager, PipeWire, keyd, udiskie], [Dienste],
  `hosts/thinkpad/`, [NixOS + HM], [Laptop: Energie, Deckel, Akku, Bluetooth, Monitore], [Hardware],
  `hosts/thinktop/`, [NixOS + HM], [Desktop: Kernelparameter, Monitore, Tags], [Hardware],
  `modules/theme.nix`, [NixOS], [Stylix, Schriften, Alias „Terminal“], [Erscheinungsbild],
  `modules/mango.nix`, [NixOS + HM], [Mango, greetd, swaylock, mako, Tastenbelegung], [Mango],
  `modules/cli.nix`, [HM], [zsh, starship, git, ripgrep, bat, eza, zoxide, fzf], [Shell],
  `modules/viewers.nix`, [HM], [ghostty, mpv, zathura, swayimg, wpaperd], [Terminal & Medien],
  `modules/yazi.nix`, [HM], [yazi mit Plugins und Öffnern], [Terminal & Medien],
  `modules/neovim.nix`, [HM], [Neovim, Plugins aus Nix, tinymist], [Neovim],
  `modules/browsers.nix`, [NixOS], [Firefox, Chromium, Tor Browser, Claude Code], [Browser],
  `secrets/backup.nix`, [NixOS], [agenix, restic, syncthing], [Backup],
)

#programm("Nix-Bausteine",
  paket: "nixpkgs.lib · pkgs",
  konfig: "lib.* · pkgs.*",
  doku: "nixpkgs-Handbuch",
  art: "Funktionen",
)[
  Keine Optionen, sondern Funktionen aus nixpkgs, die in der Konfiguration eigene Pakete,
  Dateien und Bedingungen erzeugen.
]

=== Optionen

#optionen(
  ("lib.mkIf", "bool → Modul", none,
    [Gilt nur, wenn die Bedingung wahr ist — z. B. Backup erst, wenn beide `.age`-Dateien existieren.], "—"),
  ("lib.mkMerge", "Liste → Modul", none,
    [Fasst mehrere Konfigurationsteile zu einem zusammen (in `secrets/backup.nix`).], "—"),
  ("lib.mkOption", "Optionsdeklaration", none,
    [Definiert eine eigene Option; hier `mango.workspaces` mit Typ, Standard und Beschreibung.],
    "nixos-option mango.workspaces"),
  ("builtins.pathExists", "Pfad → bool", none,
    [Prüft beim Auswerten, ob eine Datei im Repository liegt.], "test -e"),
  ("pkgs.writeShellScript", "Name, Text → Pfad", none,
    [Kleines Shell-Skript im Nix-Store (udiskie-Terminal, Akkuwarnung).], "—"),
  ("pkgs.writeShellApplication", "attrs → Paket", none,
    [Skript mit eigenen Laufzeitabhängigkeiten und shellcheck-Prüfung (`pdf-preview`).], "—"),
  ("pkgs.runCommand", "Name, attrs, Skript → Paket", none,
    [Baut ein Paket per Shell-Befehl (URW-base35-Schriften).], "—"),
  ("pkgs.fetchFromGitHub", "attrs → Quelle", none,
    [Lädt eine Revision von GitHub mit fester Prüfsumme (`hash`).], "nix-prefetch-github"),
  ("pkgs.vimUtils.buildVimPlugin", "attrs → Paket", none,
    [Verpackt ein nicht in nixpkgs enthaltenes Vim-Plugin (scrollfix.nvim).], "—"),
  ("pkgs.linkFarm", "Name, attrs → Pfad", none,
    [Verzeichnis aus Symlinks; hier der Plugin-Ordner für lazy.nvim.], "—"),
)
