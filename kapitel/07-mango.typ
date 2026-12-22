#import "../template/bauhaus.typ": *

= Mango-Sitzung

`modules/mango.nix`: Kompositor aus nixpkgs, Benutzerkonfiguration über das
Home-Manager-Modul des mango-Flakes, Anmeldung per greetd, dazu Sperre und Benachrichtigungen.

#programm("mango",
  paket: "mango",
  konfig: "programs.mango · wayland.windowManager.mango",
  doku: "mangowm.github.io",
  art: "Wayland-Kompositor",
)[
  Das NixOS-Modul installiert Kompositor, Sitzung und Portale. Das HM-Modul schreibt die
  Konfiguration, prüft sie beim Bauen mit `mango -p` und startet `graphical-session.target`,
  an dem wpaperd und udiskie hängen.
]

=== Deklarativ

#nixos(datei: "modules/mango.nix")[```nix
environment.systemPackages = with pkgs; [ grim brightnessctl ];
programs.mango.enable = true;
```]

#hm(datei: "modules/mango.nix · sharedModules")[```nix
imports = [ inputs.mango.hmModules.mango ];
wayland.windowManager.mango = {
  enable = true;
  package = pkgs.mango;              # same version as the NixOS module
  autostart_sh = startTags;          # pinned monitors jump to their first tag
  settings = {
    tag_num = 10;
    tag_rule = [ "id:*,layout_name:tile" ];
    xkb_rules_layout = "ch";
    xkb_rules_variant = "de_nodeadkeys";
    sloppy_focus = 1;
    mouse_natural_scrolling = 1;
    disable_trackpad = 1;
    cursor_theme = cursor.name;  cursor_size = cursor.size;
    gap_inner_horizontal = 4;  gap_outer_horizontal = 8;
    border_px = 0;  focused_opacity = 0.94;  blur = 1;  animations = 0;
    focus_color = "0x${c.base0D}ff";   # Stylix palette
    new_is_master = 0;  default_master_factor = 0.5;
    circle_layout = "tile,right_tile,vertical_tile,center_tile";
    bind = [
      "SUPER,l,spawn,swaylock"
      "SUPER,b,spawn,makoctl mode -t do-not-disturb"
      "SUPER,q,killclient"
      "SUPER,y,spawn,ghostty"
      "SUPER,x,spawn,firefox"
      # … power, layout, monitors, volume
    ] ++ tagBinds;                     # SUPER+1..0 / SUPER+ALT+1..0
    bindl = [
      "NONE,XF86AudioRaiseVolume,spawn,wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
      "NONE,XF86MonBrightnessUp,spawn,brightnessctl -e4 -n2 set 5%+"
      # …
    ];
    window_rule = [ "is_open_silent:1,app_id:^typst-preview$" ];
    monitor_rule = [ … ];              # per host
  };
};
```]

=== Optionen

#optionen(
  ("programs.mango.enable", "bool", "false",
    [Mango einschalten, einen Wayland-Kompositor auf Basis von dwl und scenefx.], "mango"),
  ("programs.mango.package", "Paket", "pkgs.mango",
    [Zu verwendendes mango-Paket.], "mango -v"),
  ("wayland.windowManager.mango.enable", "bool", "false",
    [Benutzerkonfiguration für mangowm schreiben (Flake-Modul).], [`mango -p` (Konfiguration prüfen)]),
  ("wayland.windowManager.mango.package", "Paket", "mango-nightly",
    [Paket des HM-Moduls; hier auf das nixpkgs-Paket gesetzt, damit beide übereinstimmen.], "—"),
  ("wayland.windowManager.mango.settings", "Mango-Wert", "{ }",
    [Konfiguration in Nix. Gleiche Schlüssel als Listen (`bind`, `tag_rule`); verschachtelte Namen werden mit `_` verbunden.],
    [`mmsg get all-monitors` · `mmsg watch all-tags`]),
  ("wayland.windowManager.mango.autostart_sh", "Zeilen", "\"\"",
    [Shell-Skript beim Start, ohne Shebang; wird zu `~/.config/mango/autostart.sh` mit passendem `exec_once`.],
    "mmsg dispatch …"),
  ("environment.systemPackages", "Liste", "[ ]",
    [Pakete in `/run/current-system/sw`, für alle Benutzer — hier grim (Bildschirmfoto) und brightnessctl.],
    [`grim` · `brightnessctl -l`]),
)

=== Erweiterbar

#optionen(
  ("wayland.windowManager.mango.extraConfig", "Zeilen", "\"\"",
    [Rohzeilen für `config.conf` — für Einstellungen, die `settings` noch nicht abbildet.], "mango -p"),
  ("wayland.windowManager.mango.systemd.enable", "bool", none,
    [`mango-session.target` beim Start, verbunden mit `graphical-session.target`; importiert Wayland-Variablen.], "systemctl --user list-units '*session*'"),
  ("wayland.windowManager.mango.systemd.variables", "Liste", none,
    [Umgebungsvariablen, die in systemd und D-Bus importiert werden.], "systemctl --user show-environment"),
  ("wayland.windowManager.mango.systemd.xdgAutostart", "bool", none,
    [Programme aus `~/.config/autostart` über `systemd-xdg-autostart-generator(8)` starten.], "—"),
  ("xdg.portal.extraPortals · config", "Liste · attrs", "[ ] · { }",
    [Zusätzliche Portale und welches Backend welche Schnittstelle bedient (Dateiauswahl, Bildschirmfreigabe).], "systemctl --user status xdg-desktop-portal"),
)

#programm("mango.workspaces",
  paket: "eigene Option",
  konfig: "mango.workspaces",
  doku: "modules/mango.nix",
  art: "Tags pro Bildschirm",
)[
  Selbst definierte Option: Tags 1–10 fest an Bildschirme binden. Gebundene Tags nutzen die
  `*crossmon`-Aktionen, beim Anmelden springt jeder Bildschirm auf seinen ersten Tag.
]

=== Deklarativ

#nixos(datei: "modules/mango.nix · hosts/thinktop")[```nix
options.mango.workspaces = lib.mkOption {
  type = lib.types.attrsOf (lib.types.listOf lib.types.int);
  default = { };
  description = "Tags (1-10) pinned to a monitor, by monitor name.";
};

# hosts/thinktop/default.nix
mango.workspaces = {
  HDMI-A-1 = lib.range 1 5;
  HDMI-A-2 = lib.range 6 10;
};
```]

=== Optionen

#optionen(
  ("mango.workspaces", "attrs von Listen (int)", "{ }",
    [An einen Bildschirm gebundene Tags, nach Bildschirmname. Nicht aufgeführte Tags bleiben je Bildschirm.],
    [`mmsg dispatch viewcrossmon,1,HDMI-A-1` · `wlr-randr`]),
)

#programm("greetd",
  paket: "greetd · tuigreet",
  konfig: "services.greetd",
  doku: "greetd(1) · greetd(5)",
  art: "Anmeldung",
)[
  Minimaler Login-Daemon mit dem Text-Greeter tuigreet, der Mango startet.
]

=== Deklarativ

#nixos(datei: "modules/mango.nix")[```nix
services.greetd = {
  enable = true;
  useTextGreeter = true;
  settings.default_session.command =
    "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks --cmd mango";
};
```]

=== Optionen

#optionen(
  ("services.greetd.enable", "bool", "false",
    [greetd einschalten, einen minimalen, flexiblen Login-Daemon.], [`systemctl status greetd`]),
  ("services.greetd.useTextGreeter", "bool", "false",
    [Für Text-Greeter wie tuigreet; passt den Dienst an, damit Bootmeldungen die Oberfläche nicht überschreiben.], "—"),
  ("services.greetd.settings", "TOML", "Standard-Sitzung",
    [greetd-Konfiguration als Nix-Attributmenge.],
    [`tuigreet --help` (`--time --remember --asterisks --cmd`)]),
)

=== Erweiterbar

#optionen(
  ("services.greetd.settings.initial_session", "TOML-Abschnitt", none,
    [Automatische Anmeldung beim ersten Start (`command`, `user`); nach dem Abmelden erscheint wieder tuigreet.], "greetd(5)"),
  ("services.greetd.restart", "bool", "ohne initial_session: true",
    [greetd nach Beenden neu starten; bei Autologin abschalten, sonst erneute Anmeldung.], "—"),
)

#programm("swaylock",
  paket: "swaylock",
  konfig: "programs.swaylock · security.pam",
  doku: "swaylock(1)",
  art: "Sperrbildschirm",
)[
  Sperre auf #kombi("Super+l"), Farben von Stylix. Ohne PAM-Eintrag akzeptiert swaylock kein
  Passwort.
]

=== Deklarativ

#nixos(datei: "modules/mango.nix")[```nix
security.pam.services.swaylock = { };
```]

#hm(datei: "modules/mango.nix · sharedModules")[```nix
programs.swaylock.enable = true;
```]

=== Optionen

#optionen(
  ("programs.swaylock.enable", "bool", "false",
    [swaylock installieren und konfigurieren. PAM muss eingerichtet sein, sonst lässt sich die Sitzung nicht entsperren.], "swaylock"),
  ("security.pam.services.<name>", "Untermodul", "{ }",
    [PAM-Dienste; jeder Eintrag entspricht einem Programm, das PAM nutzt. `{ }` legt die Standardregeln an.],
    "ls /etc/pam.d · pam.d(5)"),
)

=== Erweiterbar

#vorschlag(datei: "home.nix")[```nix
services.swayidle = {
  enable = true;
  timeouts = [
    { timeout = 300; command = "${pkgs.swaylock}/bin/swaylock -f"; }
    { timeout = 900; command = "${pkgs.systemd}/bin/systemctl suspend"; }
  ];
  events.before-sleep = "${pkgs.swaylock}/bin/swaylock -f";
};
```]

#optionen(
  ("services.swayidle.enable", "bool", "false",
    [Leerlaufverwaltung für Wayland — bisher sperrt nur #kombi("Super+l").], "systemctl --user status swayidle"),
  ("services.swayidle.timeouts", "Liste", "[ ]",
    [Befehle nach `timeout` Sekunden Untätigkeit, optional mit `resumeCommand`.], "swayidle -w timeout 300 …"),
  ("services.swayidle.events.before-sleep", "str oder null", "null",
    [Befehl vor dem Ruhezustand — sperren, bevor der Deckel zugeht.], "swayidle before-sleep …"),
  ("services.swayidle.events.lock", "str oder null", "null",
    [Befehl, wenn die logind-Sitzung gesperrt wird (`loginctl lock-session`).], "loginctl lock-session"),
  ("programs.swaylock.settings", "attrs", "{ }",
    [Standardargumente, z. B. `show-failed-attempts`, `indicator-radius`; Farben setzt Stylix.], "swaylock --show-failed-attempts"),
  ("programs.swaylock.package", "Paket oder null", "pkgs.swaylock",
    [Alternatives Paket, z. B. `pkgs.swaylock-effects` mit Unschärfe und Uhr.], "swaylock --help"),
  ("security.pam.services.<name>.fprintAuth", "bool", "fprintd.enablePam",
    [Mit Fingerabdruck entsperren (setzt `services.fprintd` voraus).], "fprintd-verify"),
)

#programm("mako",
  paket: "mako",
  konfig: "services.mako",
  doku: "mako(5) · makoctl(1)",
  art: "Benachrichtigungen",
)[
  Startet per D-Bus bei der ersten Nachricht. Kritische Meldungen bleiben stehen;
  #kombi("Super+b") schaltet „Nicht stören“.
]

=== Deklarativ

#hm(datei: "modules/mango.nix · sharedModules")[```nix
services.mako = {
  enable = true;
  settings = {
    anchor = "top-right";
    layer = "overlay";
    width = 360;  padding = "10";  margin = "10";
    border-size = 2;  border-radius = 0;
    max-icon-size = 32;  max-visible = 5;
    default-timeout = 5000;
    group-by = "app-name";
    "urgency=critical".default-timeout = 0;
    "mode=do-not-disturb".invisible = 1;
  };
};
```]

=== Optionen

#optionen(
  ("services.mako.enable", "bool", "false",
    [Den Benachrichtigungsdienst mako einschalten.], "makoctl list"),
  ("services.mako.settings", "INI (global + Abschnitte)", "{ }",
    [Globale Einstellungen und Abschnitte wie `urgency=critical` oder `mode=…`; alle Schlüssel in `mako(5)`.],
    [`mako --default-timeout` · `makoctl mode -t do-not-disturb`]),
)

=== Erweiterbar

#optionen(
  ("services.mako.settings.\"app-name=…\"", "Abschnitt", none,
    [Regeln je Programm, z. B. eigene Dauer oder `invisible = 1` für lästige Absender (Kriterien in `mako(5)`).], "makoctl list"),
  ("services.mako.settings.max-history", "int", "5",
    [Wie viele geschlossene Nachrichten `makoctl restore` zurückholen kann.], "makoctl history"),
  ("services.mako.settings.on-button-left", "Aktion", "invoke-default-action",
    [Aktion bei Linksklick; auch `on-button-middle`, `on-button-right`.], "makoctl invoke"),
  ("services.mako.extraConfig", "Zeilen", "\"\"",
    [Rohzeilen direkt in die erzeugte Konfiguration.], "makoctl reload"),
)
