#import "../template/bauhaus.typ": *

= Terminal, Dateien & Medien

`modules/viewers.nix` und `modules/yazi.nix` (Home Manager): Terminal, Dateimanager,
Video, PDF, Bilder und Hintergrund. Farben jeweils von Stylix.

#programm("ghostty",
  paket: "ghostty",
  konfig: "programs.ghostty",
  doku: "ghostty +show-config --docs",
  art: "Terminal",
)[
  Schrift über den fontconfig-Alias „Terminal“. Zwei zusätzliche Kürzel machen das
  Vergrößern auf der Schweizer Tastatur möglich, wo `=` auf #kombi("Shift+0") liegt.
]

=== Deklarativ

#hm(datei: "modules/viewers.nix")[```nix
programs.ghostty = {
  enable = true;
  settings = {
    window-padding-x = 6;
    window-padding-y = 6;
    mouse-hide-while-typing = true;
    font-family = "Terminal";
    keybind = [
      "ctrl+shift+equal=increase_font_size:1"
      "ctrl+shift+0=increase_font_size:1"
    ];
  };
};
```]

=== Optionen

#optionen(
  ("programs.ghostty.enable", "bool", "false",
    [Ghostty installieren.], "ghostty +version"),
  ("programs.ghostty.settings", "attrs (Listen für doppelte Schlüssel)", "{ }",
    [Inhalt von `ghostty/config`; jeder Schlüssel ist auch als `--schlüssel=wert` aufrufbar.],
    [`ghostty --window-padding-x=6` · `ghostty +list-keybinds`]),
)

=== Erweiterbar

#optionen(
  ("programs.ghostty.enableZshIntegration", "bool", "home.shell-Standard",
    [Shell-Integration auch in verschachtelten Shells.], "—"),
  ("programs.ghostty.clearDefaultKeybinds", "bool", "false",
    [Alle Standardkürzel entfernen und nur eigene `keybind` verwenden.], "ghostty +list-keybinds"),
  ("programs.ghostty.themes", "attrs", "{ }",
    [Eigene Farbschemata unter `ghostty/themes`.], "ghostty +list-themes"),
  ("programs.ghostty.settings.copy-on-select", "bool | clipboard", none,
    [Auswahl sofort kopieren (Schlüssel aus der Ghostty-Referenz).], "ghostty +show-config --docs"),
  ("programs.ghostty.settings.confirm-close-surface", "bool", none,
    [Nachfrage beim Schließen mit laufendem Prozess.], "ghostty +show-config"),
  ("programs.ghostty.settings.shell-integration-features", "str", none,
    [Funktionen der Shell-Integration, z. B. `no-cursor,sudo,title`.], "ghostty +show-config"),
)

#programm("yazi",
  paket: "yazi",
  konfig: "programs.yazi",
  doku: "yazi-rs.github.io",
  art: "Dateimanager",
)[
  Start mit `y`: beim Beenden bleibt die Shell im zuletzt besuchten Verzeichnis. DuckDB-Vorschau
  für Tabellen, automatisches Layout nach Fensterbreite, Öffner für zathura, nvim, mpv und swayimg.
]

=== Deklarativ

#hm(datei: "modules/yazi.nix")[```nix
programs.yazi = {
  enable = true;
  extraPackages = with pkgs; [
    duckdb ffmpegthumbnailer poppler-utils _7zz jq file imagemagick resvg
  ];
  plugins = {
    no-status = pkgs.yaziPlugins.no-status;
    duckdb = { package = pkgs.yaziPlugins.duckdb; setup = true; };
  };
  initLua = ''
    require("zoxide"):setup { update_db = true }
    -- auto-layout: 3/2/1 columns by width (function Tab:layout() … end)
    require("no-status"):setup()
  '';
  settings = {
    preview.wrap = "yes";
    mgr = { show_hidden = true; ratio = [ 4 4 4 ]; };
    opener = {
      pdf   = [ { run = "zathura %s"; orphan = true; } ];
      text  = [ { run = "nvim %s";    block = true; } ];
      video = [ { run = "mpv %s";     orphan = true; } ];
      image = [ { run = "swayimg %s"; orphan = true; } ];
      open  = [ { run = "xdg-open %s"; } ];
    };
    open.rules = [
      { mime = "application/pdf"; use = "pdf"; }
      { mime = "video/*"; use = "video"; }
      { mime = "image/*"; use = "image"; }
      { url = "*"; use = "text"; }
    ];
    plugin.prepend_previewers =
      map (url: { inherit url; run = "duckdb"; }) duckdbFiles;
  };
  keymap.mgr.prepend_keymap = [
    { on = [ "g" "o" ]; run = "plugin duckdb -open"; desc = "Open with duckdb"; }
    { on = [ "g" "u" ]; run = "plugin duckdb -ui";   desc = "Open with duckdb UI"; }
  ];
};
```]

=== Optionen

#optionen(
  ("programs.yazi.enable", "bool", "false",
    [yazi installieren.], "yazi --version"),
  ("programs.yazi.extraPackages", "Liste von Paketen", "[ ]",
    [Pakete im `PATH` des yazi-Wrappers — Vorschauwerkzeuge ohne globale Installation.], "—"),
  ("programs.yazi.plugins", "attrs (Paket oder package/setup/settings)", "{ }",
    [Lua-Plugins. Mit `setup = true` entsteht `require("name"):setup()` vor `initLua`.], "ya pkg list"),
  ("programs.yazi.initLua", "Pfad oder Zeilen", "null",
    [Inhalt von `yazi/init.lua`.], "—"),
  ("programs.yazi.settings", "TOML", "{ }",
    [Inhalt von `yazi.toml`: Ansicht, Öffner, Regeln, Vorschau.], "—"),
  ("programs.yazi.keymap", "TOML", "{ }",
    [Inhalt von `keymap.toml`.], "~ (Hilfe in yazi)"),
  ("programs.yazi.shellWrapperName", "str", "y (stateVersion ≥ 26.05)",
    [Name des Shell-Wrappers, der beim Beenden das Verzeichnis übernimmt.], "y"),
)

=== Erweiterbar

#optionen(
  ("programs.yazi.plugins", "attrs", none,
    [Weitere Plugins aus `pkgs.yaziPlugins`, z. B. `git`, `full-border`, `smart-enter`, `chmod`, `mount`, `ouch`.], "ya pkg list"),
  ("programs.yazi.flavors", "attrs", "{ }",
    [Fertige Themes unter `yazi/flavors/<name>.yazi`.], "—"),
  ("programs.yazi.theme", "TOML", "{ }",
    [Inhalt von `theme.toml` (Stylix setzt Farben bereits).], "—"),
  ("programs.yazi.vfs", "TOML", "{ }",
    [Entfernte Dateisysteme, z. B. SFTP-Server, als virtuelle Verzeichnisse.], "—"),
)

#programm("mpv",
  paket: "mpv",
  konfig: "programs.mpv",
  doku: "mpv(1)",
  art: "Medienspieler",
)[
  Bildschirmanzeige (OSD) oben links mit dünnem Balken, Fenster öffnet sofort.
]

=== Deklarativ

#hm(datei: "modules/viewers.nix")[```nix
programs.mpv = {
  enable = true;
  config = {
    osc = "yes";
    osd-bar = "yes";  osd-level = 1;  osd-on-seek = "bar";
    osd-align-x = "left";  osd-align-y = "top";
    osd-bar-w = 75;  osd-bar-h = 3.125;
    osd-margin-x = 16;  osd-margin-y = 16;
    osd-bar-marker-style = "line";
    osd-playlist-entry = "title";
    osd-duration = 1000;
    force-window = "immediate";
    # … weitere osd-bar-* Feinheiten
  };
};
```]

=== Optionen

#optionen(
  ("programs.mpv.enable", "bool", "false",
    [mpv installieren.], "mpv --version"),
  ("programs.mpv.config", "attrs", "{ }",
    [Inhalt von `mpv/mpv.conf`; jeder Schlüssel ist eine mpv-Option.],
    [`mpv --osd-level=1` · `mpv --list-options`]),
  ("programs.mpv.bindings", "attrs", "{ }",
    [Inhalt von `mpv/input.conf` (hier nicht genutzt).], "mpv --input-test"),
)

=== Erweiterbar

#optionen(
  ("programs.mpv.scripts", "Liste von Paketen", "[ ]",
    [Skripte, z. B. `with pkgs.mpvScripts; [ mpris uosc thumbfast sponsorblock ]` — Mediatasten, moderne Oberfläche, Vorschaubilder.], "playerctl status"),
  ("programs.mpv.config.save-position-on-quit", "bool", none,
    [Wiedergabeposition merken. Ebenso nützlich: `hwdec = "auto-safe"`, `ytdl-format`.], "mpv --save-position-on-quit"),
  ("programs.mpv.profiles · defaultProfiles", "attrs · Liste", "{ } · [ ]",
    [Benannte Einstellungsgruppen, z. B. für Bildschirme oder Musik.], "mpv --profile=help"),
  ("programs.mpv.scriptOpts", "attrs", "{ }",
    [Optionen für Skripte unter `script-opts/`.], "—"),
  ("programs.mpv.bindings · extraInput", "attrs · Zeilen", "{ } · \"\"",
    [Eigene Tastenbelegung in `input.conf`.], "mpv --input-test"),
)

#programm("zathura",
  paket: "zathura",
  konfig: "programs.zathura",
  doku: "zathurarc(5)",
  art: "PDF-Betrachter",
)[
  Auswahl landet in der Zwischenablage, große Scroll- und Zoomschritte, Dokument öffnet
  bestmöglich eingepasst.
]

=== Deklarativ

#hm(datei: "modules/viewers.nix")[```nix
programs.zathura = {
  enable = true;
  options = {
    selection-clipboard = "clipboard";
    recolor = false;
    font = "monospace 12";
    scroll-step = 50;
    zoom-step = 10;
    window-title-basename = true;
    adjust-open = "best-fit";
  };
};
```]

=== Optionen

#optionen(
  ("programs.zathura.enable", "bool", "false",
    [zathura installieren.], "zathura --version"),
  ("programs.zathura.options", "attrs", "{ }",
    [`:set`-Optionen dauerhaft machen; alle Optionen in `zathurarc(5)`.], [`:set scroll-step 50` (in zathura)]),
)

=== Erweiterbar

#optionen(
  ("programs.zathura.mappings", "attrs", "{ }",
    [Dauerhafte `:map`-Belegungen, auch je Modus: `"[normal] <C-b>" = "scroll left"`.], ":map (in zathura)"),
  ("programs.zathura.options.recolor-keephue", "bool", none,
    [Beim Umfärben die Farbtöne der Bilder erhalten.], ":set recolor-keephue true"),
  ("programs.zathura.options.synctex", "bool", none,
    [Rückwärtssuche vom PDF in den Quelltext (LaTeX).], "zathura --synctex-forward"),
  ("programs.zathura.extraConfig", "Zeilen", "\"\"",
    [Weitere Befehle für `zathurarc`, z. B. `include`.], "zathurarc(5)"),
)

#programm("swayimg",
  paket: "swayimg",
  konfig: "home.packages",
  doku: "swayimg(1)",
  art: "Bildbetrachter",
)[
  Mit Standardkonfiguration; nur das Paket wird installiert.
]

=== Deklarativ

#hm(datei: "modules/viewers.nix")[```nix
home.packages = [ pkgs.swayimg ];
```]

=== Optionen

#optionen(
  ("home.packages", "Liste von Paketen", "[ ]",
    [Pakete der Benutzerumgebung. Für eigene Einstellungen gäbe es `programs.swayimg.initLua`.],
    "swayimg --help"),
)

=== Erweiterbar

#optionen(
  ("programs.swayimg.enable", "bool", "false",
    [swayimg über Home Manager statt `home.packages` — Voraussetzung für `initLua`.], "swayimg --version"),
  ("programs.swayimg.initLua", "Pfad oder Zeilen", "null",
    [Lua-Konfiguration in `swayimg/init.lua`: Skalierung, Text, eigene Tasten (z. B. Löschen in der Galerie).], "swayimg -c datei.lua"),
)

#programm("wpaperd",
  paket: "wpaperd",
  konfig: "services.wpaperd",
  doku: "github.com/danyspin97/wpaperd",
  art: "Hintergrundbild",
)[
  Wechselt jede Minute zufällig das Bild aus einem Ordner; startet mit der Wayland-Sitzung.
]

=== Deklarativ

#hm(datei: "modules/viewers.nix")[```nix
services.wpaperd = {
  enable = true;
  settings = {
    default = {
      mode = "center";
      duration = "60s";
      sorting = "random";
      transition-time = 200;
    };
    any = {
      path = "/home/blinux-3/00 Asset/";
      group = 1;
    };
  };
};
```]

=== Optionen

#optionen(
  ("services.wpaperd.enable", "bool", "false",
    [wpaperd als Benutzerdienst starten.], [`systemctl --user status wpaperd`]),
  ("services.wpaperd.settings", "TOML", "{ }",
    [Inhalt von `wpaperd/wallpaper.toml`; Abschnitte `default`, `any` oder Bildschirmname.],
    [`wpaperctl next` · `wpaperctl toggle-pause`]),
)

#hinweis[Der Pfad `/home/blinux-3/…` stammt noch vom alten Rechner — auf den Hosts mit Benutzer
`andriberger` existiert er vermutlich nicht.]

=== Erweiterbar

#optionen(
  ("services.wpaperd.settings.<bildschirm>", "Abschnitt", none,
    [Eigene Einstellungen je Ausgang, z. B. `eDP-1` oder `HDMI-A-1`, statt nur `any`.], "wlr-randr"),
  ("services.wpaperd.settings.<abschnitt>.exec", "Pfad", none,
    [Skript bei jedem Bildwechsel, aufgerufen mit Bildschirm und Bild.], "—"),
  ("services.wpaperd.settings.<abschnitt>.recursive · queue-size", "bool · int", "true · 10",
    [Unterordner durchsuchen; Länge der Warteschlange bei `random`.], "wpaperctl all-wallpapers"),
)
