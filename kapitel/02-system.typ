#import "../template/bauhaus.typ": *

= Nix & System

Alles aus `hosts/default.nix`: was auf jedem Rechner gleich ist — Bootloader, Nix selbst,
Aufräumen, automatische Aktualisierung, systemd und Lokalisierung.

#programm("nix",
  paket: "nix",
  konfig: "nix.*",
  doku: "nix.conf(5)",
  art: "Paketverwaltung",
)[
  Konfiguration des Nix-Daemons: Flakes einschalten, Vertrauen für `wheel`, das nixpkgs des
  Flakes als systemweite Registry sowie wöchentliches Aufräumen und Deduplizieren.
]

=== Deklarativ

#nixos(datei: "hosts/default.nix")[```nix
nix.settings = {
  experimental-features = [ "nix-command" "flakes" ];
  trusted-users = [ "@wheel" ];
};

# Pin the flake's nixpkgs for `nix shell nixpkgs#...` and legacy <nixpkgs>.
nix.registry.nixpkgs.flake = inputs.nixpkgs;
nix.nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];

nix.gc = {
  automatic = true;
  dates = "weekly";
  options = "--delete-older-than 14d";
  persistent = true; # catch up if the machine was off
};
nix.optimise.automatic = true;
```]

=== Optionen

#optionen(
  ("nix.settings", "Freiform-Untermodul", "{ }",
    [Einstellungen für Nix, die direkt als Schlüssel-Wert-Paare in `nix.conf` geschrieben werden.],
    [`nix config show` · `nix.conf(5)`]),
  ("nix.settings.experimental-features", "Liste", none,
    [Schaltet `nix-command` (neue CLI) und `flakes` frei.],
    "nix --extra-experimental-features"),
  ("nix.settings.trusted-users", "Liste", none,
    [Benutzer, die dem Daemon zusätzliche Substituter und Einstellungen übergeben dürfen; `@wheel` = Gruppe.],
    "nix.conf(5) trusted-users"),
  ("nix.registry.<name>.flake", "attrs oder null", "null",
    [Flake, auf den der Registry-Eintrag umgeschrieben wird. `nixpkgs#…` nutzt so dieselbe Revision wie das System.],
    [`nix registry list` · `nix registry pin`]),
  ("nix.nixPath", "Liste", "Kanalpfade",
    [Suchpfad für spitze Klammern wie `<nixpkgs>` (alte Befehle wie `nix-shell -p`).],
    [`NIX_PATH` · `nix-instantiate -I`]),
  ("nix.gc.automatic", "bool", "false",
    [Garbage Collector regelmäßig automatisch ausführen.], "nix-collect-garbage"),
  ("nix.gc.dates", "Zeitangabe", "03:15",
    [Wann aufgeräumt wird; Kalenderereignis im Format von `systemd.time(7)`.], "systemd.time(7)"),
  ("nix.gc.options", "str", "\"\"",
    [Optionen für `nix-collect-garbage` beim automatischen Lauf.],
    "nix-collect-garbage --delete-older-than 14d"),
  ("nix.gc.persistent", "bool", "true",
    [Letzten Lauf speichern und verpasste Läufe nach dem Einschalten nachholen.], "systemd.timer(5) Persistent="),
  ("nix.optimise.automatic", "bool", "false",
    [Den Store-Optimierer (Deduplizieren per Hardlinks) regelmäßig ausführen.], "nix store optimise"),
)

=== Erweiterbar

#optionen(
  ("nix.settings.auto-optimise-store", "bool", "false",
    [Identische Dateien schon beim Bauen per Hardlink zusammenführen — Alternative zum wöchentlichen `nix.optimise`.], "nix store optimise"),
  ("nix.settings.substituters", "Liste", "[ ]",
    [Zusätzliche Binär-Caches; `cache.nixos.org` wird immer ergänzt.], "nix.conf(5) substituters"),
  ("nix.settings.trusted-public-keys", "Liste", "[ ]",
    [Öffentliche Schlüssel, deren Signatur einen Cache-Eintrag gültig macht — passend zu `substituters`.], "nix store verify"),
  ("nix.settings.max-jobs", "int oder auto", "auto",
    [Höchstzahl parallel laufender Builds; `auto` = alle logischen Kerne.], "nix build -j"),
  ("nix.channel.enable", "bool", "true",
    [Stellt `nix-channel` und die Kanaldateien bereit. Bei reinem Flake-Betrieb abschaltbar (`nix.nixPath` ist bereits gesetzt).], "nix-channel --list"),
  ("programs.nh.enable", "bool", "false",
    [nh, ein Nix-Hilfsprogramm: Rebuild mit Diff der Pakete, Aufräumen, Suche.], "nh os switch"),
  ("programs.nh.flake", "str oder null", "null",
    [Setzt `NH_FLAKE`: Standard-Flake für `nh os switch` (z. B. `/home/andriberger/__nixos__`).], "NH_FLAKE"),
  ("programs.nh.clean.enable", "bool", "false",
    [Regelmäßig `nh clean all` ausführen — Ersatz für `nix.gc`, nicht beides zugleich.], "nh clean all"),
  ("programs.nh.clean.extraArgs", "str", "\"\"",
    [Optionen für den automatischen Lauf, z. B. `--keep 5 --keep-since 3d`.], "nh clean all --help"),
)

#programm("system.autoUpgrade",
  paket: "nixos-rebuild",
  konfig: "system.autoUpgrade",
  doku: "nixos-rebuild(8)",
  art: "Automatische Aktualisierung",
)[
  Baut täglich die Konfiguration dieses Hosts direkt von GitHub — mit dem neuesten nixpkgs
  des Zweigs 26.11, ohne `flake.lock` zu verändern und ohne Neustart.
]

=== Deklarativ

#nixos(datei: "hosts/default.nix")[```nix
let repo = "github:andri-berger/nixOs"; in
system.autoUpgrade = {
  enable = true;
  flake = repo;
  flags = [
    "--override-input" "nixpkgs" "github:NixOS/nixpkgs/nixos-26.11"
    "--no-write-lock-file"
  ];
  dates = "daily";
  randomizedDelaySec = "45min";
  persistent = true;
  allowReboot = false;
};
system.stateVersion = "26.11";   # in hosts/<name>/default.nix
```]

=== Optionen

#optionen(
  ("system.autoUpgrade.enable", "bool", "false",
    [NixOS regelmäßig aktualisieren; ein systemd-Timer führt `nixos-rebuild switch --upgrade` aus.],
    [`systemctl status nixos-upgrade`]),
  ("system.autoUpgrade.flake", "str oder null", "null",
    [Flake-URI der zu bauenden Konfiguration; schaltet Kanäle ab.], "nixos-rebuild --flake"),
  ("system.autoUpgrade.flags", "Liste", "[ ]",
    [Zusätzliche Argumente für `nixos-rebuild`.],
    "nix flake … --override-input · --no-write-lock-file"),
  ("system.autoUpgrade.dates", "str", "04:40",
    [Wann aktualisiert wird; Format von `systemd.time(7)`.], "systemctl list-timers"),
  ("system.autoUpgrade.randomizedDelaySec", "str", "0",
    [Zufällige Verzögerung zwischen null und diesem Wert vor jedem Lauf.], "systemd.timer(5) RandomizedDelaySec="),
  ("system.autoUpgrade.persistent", "bool", "true",
    [Verpasste Läufe nach dem Einschalten nachholen.], "systemd.timer(5) Persistent="),
  ("system.autoUpgrade.allowReboot", "bool", "false",
    [Bei neuem Kernel, Modulen oder initrd neu starten statt nur umzuschalten.], "nixos-rebuild boot"),
  ("system.stateVersion", "str", "aktuelle Version",
    [Erste installierte NixOS-Version; hält Datenformate älterer Dienste kompatibel. Nie nachträglich ändern.],
    "nixos-version"),
)

=== Erweiterbar

#optionen(
  ("system.autoUpgrade.operation", "switch | boot", "switch",
    [Neue Generation sofort aktivieren oder erst beim nächsten Start.], "nixos-rebuild boot"),
  ("system.autoUpgrade.rebootWindow", "null oder { lower, upper }", "null",
    [Zeitfenster (HH:MM), in dem nach dem Upgrade neu gestartet werden darf — nur mit `allowReboot`.], "—"),
  ("system.autoUpgrade.fixedRandomDelay", "bool", "false",
    [Die zufällige Verzögerung bleibt zwischen den Läufen gleich.], "systemd.timer(5) FixedRandomDelay="),
  ("system.autoUpgrade.runGarbageCollection", "bool", "false",
    [Nach erfolgreichem Upgrade `nix-gc.service` starten.], "systemctl start nix-gc"),
)

#programm("systemd-boot",
  paket: "systemd",
  konfig: "boot.loader",
  doku: "bootctl(1)",
  art: "Bootloader",
)[
  UEFI-Bootmanager; jede NixOS-Generation erscheint als Menüeintrag.
]

=== Deklarativ

#nixos(datei: "hosts/default.nix")[```nix
boot.loader.systemd-boot.enable = true;
boot.loader.efi.canTouchEfiVariables = true;
boot.loader.systemd-boot.configurationLimit = 10;
```]

=== Optionen

#optionen(
  ("boot.loader.systemd-boot.enable", "bool", "false",
    [Den EFI-Bootmanager systemd-boot (früher gummiboot) verwenden.], [`bootctl status`]),
  ("boot.loader.efi.canTouchEfiVariables", "bool", "false",
    [Die Installation darf EFI-Bootvariablen ändern.], [`efibootmgr` · `bootctl install`]),
  ("boot.loader.systemd-boot.configurationLimit", "int oder null", "null",
    [Höchstzahl der Generationen im Bootmenü, damit `/boot` nicht vollläuft.], "bootctl list"),
)

=== Erweiterbar

#optionen(
  ("boot.loader.timeout", "int oder null", "5",
    [Sekunden bis zum Start des Standardeintrags; `null` = Menü bleibt stehen.], "bootctl set-timeout"),
  ("boot.loader.systemd-boot.editor", "bool", "true",
    [Bearbeiten der Kernel-Befehlszeile im Bootmenü. Empfohlen: `false` — sonst root-Zugriff über `init=/bin/sh`.], "—"),
  ("boot.loader.systemd-boot.consoleMode", "0 | 1 | 2 | 5 | auto | max | keep", "keep",
    [Auflösung der Konsole im Bootmenü.], "—"),
  ("boot.kernelPackages", "Kernel-Paketsatz", "pkgs.linuxPackages",
    [Kernel wählen, z. B. `pkgs.linuxPackages_latest`; externe Module folgen automatisch.], "uname -r"),
  ("boot.plymouth.enable", "bool", "false",
    [Grafischer Startbildschirm, auch für die LUKS-Passwortabfrage.], "plymouth --help"),
  ("boot.tmp.cleanOnBoot", "bool", "false",
    [`/tmp` bei jedem Start leeren.], "—"),
  ("boot.tmp.useTmpfs", "bool", "false",
    [`/tmp` im Arbeitsspeicher; große Nix-Builds können dann scheitern.], "findmnt /tmp"),
)

#programm("systemd",
  paket: "systemd",
  konfig: "systemd.settings · services.journald",
  doku: "systemd-system.conf(5)",
  art: "Init & Protokoll",
)[
  Nur Abweichungen vom Standard: Journal auf 500 MB begrenzen und beim Herunterfahren nicht
  90 Sekunden auf hängende Dienste warten.
]

=== Deklarativ

#nixos(datei: "hosts/default.nix")[```nix
services.journald.settings.Journal.SystemMaxUse = "500M";
systemd.settings.Manager.DefaultTimeoutStopSec = "15s";
```]

=== Optionen

#optionen(
  ("services.journald.settings.Journal", "Untermodul", "{ }",
    [Einstellungen des systemd-Journals; siehe `journald.conf(5)`.],
    [`journalctl --disk-usage` · `--vacuum-size=500M`]),
  ("systemd.settings.Manager", "Untermodul", "IO-/IP-Accounting an",
    [Einstellungen des globalen systemd-Dienstmanagers; siehe `systemd-system.conf(5)`.],
    "systemctl show -p DefaultTimeoutStopUSec"),
)

=== Erweiterbar

#optionen(
  ("zramSwap.enable", "bool", "false",
    [Komprimierter Swap im Arbeitsspeicher (zram) — nützlich ohne oder neben einer Swap-Partition.], "zramctl"),
  ("zramSwap.memoryPercent", "int > 0", "50",
    [Höchstanteil des RAM, der in zram liegen darf.], "zramctl"),
  ("zramSwap.algorithm", "zstd | lz4 | lzo | …", "zstd",
    [Kompressionsverfahren; `zstd` komprimiert gut und schnell.], "cat /sys/block/zram0/comp_algorithm"),
  ("services.earlyoom.enable", "bool", "false",
    [Beendet Speicherfresser früh, bevor das System hängt (systemd-oomd ist bereits standardmäßig an).], "earlyoom --help"),
  ("systemd.services.<name>.onFailure", "Liste von Units", "[ ]",
    [Units, die starten, wenn dieser Dienst fehlschlägt — etwa eine Benachrichtigung bei gescheitertem Backup.], "systemctl --failed"),
)

#programm("openssh",
  paket: "openssh",
  konfig: "services.openssh",
  doku: "sshd(8)",
  art: "Fernzugang",
)[
  SSH-Server für Fernwartung; der Host-Schlüssel dient zugleich agenix zum Entschlüsseln.
]

=== Deklarativ

#nixos(datei: "hosts/default.nix")[```nix
services.openssh.enable = true;
```]

=== Optionen

#optionen(
  ("services.openssh.enable", "bool", "false",
    [Den OpenSSH-Daemon für sichere Fernanmeldungen einschalten.], [`systemctl status sshd` · `sshd -T`]),
)

=== Erweiterbar

#optionen(
  ("services.openssh.settings.PasswordAuthentication", "bool oder null", "true",
    [Passwortanmeldung erlauben. Mit hinterlegten Schlüsseln auf `false`.], "sshd -T | grep -i password"),
  ("services.openssh.settings.KbdInteractiveAuthentication", "bool oder null", "true",
    [Tastatur-interaktive Anmeldung — zusammen mit der Passwortanmeldung abschalten.], "sshd_config(5)"),
  ("services.openssh.settings.PermitRootLogin", "yes | prohibit-password | no | …", "prohibit-password",
    [Ob sich root per SSH anmelden darf.], "sshd_config(5)"),
  ("services.openssh.ports", "Liste", "[ 22 ]",
    [Ports, auf denen sshd lauscht.], "ss -tlnp"),
  ("services.openssh.openFirewall", "bool", "true",
    [Ports automatisch in der Firewall öffnen — am Laptop unterwegs eventuell `false`.], "nft list ruleset"),
  ("services.openssh.startWhenNeeded", "bool", "false",
    [Socket-Aktivierung: sshd startet erst bei einer eingehenden Verbindung.], "systemctl status sshd.socket"),
)

#programm("sudo",
  paket: "sudo",
  konfig: "security.sudo",
  doku: "sudoers(5)",
  art: "Rechte",
)[
  Das sudo-Passwort gilt 30 Minuten statt der üblichen 5.
]

=== Deklarativ

#nixos(datei: "hosts/default.nix")[```nix
security.sudo.extraConfig = "Defaults timestamp_timeout=30";
```]

=== Optionen

#optionen(
  ("security.sudo.extraConfig", "Zeilen", "\"\"",
    [Zusätzlicher Text, der an `sudoers` angehängt wird.], [`sudo -l` · `visudo -c`]),
)

=== Erweiterbar

#optionen(
  ("security.sudo.wheelNeedsPassword", "bool", "true",
    [Ob Mitglieder von `wheel` für sudo ein Passwort eingeben müssen.], "sudo -l"),
  ("security.sudo.extraRules", "Liste", "[ ]",
    [Gezielte sudoers-Regeln, z. B. `NOPASSWD` nur für `nixos-rebuild`. Spezifische Regeln nach allgemeinen.], "visudo -c"),
  ("security.sudo-rs.enable", "bool", "false",
    [Speichersichere Neuimplementierung von sudo (Rust).], "sudo --version"),
  ("security.polkit.enable", "bool", "false",
    [polkit für Rechteabfragen grafischer Programme; viele Desktop-Module setzen es mit.], "pkexec"),
)

#programm("locale",
  paket: "glibc · kbd",
  konfig: "time · i18n · console",
  doku: "locale(7)",
  art: "Lokalisierung",
)[
  Zeitzone Zürich, Schweizer Deutsch für Meldungen und Formate, Schweizer Tastatur in der
  Konsole.
]

=== Deklarativ

#nixos(datei: "hosts/default.nix")[```nix
time.timeZone = "Europe/Zurich";
i18n.defaultLocale = "de_CH.UTF-8";
console.keyMap = "sg";
```]

=== Optionen

#optionen(
  ("time.timeZone", "str oder null", "null (UTC)",
    [Zeitzone für die Anzeige von Datum und Uhrzeit. Bei `null` gilt UTC und `timedatectl` darf sie ändern.],
    "timedatectl set-timezone"),
  ("i18n.defaultLocale", "str", "en_US.UTF-8",
    [Standard-Locale: Sprache der Meldungen, Datums- und Zeitformat, Sortierung.],
    [`localectl set-locale` · `locale`]),
  ("console.keyMap", "str oder Pfad", "us",
    [Tastaturbelegung der virtuellen Konsolen.], [`loadkeys sg` · `localectl set-keymap`]),
)

=== Erweiterbar

#optionen(
  ("i18n.extraLocaleSettings", "attrs", "{ }",
    [Einzelne Kategorien abweichend von `LANG`, z. B. `LC_MESSAGES = "en_US.UTF-8"` für englische Meldungen.], "locale"),
  ("console.useXkbConfig", "bool", "false",
    [Konsolenbelegung aus den XKB-Einstellungen übernehmen statt `console.keyMap`.], "localectl status"),
  ("services.xserver.xkb.layout", "str", "us",
    [XKB-Belegung (mehrere durch Komma); gilt für Programme, die die System-XKB-Einstellung lesen.], "localectl list-x11-keymap-layouts"),
  ("time.hardwareClockInLocalTime", "bool", "false",
    [Hardware-Uhr in Ortszeit statt UTC — nur bei Dual-Boot mit Windows nötig.], "timedatectl"),
  ("services.automatic-timezoned.enable", "bool", "false",
    [Zeitzone automatisch nach Standort (geoclue2) statt fester `time.timeZone`.], "timedatectl"),
)
