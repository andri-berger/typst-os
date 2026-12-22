#import "../template/bauhaus.typ": *

= Neovim

`modules/neovim.nix` and `modules/nvim/`: Nix provides every plugin, lazy.nvim only loads
them (keys, events, `opts`) and never downloads anything. Versions come from the flake.

#programm("neovim",
  paket: "neovim",
  konfig: "programs.neovim",
  doku: ":help",
  art: "Editor",
)[
  The own Lua files stay unchanged in the repository and are linked to `~/.config/nvim`.
  Language servers and preview helpers live only on Neovim's `PATH`.
]

=== Declarative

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

=== Options

#optionen(
  ("programs.neovim.enable", "bool", "false",
    [Install Neovim.], "nvim --version"),
  ("programs.neovim.defaultEditor", "bool", "false",
    [Set Neovim as default editor via `EDITOR` and `VISUAL`.], "echo $EDITOR"),
  ("programs.neovim.extraPackages", "list of packages", "[ ]",
    [Extra packages available to nvim.], ":checkhealth"),
  ("programs.neovim.plugins", "list (package or submodule)", "[ ]",
    [Vim plugins, optionally with configuration. Here only the Tree-sitter parser for Typst.], ":checkhealth nvim-treesitter"),
  ("programs.neovim.initLua", "lines", "\"\"",
    [Contents of `init.lua`; order controllable with `lib.mkBefore`/`mkAfter`.], ":edit $MYVIMRC"),
  ("xdg.configFile.<name>.source", "path", none,
    [File or directory linked to `~/.config/<name>`.], "ls -l ~/.config/nvim"),
  ("xdg.configFile.<name>.executable", "bool or null", "null",
    [Set the execute bit (script `preview/open`).], "—"),
)

=== Extensible

#optionen(
  ("programs.neovim.viAlias · vimAlias · vimdiffAlias", "bool", "false",
    [`vi`, `vim` or `vimdiff` start Neovim.], "vim --version"),
  ("programs.neovim.withPython3", "bool", "false (stateVersion ≥ 26.05)",
    [Python 3 provider for Python plugins.], ":checkhealth provider"),
  ("programs.neovim.withNodeJs", "bool", "false",
    [Node provider for Node plugins.], ":checkhealth provider"),
  ("programs.neovim.extraLuaPackages", "function", none,
    [Lua packages for plugins, e.g. `ps: [ ps.magick ]`.], "—"),
  ("programs.neovim.extraPython3Packages", "function", none,
    [Python packages for plugins.], "—"),
)

#programm("lazy.nvim",
  paket: "vimPlugins.lazy-nvim",
  konfig: "nvim/lua/lazies.lua",
  doku: ":help lazy.nvim",
  art: "Plugin loader",
)[
  Runs in dev mode: every plugin is found by its repository name in the folder `lazyPlugins`
  (a `linkFarm`) that Nix builds.
]

=== Declarative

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

=== Options

#optionen(
  ("dev.path · dev.patterns", "path · list", none,
    [Load plugins whose name matches a pattern from this local folder. `""` matches all.], ":Lazy"),
  ("dev.fallback", "bool", "false",
    [If a plugin is missing locally, don't fetch it from the network.], "—"),
  ("install.missing", "bool", "true",
    [Install missing plugins on startup — off here.], ":Lazy install"),
  ("checker.enabled", "bool", "false",
    [Check for updates periodically.], ":Lazy check"),
  ("lockfile", "path", "config/lazy-lock.json",
    [Location of the lockfile; unused, moved out of `~/.config`.], "—"),
  ("performance.reset_packpath · rtp.reset", "bool", "true",
    [Reset package path and runtime path. Off, so Stylix colours and the Typst parser from Nix stay visible.],
    ":set rtp?"),
  ("rocks.enabled", "bool", "true",
    [luarocks support; not needed without network access.], "—"),
)

#programm("nvim-treesitter",
  paket: "vimPlugins.nvim-treesitter",
  konfig: "programs.neovim.plugins",
  doku: ":help treesitter",
  art: "Syntax",
)[
  Only the Typst parser with its queries; started by an autocommand for the file type `typst`.
]

=== Options

#optionen(
  ("nvim-treesitter.withPlugins", "function → package", none,
    [Builds nvim-treesitter with exactly the chosen parsers (here `p.typst`).], ":InspectTree"),
)

#programm("flash.nvim",
  paket: "vimPlugins.flash-nvim",
  konfig: "nvim/lua/plugins/flash-1.lua",
  doku: ":help flash.nvim",
  art: "Motion",
)[
  Jumping by search labels, default options; loaded on `VeryLazy`.
]

=== Declarative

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

=== Options

#optionen(
  ("opts", "Flash.Config", "{ }",
    [Default configuration of flash.nvim.], ":help flash.nvim-configuration"),
  ("keys", "list", none,
    [Keys that load and bind the plugin (lazy.nvim spec).], ":map s"),
)

#programm("fzf-lua",
  paket: "vimPlugins.fzf-lua",
  konfig: "nvim/lua/plugins/fzf-lua.lua",
  doku: ":help fzf-lua",
  art: "Picker",
)[
  Pickers for files, grep, buffers, help and history. Images are previewed with chafa, PDFs
  with the custom script `pdf-preview` in the terminal.
]

=== Declarative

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

=== Options

#optionen(
  ("previewers.builtin.extensions", "table", "{ }",
    [File extension → external command for previewing in the builtin previewer.], ":FzfLua files"),
  ("dependencies", "list", none,
    [nvim-web-devicons for file icons (also from Nix).], "—"),
)

#programm("yazi.nvim",
  paket: "vimPlugins.yazi-nvim",
  konfig: "nvim/lua/plugins/yazi.lua",
  doku: ":help yazi.nvim",
  art: "File manager",
)[
  yazi as a floating window; netrw is not loaded at all.
]

=== Declarative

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

=== Options

#optionen(
  ("open_for_directories", "bool", "false",
    [Open yazi instead of netrw when editing a directory.], "nvim ."),
  ("keymaps.show_help", "key", "<f1>",
    [Key for the help in the yazi window.], ":Yazi"),
)

#programm("scrollfix.nvim",
  paket: "vimUtils.buildVimPlugin",
  konfig: "nvim/lua/plugins/scrollfix.lua",
  doku: "github.com/trkwyk/scrollfix.nvim",
  art: "View",
)[
  Not in nixpkgs: packaged by hand and pinned to a revision. Keeps the cursor at 66 % of the
  window height.
]

=== Declarative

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

=== Options

#optionen(
  ("scrollfix", "int (%)", "50",
    [Percentage of the window height at which the cursor line is fixed.], ":set scrolloff?"),
  ("fixeof", "bool", "true",
    [Also fix it near the end of the file and leave space below.], "—"),
  ("scrollinfo", "bool", "false",
    [Show a message when scrollfix steps in.], "—"),
)

#programm("auto-save.nvim",
  paket: "vimPlugins.auto-save-nvim",
  konfig: "nvim/lua/plugins/auto-save.lua",
  doku: "github.com/okuuva/auto-save.nvim",
  art: "Saving",
)[
  Automatic saving with the default triggers; loaded on `InsertLeave`/`TextChanged`.
]

=== Options

#optionen(
  ("opts", "table", "{ }",
    [Default: immediately on `BufLeave`, `FocusLost`, `QuitPre`, `VimSuspend`; deferred (1000 ms) after `InsertLeave`, `TextChanged`.],
    ":ASToggle"),
  ("cmd · event", "triggers", none,
    [Loads the plugin on the command `ASToggle` or on these events.], ":Lazy"),
)

#programm("typst-preview.nvim",
  paket: "vimPlugins.typst-preview-nvim",
  konfig: "nvim/lua/plugins/preview.lua",
  doku: ":help typst-preview",
  art: "Preview",
)[
  Live preview in a dedicated Firefox window (`~/.config/preview/open`, app ID
  `typst-preview`) that Mango opens without stealing focus. tinymist comes from Nix.
]

=== Declarative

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

=== Options

#optionen(
  ("open_cmd", "format string", "nil",
    [Command to open the preview URL (`%s`).], ":TypstPreview"),
  ("invert_colors", "never | auto | always", "never",
    [Invert black and white in the preview.], "—"),
  ("partial_rendering", "bool", "true",
    [Only render the visible part — much faster for large documents.], "—"),
  ("follow_cursor", "bool", "true",
    [The preview follows the cursor; here handled in `options.lua` instead.], ":TypstPreviewFollowCursorToggle"),
  ("dependencies_bin", "table", "nil",
    [Paths to tinymist/websocat; skips the download (necessary on NixOS).], "—"),
  ("get_root", "function", "directory of the file",
    [Determine the project root: folder containing "50 Marcel-Proust", else `TYPST_ROOT`, else the file's folder.],
    "typst compile --root"),
)

#programm("remember.nvim",
  paket: "vimPlugins.remember-nvim",
  konfig: "nvim/lua/plugins/remember.lua",
  doku: "github.com/vladdoster/remember.nvim",
  art: "Session",
)[
  Reopens files at the last edit position; commit messages are excluded.
]

=== Options

#optionen(
  ("opts", "table", "{ }",
    [Default behaviour (port of vim-lastplace).], "—"),
)

#programm("snacks.nvim",
  paket: "vimPlugins.snacks-nvim",
  konfig: "nvim/lua/plugins/min-dim.lua",
  doku: ":help snacks-dim",
  art: "Focus",
)[
  From the snacks.nvim collection only the `dim` module: code outside the current scope is
  dimmed.
]

=== Options

#optionen(
  ("opts.dim", "table", "{ }",
    [Configuration of the dim module; empty = defaults.], [`:lua Snacks.dim()`]),
)

#programm("tinymist",
  paket: "tinymist",
  konfig: "nvim/lsp/tinymist.lua",
  doku: "tinymist --help",
  art: "Language server",
)[
  Typst language server via Neovim's builtin LSP configuration (`lsp/*.lua`); formatting with
  typstyle, no PDF export from the editor.
]

=== Declarative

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

=== Options

#optionen(
  ("root_markers", "list", none,
    [Files or folders marking the project root.], ":checkhealth vim.lsp"),
  ("settings.rootPath", "path", none,
    [Root for absolute imports; here from `TYPST_ROOT`.], "typst compile --root"),
  ("settings.formatterMode", "typstyle | typstfmt | disable", none,
    [Formatter for `vim.lsp.buf.format()`.], "typstyle --help"),
  ("settings.exportPdf", "never | onSave | onType", none,
    [When tinymist writes a PDF.], "typst compile"),
  ("settings.semanticTokens", "enable | disable", none,
    [Semantic highlighting by the server; off, Tree-sitter takes over.], "—"),
)
