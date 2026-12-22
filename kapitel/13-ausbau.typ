#import "../template/bauhaus.typ": *

= Ausbau

Module, die im Repository noch fehlen, im Alltag aber häufig gebraucht werden. Jeder Eintrag
zeigt einen Vorschlag und die Optionen aus der Referenz.

#programm("nix-ld",
  paket: "nix-ld",
  konfig: "programs.nix-ld",
  doku: "github.com/nix-community/nix-ld",
  art: "Fremde Binärdateien",
)[
  Lässt vorkompilierte Linux-Programme laufen, die einen klassischen Dynamic Linker
  erwarten — etwa von Sprachservern, npm-Paketen oder heruntergeladenen Werkzeugen.
]

=== Erweiterbar

#vorschlag(datei: "hosts/default.nix")[```nix
programs.nix-ld.enable = true;
```]

#optionen(
  ("programs.nix-ld.enable", "bool", "false",
    [nix-ld einschalten.], "ldd programm"),
  ("programs.nix-ld.libraries", "Liste von Paketen", "Basisbibliotheken",
    [Bibliotheken, die allen fremden Programmen zur Verfügung stehen.], "—"),
)

#programm("direnv",
  paket: "direnv · nix-direnv",
  konfig: "programs.direnv",
  doku: "direnv(1)",
  art: "Projektumgebungen",
)[
  Lädt beim Betreten eines Projektordners automatisch dessen Nix-Umgebung (`use flake`) —
  Werkzeuge pro Projekt statt global.
]

=== Erweiterbar

#vorschlag(datei: "modules/cli.nix")[```nix
programs.direnv = {
  enable = true;
  nix-direnv.enable = true;
};
```]

#optionen(
  ("programs.direnv.enable (HM)", "bool", "false",
    [direnv installieren und in die Shell einhängen.], "direnv allow"),
  ("programs.direnv.nix-direnv.enable (HM)", "bool", "true",
    [Schnelles, dauerhaftes `use_nix` und `use_flake` (Umgebung wird zwischengespeichert).], "echo 'use flake' > .envrc"),
  ("programs.direnv.enable (NixOS)", "bool", "false",
    [Systemweite Variante; schaltet nix-direnv ebenfalls ein.], "direnv status"),
)

#programm("nix-index",
  paket: "nix-index",
  konfig: "programs.nix-index",
  doku: "nix-locate(1)",
  art: "Paketsuche nach Datei",
)[
  Findet, welches Paket eine Datei oder einen Befehl enthält — auch als Ersatz für
  `command-not-found`, das mit Flakes keine Datenbank hat.
]

=== Erweiterbar

#optionen(
  ("programs.nix-index.enable", "bool", "false",
    [nix-index mit Shell-Hook für unbekannte Befehle.], "nix-locate bin/rg"),
  ("programs.command-not-found.enable", "bool", "wenn Datenbank vorhanden",
    [Bei unbekanntem Befehl das passende Paket nennen (Kanal-basiert).], "—"),
)

#programm("Drucken & Scannen",
  paket: "cups · avahi · sane",
  konfig: "services.printing · services.avahi · hardware.sane",
  doku: "localhost:631",
  art: "Peripherie",
)[
  CUPS mit automatischer Druckererkennung im Netz (mDNS) und Scanner-Unterstützung.
]

=== Erweiterbar

#vorschlag(datei: "hosts/services.nix")[```nix
services.printing.enable = true;
services.avahi = {
  enable = true;
  nssmdns4 = true;
};
hardware.sane.enable = true;   # Benutzer in die Gruppe "scanner"
```]

#optionen(
  ("services.printing.enable", "bool", "false",
    [Druckunterstützung über den CUPS-Daemon.], [`lpstat -p` · `localhost:631`]),
  ("services.printing.drivers", "Liste von Pfaden", "[ ]",
    [Zusätzliche Treiber, z. B. `gutenprint`, `hplip`, `splix`.], "lpinfo -m"),
  ("services.avahi.enable", "bool", "false",
    [Avahi-Daemon für Diensterkennung im lokalen Netz.], "avahi-browse -a"),
  ("services.avahi.nssmdns4", "bool", "false",
    [Namen unter `.local` per mDNS auflösen (IPv4).], "getent hosts drucker.local"),
  ("hardware.sane.enable", "bool", "false",
    [Scanner über SANE; Zugriff für die Gruppe `scanner` (oder `lp`).], "scanimage -L"),
)

#programm("tailscale",
  paket: "tailscale",
  konfig: "services.tailscale",
  doku: "tailscale(1)",
  art: "Privates Netz",
)[
  WireGuard-basiertes Netz zwischen eigenen Geräten — thinkpad und thinktop sind sich
  überall erreichbar, auch für Syncthing und SSH.
]

=== Erweiterbar

#vorschlag(datei: "hosts/services.nix")[```nix
services.tailscale.enable = true;
```]

#optionen(
  ("services.tailscale.enable", "bool", "false",
    [Tailscale-Client-Daemon.], [`tailscale up` · `tailscale status`]),
  ("services.tailscale.useRoutingFeatures", "none | client | server | both", "none",
    [Einstellungen für Subnetz-Router und Exit-Nodes; danach `tailscale up` mit passenden Flags.], "tailscale up --advertise-exit-node"),
)

#programm("podman",
  paket: "podman",
  konfig: "virtualisation.podman",
  doku: "podman(1)",
  art: "Container",
)[
  Container ohne Daemon und ohne Root, kompatibel zur `docker`-Befehlszeile.
]

=== Erweiterbar

#vorschlag(datei: "hosts/default.nix")[```nix
virtualisation.podman = {
  enable = true;
  dockerCompat = true;
};
```]

#optionen(
  ("virtualisation.podman.enable", "bool", "false",
    [Podman, eine Container-Engine ohne Daemon; Ersatz für `docker`.], "podman run --rm -it alpine"),
  ("virtualisation.podman.dockerCompat", "bool", "false",
    [Alias `docker` → `podman`.], "docker ps"),
  ("virtualisation.docker.enable", "bool", "false",
    [Alternative: Docker-Daemon; Mitglieder der Gruppe `docker` steuern ihn.], "docker info"),
)

#programm("flatpak",
  paket: "flatpak",
  konfig: "services.flatpak",
  doku: "flatpak(1)",
  art: "Fremde Programme",
)[
  Für Programme, die es in nixpkgs nicht oder nur veraltet gibt. Benötigt ein Portal
  (`xdg.portal`).
]

=== Erweiterbar

#optionen(
  ("services.flatpak.enable", "bool", "false",
    [Flatpak einschalten.], [`flatpak remote-add --if-not-exists flathub …` · `flatpak install`]),
)

#programm("Schlüssel-Agenten",
  paket: "gnupg · openssh",
  konfig: "programs.gnupg.agent · programs.ssh",
  doku: "gpg-agent(1) · ssh-agent(1)",
  art: "Passphrasen merken",
)[
  Ein Agent hält entsperrte Schlüssel im Speicher, damit `git push` per SSH oder signierte
  Commits nicht jedes Mal nach der Passphrase fragen.
]

=== Erweiterbar

#optionen(
  ("programs.ssh.startAgent", "bool", "false",
    [OpenSSH-Agent bei der Anmeldung starten; Schlüssel mit `ssh-add` hinzufügen.], "ssh-add -l"),
  ("programs.gnupg.agent.enable", "bool", "false",
    [GnuPG-Agent mit Socket-Aktivierung je Sitzung.], "gpg-connect-agent /bye"),
  ("programs.gnupg.agent.enableSSHSupport", "bool", "false",
    [gpg-agent übernimmt auch SSH (setzt `SSH_AUTH_SOCK`) — nicht zusammen mit `startAgent`.], "echo $SSH_AUTH_SOCK"),
  ("programs.ssh.extraConfig", "Zeilen", "\"\"",
    [Text am Anfang der systemweiten `ssh_config`.], "ssh -G host"),
)

#programm("Alltagshelfer",
  paket: "localsend · plocate",
  konfig: "programs.localsend · services.locate",
  doku: "locate(1)",
  art: "Kleinigkeiten",
)[
  Dateien zwischen Geräten im lokalen Netz senden und das ganze Dateisystem blitzschnell
  nach Namen durchsuchen.
]

=== Erweiterbar

#optionen(
  ("programs.localsend.enable", "bool", "false",
    [LocalSend, eine freie AirDrop-Alternative (öffnet die nötigen Ports).], "localsend"),
  ("services.locate.enable", "bool", "false",
    [Datenbank für `locate` regelmäßig aktualisieren.], "locate datei"),
  ("services.locate.package", "Paket", "pkgs.plocate",
    [Implementierung von locate.], "updatedb"),
)
