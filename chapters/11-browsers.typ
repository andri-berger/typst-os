#import "../template/bauhaus.typ": *

= Browsers & AI

`modules/browsers.nix` (NixOS): three browsers, Vimium in both the Blink and the Gecko
variant, and Claude Code as the only unfree package allowed.

#programm("firefox",
  paket: "firefox",
  konfig: "programs.firefox",
  doku: "about:policies",
  art: "Web browser",
)[
  Enterprise policies switch off telemetry, studies and Pocket and force-install Vimium.
  Firefox therefore shows "Your browser is being managed by your organisation".
]

=== Declarative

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

=== Options

#optionen(
  ("programs.firefox.enable", "bool", "false",
    [Enable the Firefox web browser.], "firefox --version"),
  ("programs.firefox.policies", "JSON", "{ }",
    [Group policies to install (list at Mozilla). Also installs extensions through `ExtensionSettings`.],
    [`about:policies` · `about:support`]),
  ("policies.ExtensionSettings.<id>", "JSON", none,
    [Per add-on ID: `installation_mode` (`force_installed`, `normal_installed`, `blocked`) and `install_url`.],
    "about:addons"),
)

#hinweis[The Internet Archive Downloader is only a comment. Its add-on ID is
`internet_archive_downloader@timelegend.net`, the URL follows the pattern
`…/downloads/latest/internet_archive_downloader/latest.xpi`.]

=== Extensible

#optionen(
  ("programs.firefox.preferences", "attrs", "{ }",
    [Entries from `about:config`, set system-wide.], "about:config"),
  ("programs.firefox.languagePacks", "list", "[ ]",
    [Language packs, e.g. `[ "de" "en-US" ]`.], "about:preferences"),
  ("programs.firefox.nativeMessagingHosts.packages", "list of packages", "[ ]",
    [Native hosts for extensions (e.g. password managers, `tridactyl-native`).], "about:support"),
  ("programs.firefox.autoConfig", "lines", "\"\"",
    [AutoConfig to set and lock preferences not covered by any policy.], "about:config"),
  ("policies.PasswordManagerEnabled · OfferToSaveLogins", "bool", none,
    [Turn off the built-in password store (Mozilla policy names).], "about:policies"),
  ("policies.DNSOverHTTPS · Homepage · SearchEngines", "JSON", none,
    [DNS over HTTPS, start page, default search.], "about:policies"),
  ("programs.firefox.profiles.<name>.settings · search.default (HM)", "attrs · str", none,
    [Per profile: preferences and default search engine (Home Manager).], "about:profiles"),
)

#programm("chromium",
  paket: "chromium",
  konfig: "programs.chromium",
  doku: "chrome://policy",
  art: "Web browser",
)[
  `programs.chromium` only sets policies; the package comes through `environment.systemPackages`.
]

=== Declarative

#nixos(datei: "modules/browsers.nix")[```nix
programs.chromium = {
  enable = true;
  extensions = [ "dbepggeogbaibhgnhhndojpepiihcmeb" ];   # Vimium
};
```]

=== Options

#optionen(
  ("programs.chromium.enable", "bool", "false",
    [Enable policies for Chromium-based browsers (Chromium, Chrome, Brave).], "chrome://policy"),
  ("programs.chromium.extensions", "list or null", "null",
    [Extensions to install by ID from the Chrome Web Store; others with an update URL appended after `;`.],
    [`chrome://extensions` · `--load-extension`]),
)

=== Extensible

#optionen(
  ("programs.chromium.extraOpts", "attrs", "{ }",
    [More locked policies, e.g. `PasswordManagerEnabled = false`, `SyncDisabled = true`.], "chrome://policy"),
  ("programs.chromium.homepageLocation", "str or null", "null",
    [Start page.], "chrome://settings"),
  ("programs.chromium.defaultSearchProviderSearchURL", "str or null", "null",
    [URL of the default search with `{searchTerms}`.], "chrome://settings/search"),
  ("programs.chromium.initialPrefs", "attrs", "{ }",
    [Preferences for the first start; the user may change them later.], "—"),
  ("programs.chromium.commandLineArgs (HM)", "list", "[ ]",
    [Start arguments, e.g. `--ozone-platform-hint=auto` for native Wayland.], "chrome://flags"),
)

#programm("Packages & unfree",
  paket: "tor-browser · chromium · claude-code",
  konfig: "environment.systemPackages · nixpkgs.config",
  doku: "nixpkgs manual",
  art: "Installation",
)[
  Tor Browser has no NixOS module, hence just the package. Unfree packages are allowed one by
  one by name — everything else stays free.
]

=== Declarative

#nixos(datei: "modules/browsers.nix")[```nix
environment.systemPackages = with pkgs; [
  tor-browser
  chromium
  claude-code
];

nixpkgs.config.allowUnfreePredicate = pkg:
  builtins.elem (lib.getName pkg) [ "claude-code" ];
```]

=== Options

#optionen(
  ("environment.systemPackages", "list of packages", "[ ]",
    [Packages in `/run/current-system/sw`, for every user, updated on every rebuild.],
    [`tor-browser` · `chromium --help` · `claude --help`]),
  ("nixpkgs.config", "nixpkgs configuration", "{ }",
    [Global nixpkgs settings; `allowUnfreePredicate` decides per package on unfree licences.],
    "NIXPKGS_ALLOW_UNFREE=1 nix … --impure"),
)

=== Extensible

#optionen(
  ("services.tor.enable · client.enable", "bool", "false",
    [Tor daemon with a SOCKS proxy for other programs (Tor Browser brings its own Tor).], "torsocks curl …"),
  ("services.tor.torsocks.enable", "bool", "false",
    [Generate `torsocks.conf` to route single commands through Tor.], "torsocks"),
  ("programs.claude-code.enable (HM)", "bool", "false",
    [Claude Code through Home Manager instead of `environment.systemPackages` — enables the options below.], "claude --version"),
  ("programs.claude-code.settings", "JSON", "{ }",
    [Contents of `settings.json`: model, permissions (`allow`, `ask`, `deny`), hooks.], "claude config"),
  ("programs.claude-code.context", "lines or path", "\"\"",
    [Global instructions as `~/.claude/CLAUDE.md`.], "/memory (in claude)"),
  ("programs.claude-code.mcpServers", "attrs", "{ }",
    [MCP servers; they end up in the world-readable Nix store — don't put secrets in directly.], "claude mcp list"),
  ("programs.claude-code.agents · commands", "attrs", "{ }",
    [Custom agents and slash commands as files.], "/agents (in claude)"),
)
