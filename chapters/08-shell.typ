#import "../template/bauhaus.typ": *

= Shell & CLI

`modules/cli.nix` (Home Manager): the shell and the plain command-line tools. fzf, zoxide,
eza and starship hook into zsh on their own.

#programm("zsh",
  paket: "zsh",
  konfig: "programs.zsh",
  doku: "zshoptions(1)",
  art: "Shell",
)[
  Login shell (system-wide in `hosts/user.nix`), configured in `~/.config/zsh` with
  suggestions from history, syntax colours and a large history with timestamps.
]

=== Declarative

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

=== Options

#optionen(
  ("programs.zsh.enable", "bool", "false",
    [Set up the Z shell for the user.], "zsh --version"),
  ("programs.zsh.dotDir", "str or null", "XDG from stateVersion 26.05",
    [Directory of the zsh configuration. With `stateVersion` ≥ 26.05 it is `~/.config/zsh` anyway.], "ZDOTDIR"),
  ("programs.zsh.autosuggestion.enable", "bool", "false",
    [Grey suggestions from history (zsh-autosuggestions).], "—"),
  ("programs.zsh.syntaxHighlighting.enable", "bool", "false",
    [Syntax highlighting while typing.], "—"),
  ("programs.zsh.autocd", "bool or null", "null",
    [Type a directory name to change into it.], "setopt autocd"),
  ("programs.zsh.history.size", "int", "10000",
    [Number of history lines to keep.], "HISTSIZE"),
  ("programs.zsh.history.ignoreAllDups", "bool", "false",
    [Duplicate commands: the older copy is removed, even if it is not the previous one.],
    "setopt hist_ignore_all_dups"),
  ("programs.zsh.history.extended", "bool", "false",
    [Save timestamps into the history file.], [`setopt extended_history` · `history -i`]),
  ("programs.zsh.history.share", "bool", "true",
    [Share history between open sessions (default, not set).], "setopt share_history"),
  ("programs.zsh.history.ignoreSpace", "bool", "true",
    [Don't save commands with a leading space (default).], "setopt hist_ignore_space"),
  ("programs.zsh.shellAliases", "attrs", "{ }",
    [Aliases: name → command.], "alias"),
)

=== Extensible

#optionen(
  ("programs.zsh.initContent", "lines", "\"\"",
    [Content for `.zshrc`; order with `lib.mkOrder` (500 early, 1500 late).], "zsh -x"),
  ("programs.zsh.historySubstringSearch.enable", "bool", "false",
    [Search history with #kombi("Up") / #kombi("Down") for what is already typed.], "—"),
  ("programs.zsh.defaultKeymap", "emacs | vicmd | viins or null", "null",
    [Base keymap of the line editor.], "bindkey -e · bindkey -v"),
  ("programs.zsh.dirHashes", "attrs", "{ }",
    [Named directories: `cd ~nixos` instead of the full path.], "hash -d"),
  ("programs.zsh.shellGlobalAliases", "attrs", "{ }",
    [Aliases substituted anywhere on the line, e.g. `G = "| grep"`.], "alias -g"),
  ("programs.zsh.plugins", "list", "[ ]",
    [More plugins with `name`, `src` and `file`.], "—"),
  ("programs.zsh.history.saveNoDups", "bool", "false",
    [Don't write duplicates into the history file.], "setopt hist_save_no_dups"),
  ("programs.zsh.sessionVariables", "attrs", "{ }",
    [Environment variables for zsh sessions only.], "env"),
)

#programm("starship",
  paket: "starship",
  konfig: "programs.starship",
  doku: "starship.rs/config",
  art: "Prompt",
)[
  Fast prompt with git branch and status, exit code and durations; colours from Stylix.
]

=== Declarative

#hm(datei: "modules/cli.nix")[```nix
programs.starship = {
  enable = true;
  settings.add_newline = false;
};
```]

=== Options

#optionen(
  ("programs.starship.enable", "bool", "false",
    [Enable starship and hook it into the shell.], "starship explain"),
  ("programs.starship.settings", "TOML", "{ }",
    [Contents of `starship.toml`; all keys at starship.rs/config.], [`starship print-config` · `starship config`]),
)

=== Extensible

#optionen(
  ("programs.starship.settings.command_duration.min_time", "int (ms)", "2000",
    [Only show the duration above this time (commented out in the repository). Key from `starship.toml`.], "starship explain"),
  ("programs.starship.settings.format", "str", "$all",
    [Order and selection of the modules in the prompt.], "starship print-config"),
  ("programs.starship.settings.nix_shell", "section", none,
    [Indicator inside `nix shell` / `nix develop`.], "starship module nix_shell"),
)

#programm("git",
  paket: "git · gh",
  konfig: "programs.git",
  doku: "git-config(1)",
  art: "Version control",
)[
  Installed system-wide so root and a fresh machine can clone the flake; identity and defaults
  in Home Manager. Passwords for github.com come from the GitHub CLI.
]

=== Declarative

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

=== Options

#optionen(
  ("programs.git.enable (NixOS)", "bool", "false",
    [Install git system-wide.], "git --version"),
  ("programs.git.enable (HM)", "bool", "false",
    [Configure git for the user.], "git config --list --show-origin"),
  ("programs.git.settings", "attrs or list", "{ }",
    [Contents of `~/.config/git/config`; sections as nested attributes.],
    [`git config --global user.name` · `git-config(1)`]),
  ("settings.credential.<url>.helper", "list", none,
    [An empty entry resets inherited helpers, then `gh` becomes the password source.],
    [`gh auth login` · `gh auth git-credential`]),
)

=== Extensible

#optionen(
  ("programs.git.signing.format", "openpgp | ssh | x509 or null", none,
    [Method for signing commits and tags — with `ssh` the existing SSH key is enough.], "git config gpg.format"),
  ("programs.git.signing.key", "str or null", "null",
    [Signing key (fingerprint or path to the public SSH key).], "git config user.signingkey"),
  ("programs.git.signing.signByDefault", "bool or null", "null",
    [Sign commits and tags by default.], "git commit -S"),
  ("programs.git.ignores", "list", "[ ]",
    [Globally ignored patterns, e.g. `result` (Nix build links) and `.direnv/`.], "git check-ignore -v"),
  ("programs.git.includes", "list", "[ ]",
    [More configuration files, also conditional (`condition = "gitdir:~/work/"`).], "git config --show-origin"),
  ("programs.git.lfs.enable", "bool", "false",
    [Git Large File Storage.], "git lfs status"),
  ("programs.delta.enable · enableGitIntegration", "bool", "false",
    [delta as pager for `diff`, `log`, `show`, `blame` and as filter for `add -p`.], "delta --help"),
  ("programs.lazygit.enable", "bool", "false",
    [Terminal UI for git.], "lazygit"),
)

#programm("ripgrep",
  paket: "ripgrep",
  konfig: "programs.ripgrep",
  doku: "rg(1)",
  art: "Search",
)[
  Fast recursive grep (`rg`); the argument list is prepared but currently empty.
]

=== Declarative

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

=== Options

#optionen(
  ("programs.ripgrep.enable", "bool", "false",
    [Install ripgrep; sets `RIPGREP_CONFIG_PATH`.], "rg --version"),
  ("programs.ripgrep.arguments", "list", "[ ]",
    [Arguments ripgrep receives verbatim, each as its own command-line argument.],
    [`rg --smart-case` · `rg --hidden`]),
)

=== Extensible

#optionen(
  ("programs.ripgrep-all.enable", "bool", "false",
    [rga: ripgrep also inside PDFs, e-books, office files and archives.], "rga --help"),
)

#programm("bat",
  paket: "bat",
  konfig: "programs.bat",
  doku: "bat(1)",
  art: "File viewer",
)[
  `cat` with syntax colours: always coloured, with all decorations, without a pager.
]

=== Declarative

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

=== Options

#optionen(
  ("programs.bat.enable", "bool", "false",
    [Install bat.], "bat --version"),
  ("programs.bat.config", "attrs", "{ }",
    [Contents of `bat/config`; every key corresponds to a long option.],
    [`bat --wrap --paging --color --decorations --italic-text --style` · `bat --config-file`]),
)

=== Extensible

#optionen(
  ("programs.bat.extraPackages", "list of packages", "[ ]",
    [Extra tools, e.g. `with pkgs.bat-extras; [ batman batgrep batdiff ]`.], "batman --help"),
  ("programs.bat.themes · syntaxes", "attrs", "{ }",
    [Custom colour schemes and language definitions (Sublime format).], "bat --list-themes"),
  ("programs.bat.config.map-syntax", "list", none,
    [Map file patterns to a language, e.g. `"*.conf:INI"`.], "bat --map-syntax"),
)

#programm("eza",
  paket: "eza",
  konfig: "programs.eza",
  doku: "eza(1)",
  art: "Directory listing",
)[
  Modern `ls` replacement with git status and icons; the zsh integration sets the aliases
  `ls`, `ll`, `la`, `lt`, `lla`.
]

=== Declarative

#hm(datei: "modules/cli.nix")[```nix
programs.eza = {
  enable = true;
  git = true;
  icons = "auto";
  extraOptions = [ ];   # "--group-directories-first" "--header"
};
```]

=== Options

#optionen(
  ("programs.eza.enable", "bool", "false",
    [Install eza.], "eza --version"),
  ("programs.eza.git", "bool", "false",
    [Show the git status of each file.], "eza --git"),
  ("programs.eza.icons", "null | auto | always | never", "null",
    [Icons next to file names.], "eza --icons=auto"),
  ("programs.eza.extraOptions", "list", "[ ]",
    [Further command-line options for eza.], "eza --group-directories-first"),
)

=== Extensible

#optionen(
  ("programs.eza.colors", "null | auto | always | never", "null",
    [Colour output (`--color`).], "eza --color=always"),
  ("programs.eza.theme", "YAML or path", "{ }",
    [Custom colour theme in `eza/theme.yml`.], "—"),
  ("programs.eza.enableZshIntegration", "bool", "home.shell default",
    [Set the aliases `ls`, `ll`, `la`, `lt`, `lla`; `false` keeps the original `ls`.], "alias ls"),
)

#programm("zoxide",
  paket: "zoxide",
  konfig: "programs.zoxide",
  doku: "zoxide(1)",
  art: "Directory jumping",
)[
  `z <name>` jumps to frequently visited directories; yazi updates the same database.
]

=== Declarative

#hm(datei: "modules/cli.nix")[```nix
programs.zoxide = {
  enable = true;
  options = [ ];   # "--cmd cd"
};
```]

=== Options

#optionen(
  ("programs.zoxide.enable", "bool", "false",
    [Install zoxide and hook it into the shell.], "zoxide query -ls"),
  ("programs.zoxide.options", "list", "[ ]",
    [Options for `zoxide init`.], "zoxide init zsh --cmd cd"),
)

=== Extensible

#optionen(
  ("programs.zoxide.options = [ \"--cmd cd\" ]", "list", none,
    [`cd` and `cdi` instead of `z` and `zi` (commented out in the repository).], "zoxide init zsh --cmd cd"),
)

#programm("fzf",
  paket: "fzf",
  konfig: "programs.fzf",
  doku: "fzf(1)",
  art: "Fuzzy finder",
)[
  #kombi("Ctrl+r") history, #kombi("Ctrl+t") files, #kombi("Alt+c") directories — fed by fd.
]

=== Declarative

#hm(datei: "modules/cli.nix")[```nix
programs.fzf = {
  enable = true;
  defaultCommand = "fd --type f --hidden --exclude .git";
};
```]

=== Options

#optionen(
  ("programs.fzf.enable", "bool", "false",
    [Install fzf and set up the shell key bindings.], "fzf --version"),
  ("programs.fzf.defaultCommand", "str or null", "null",
    [Command that feeds fzf its list by default.], "FZF_DEFAULT_COMMAND"),
)

=== Extensible

#optionen(
  ("programs.fzf.defaultOptions", "list", "[ ]",
    [Default options, e.g. `--height 40%`, `--layout=reverse`, `--border`.], "FZF_DEFAULT_OPTS"),
  ("programs.fzf.fileWidget.command · options", "str · list", "null · [ ]",
    [Source and options for #kombi("Ctrl+t"), e.g. a preview with `bat --color=always {}`.], "FZF_CTRL_T_COMMAND"),
  ("programs.fzf.changeDirWidget.command · options", "str · list", "null · [ ]",
    [Source and options for #kombi("Alt+c"), e.g. `fd --type d`.], "FZF_ALT_C_COMMAND"),
  ("programs.fzf.historyWidget.options", "list", "[ ]",
    [Options for #kombi("Ctrl+r"), e.g. `--exact`.], "FZF_CTRL_R_OPTS"),
)

#programm("home.packages",
  paket: "fd · gh · typst",
  konfig: "home.packages",
  doku: "fd(1) · gh(1) · typst help",
  art: "Packages without a module",
)[
  Tools without settings of their own: fd (also the source for fzf), the GitHub CLI and typst.
]

=== Declarative

#hm(datei: "modules/cli.nix")[```nix
home.packages = with pkgs; [ fd gh typst ];
```]

=== Options

#optionen(
  ("home.packages", "list of packages", "[ ]",
    [Packages that appear in the user environment.], [`fd --help` · `gh --help` · `typst --help`]),
)

=== Extensible

#optionen(
  ("programs.tealdeer.enable", "bool", "false",
    [Fast tldr pages: short examples instead of long man pages.], "tldr tar"),
  ("programs.btop.enable · settings", "bool · attrs", "false · { }",
    [Resource monitor in the terminal; colours via Stylix.], "btop"),
)
