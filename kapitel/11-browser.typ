#import "../template/bauhaus.typ": *

= Browser & KI

`modules/browsers.nix` (NixOS): drei Browser, Vimium in beiden Blink/Gecko-Varianten und
Claude Code als einziges erlaubtes unfreies Paket.

#programm("firefox",
  paket: "firefox",
  konfig: "programs.firefox",
  doku: "about:policies",
  art: "Webbrowser",
)[
  Unternehmensrichtlinien schalten Telemetrie, Studien und Pocket ab und installieren Vimium
  zwingend. Firefox zeigt deshalb „Ihr Browser wird von Ihrer Organisation verwaltet“.
]

=== Deklarativ

#nixos(datei: "modules/browsers.nix")[```nix
programs.firefox = {
  enable = true;
  policies = {
    DisableTelemetry = true;
    DisableFirefoxStudies = true;
    DisablePocket = true;
    ExtensionSettings = {
      # addon/internet_archive_downloader
      "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = {      # Vimium
        installation_mode = "force_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/vimium-ff/latest.xpi";
      };
    };
  };
};
```]

=== Optionen

#optionen(
  ("programs.firefox.enable", "bool", "false",
    [Den Webbrowser Firefox einschalten.], "firefox --version"),
  ("programs.firefox.policies", "JSON", "{ }",
    [Zu installierende Gruppenrichtlinien (Liste bei Mozilla). Installiert über `ExtensionSettings` auch Erweiterungen.],
    [`about:policies` · `about:support`]),
  ("policies.ExtensionSettings.<id>", "JSON", none,
    [Je Add-on-ID: `installation_mode` (`force_installed`, `normal_installed`, `blocked`) und `install_url`.],
    "about:addons"),
)

#hinweis[Der Internet Archive Downloader steht nur als Kommentar. Seine Add-on-ID ist
`internet_archive_downloader@timelegend.net`, die URL folgt dem Muster
`…/downloads/latest/internet_archive_downloader/latest.xpi`.]

=== Erweiterbar

#optionen(
  ("programs.firefox.preferences", "attrs", "{ }",
    [Einträge aus `about:config`, systemweit gesetzt.], "about:config"),
  ("programs.firefox.languagePacks", "Liste", "[ ]",
    [Sprachpakete, z. B. `[ "de" "en-US" ]`.], "about:preferences"),
  ("programs.firefox.nativeMessagingHosts.packages", "Liste von Paketen", "[ ]",
    [Native Hosts für Erweiterungen (z. B. Passwortmanager, `tridactyl-native`).], "about:support"),
  ("programs.firefox.autoConfig", "Zeilen", "\"\"",
    [AutoConfig zum Setzen und Sperren von Einstellungen, die keine Richtlinie abdeckt.], "about:config"),
  ("policies.PasswordManagerEnabled · OfferToSaveLogins", "bool", none,
    [Eingebauten Passwortspeicher abschalten (Richtliniennamen von Mozilla).], "about:policies"),
  ("policies.DNSOverHTTPS · Homepage · SearchEngines", "JSON", none,
    [DNS über HTTPS, Startseite, Standardsuche.], "about:policies"),
  ("programs.firefox.profiles.<name>.settings · search.default (HM)", "attrs · str", none,
    [Pro Profil: Einstellungen und Standardsuchmaschine (Home Manager).], "about:profiles"),
)

#programm("chromium",
  paket: "chromium",
  konfig: "programs.chromium",
  doku: "chrome://policy",
  art: "Webbrowser",
)[
  `programs.chromium` setzt nur Richtlinien; das Paket kommt über `environment.systemPackages`.
]

=== Deklarativ

#nixos(datei: "modules/browsers.nix")[```nix
programs.chromium = {
  enable = true;
  extensions = [ "dbepggeogbaibhgnhhndojpepiihcmeb" ];   # Vimium
};
```]

=== Optionen

#optionen(
  ("programs.chromium.enable", "bool", "false",
    [Richtlinien für Chromium-basierte Browser (Chromium, Chrome, Brave) einschalten.], "chrome://policy"),
  ("programs.chromium.extensions", "Liste oder null", "null",
    [Zu installierende Erweiterungen per ID aus dem Chrome Web Store; andere mit `;`-angehängter Update-URL.],
    [`chrome://extensions` · `--load-extension`]),
)

=== Erweiterbar

#optionen(
  ("programs.chromium.extraOpts", "attrs", "{ }",
    [Weitere, gesperrte Richtlinien, z. B. `PasswordManagerEnabled = false`, `SyncDisabled = true`.], "chrome://policy"),
  ("programs.chromium.homepageLocation", "str oder null", "null",
    [Startseite.], "chrome://settings"),
  ("programs.chromium.defaultSearchProviderSearchURL", "str oder null", "null",
    [URL der Standardsuche mit `{searchTerms}`.], "chrome://settings/search"),
  ("programs.chromium.initialPrefs", "attrs", "{ }",
    [Voreinstellungen für den ersten Start; später vom Benutzer änderbar.], "—"),
  ("programs.chromium.commandLineArgs (HM)", "Liste", "[ ]",
    [Startargumente, z. B. `--ozone-platform-hint=auto` für natives Wayland.], "chrome://flags"),
)

#programm("Pakete & unfrei",
  paket: "tor-browser · chromium · claude-code",
  konfig: "environment.systemPackages · nixpkgs.config",
  doku: "nixpkgs-Handbuch",
  art: "Installation",
)[
  Tor Browser hat kein NixOS-Modul, daher nur das Paket. Unfreie Pakete sind einzeln per Name
  freigegeben — alles andere bleibt frei.
]

=== Deklarativ

#nixos(datei: "modules/browsers.nix")[```nix
environment.systemPackages = with pkgs; [
  tor-browser
  chromium
  claude-code
];

nixpkgs.config.allowUnfreePredicate = pkg:
  builtins.elem (lib.getName pkg) [ "claude-code" ];
```]

=== Optionen

#optionen(
  ("environment.systemPackages", "Liste von Paketen", "[ ]",
    [Pakete in `/run/current-system/sw`, für alle Benutzer, bei jedem Rebuild aktualisiert.],
    [`tor-browser` · `chromium --help` · `claude --help`]),
  ("nixpkgs.config", "nixpkgs-Konfiguration", "{ }",
    [Globale nixpkgs-Einstellungen; `allowUnfreePredicate` entscheidet je Paket über unfreie Lizenzen.],
    "NIXPKGS_ALLOW_UNFREE=1 nix … --impure"),
)

=== Erweiterbar

#optionen(
  ("services.tor.enable · client.enable", "bool", "false",
    [Tor-Dienst mit SOCKS-Proxy für andere Programme (Tor Browser bringt ein eigenes Tor mit).], "torsocks curl …"),
  ("services.tor.torsocks.enable", "bool", "false",
    [`torsocks.conf` erzeugen, um einzelne Befehle über Tor zu leiten.], "torsocks"),
  ("programs.claude-code.enable (HM)", "bool", "false",
    [Claude Code über Home Manager statt `environment.systemPackages` — erlaubt die folgenden Optionen.], "claude --version"),
  ("programs.claude-code.settings", "JSON", "{ }",
    [Inhalt von `settings.json`: Modell, Berechtigungen (`allow`, `ask`, `deny`), Hooks.], "claude config"),
  ("programs.claude-code.context", "Zeilen oder Pfad", "\"\"",
    [Globale Anweisungen als `~/.claude/CLAUDE.md`.], "/memory (in claude)"),
  ("programs.claude-code.mcpServers", "attrs", "{ }",
    [MCP-Server; landen im für alle lesbaren Nix-Store — keine Geheimnisse direkt eintragen.], "claude mcp list"),
  ("programs.claude-code.agents · commands", "attrs", "{ }",
    [Eigene Agenten und Slash-Befehle als Dateien.], "/agents (in claude)"),
)
