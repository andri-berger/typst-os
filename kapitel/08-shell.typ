#import "../template/bauhaus.typ": *

= Shell & CLI

`modules/cli.nix` (Home Manager): die Shell und die reinen Kommandozeilenwerkzeuge.
fzf, zoxide, eza und starship hängen sich selbst in zsh ein.

#programm("zsh",
  paket: "zsh",
  konfig: "programs.zsh",
  doku: "zshoptions(1)",
  art: "Shell",
)[
  Login-Shell (systemweit in `hosts/user.nix`), konfiguriert in `~/.config/zsh` mit
  Vorschlägen aus dem Verlauf, Syntaxfarben und großem Verlauf mit Zeitstempeln.
]

=== Deklarativ

#hm(datei: "modules/cli.nix")[```nix
programs.zsh = {
  enable = true;
  dotDir = "${config.xdg.configHome}/zsh";
  autosuggestion.enable = true;
  syntaxHighlighting.enable = true;
  autocd = true;
  history = {
    size = 100000;
    ignoreAllDups = true;
    extended = true;
  };
  shellAliases = {
    vu = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+";
    vd = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
  };
};
```]

=== Optionen

#optionen(
  ("programs.zsh.enable", "bool", "false",
    [Z-Shell für den Benutzer einrichten.], "zsh --version"),
  ("programs.zsh.dotDir", "str oder null", "XDG ab stateVersion 26.05",
    [Verzeichnis der zsh-Konfiguration. Mit `stateVersion` ≥ 26.05 ohnehin `~/.config/zsh`.], "ZDOTDIR"),
  ("programs.zsh.autosuggestion.enable", "bool", "false",
    [Grau eingeblendete Vorschläge aus dem Verlauf (zsh-autosuggestions).], "—"),
  ("programs.zsh.syntaxHighlighting.enable", "bool", "false",
    [Syntaxhervorhebung während der Eingabe.], "—"),
  ("programs.zsh.autocd", "bool oder null", "null",
    [Verzeichnisnamen direkt eingeben, um hineinzuwechseln.], "setopt autocd"),
  ("programs.zsh.history.size", "int", "10000",
    [Anzahl der Verlaufszeilen.], "HISTSIZE"),
  ("programs.zsh.history.ignoreAllDups", "bool", "false",
    [Doppelte Befehle: die ältere Kopie wird entfernt, auch wenn sie nicht direkt davor steht.],
    "setopt hist_ignore_all_dups"),
  ("programs.zsh.history.extended", "bool", "false",
    [Zeitstempel in der Verlaufsdatei speichern.], [`setopt extended_history` · `history -i`]),
  ("programs.zsh.history.share", "bool", "true",
    [Verlauf zwischen offenen Sitzungen teilen (Standard, nicht gesetzt).], "setopt share_history"),
  ("programs.zsh.history.ignoreSpace", "bool", "true",
    [Befehle mit führendem Leerzeichen nicht speichern (Standard).], "setopt hist_ignore_space"),
  ("programs.zsh.shellAliases", "attrs", "{ }",
    [Aliase: Name → Befehl.], "alias"),
)

=== Erweiterbar

#optionen(
  ("programs.zsh.initContent", "Zeilen", "\"\"",
    [Inhalt für `.zshrc`; Reihenfolge mit `lib.mkOrder` (500 früh, 1500 spät).], "zsh -x"),
  ("programs.zsh.historySubstringSearch.enable", "bool", "false",
    [Verlauf mit #kombi("Up") / #kombi("Down") nach dem bereits Getippten durchsuchen.], "—"),
  ("programs.zsh.defaultKeymap", "emacs | vicmd | viins oder null", "null",
    [Grundbelegung des Zeileneditors.], "bindkey -e · bindkey -v"),
  ("programs.zsh.dirHashes", "attrs", "{ }",
    [Benannte Verzeichnisse: `cd ~nixos` statt des vollen Pfads.], "hash -d"),
  ("programs.zsh.shellGlobalAliases", "attrs", "{ }",
    [Aliase, die überall in der Zeile ersetzt werden, z. B. `G = "| grep"`.], "alias -g"),
  ("programs.zsh.plugins", "Liste", "[ ]",
    [Weitere Plugins mit `name`, `src` und `file`.], "—"),
  ("programs.zsh.history.saveNoDups", "bool", "false",
    [Keine Duplikate in die Verlaufsdatei schreiben.], "setopt hist_save_no_dups"),
  ("programs.zsh.sessionVariables", "attrs", "{ }",
    [Umgebungsvariablen nur für zsh-Sitzungen.], "env"),
)

#programm("starship",
  paket: "starship",
  konfig: "programs.starship",
  doku: "starship.rs/config",
  art: "Prompt",
)[
  Schneller Prompt mit Git-Zweig und -Status, Exitcode und Laufzeiten; Farben von Stylix.
]

=== Deklarativ

#hm(datei: "modules/cli.nix")[```nix
programs.starship = {
  enable = true;
  settings.add_newline = false;
};
```]

=== Optionen

#optionen(
  ("programs.starship.enable", "bool", "false",
    [starship einschalten und in die Shell einhängen.], "starship explain"),
  ("programs.starship.settings", "TOML", "{ }",
    [Inhalt von `starship.toml`; alle Schlüssel unter starship.rs/config.], [`starship print-config` · `starship config`]),
)

=== Erweiterbar

#optionen(
  ("programs.starship.settings.command_duration.min_time", "int (ms)", "2000",
    [Laufzeit erst ab dieser Dauer anzeigen (im Repository auskommentiert). Schlüssel aus `starship.toml`.], "starship explain"),
  ("programs.starship.settings.format", "str", "$all",
    [Reihenfolge und Auswahl der Module im Prompt.], "starship print-config"),
  ("programs.starship.settings.nix_shell", "Abschnitt", none,
    [Anzeige innerhalb von `nix shell` / `nix develop`.], "starship module nix_shell"),
)

#programm("git",
  paket: "git · gh",
  konfig: "programs.git",
  doku: "git-config(1)",
  art: "Versionskontrolle",
)[
  Systemweit installiert, damit root und eine frische Maschine den Flake klonen können;
  Identität und Voreinstellungen im Home Manager. Passwörter für github.com liefert die
  GitHub-CLI.
]

=== Deklarativ

#nixos(datei: "hosts/default.nix")[```nix
programs.git.enable = true;
```]

#hm(datei: "modules/cli.nix")[```nix
programs.git = {
  enable = true;
  settings = {
    user.name = "Andri Berger";
    user.email = "211067859+andri-berger@users.noreply.github.com";
    init.defaultBranch = "main";
    pull.rebase = true;
    rebase.autoStash = true;
    credential."https://github.com".helper = [
      ""
      "${pkgs.gh}/bin/gh auth git-credential"
    ];
  };
};
```]

=== Optionen

#optionen(
  ("programs.git.enable (NixOS)", "bool", "false",
    [git systemweit installieren.], "git --version"),
  ("programs.git.enable (HM)", "bool", "false",
    [git für den Benutzer konfigurieren.], "git config --list --show-origin"),
  ("programs.git.settings", "attrs oder Liste", "{ }",
    [Inhalt von `~/.config/git/config`; Abschnitte als verschachtelte Attribute.],
    [`git config --global user.name` · `git-config(1)`]),
  ("settings.credential.<url>.helper", "Liste", none,
    [Leerer Eintrag setzt geerbte Helfer zurück, danach `gh` als Passwortquelle.],
    [`gh auth login` · `gh auth git-credential`]),
)

=== Erweiterbar

#optionen(
  ("programs.git.signing.format", "openpgp | ssh | x509 oder null", none,
    [Verfahren zum Signieren von Commits und Tags — mit `ssh` reicht der vorhandene SSH-Schlüssel.], "git config gpg.format"),
  ("programs.git.signing.key", "str oder null", "null",
    [Signierschlüssel (Fingerabdruck oder Pfad zum öffentlichen SSH-Schlüssel).], "git config user.signingkey"),
  ("programs.git.signing.signByDefault", "bool oder null", "null",
    [Commits und Tags standardmäßig signieren.], "git commit -S"),
  ("programs.git.ignores", "Liste", "[ ]",
    [Global ignorierte Muster, z. B. `result` (Nix-Build-Links) und `.direnv/`.], "git check-ignore -v"),
  ("programs.git.includes", "Liste", "[ ]",
    [Weitere Konfigurationsdateien, auch bedingt (`condition = "gitdir:~/arbeit/"`).], "git config --show-origin"),
  ("programs.git.lfs.enable", "bool", "false",
    [Git Large File Storage.], "git lfs status"),
  ("programs.delta.enable · enableGitIntegration", "bool", "false",
    [delta als Pager für `diff`, `log`, `show`, `blame` und als Filter für `add -p`.], "delta --help"),
  ("programs.lazygit.enable", "bool", "false",
    [Terminal-Oberfläche für git.], "lazygit"),
)

#programm("ripgrep",
  paket: "ripgrep",
  konfig: "programs.ripgrep",
  doku: "rg(1)",
  art: "Suche",
)[
  Schnelles rekursives grep (`rg`); Argumentliste vorbereitet, derzeit leer.
]

=== Deklarativ

#hm(datei: "modules/cli.nix")[```nix
programs.ripgrep = {
  enable = true;
  arguments = [
    # "--smart-case"
    # "--hidden"
    # "--glob=!.git/*"
  ];
};
```]

=== Optionen

#optionen(
  ("programs.ripgrep.enable", "bool", "false",
    [ripgrep installieren; setzt `RIPGREP_CONFIG_PATH`.], "rg --version"),
  ("programs.ripgrep.arguments", "Liste", "[ ]",
    [Argumente, die ripgrep jeweils wörtlich als eigenes Befehlszeilenargument erhält.],
    [`rg --smart-case` · `rg --hidden`]),
)

=== Erweiterbar

#optionen(
  ("programs.ripgrep-all.enable", "bool", "false",
    [rga: ripgrep auch in PDFs, E-Books, Office-Dateien und Archiven.], "rga --help"),
)

#programm("bat",
  paket: "bat",
  konfig: "programs.bat",
  doku: "bat(1)",
  art: "Dateianzeige",
)[
  `cat` mit Syntaxfarben: immer farbig, mit allen Rahmenelementen, ohne Pager.
]

=== Deklarativ

#hm(datei: "modules/cli.nix")[```nix
programs.bat = {
  enable = true;
  config = {
    wrap = "auto";
    paging = "never";
    color = "always";
    decorations = "always";
    italic-text = "always";
    style = "full";
  };
};
```]

=== Optionen

#optionen(
  ("programs.bat.enable", "bool", "false",
    [bat installieren.], "bat --version"),
  ("programs.bat.config", "attrs", "{ }",
    [Inhalt von `bat/config`; jeder Schlüssel entspricht einer Langoption.],
    [`bat --wrap --paging --color --decorations --italic-text --style` · `bat --config-file`]),
)

=== Erweiterbar

#optionen(
  ("programs.bat.extraPackages", "Liste von Paketen", "[ ]",
    [Zusatzwerkzeuge, z. B. `with pkgs.bat-extras; [ batman batgrep batdiff ]`.], "batman --help"),
  ("programs.bat.themes · syntaxes", "attrs", "{ }",
    [Eigene Farbschemata und Sprachdefinitionen (Sublime-Format).], "bat --list-themes"),
  ("programs.bat.config.map-syntax", "Liste", none,
    [Dateimuster einer Sprache zuordnen, z. B. `"*.conf:INI"`.], "bat --map-syntax"),
)

#programm("eza",
  paket: "eza",
  konfig: "programs.eza",
  doku: "eza(1)",
  art: "Verzeichnisliste",
)[
  Moderner `ls`-Ersatz mit Git-Status und Symbolen; die zsh-Integration setzt die Aliase
  `ls`, `ll`, `la`, `lt`, `lla`.
]

=== Deklarativ

#hm(datei: "modules/cli.nix")[```nix
programs.eza = {
  enable = true;
  git = true;
  icons = "auto";
  extraOptions = [ ];   # "--group-directories-first" "--header"
};
```]

=== Optionen

#optionen(
  ("programs.eza.enable", "bool", "false",
    [eza installieren.], "eza --version"),
  ("programs.eza.git", "bool", "false",
    [Git-Status jeder Datei anzeigen.], "eza --git"),
  ("programs.eza.icons", "null | auto | always | never", "null",
    [Symbole neben Dateinamen.], "eza --icons=auto"),
  ("programs.eza.extraOptions", "Liste", "[ ]",
    [Weitere Befehlszeilenoptionen für eza.], "eza --group-directories-first"),
)

=== Erweiterbar

#optionen(
  ("programs.eza.colors", "null | auto | always | never", "null",
    [Farbausgabe (`--color`).], "eza --color=always"),
  ("programs.eza.theme", "YAML oder Pfad", "{ }",
    [Eigenes Farbthema in `eza/theme.yml`.], "—"),
  ("programs.eza.enableZshIntegration", "bool", "home.shell-Standard",
    [Aliase `ls`, `ll`, `la`, `lt`, `lla` setzen; `false` behält das originale `ls`.], "alias ls"),
)

#programm("zoxide",
  paket: "zoxide",
  konfig: "programs.zoxide",
  doku: "zoxide(1)",
  art: "Verzeichnissprung",
)[
  `z <name>` springt in häufig besuchte Verzeichnisse; yazi aktualisiert dieselbe Datenbank.
]

=== Deklarativ

#hm(datei: "modules/cli.nix")[```nix
programs.zoxide = {
  enable = true;
  options = [ ];   # "--cmd cd"
};
```]

=== Optionen

#optionen(
  ("programs.zoxide.enable", "bool", "false",
    [zoxide installieren und in die Shell einhängen.], "zoxide query -ls"),
  ("programs.zoxide.options", "Liste", "[ ]",
    [Optionen für `zoxide init`.], "zoxide init zsh --cmd cd"),
)

=== Erweiterbar

#optionen(
  ("programs.zoxide.options = [ \"--cmd cd\" ]", "Liste", none,
    [`cd` und `cdi` statt `z` und `zi` (im Repository auskommentiert).], "zoxide init zsh --cmd cd"),
)

#programm("fzf",
  paket: "fzf",
  konfig: "programs.fzf",
  doku: "fzf(1)",
  art: "Unscharfe Auswahl",
)[
  #kombi("Ctrl+r") Verlauf, #kombi("Ctrl+t") Dateien, #kombi("Alt+c") Verzeichnisse — gespeist von fd.
]

=== Deklarativ

#hm(datei: "modules/cli.nix")[```nix
programs.fzf = {
  enable = true;
  defaultCommand = "fd --type f --hidden --exclude .git";
};
```]

=== Optionen

#optionen(
  ("programs.fzf.enable", "bool", "false",
    [fzf installieren und die Shell-Tastenkürzel einrichten.], "fzf --version"),
  ("programs.fzf.defaultCommand", "str oder null", "null",
    [Befehl, der fzf standardmäßig die Liste liefert.], "FZF_DEFAULT_COMMAND"),
)

=== Erweiterbar

#optionen(
  ("programs.fzf.defaultOptions", "Liste", "[ ]",
    [Standardoptionen, z. B. `--height 40%`, `--layout=reverse`, `--border`.], "FZF_DEFAULT_OPTS"),
  ("programs.fzf.fileWidget.command · options", "str · Liste", "null · [ ]",
    [Quelle und Optionen für #kombi("Ctrl+t"), z. B. Vorschau mit `bat --color=always {}`.], "FZF_CTRL_T_COMMAND"),
  ("programs.fzf.changeDirWidget.command · options", "str · Liste", "null · [ ]",
    [Quelle und Optionen für #kombi("Alt+c"), z. B. `fd --type d`.], "FZF_ALT_C_COMMAND"),
  ("programs.fzf.historyWidget.options", "Liste", "[ ]",
    [Optionen für #kombi("Ctrl+r"), z. B. `--exact`.], "FZF_CTRL_R_OPTS"),
)

#programm("home.packages",
  paket: "fd · gh · typst",
  konfig: "home.packages",
  doku: "fd(1) · gh(1) · typst help",
  art: "Pakete ohne Modul",
)[
  Werkzeuge ohne eigene Einstellungen: fd (auch Quelle für fzf), die GitHub-CLI und typst.
]

=== Deklarativ

#hm(datei: "modules/cli.nix")[```nix
home.packages = with pkgs; [ fd gh typst ];
```]

=== Optionen

#optionen(
  ("home.packages", "Liste von Paketen", "[ ]",
    [Pakete, die in der Benutzerumgebung erscheinen.], [`fd --help` · `gh --help` · `typst --help`]),
)

=== Erweiterbar

#optionen(
  ("programs.tealdeer.enable", "bool", "false",
    [Schnelle tldr-Seiten: Kurzbeispiele statt langer Manpages.], "tldr tar"),
  ("programs.btop.enable · settings", "bool · attrs", "false · { }",
    [Ressourcenmonitor im Terminal; Farben über Stylix.], "btop"),
)
