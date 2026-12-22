#import "../template/bauhaus.typ": *

= Nix & System

Everything from `hosts/default.nix`: what is the same on every machine — bootloader, Nix
itself, cleanup, automatic upgrades, systemd and localisation.

#programm("nix",
  paket: "nix",
  konfig: "nix.*",
  doku: "nix.conf(5)",
  art: "Package management",
)[
  Configuration of the Nix daemon: enable flakes, trust `wheel`, use the flake's nixpkgs as
  the system-wide registry, and clean up and deduplicate weekly.
]

=== Declarative

#nixos(datei: "hosts/default.nix")[```nix
nix.settings = {
  experimental-features = [ "nix-command" "flakes" ];
  trusted-users = [ "@wheel" ];
};

# Pin the flake's nixpkgs for `nix shell nixpkgs#...` and legacy <nixpkgs>.
nix.registry.nixpkgs.flake = inputs.nixpkgs;
nix.nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];

nix.gc = {
  automatic = true;
  dates = "weekly";
  options = "--delete-older-than 14d";
  persistent = true; # catch up if the machine was off
};
nix.optimise.automatic = true;
```]

=== Options

#optionen(
  ("nix.settings", "freeform submodule", "{ }",
    [Settings for Nix, written directly as key-value pairs to `nix.conf`.],
    [`nix config show` · `nix.conf(5)`]),
  ("nix.settings.experimental-features", "list", none,
    [Enables `nix-command` (the new CLI) and `flakes`.],
    "nix --extra-experimental-features"),
  ("nix.settings.trusted-users", "list", none,
    [Users who may pass extra substituters and settings to the daemon; `@wheel` = group.],
    "nix.conf(5) trusted-users"),
  ("nix.registry.<name>.flake", "attrs or null", "null",
    [Flake the registry entry is rewritten to, so `nixpkgs#…` uses the same revision as the system.],
    [`nix registry list` · `nix registry pin`]),
  ("nix.nixPath", "list", "channel paths",
    [Search path for angle brackets like `<nixpkgs>` (legacy commands such as `nix-shell -p`).],
    [`NIX_PATH` · `nix-instantiate -I`]),
  ("nix.gc.automatic", "bool", "false",
    [Run the garbage collector automatically at regular intervals.], "nix-collect-garbage"),
  ("nix.gc.dates", "time spec", "03:15",
    [When to collect garbage; a calendar event in the format of `systemd.time(7)`.], "systemd.time(7)"),
  ("nix.gc.options", "str", "\"\"",
    [Options passed to `nix-collect-garbage` on the automatic run.],
    "nix-collect-garbage --delete-older-than 14d"),
  ("nix.gc.persistent", "bool", "true",
    [Store the last run and catch up on missed runs after power-on.], "systemd.timer(5) Persistent="),
  ("nix.optimise.automatic", "bool", "false",
    [Run the store optimiser (deduplication via hard links) at regular intervals.], "nix store optimise"),
)

=== Extensible

#optionen(
  ("nix.settings.auto-optimise-store", "bool", "false",
    [Hard-link identical files already while building — an alternative to the weekly `nix.optimise`.], "nix store optimise"),
  ("nix.settings.substituters", "list", "[ ]",
    [Additional binary caches; `cache.nixos.org` is always added.], "nix.conf(5) substituters"),
  ("nix.settings.trusted-public-keys", "list", "[ ]",
    [Public keys whose signature makes a cache entry valid — matching `substituters`.], "nix store verify"),
  ("nix.settings.max-jobs", "int or auto", "auto",
    [Maximum number of builds in parallel; `auto` = all logical cores.], "nix build -j"),
  ("nix.channel.enable", "bool", "true",
    [Provides `nix-channel` and the channel files. Can be turned off on a flakes-only system (`nix.nixPath` is already set).], "nix-channel --list"),
  ("programs.nh.enable", "bool", "false",
    [nh, a Nix helper: rebuild with a package diff, cleanup, search.], "nh os switch"),
  ("programs.nh.flake", "str or null", "null",
    [Sets `NH_FLAKE`: the default flake for `nh os switch` (e.g. `/home/andriberger/__nixos__`).], "NH_FLAKE"),
  ("programs.nh.clean.enable", "bool", "false",
    [Run `nh clean all` regularly — a replacement for `nix.gc`, not both at once.], "nh clean all"),
  ("programs.nh.clean.extraArgs", "str", "\"\"",
    [Options for the automatic run, e.g. `--keep 5 --keep-since 3d`.], "nh clean all --help"),
)

#programm("system.autoUpgrade",
  paket: "nixos-rebuild",
  konfig: "system.autoUpgrade",
  doku: "nixos-rebuild(8)",
  art: "Automatic upgrade",
)[
  Builds this host's configuration daily, straight from GitHub — with the newest nixpkgs of
  the 26.11 branch, without touching `flake.lock` and without rebooting.
]

=== Declarative

#nixos(datei: "hosts/default.nix")[```nix
let repo = "github:andri-berger/nixOs"; in
system.autoUpgrade = {
  enable = true;
  flake = repo;
  flags = [
    "--override-input" "nixpkgs" "github:NixOS/nixpkgs/nixos-26.11"
    "--no-write-lock-file"
  ];
  dates = "daily";
  randomizedDelaySec = "45min";
  persistent = true;
  allowReboot = false;
};
system.stateVersion = "26.11";   # in hosts/<name>/default.nix
```]

=== Options

#optionen(
  ("system.autoUpgrade.enable", "bool", "false",
    [Upgrade NixOS periodically; a systemd timer runs `nixos-rebuild switch --upgrade`.],
    [`systemctl status nixos-upgrade`]),
  ("system.autoUpgrade.flake", "str or null", "null",
    [Flake URI of the configuration to build; disables channels.], "nixos-rebuild --flake"),
  ("system.autoUpgrade.flags", "list", "[ ]",
    [Additional arguments for `nixos-rebuild`.],
    "nix flake … --override-input · --no-write-lock-file"),
  ("system.autoUpgrade.dates", "str", "04:40",
    [When to upgrade; format of `systemd.time(7)`.], "systemctl list-timers"),
  ("system.autoUpgrade.randomizedDelaySec", "str", "0",
    [Random delay between zero and this value before each run.], "systemd.timer(5) RandomizedDelaySec="),
  ("system.autoUpgrade.persistent", "bool", "true",
    [Catch up on missed runs after power-on.], "systemd.timer(5) Persistent="),
  ("system.autoUpgrade.allowReboot", "bool", "false",
    [Reboot instead of only switching when the kernel, modules or initrd change.], "nixos-rebuild boot"),
  ("system.stateVersion", "str", "current release",
    [The first NixOS release installed; keeps data formats of older services compatible. Never change it later.],
    "nixos-version"),
)

=== Extensible

#optionen(
  ("system.autoUpgrade.operation", "switch | boot", "switch",
    [Activate the new generation immediately or only on the next boot.], "nixos-rebuild boot"),
  ("system.autoUpgrade.rebootWindow", "null or { lower, upper }", "null",
    [Time window (HH:MM) in which a reboot after the upgrade is allowed — only with `allowReboot`.], "—"),
  ("system.autoUpgrade.fixedRandomDelay", "bool", "false",
    [The random delay stays the same between runs.], "systemd.timer(5) FixedRandomDelay="),
  ("system.autoUpgrade.runGarbageCollection", "bool", "false",
    [Start `nix-gc.service` after a successful upgrade.], "systemctl start nix-gc"),
)

#programm("systemd-boot",
  paket: "systemd",
  konfig: "boot.loader",
  doku: "bootctl(1)",
  art: "Bootloader",
)[
  UEFI boot manager; every NixOS generation appears as a menu entry.
]

=== Declarative

#nixos(datei: "hosts/default.nix")[```nix
boot.loader.systemd-boot.enable = true;
boot.loader.efi.canTouchEfiVariables = true;
boot.loader.systemd-boot.configurationLimit = 10;
```]

=== Options

#optionen(
  ("boot.loader.systemd-boot.enable", "bool", "false",
    [Use the EFI boot manager systemd-boot (formerly gummiboot).], [`bootctl status`]),
  ("boot.loader.efi.canTouchEfiVariables", "bool", "false",
    [The installation may modify EFI boot variables.], [`efibootmgr` · `bootctl install`]),
  ("boot.loader.systemd-boot.configurationLimit", "int or null", "null",
    [Maximum number of generations in the boot menu, so `/boot` does not fill up.], "bootctl list"),
)

=== Extensible

#optionen(
  ("boot.loader.timeout", "int or null", "5",
    [Seconds until the default entry boots; `null` = the menu stays.], "bootctl set-timeout"),
  ("boot.loader.systemd-boot.editor", "bool", "true",
    [Allow editing the kernel command line in the boot menu. Recommended: `false` — otherwise root access via `init=/bin/sh`.], "—"),
  ("boot.loader.systemd-boot.consoleMode", "0 | 1 | 2 | 5 | auto | max | keep", "keep",
    [Console resolution in the boot menu.], "—"),
  ("boot.kernelPackages", "kernel package set", "pkgs.linuxPackages",
    [Choose the kernel, e.g. `pkgs.linuxPackages_latest`; external modules follow automatically.], "uname -r"),
  ("boot.plymouth.enable", "bool", "false",
    [Graphical boot splash, also for the LUKS passphrase prompt.], "plymouth --help"),
  ("boot.tmp.cleanOnBoot", "bool", "false",
    [Empty `/tmp` on every boot.], "—"),
  ("boot.tmp.useTmpfs", "bool", "false",
    [`/tmp` in RAM; large Nix builds may then fail.], "findmnt /tmp"),
)

#programm("systemd",
  paket: "systemd",
  konfig: "systemd.settings · services.journald",
  doku: "systemd-system.conf(5)",
  art: "Init & logging",
)[
  Only what differs from the defaults: cap the journal at 500 MB and don't wait 90 seconds
  for hanging services at shutdown.
]

=== Declarative

#nixos(datei: "hosts/default.nix")[```nix
services.journald.settings.Journal.SystemMaxUse = "500M";
systemd.settings.Manager.DefaultTimeoutStopSec = "15s";
```]

=== Options

#optionen(
  ("services.journald.settings.Journal", "submodule", "{ }",
    [Settings of the systemd journal; see `journald.conf(5)`.],
    [`journalctl --disk-usage` · `--vacuum-size=500M`]),
  ("systemd.settings.Manager", "submodule", "IO/IP accounting on",
    [Settings of the global systemd service manager; see `systemd-system.conf(5)`.],
    "systemctl show -p DefaultTimeoutStopUSec"),
)

=== Extensible

#optionen(
  ("zramSwap.enable", "bool", "false",
    [Compressed swap in RAM (zram) — useful without or alongside a swap partition.], "zramctl"),
  ("zramSwap.memoryPercent", "int > 0", "50",
    [Maximum share of RAM that may be stored in zram.], "zramctl"),
  ("zramSwap.algorithm", "zstd | lz4 | lzo | …", "zstd",
    [Compression algorithm; `zstd` compresses well and fast.], "cat /sys/block/zram0/comp_algorithm"),
  ("services.earlyoom.enable", "bool", "false",
    [Kills memory hogs early, before the system freezes (systemd-oomd is already on by default).], "earlyoom --help"),
  ("systemd.services.<name>.onFailure", "list of units", "[ ]",
    [Units started when this service fails — e.g. a notification for a failed backup.], "systemctl --failed"),
)

#programm("openssh",
  paket: "openssh",
  konfig: "services.openssh",
  doku: "sshd(8)",
  art: "Remote access",
)[
  SSH server for remote maintenance; its host key also lets agenix decrypt the secrets.
]

=== Declarative

#nixos(datei: "hosts/default.nix")[```nix
services.openssh.enable = true;
```]

=== Options

#optionen(
  ("services.openssh.enable", "bool", "false",
    [Enable the OpenSSH daemon for secure remote logins.], [`systemctl status sshd` · `sshd -T`]),
)

=== Extensible

#optionen(
  ("services.openssh.settings.PasswordAuthentication", "bool or null", "true",
    [Allow password login. Set to `false` once keys are in place.], "sshd -T | grep -i password"),
  ("services.openssh.settings.KbdInteractiveAuthentication", "bool or null", "true",
    [Keyboard-interactive login — turn off together with password login.], "sshd_config(5)"),
  ("services.openssh.settings.PermitRootLogin", "yes | prohibit-password | no | …", "prohibit-password",
    [Whether root may log in via SSH.], "sshd_config(5)"),
  ("services.openssh.ports", "list", "[ 22 ]",
    [Ports sshd listens on.], "ss -tlnp"),
  ("services.openssh.openFirewall", "bool", "true",
    [Open the ports in the firewall automatically — maybe `false` on a travelling laptop.], "nft list ruleset"),
  ("services.openssh.startWhenNeeded", "bool", "false",
    [Socket activation: sshd only starts on an incoming connection.], "systemctl status sshd.socket"),
)

#programm("sudo",
  paket: "sudo",
  konfig: "security.sudo",
  doku: "sudoers(5)",
  art: "Privileges",
)[
  The sudo password stays valid for 30 minutes instead of the usual 5.
]

=== Declarative

#nixos(datei: "hosts/default.nix")[```nix
security.sudo.extraConfig = "Defaults timestamp_timeout=30";
```]

=== Options

#optionen(
  ("security.sudo.extraConfig", "lines", "\"\"",
    [Extra text appended to `sudoers`.], [`sudo -l` · `visudo -c`]),
)

=== Extensible

#optionen(
  ("security.sudo.wheelNeedsPassword", "bool", "true",
    [Whether members of `wheel` must enter a password for sudo.], "sudo -l"),
  ("security.sudo.extraRules", "list", "[ ]",
    [Targeted sudoers rules, e.g. `NOPASSWD` only for `nixos-rebuild`. Specific rules after general ones.], "visudo -c"),
  ("security.sudo-rs.enable", "bool", "false",
    [Memory-safe reimplementation of sudo (Rust).], "sudo --version"),
  ("security.polkit.enable", "bool", "false",
    [polkit for privilege prompts of graphical programs; many desktop modules set it already.], "pkexec"),
)

#programm("locale",
  paket: "glibc · kbd",
  konfig: "time · i18n · console",
  doku: "locale(7)",
  art: "Localisation",
)[
  Zurich time zone, Swiss German for messages and formats, Swiss keyboard on the console.
]

=== Declarative

#nixos(datei: "hosts/default.nix")[```nix
time.timeZone = "Europe/Zurich";
i18n.defaultLocale = "de_CH.UTF-8";
console.keyMap = "sg";
```]

=== Options

#optionen(
  ("time.timeZone", "str or null", "null (UTC)",
    [Time zone for displaying date and time. With `null`, UTC applies and `timedatectl` may change it.],
    "timedatectl set-timezone"),
  ("i18n.defaultLocale", "str", "en_US.UTF-8",
    [Default locale: language of messages, date and time format, sort order.],
    [`localectl set-locale` · `locale`]),
  ("console.keyMap", "str or path", "us",
    [Keyboard layout of the virtual consoles.], [`loadkeys sg` · `localectl set-keymap`]),
)

=== Extensible

#optionen(
  ("i18n.extraLocaleSettings", "attrs", "{ }",
    [Individual categories that differ from `LANG`, e.g. `LC_MESSAGES = "en_US.UTF-8"` for English messages.], "locale"),
  ("console.useXkbConfig", "bool", "false",
    [Take the console layout from the XKB settings instead of `console.keyMap`.], "localectl status"),
  ("services.xserver.xkb.layout", "str", "us",
    [XKB layout (several separated by commas); used by programs that read the system XKB setting.], "localectl list-x11-keymap-layouts"),
  ("time.hardwareClockInLocalTime", "bool", "false",
    [Keep the hardware clock in local time instead of UTC — only needed when dual-booting Windows.], "timedatectl"),
  ("services.automatic-timezoned.enable", "bool", "false",
    [Set the time zone automatically by location (geoclue2) instead of a fixed `time.timeZone`.], "timedatectl"),
)
