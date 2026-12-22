#import "../template/bauhaus.typ": *

= Neovim

`modules/neovim.nix` und `modules/nvim/`: Nix liefert alle Plugins, lazy.nvim lädt sie nur
(Tasten, Ereignisse, `opts`) und lädt nie etwas herunter. Versionen kommen aus dem Flake.

#programm("neovim",
  paket: "neovim",
  konfig: "programs.neovim",
  doku: ":help",
  art: "Editor",
)[
  Eigene Lua-Dateien bleiben unverändert im Repository und werden nach `~/.config/nvim`
  verlinkt. Sprachserver und Vorschauhelfer liegen nur im `PATH` von Neovim.
]

=== Deklarativ

#hm(datei: "modules/neovim.nix")[```nix
programs.neovim = {
  enable = true;
  defaultEditor = true;
  extraPackages = with pkgs; [ tinymist chafa pdf-preview procps jq ];
  plugins = [ (vp.nvim-treesitter.withPlugins (p: [ p.typst ])) ];
  initLua = ''
    vim.g.nix_lazy_nvim = "${vp.lazy-nvim}"
    vim.g.nix_lazy_plugins = "${lazyPlugins}"
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "typst",
      callback = function() pcall(vim.treesitter.start) end,
    })
    ${builtins.readFile ./nvim/init.lua}
  '';
};

xdg.configFile = {
  "nvim/lua".source = ./nvim/lua;
  "nvim/lsp".source = ./nvim/lsp;
  "preview/open" = { source = ./nvim/preview/open; executable = true; };
  "preview/user.js".source = ./nvim/preview/user.js;
  "preview/chrome".source = ./nvim/preview/chrome;
};
```]

=== Optionen

#optionen(
  ("programs.neovim.enable", "bool", "false",
    [Neovim installieren.], "nvim --version"),
  ("programs.neovim.defaultEditor", "bool", "false",
    [Neovim über `EDITOR` und `VISUAL` als Standardeditor setzen.], "echo $EDITOR"),
  ("programs.neovim.extraPackages", "Liste von Paketen", "[ ]",
    [Zusätzliche Pakete, die nvim zur Verfügung stehen.], ":checkhealth"),
  ("programs.neovim.plugins", "Liste (Paket oder Untermodul)", "[ ]",
    [Vim-Plugins, optional mit Konfiguration. Hier nur der Tree-sitter-Parser für Typst.], ":checkhealth nvim-treesitter"),
  ("programs.neovim.initLua", "Zeilen", "\"\"",
    [Inhalt von `init.lua`; Reihenfolge mit `lib.mkBefore`/`mkAfter` steuerbar.], ":edit $MYVIMRC"),
  ("xdg.configFile.<name>.source", "Pfad", none,
    [Datei oder Verzeichnis, das nach `~/.config/<name>` verlinkt wird.], "ls -l ~/.config/nvim"),
  ("xdg.configFile.<name>.executable", "bool oder null", "null",
    [Ausführbit setzen (Skript `preview/open`).], "—"),
)

=== Erweiterbar

#optionen(
  ("programs.neovim.viAlias · vimAlias · vimdiffAlias", "bool", "false",
    [`vi`, `vim` bzw. `vimdiff` starten Neovim.], "vim --version"),
  ("programs.neovim.withPython3", "bool", "false (stateVersion ≥ 26.05)",
    [Python-3-Provider für Python-Plugins.], ":checkhealth provider"),
  ("programs.neovim.withNodeJs", "bool", "false",
    [Node-Provider für Node-Plugins.], ":checkhealth provider"),
  ("programs.neovim.extraLuaPackages", "Funktion", none,
    [Lua-Pakete für Plugins, z. B. `ps: [ ps.magick ]`.], "—"),
  ("programs.neovim.extraPython3Packages", "Funktion", none,
    [Python-Pakete für Plugins.], "—"),
)

#programm("lazy.nvim",
  paket: "vimPlugins.lazy-nvim",
  konfig: "nvim/lua/lazies.lua",
  doku: ":help lazy.nvim",
  art: "Plugin-Lader",
)[
  Läuft im Entwicklungsmodus: jedes Plugin wird aus dem von Nix gebauten Ordner
  `lazyPlugins` (ein `linkFarm`) per Repository-Namen gefunden.
]

=== Deklarativ

#hm(datei: "modules/neovim.nix")[```nix
lazyPlugins = pkgs.linkFarm "lazy-plugins" {
  "auto-save.nvim"     = vp.auto-save-nvim;
  "flash.nvim"         = vp.flash-nvim;
  "fzf-lua"            = vp.fzf-lua;
  "nvim-web-devicons"  = vp.nvim-web-devicons;
  "plenary.nvim"       = vp.plenary-nvim;
  "remember.nvim"      = vp.remember-nvim;
  "scrollfix.nvim"     = scrollfix-nvim;
  "snacks.nvim"        = vp.snacks-nvim;
  "typst-preview.nvim" = vp.typst-preview-nvim;
  "yazi.nvim"          = vp.yazi-nvim;
};
```]

#konfig("modules/nvim/lua/lazies.lua", marke: "Lua")[```lua
require("lazy").setup({
  spec = { { import = "plugins" } },
  dev = { path = vim.g.nix_lazy_plugins, patterns = { "" }, fallback = false },
  install = { missing = false },
  checker = { enabled = false },
  change_detection = { enabled = false },
  lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json",
  performance = { reset_packpath = false, rtp = { reset = false } },
  rocks = { enabled = false },
})
```]

=== Optionen

#optionen(
  ("dev.path · dev.patterns", "Pfad · Liste", none,
    [Plugins, deren Name auf ein Muster passt, aus diesem lokalen Ordner laden. `""` passt auf alle.], ":Lazy"),
  ("dev.fallback", "bool", "false",
    [Fehlt ein Plugin lokal, nicht aus dem Netz holen.], "—"),
  ("install.missing", "bool", "true",
    [Fehlende Plugins beim Start installieren — hier aus.], ":Lazy install"),
  ("checker.enabled", "bool", "false",
    [Regelmäßig nach Updates suchen.], ":Lazy check"),
  ("lockfile", "Pfad", "config/lazy-lock.json",
    [Ort des Lockfiles; ungenutzt, aus `~/.config` herausgelegt.], "—"),
  ("performance.reset_packpath · rtp.reset", "bool", "true",
    [Paket- und Laufzeitpfad zurücksetzen. Aus, damit Stylix-Farben und der Typst-Parser aus Nix sichtbar bleiben.],
    ":set rtp?"),
  ("rocks.enabled", "bool", "true",
    [luarocks-Unterstützung; ohne Netzzugriff nicht nötig.], "—"),
)

#programm("nvim-treesitter",
  paket: "vimPlugins.nvim-treesitter",
  konfig: "programs.neovim.plugins",
  doku: ":help treesitter",
  art: "Syntax",
)[
  Nur der Typst-Parser samt Abfragen; gestartet per Autocommand beim Dateityp `typst`.
]

=== Optionen

#optionen(
  ("nvim-treesitter.withPlugins", "Funktion → Paket", none,
    [Baut nvim-treesitter mit genau den gewählten Parsern (hier `p.typst`).], ":InspectTree"),
)

#programm("flash.nvim",
  paket: "vimPlugins.flash-nvim",
  konfig: "nvim/lua/plugins/flash-1.lua",
  doku: ":help flash.nvim",
  art: "Bewegung",
)[
  Springen per Suchmarke, Standardoptionen; geladen bei `VeryLazy`.
]

=== Deklarativ

#konfig("modules/nvim/lua/plugins/flash-1.lua", marke: "Lua")[```lua
return {
  "folke/flash.nvim",
  event = "VeryLazy",
  opts = {},
  keys = {
    { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end },
    { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end },
    { "r", mode = "o", function() require("flash").remote() end },
    { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end },
    { "<c-s>", mode = { "c" }, function() require("flash").toggle() end },
  },
}
```]

=== Optionen

#optionen(
  ("opts", "Flash.Config", "{ }",
    [Standardkonfiguration von flash.nvim.], ":help flash.nvim-configuration"),
  ("keys", "Liste", none,
    [Tasten, die das Plugin laden und belegen (lazy.nvim-Spezifikation).], ":map s"),
)

#programm("fzf-lua",
  paket: "vimPlugins.fzf-lua",
  konfig: "nvim/lua/plugins/fzf-lua.lua",
  doku: ":help fzf-lua",
  art: "Auswahl",
)[
  Picker für Dateien, Grep, Puffer, Hilfe und Verlauf. Bilder werden mit chafa, PDFs mit
  dem eigenen Skript `pdf-preview` im Terminal vorgeschaut.
]

=== Deklarativ

#hm(datei: "modules/neovim.nix")[```nix
pdf-preview = pkgs.writeShellApplication {
  name = "pdf-preview";
  runtimeInputs = with pkgs; [ poppler-utils chafa ];
  text = ''pdftoppm -png -r 100 -f 1 -l 1 -singlefile "$1" | chafa "''${size[@]}" -'';
};
```]

#konfig("modules/nvim/lua/plugins/fzf-lua.lua", marke: "Lua")[```lua
keys = {
  { "<leader>ff", "<cmd>FzfLua files<cr>" },
  { "<leader>fg", "<cmd>FzfLua live_grep<cr>" },
  { "<leader>fb", "<cmd>FzfLua buffers<cr>" },
  { "<leader>fh", "<cmd>FzfLua helptags<cr>" },
  { "<leader>fr", "<cmd>FzfLua oldfiles<cr>" },
  { "<leader>fR", "<cmd>FzfLua resume<cr>" },
},
opts = {
  previewers = { builtin = { extensions = {
    ["png"] = { "chafa", "{file}" },  ["jpg"] = { "chafa", "{file}" },
    ["pdf"] = { "pdf-preview", "{file}" },
  } } },
},
```]

=== Optionen

#optionen(
  ("previewers.builtin.extensions", "Tabelle", "{ }",
    [Dateiendung → externer Befehl für die Vorschau im eingebauten Previewer.], ":FzfLua files"),
  ("dependencies", "Liste", none,
    [nvim-web-devicons für Dateisymbole (ebenfalls aus Nix).], "—"),
)

#programm("yazi.nvim",
  paket: "vimPlugins.yazi-nvim",
  konfig: "nvim/lua/plugins/yazi.lua",
  doku: ":help yazi.nvim",
  art: "Dateimanager",
)[
  yazi als schwebendes Fenster; netrw wird gar nicht erst geladen.
]

=== Deklarativ

#konfig("modules/nvim/lua/plugins/yazi.lua", marke: "Lua")[```lua
return {
  "mikavilpas/yazi.nvim",
  event = "VeryLazy",
  dependencies = { { "nvim-lua/plenary.nvim", lazy = true } },
  keys = {
    { "<leader>-", mode = { "n", "v" }, "<cmd>Yazi<cr>" },
    { "<leader>cw", "<cmd>Yazi cwd<cr>" },
    { "<c-up>", "<cmd>Yazi toggle<cr>" },
  },
  opts = {
    open_for_directories = false,
    keymaps = { show_help = "<f1>" },
  },
  init = function() vim.g.loaded_netrwPlugin = 1 end,
}
```]

=== Optionen

#optionen(
  ("open_for_directories", "bool", "false",
    [yazi statt netrw öffnen, wenn ein Verzeichnis bearbeitet wird.], "nvim ."),
  ("keymaps.show_help", "Taste", "<f1>",
    [Taste für die Hilfe im yazi-Fenster.], ":Yazi"),
)

#programm("scrollfix.nvim",
  paket: "vimUtils.buildVimPlugin",
  konfig: "nvim/lua/plugins/scrollfix.lua",
  doku: "github.com/trkwyk/scrollfix.nvim",
  art: "Ansicht",
)[
  Nicht in nixpkgs: selbst verpackt, auf eine Revision festgelegt. Hält den Cursor auf 66 %
  der Fensterhöhe.
]

=== Deklarativ

#hm(datei: "modules/neovim.nix")[```nix
scrollfix-nvim = pkgs.vimUtils.buildVimPlugin {
  pname = "scrollfix.nvim";
  version = "0-unstable-57ebbfe";
  src = pkgs.fetchFromGitHub {
    owner = "trkwyk"; repo = "scrollfix.nvim";
    rev = "57ebbfe28052586758e05a5dfde14a9cf81873c7";
    hash = "sha256-Fyxy/k83ckrKcYTW/E1Ukbqtx+5y8bFOeLm4cdBFpZA=";
  };
};
```]

#konfig("modules/nvim/lua/plugins/scrollfix.lua", marke: "Lua")[```lua
opts = { scrollfix = 66, fixeof = true, scrollinfo = false }
```]

=== Optionen

#optionen(
  ("scrollfix", "int (%)", "50",
    [Prozent der Fensterhöhe, auf der die Cursorzeile fixiert wird.], ":set scrolloff?"),
  ("fixeof", "bool", "true",
    [Auch am Dateiende fixieren und darunter Leerraum lassen.], "—"),
  ("scrollinfo", "bool", "false",
    [Hinweis anzeigen, wenn scrollfix eingreift.], "—"),
)

#programm("auto-save.nvim",
  paket: "vimPlugins.auto-save-nvim",
  konfig: "nvim/lua/plugins/auto-save.lua",
  doku: "github.com/okuuva/auto-save.nvim",
  art: "Speichern",
)[
  Automatisches Speichern mit Standardauslösern; geladen bei `InsertLeave`/`TextChanged`.
]

=== Optionen

#optionen(
  ("opts", "Tabelle", "{ }",
    [Standard: sofort bei `BufLeave`, `FocusLost`, `QuitPre`, `VimSuspend`; verzögert (1000 ms) nach `InsertLeave`, `TextChanged`.],
    ":ASToggle"),
  ("cmd · event", "Auslöser", none,
    [Lädt das Plugin beim Befehl `ASToggle` bzw. bei den Ereignissen.], ":Lazy"),
)

#programm("typst-preview.nvim",
  paket: "vimPlugins.typst-preview-nvim",
  konfig: "nvim/lua/plugins/preview.lua",
  doku: ":help typst-preview",
  art: "Vorschau",
)[
  Live-Vorschau in einem eigenen Firefox-Fenster (`~/.config/preview/open`, App-ID
  `typst-preview`), das Mango ohne Fokuswechsel öffnet. tinymist kommt aus Nix.
]

=== Deklarativ

#konfig("modules/nvim/lua/plugins/preview.lua", marke: "Lua")[```lua
opts = {
  follow_cursor = false,   -- handled in options.lua
  partial_rendering = true,
  invert_colors = 'always',
  open_cmd = vim.fn.expand('~/.config/preview/open') .. ' %s',
  dependencies_bin = { tinymist = 'tinymist' },
  get_root = function(path_of_main_file)
    return vim.fs.root(path_of_main_file, { "50 Marcel-Proust" })
      or os.getenv("TYPST_ROOT")
      or vim.fs.dirname(vim.fn.fnamemodify(path_of_main_file, ":p"))
  end,
},
```]

=== Optionen

#optionen(
  ("open_cmd", "Formatstring", "nil",
    [Befehl zum Öffnen der Vorschau-URL (`%s`).], ":TypstPreview"),
  ("invert_colors", "never | auto | always", "never",
    [Schwarz und Weiß in der Vorschau vertauschen.], "—"),
  ("partial_rendering", "bool", "true",
    [Nur den sichtbaren Teil rendern — deutlich schneller bei großen Dokumenten.], "—"),
  ("follow_cursor", "bool", "true",
    [Vorschau folgt dem Cursor; hier eigene Lösung in `options.lua`.], ":TypstPreviewFollowCursorToggle"),
  ("dependencies_bin", "Tabelle", "nil",
    [Pfade zu tinymist/websocat; überspringt den Download (auf NixOS nötig).], "—"),
  ("get_root", "Funktion", "Verzeichnis der Datei",
    [Projektwurzel bestimmen: Ordner mit „50 Marcel-Proust“, sonst `TYPST_ROOT`, sonst Dateiordner.],
    "typst compile --root"),
)

#programm("remember.nvim",
  paket: "vimPlugins.remember-nvim",
  konfig: "nvim/lua/plugins/remember.lua",
  doku: "github.com/vladdoster/remember.nvim",
  art: "Sitzung",
)[
  Öffnet Dateien an der letzten Bearbeitungsstelle; Commit-Nachrichten ausgenommen.
]

=== Optionen

#optionen(
  ("opts", "Tabelle", "{ }",
    [Standardverhalten (Port von vim-lastplace).], "—"),
)

#programm("snacks.nvim",
  paket: "vimPlugins.snacks-nvim",
  konfig: "nvim/lua/plugins/min-dim.lua",
  doku: ":help snacks-dim",
  art: "Fokus",
)[
  Aus der Sammlung snacks.nvim nur das Modul `dim`: Code außerhalb des aktuellen Bereichs
  wird abgedunkelt.
]

=== Optionen

#optionen(
  ("opts.dim", "Tabelle", "{ }",
    [Konfiguration des Moduls dim; leer = Standardwerte.], [`:lua Snacks.dim()`]),
)

#programm("tinymist",
  paket: "tinymist",
  konfig: "nvim/lsp/tinymist.lua",
  doku: "tinymist --help",
  art: "Sprachserver",
)[
  Typst-Sprachserver über die eingebaute LSP-Konfiguration von Neovim (`lsp/*.lua`);
  Formatierung mit typstyle, kein PDF-Export aus dem Editor.
]

=== Deklarativ

#konfig("modules/nvim/lsp/tinymist.lua", marke: "Lua")[```lua
return {
  cmd = { "tinymist" },
  filetypes = { "typst" },
  root_markers = { "50 Marcel-Proust", ".git", "typst.toml" },
  settings = {
    rootPath = os.getenv("TYPST_ROOT"),
    formatterMode = "typstyle",
    exportPdf = "never",
    semanticTokens = "disable",
  },
}
```]

=== Optionen

#optionen(
  ("root_markers", "Liste", none,
    [Dateien oder Ordner, die die Projektwurzel kennzeichnen.], ":checkhealth vim.lsp"),
  ("settings.rootPath", "Pfad", none,
    [Wurzel für absolute Importe; hier aus `TYPST_ROOT`.], "typst compile --root"),
  ("settings.formatterMode", "typstyle | typstfmt | disable", none,
    [Formatierer für `vim.lsp.buf.format()`.], "typstyle --help"),
  ("settings.exportPdf", "never | onSave | onType", none,
    [Wann tinymist ein PDF schreibt.], "typst compile"),
  ("settings.semanticTokens", "enable | disable", none,
    [Semantische Hervorhebung durch den Server; aus, Tree-sitter übernimmt.], "—"),
)
