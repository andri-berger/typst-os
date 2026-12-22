#import "../template/bauhaus.typ": *

= Hardware & Power

What differs between the hosts: the thinkpad needs battery, lid and charging management, the
thinktop fixed display modes. Graphics acceleration applies to both.

#programm("hardware.graphics",
  paket: "mesa",
  konfig: "hardware.graphics",
  doku: "NixOS manual",
  art: "Graphics",
)[
  Hardware-accelerated graphics drivers for Wayland, video decoding and GPU rendering.
]

=== Declarative

#nixos(datei: "hosts/default.nix")[```nix
hardware.graphics.enable = true;
```]

=== Options

#optionen(
  ("hardware.graphics.enable", "bool", "false",
    [Enable hardware-accelerated graphics drivers. Usually set by modules such as `programs.mango` as well.],
    [`glxinfo -B` · `vainfo`]),
)

=== Extensible

#optionen(
  ("hardware.graphics.enable32Bit", "bool", "false",
    [Also install 32-bit drivers for 32-bit programs (Wine, Steam).], "—"),
  ("hardware.graphics.extraPackages", "list of packages", "[ ]",
    [VA-API, VDPAU or OpenCL drivers, e.g. `intel-media-driver` for hardware video decoding.], "vainfo"),
  ("hardware.cpu.intel.updateMicrocode", "bool", "false",
    [Microcode updates for Intel processors (`amd` likewise).], "journalctl -k | grep microcode"),
  ("hardware.enableRedistributableFirmware", "bool", "enableAllFirmware",
    [Firmware with a redistribution licence (Wi-Fi, Bluetooth); often already in `hardware-configuration.nix`.], "journalctl -k | grep firmware"),
  ("services.fwupd.enable", "bool", "false",
    [Firmware updates via LVFS — ThinkPads are well supported.], [`fwupdmgr get-updates` · `fwupdmgr update`]),
)

#programm("upower",
  paket: "upower",
  konfig: "services.upower",
  doku: "upower(1)",
  art: "Battery (thinkpad)",
)[
  Battery state as a D-Bus service; at 3 % the laptop hibernates to disk.
]

=== Declarative

#nixos(datei: "hosts/thinkpad/default.nix")[```nix
services.upower = {
  enable = true;
  percentageCritical = 5;
  percentageAction = 3;
  criticalPowerAction = "Hibernate";
};
```]

=== Options

#optionen(
  ("services.upower.enable", "bool", "false",
    [Enable UPower, a D-Bus service for power management.], "upower -d"),
  ("services.upower.percentageCritical", "int ≥ 0", "5",
    [Battery level at which UPower considers it critical (with `usePercentageForPolicy = true`, the default).],
    "UPower.conf(5) PercentageCritical"),
  ("services.upower.percentageAction", "int ≥ 0", "2",
    [Battery level at which UPower takes the critical action.], "UPower.conf(5) PercentageAction"),
  ("services.upower.criticalPowerAction", "PowerOff | Hibernate | HybridSleep | Suspend | Ignore", "HybridSleep",
    [Action when `percentageAction` is reached. `Suspend` and `Ignore` require `allowRiskyCriticalPowerAction`.],
    "UPower.conf(5) CriticalPowerAction"),
)

=== Extensible

#optionen(
  ("services.upower.percentageLow", "int ≥ 0", "20",
    [Battery level at which UPower reports "low".], "upower -d"),
  ("services.upower.allowRiskyCriticalPowerAction", "bool", "false",
    [Allows `Suspend` and `Ignore` as the critical action.], "—"),
  ("services.upower.ignoreLid", "bool", "false",
    [Ignore the lid state — for devices with a broken lid sensor.], "—"),
)

#programm("logind & sleep",
  paket: "systemd",
  konfig: "services.logind · systemd.sleep",
  doku: "logind.conf(5)",
  art: "Lid & hibernation (thinkpad)",
)[
  Lid closed: suspend, and after one hour on battery hibernate. On power: only suspend; docked
  with external screens: nothing.
]

=== Declarative

#nixos(datei: "hosts/thinkpad/default.nix")[```nix
services.logind.settings.Login = {
  HandleLidSwitch = "suspend-then-hibernate";
  HandleLidSwitchExternalPower = "suspend";
};
systemd.sleep.settings.Sleep.HibernateDelaySec = "1h";
# boot.resumeDevice = "/dev/disk/by-uuid/<swap-uuid>";
```]

=== Options

#optionen(
  ("services.logind.settings.Login", "submodule", "{ }",
    [Settings for systemd-logind, e.g. `HandleLidSwitch`; see `logind.conf(5)`.],
    [`loginctl` · `systemd-inhibit --list`]),
  ("systemd.sleep.settings.Sleep", "submodule", "{ }",
    [Settings of the sleep states, e.g. `HibernateDelaySec`; see `sleep.conf.d(5)`.],
    "systemctl suspend-then-hibernate"),
  ("boot.resumeDevice", "str", "\"\"",
    [Device to resume from hibernation. Empty: the swap partitions are used.],
    "kernel parameter resume="),
)

=== Extensible

#optionen(
  ("services.logind.settings.Login.HandlePowerKey", "logind action", "poweroff",
    [Behaviour of the power button (key from `logind.conf(5)`), e.g. `suspend` or `hibernate`.], "logind.conf(5)"),
  ("services.logind.settings.Login.HandleLidSwitchDocked", "logind action", "ignore",
    [Closing the lid while docked.], "loginctl"),
  ("services.logind.settings.Login.IdleAction · IdleActionSec", "action · time span", "ignore · 30min",
    [Action after the session has been idle.], "logind.conf(5)"),
)

#programm("tlp",
  paket: "tlp",
  konfig: "services.tlp",
  doku: "tlp(8) · tlp-stat(8)",
  art: "Power & charging (thinkpad)",
)[
  Power saving and battery care: charging only between 75 and 80 %. The competing
  power-profiles-daemon is switched off.
]

=== Declarative

#nixos(datei: "hosts/thinkpad/default.nix")[```nix
services.power-profiles-daemon.enable = false; # conflicts with TLP
services.tlp = {
  enable = true;
  settings = {
    START_CHARGE_THRESH_BAT0 = 75;
    STOP_CHARGE_THRESH_BAT0 = 80;
  };
};
```]

=== Options

#optionen(
  ("services.tlp.enable", "bool", "false",
    [Enable the TLP power management daemon.], "tlp-stat -s"),
  ("services.tlp.settings", "attrs", "{ }",
    [Options for TLP (keys as in `tlp.conf`), see linrunner.de/tlp.],
    [`tlp-stat -b` · `tlp setcharge 75 80` · `tlp fullcharge`]),
  ("services.power-profiles-daemon.enable", "bool", "false",
    [D-Bus service for selectable power profiles — cannot be used together with TLP.], "powerprofilesctl"),
)

=== Extensible

#optionen(
  ("services.tlp.settings.CPU_SCALING_GOVERNOR_ON_BAT", "str", none,
    [CPU governor on battery, e.g. `powersave` (`…_ON_AC` likewise). Key from `tlp.conf`.], "tlp-stat -p"),
  ("services.tlp.settings.CPU_ENERGY_PERF_POLICY_ON_BAT", "str", none,
    [CPU energy/performance policy on battery, e.g. `power`.], "tlp-stat -p"),
  ("services.tlp.settings.PLATFORM_PROFILE_ON_BAT", "str", none,
    [Platform profile of the laptop on battery, e.g. `low-power`.], "tlp-stat -p"),
  ("services.thermald.enable", "bool", "false",
    [Temperature management for Intel processors.], "thermald --help"),
  ("services.auto-cpufreq.enable", "bool", "false",
    [Automatic CPU frequency scaling — an alternative to TLP, not both at once.], "auto-cpufreq --stats"),
)

#programm("bluetooth",
  paket: "bluez",
  konfig: "hardware.bluetooth",
  doku: "bluetoothctl(1)",
  art: "Wireless (thinkpad)",
)[
  BlueZ stack for Bluetooth devices.
]

=== Declarative

#nixos(datei: "hosts/thinkpad/default.nix")[```nix
hardware.bluetooth.enable = true;
# services.fprintd.enable = true;
```]

=== Options

#optionen(
  ("hardware.bluetooth.enable", "bool", "false",
    [Enable Bluetooth support.], "bluetoothctl"),
  ("services.fprintd.enable", "bool", "false",
    [fprintd and PAM module for fingerprint readers (commented out).], "fprintd-enroll"),
)

=== Extensible

#optionen(
  ("hardware.bluetooth.powerOnBoot", "bool", "true",
    [Power the controller on at boot; `false` saves power.], "bluetoothctl power on"),
  ("hardware.bluetooth.settings", "INI sections", "{ }",
    [Contents of `/etc/bluetooth/main.conf`, e.g. `General.Experimental = true` for headphone battery levels.], "bluetoothctl show"),
  ("services.blueman.enable", "bool", "false",
    [Graphical Bluetooth manager with tray icon.], "blueman-manager"),
)

#programm("battery-warn",
  paket: "libnotify",
  konfig: "systemd.user",
  doku: "systemd.timer(5)",
  art: "Battery warning (thinkpad)",
)[
  Custom user service: checks every two minutes; at 10 % or less on battery it shows a
  critical notification that stays until dismissed.
]

=== Declarative

#hm(datei: "hosts/thinkpad/default.nix · sharedModules")[```nix
systemd.user.services.battery-warn.Service = {
  Type = "oneshot";
  ExecStart = pkgs.writeShellScript "battery-warn" ''
    for bat in /sys/class/power_supply/BAT*; do
      cap=$(cat "$bat/capacity")
      if [ "$(cat "$bat/status")" = Discharging ] && [ "$cap" -le 10 ]; then
        ${pkgs.libnotify}/bin/notify-send -u critical "Battery low" "$cap% left"
      fi
    done
  '';
};
systemd.user.timers.battery-warn = {
  Unit.PartOf = [ "graphical-session.target" ];
  Timer = { OnActiveSec = "1min"; OnUnitActiveSec = "2min"; };
  Install.WantedBy = [ "graphical-session.target" ];
};
```]

=== Options

#optionen(
  ("systemd.user.services", "attrs of units", "{ }",
    [User services; sections and keys in systemd notation (`Unit`, `Service`, `Install`).],
    [`systemctl --user status battery-warn` · `systemd.service(5)`]),
  ("systemd.user.timers", "attrs of units", "{ }",
    [User timers; the `Timer` section as in `systemd.timer(5)`.], "systemctl --user list-timers"),
)

#programm("kernel",
  paket: "linux",
  konfig: "boot.kernelParams",
  doku: "kernel-command-line(7)",
  art: "Display modes (thinktop)",
)[
  Both HDMI outputs of the thinktop run at 1920 × 1200 and 60 Hz from the start.
]

=== Declarative

#nixos(datei: "hosts/thinktop/default.nix")[```nix
boot.kernelParams = [
  "video=HDMI-A-1:1920x1200@60"
  "video=HDMI-A-2:1920x1200@60"
];
```]

=== Options

#optionen(
  ("boot.kernelParams", "list", "[ ]",
    [Additional parameters for the kernel command line.], "cat /proc/cmdline"),
)

=== Extensible

#optionen(
  ("boot.kernelModules", "list or attrs", "{ }",
    [Kernel modules loaded in the second boot stage.], "lsmod"),
  ("boot.blacklistedKernelModules", "list or attrs", "{ }",
    [Modules the hardware detection should not load automatically.], "modprobe -c"),
  ("boot.kernel.sysctl", "attrs", "{ }",
    [Runtime kernel parameters; names in quotes, e.g. `"vm.swappiness" = 10`.], "sysctl -a"),
)
