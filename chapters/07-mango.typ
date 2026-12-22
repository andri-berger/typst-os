#import "../template/bauhaus.typ": *

= Mango Session

`modules/mango.nix`: the compositor from nixpkgs, the user configuration through the mango
flake's Home Manager module, login via greetd, plus lock screen and notifications.

#programm("mango",
  paket: "mango",
  konfig: "programs.mango · wayland.windowManager.mango",
  doku: "mangowm.github.io",
  art: "Wayland compositor",
)[
  The NixOS module installs compositor, session and portals. The HM module writes the
  configuration, checks it at build time with `mango -p` and starts `graphical-session.target`,
  which wpaperd and udiskie are attached to.
]

=== Declarative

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

=== Options

#optionen(
  ("programs.mango.enable", "bool", "false",
    [Enable Mango, a Wayland compositor based on dwl and scenefx.], "mango"),
  ("programs.mango.package", "package", "pkgs.mango",
    [The mango package to use.], "mango -v"),
  ("wayland.windowManager.mango.enable", "bool", "false",
    [Write the user configuration for mangowm (flake module).], [`mango -p` (check config)]),
  ("wayland.windowManager.mango.package", "package", "mango-nightly",
    [Package of the HM module; set to the nixpkgs package here so both match.], "—"),
  ("wayland.windowManager.mango.settings", "Mango value", "{ }",
    [Configuration in Nix. Repeated keys as lists (`bind`, `tag_rule`); nested names are joined with `_`.],
    [`mmsg get all-monitors` · `mmsg watch all-tags`]),
  ("wayland.windowManager.mango.autostart_sh", "lines", "\"\"",
    [Shell script on startup, without shebang; becomes `~/.config/mango/autostart.sh` with a matching `exec_once`.],
    "mmsg dispatch …"),
  ("environment.systemPackages", "list", "[ ]",
    [Packages in `/run/current-system/sw` for every user — here grim (screenshots) and brightnessctl.],
    [`grim` · `brightnessctl -l`]),
)

=== Extensible

#optionen(
  ("wayland.windowManager.mango.extraConfig", "lines", "\"\"",
    [Raw lines for `config.conf` — for settings that `settings` does not cover yet.], "mango -p"),
  ("wayland.windowManager.mango.systemd.enable", "bool", none,
    [`mango-session.target` on startup, linked to `graphical-session.target`; imports Wayland variables.], "systemctl --user list-units '*session*'"),
  ("wayland.windowManager.mango.systemd.variables", "list", none,
    [Environment variables imported into systemd and D-Bus.], "systemctl --user show-environment"),
  ("wayland.windowManager.mango.systemd.xdgAutostart", "bool", none,
    [Start programs from `~/.config/autostart` via `systemd-xdg-autostart-generator(8)`.], "—"),
  ("xdg.portal.extraPortals · config", "list · attrs", "[ ] · { }",
    [Extra portals and which backend serves which interface (file chooser, screen sharing).], "systemctl --user status xdg-desktop-portal"),
)

#programm("mango.workspaces",
  paket: "custom option",
  konfig: "mango.workspaces",
  doku: "modules/mango.nix",
  art: "Tags per monitor",
)[
  A self-defined option: pin tags 1–10 to monitors. Pinned tags use the `*crossmon` actions;
  at login every monitor jumps to its first tag.
]

=== Declarative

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

=== Options

#optionen(
  ("mango.workspaces", "attrs of lists (int)", "{ }",
    [Tags pinned to a monitor, by monitor name. Tags not listed stay per monitor.],
    [`mmsg dispatch viewcrossmon,1,HDMI-A-1` · `wlr-randr`]),
)

#programm("greetd",
  paket: "greetd · tuigreet",
  konfig: "services.greetd",
  doku: "greetd(1) · greetd(5)",
  art: "Login",
)[
  Minimal login daemon with the text greeter tuigreet, which starts Mango.
]

=== Declarative

#nixos(datei: "modules/mango.nix")[```nix
services.greetd = {
  enable = true;
  useTextGreeter = true;
  settings.default_session.command =
    "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks --cmd mango";
};
```]

=== Options

#optionen(
  ("services.greetd.enable", "bool", "false",
    [Enable greetd, a minimal and flexible login daemon.], [`systemctl status greetd`]),
  ("services.greetd.useTextGreeter", "bool", "false",
    [For text greeters such as tuigreet; adjusts the service so boot messages don't draw over it.], "—"),
  ("services.greetd.settings", "TOML", "default session",
    [greetd configuration as a Nix attribute set.],
    [`tuigreet --help` (`--time --remember --asterisks --cmd`)]),
)

=== Extensible

#optionen(
  ("services.greetd.settings.initial_session", "TOML section", none,
    [Automatic login on first start (`command`, `user`); after logout, tuigreet appears again.], "greetd(5)"),
  ("services.greetd.restart", "bool", "without initial_session: true",
    [Restart greetd when it exits; turn off with autologin, otherwise it logs in again.], "—"),
)

#programm("swaylock",
  paket: "swaylock",
  konfig: "programs.swaylock · security.pam",
  doku: "swaylock(1)",
  art: "Lock screen",
)[
  Locks on #kombi("Super+l"), colours from Stylix. Without the PAM entry swaylock accepts no
  password.
]

=== Declarative

#nixos(datei: "modules/mango.nix")[```nix
security.pam.services.swaylock = { };
```]

#hm(datei: "modules/mango.nix · sharedModules")[```nix
programs.swaylock.enable = true;
```]

=== Options

#optionen(
  ("programs.swaylock.enable", "bool", "false",
    [Install and configure swaylock. PAM must be set up, otherwise the session cannot be unlocked.], "swaylock"),
  ("security.pam.services.<name>", "submodule", "{ }",
    [PAM services; each entry corresponds to a program that uses PAM. `{ }` creates the default rules.],
    "ls /etc/pam.d · pam.d(5)"),
)

=== Extensible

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
    [Idle manager for Wayland — so far only #kombi("Super+l") locks.], "systemctl --user status swayidle"),
  ("services.swayidle.timeouts", "list", "[ ]",
    [Commands after `timeout` seconds of inactivity, optionally with `resumeCommand`.], "swayidle -w timeout 300 …"),
  ("services.swayidle.events.before-sleep", "str or null", "null",
    [Command before suspending — lock before the lid closes.], "swayidle before-sleep …"),
  ("services.swayidle.events.lock", "str or null", "null",
    [Command when the logind session is locked (`loginctl lock-session`).], "loginctl lock-session"),
  ("programs.swaylock.settings", "attrs", "{ }",
    [Default arguments, e.g. `show-failed-attempts`, `indicator-radius`; Stylix sets the colours.], "swaylock --show-failed-attempts"),
  ("programs.swaylock.package", "package or null", "pkgs.swaylock",
    [Alternative package, e.g. `pkgs.swaylock-effects` with blur and clock.], "swaylock --help"),
  ("security.pam.services.<name>.fprintAuth", "bool", "fprintd.enablePam",
    [Unlock with a fingerprint (requires `services.fprintd`).], "fprintd-verify"),
)

#programm("mako",
  paket: "mako",
  konfig: "services.mako",
  doku: "mako(5) · makoctl(1)",
  art: "Notifications",
)[
  Started via D-Bus on the first notification. Critical messages stay; #kombi("Super+b")
  toggles do-not-disturb.
]

=== Declarative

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

=== Options

#optionen(
  ("services.mako.enable", "bool", "false",
    [Enable the notification daemon mako.], "makoctl list"),
  ("services.mako.settings", "INI (global + sections)", "{ }",
    [Global settings and sections such as `urgency=critical` or `mode=…`; every key in `mako(5)`.],
    [`mako --default-timeout` · `makoctl mode -t do-not-disturb`]),
)

=== Extensible

#optionen(
  ("services.mako.settings.\"app-name=…\"", "section", none,
    [Rules per program, e.g. a different duration or `invisible = 1` for noisy senders (criteria in `mako(5)`).], "makoctl list"),
  ("services.mako.settings.max-history", "int", "5",
    [How many dismissed notifications `makoctl restore` can bring back.], "makoctl history"),
  ("services.mako.settings.on-button-left", "action", "invoke-default-action",
    [Action on left click; also `on-button-middle`, `on-button-right`.], "makoctl invoke"),
  ("services.mako.extraConfig", "lines", "\"\"",
    [Raw lines straight into the generated configuration.], "makoctl reload"),
)
