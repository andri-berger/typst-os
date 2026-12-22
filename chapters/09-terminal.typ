#import "../template/bauhaus.typ": *

= Terminal, Files & Media

`modules/viewers.nix` and `modules/yazi.nix` (Home Manager): terminal, file manager, video,
PDF, images and wallpaper. Colours from Stylix throughout.

#programm("ghostty",
  paket: "ghostty",
  konfig: "programs.ghostty",
  doku: "ghostty +show-config --docs",
  art: "Terminal",
)[
  Font via the fontconfig alias "Terminal". Two extra bindings make zooming possible on the
  Swiss keyboard, where `=` sits on #kombi("Shift+0").
]

=== Declarative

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

=== Options

#optionen(
  ("programs.ghostty.enable", "bool", "false",
    [Install Ghostty.], "ghostty +version"),
  ("programs.ghostty.settings", "attrs (lists for repeated keys)", "{ }",
    [Contents of `ghostty/config`; every key also works as `--key=value`.],
    [`ghostty --window-padding-x=6` · `ghostty +list-keybinds`]),
)

=== Extensible

#optionen(
  ("programs.ghostty.enableZshIntegration", "bool", "home.shell default",
    [Shell integration also in nested shells.], "—"),
  ("programs.ghostty.clearDefaultKeybinds", "bool", "false",
    [Remove all default bindings and use only your own `keybind`.], "ghostty +list-keybinds"),
  ("programs.ghostty.themes", "attrs", "{ }",
    [Custom colour schemes under `ghostty/themes`.], "ghostty +list-themes"),
  ("programs.ghostty.settings.copy-on-select", "bool | clipboard", none,
    [Copy the selection immediately (key from the Ghostty reference).], "ghostty +show-config --docs"),
  ("programs.ghostty.settings.confirm-close-surface", "bool", none,
    [Ask before closing with a running process.], "ghostty +show-config"),
  ("programs.ghostty.settings.shell-integration-features", "str", none,
    [Features of the shell integration, e.g. `no-cursor,sudo,title`.], "ghostty +show-config"),
)

#programm("yazi",
  paket: "yazi",
  konfig: "programs.yazi",
  doku: "yazi-rs.github.io",
  art: "File manager",
)[
  Start it with `y`: on quit the shell stays in the last directory. DuckDB previews for
  tables, automatic layout by window width, openers for zathura, nvim, mpv and swayimg.
]

=== Declarative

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

=== Options

#optionen(
  ("programs.yazi.enable", "bool", "false",
    [Install yazi.], "yazi --version"),
  ("programs.yazi.extraPackages", "list of packages", "[ ]",
    [Packages on the `PATH` of the yazi wrapper — preview tools without a global install.], "—"),
  ("programs.yazi.plugins", "attrs (package or package/setup/settings)", "{ }",
    [Lua plugins. With `setup = true`, `require("name"):setup()` is generated before `initLua`.], "ya pkg list"),
  ("programs.yazi.initLua", "path or lines", "null",
    [Contents of `yazi/init.lua`.], "—"),
  ("programs.yazi.settings", "TOML", "{ }",
    [Contents of `yazi.toml`: view, openers, rules, previews.], "—"),
  ("programs.yazi.keymap", "TOML", "{ }",
    [Contents of `keymap.toml`.], "~ (help in yazi)"),
  ("programs.yazi.shellWrapperName", "str", "y (stateVersion ≥ 26.05)",
    [Name of the shell wrapper that takes over the directory on quit.], "y"),
)

=== Extensible

#optionen(
  ("programs.yazi.plugins", "attrs", none,
    [More plugins from `pkgs.yaziPlugins`, e.g. `git`, `full-border`, `smart-enter`, `chmod`, `mount`, `ouch`.], "ya pkg list"),
  ("programs.yazi.flavors", "attrs", "{ }",
    [Ready-made themes under `yazi/flavors/<name>.yazi`.], "—"),
  ("programs.yazi.theme", "TOML", "{ }",
    [Contents of `theme.toml` (Stylix already sets the colours).], "—"),
  ("programs.yazi.vfs", "TOML", "{ }",
    [Remote file systems, e.g. SFTP servers, as virtual directories.], "—"),
)

#programm("mpv",
  paket: "mpv",
  konfig: "programs.mpv",
  doku: "mpv(1)",
  art: "Media player",
)[
  On-screen display (OSD) top left with a thin bar; the window opens immediately.
]

=== Declarative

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
    # … further osd-bar-* details
  };
};
```]

=== Options

#optionen(
  ("programs.mpv.enable", "bool", "false",
    [Install mpv.], "mpv --version"),
  ("programs.mpv.config", "attrs", "{ }",
    [Contents of `mpv/mpv.conf`; every key is an mpv option.],
    [`mpv --osd-level=1` · `mpv --list-options`]),
  ("programs.mpv.bindings", "attrs", "{ }",
    [Contents of `mpv/input.conf` (not used here).], "mpv --input-test"),
)

=== Extensible

#optionen(
  ("programs.mpv.scripts", "list of packages", "[ ]",
    [Scripts, e.g. `with pkgs.mpvScripts; [ mpris uosc thumbfast sponsorblock ]` — media keys, modern UI, thumbnails.], "playerctl status"),
  ("programs.mpv.config.save-position-on-quit", "bool", none,
    [Remember the playback position. Also useful: `hwdec = "auto-safe"`, `ytdl-format`.], "mpv --save-position-on-quit"),
  ("programs.mpv.profiles · defaultProfiles", "attrs · list", "{ } · [ ]",
    [Named groups of settings, e.g. for displays or music.], "mpv --profile=help"),
  ("programs.mpv.scriptOpts", "attrs", "{ }",
    [Options for scripts under `script-opts/`.], "—"),
  ("programs.mpv.bindings · extraInput", "attrs · lines", "{ } · \"\"",
    [Custom key bindings in `input.conf`.], "mpv --input-test"),
)

#programm("zathura",
  paket: "zathura",
  konfig: "programs.zathura",
  doku: "zathurarc(5)",
  art: "PDF viewer",
)[
  The selection goes to the clipboard, large scroll and zoom steps, the document opens with
  the best fit.
]

=== Declarative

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

=== Options

#optionen(
  ("programs.zathura.enable", "bool", "false",
    [Install zathura.], "zathura --version"),
  ("programs.zathura.options", "attrs", "{ }",
    [Make `:set` options permanent; all options in `zathurarc(5)`.], [`:set scroll-step 50` (in zathura)]),
)

=== Extensible

#optionen(
  ("programs.zathura.mappings", "attrs", "{ }",
    [Permanent `:map` bindings, also per mode: `"[normal] <C-b>" = "scroll left"`.], ":map (in zathura)"),
  ("programs.zathura.options.recolor-keephue", "bool", none,
    [Keep the hue of images when recolouring.], ":set recolor-keephue true"),
  ("programs.zathura.options.synctex", "bool", none,
    [Backward search from the PDF into the source (LaTeX).], "zathura --synctex-forward"),
  ("programs.zathura.extraConfig", "lines", "\"\"",
    [Further commands for `zathurarc`, e.g. `include`.], "zathurarc(5)"),
)

#programm("swayimg",
  paket: "swayimg",
  konfig: "home.packages",
  doku: "swayimg(1)",
  art: "Image viewer",
)[
  With its default configuration; only the package is installed.
]

=== Declarative

#hm(datei: "modules/viewers.nix")[```nix
home.packages = [ pkgs.swayimg ];
```]

=== Options

#optionen(
  ("home.packages", "list of packages", "[ ]",
    [Packages of the user environment. For custom settings there is `programs.swayimg.initLua`.],
    "swayimg --help"),
)

=== Extensible

#optionen(
  ("programs.swayimg.enable", "bool", "false",
    [swayimg through Home Manager instead of `home.packages` — required for `initLua`.], "swayimg --version"),
  ("programs.swayimg.initLua", "path or lines", "null",
    [Lua configuration in `swayimg/init.lua`: scaling, text, custom keys (e.g. delete in the gallery).], "swayimg -c file.lua"),
)

#programm("wpaperd",
  paket: "wpaperd",
  konfig: "services.wpaperd",
  doku: "github.com/danyspin97/wpaperd",
  art: "Wallpaper",
)[
  Changes the picture every minute at random from a folder; starts with the Wayland session.
]

=== Declarative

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

=== Options

#optionen(
  ("services.wpaperd.enable", "bool", "false",
    [Start wpaperd as a user service.], [`systemctl --user status wpaperd`]),
  ("services.wpaperd.settings", "TOML", "{ }",
    [Contents of `wpaperd/wallpaper.toml`; sections `default`, `any` or an output name.],
    [`wpaperctl next` · `wpaperctl toggle-pause`]),
)

#hinweis[The path `/home/blinux-3/…` is still from the old machine — it probably does not exist
on the hosts with user `andriberger`.]

=== Extensible

#optionen(
  ("services.wpaperd.settings.<output>", "section", none,
    [Settings per output, e.g. `eDP-1` or `HDMI-A-1`, instead of only `any`.], "wlr-randr"),
  ("services.wpaperd.settings.<section>.exec", "path", none,
    [Script run on every change, called with output and picture.], "—"),
  ("services.wpaperd.settings.<section>.recursive · queue-size", "bool · int", "true · 10",
    [Search subfolders; queue length for `random`.], "wpaperctl all-wallpapers"),
)
