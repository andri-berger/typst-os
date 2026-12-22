#import "../template/bauhaus.typ": *

= Hardware & Energie

Was sich zwischen den Hosts unterscheidet: Der thinkpad braucht Akku-, Deckel- und
Ladeverwaltung, der thinktop feste Bildschirmmodi. Grafikbeschleunigung gilt für beide.

#programm("hardware.graphics",
  paket: "mesa",
  konfig: "hardware.graphics",
  doku: "NixOS-Handbuch",
  art: "Grafik",
)[
  Hardwarebeschleunigte Grafiktreiber für Wayland, Videodekodierung und GPU-Rendering.
]

=== Deklarativ

#nixos(datei: "hosts/default.nix")[```nix
hardware.graphics.enable = true;
```]

=== Optionen

#optionen(
  ("hardware.graphics.enable", "bool", "false",
    [Hardwarebeschleunigte Grafiktreiber aktivieren. Wird meist von Modulen wie `programs.mango` mitgesetzt.],
    [`glxinfo -B` · `vainfo`]),
)

=== Erweiterbar

#optionen(
  ("hardware.graphics.enable32Bit", "bool", "false",
    [Zusätzlich 32-Bit-Treiber für 32-Bit-Programme (Wine, Steam).], "—"),
  ("hardware.graphics.extraPackages", "Liste von Paketen", "[ ]",
    [VA-API-, VDPAU- oder OpenCL-Treiber, z. B. `intel-media-driver` für Hardware-Videodekodierung.], "vainfo"),
  ("hardware.cpu.intel.updateMicrocode", "bool", "false",
    [Mikrocode-Updates für Intel-Prozessoren (`amd` analog).], "journalctl -k | grep microcode"),
  ("hardware.enableRedistributableFirmware", "bool", "enableAllFirmware",
    [Firmware mit Weitergabelizenz (WLAN, Bluetooth); oft schon in `hardware-configuration.nix`.], "journalctl -k | grep firmware"),
  ("services.fwupd.enable", "bool", "false",
    [Firmware-Updates über LVFS — ThinkPads werden gut unterstützt.], [`fwupdmgr get-updates` · `fwupdmgr update`]),
)

#programm("upower",
  paket: "upower",
  konfig: "services.upower",
  doku: "upower(1)",
  art: "Akku (thinkpad)",
)[
  Akkustand als D-Bus-Dienst; bei 3 % geht der Laptop in den Ruhezustand auf die Festplatte.
]

=== Deklarativ

#nixos(datei: "hosts/thinkpad/default.nix")[```nix
services.upower = {
  enable = true;
  percentageCritical = 5;
  percentageAction = 3;
  criticalPowerAction = "Hibernate";
};
```]

=== Optionen

#optionen(
  ("services.upower.enable", "bool", "false",
    [UPower, einen D-Bus-Dienst für Energieverwaltung, einschalten.], "upower -d"),
  ("services.upower.percentageCritical", "int ≥ 0", "5",
    [Akkustand, ab dem UPower ihn als kritisch einstuft (bei `usePercentageForPolicy = true`, Standard).],
    "UPower.conf(5) PercentageCritical"),
  ("services.upower.percentageAction", "int ≥ 0", "2",
    [Akkustand, bei dem UPower die kritische Aktion ausführt.], "UPower.conf(5) PercentageAction"),
  ("services.upower.criticalPowerAction", "PowerOff | Hibernate | HybridSleep | Suspend | Ignore", "HybridSleep",
    [Aktion beim Erreichen von `percentageAction`. `Suspend` und `Ignore` erfordern `allowRiskyCriticalPowerAction`.],
    "UPower.conf(5) CriticalPowerAction"),
)

=== Erweiterbar

#optionen(
  ("services.upower.percentageLow", "int ≥ 0", "20",
    [Akkustand, ab dem UPower „niedrig“ meldet.], "upower -d"),
  ("services.upower.allowRiskyCriticalPowerAction", "bool", "false",
    [Erlaubt `Suspend` und `Ignore` als kritische Aktion.], "—"),
  ("services.upower.ignoreLid", "bool", "false",
    [Deckelstatus ignorieren — für Geräte mit defektem Deckelsensor.], "—"),
)

#programm("logind & sleep",
  paket: "systemd",
  konfig: "services.logind · systemd.sleep",
  doku: "logind.conf(5)",
  art: "Deckel & Ruhezustand (thinkpad)",
)[
  Deckel zu: Bereitschaft, nach einer Stunde auf Akku Ruhezustand. Am Netzteil nur
  Bereitschaft; angedockt mit externen Bildschirmen nichts.
]

=== Deklarativ

#nixos(datei: "hosts/thinkpad/default.nix")[```nix
services.logind.settings.Login = {
  HandleLidSwitch = "suspend-then-hibernate";
  HandleLidSwitchExternalPower = "suspend";
};
systemd.sleep.settings.Sleep.HibernateDelaySec = "1h";
# boot.resumeDevice = "/dev/disk/by-uuid/<swap-uuid>";
```]

=== Optionen

#optionen(
  ("services.logind.settings.Login", "Untermodul", "{ }",
    [Einstellungen für systemd-logind, z. B. `HandleLidSwitch`; siehe `logind.conf(5)`.],
    [`loginctl` · `systemd-inhibit --list`]),
  ("systemd.sleep.settings.Sleep", "Untermodul", "{ }",
    [Einstellungen der Schlafzustände, z. B. `HibernateDelaySec`; siehe `sleep.conf.d(5)`.],
    "systemctl suspend-then-hibernate"),
  ("boot.resumeDevice", "str", "\"\"",
    [Gerät für das Aufwachen aus dem Ruhezustand. Leer: Swap-Partitionen werden verwendet.],
    "Kernelparameter resume="),
)

=== Erweiterbar

#optionen(
  ("services.logind.settings.Login.HandlePowerKey", "logind-Aktion", "poweroff",
    [Verhalten der Einschalttaste (Schlüssel aus `logind.conf(5)`), z. B. `suspend` oder `hibernate`.], "logind.conf(5)"),
  ("services.logind.settings.Login.HandleLidSwitchDocked", "logind-Aktion", "ignore",
    [Deckel schließen, wenn angedockt.], "loginctl"),
  ("services.logind.settings.Login.IdleAction · IdleActionSec", "Aktion · Zeitspanne", "ignore · 30min",
    [Aktion nach Untätigkeit der Sitzung.], "logind.conf(5)"),
)

#programm("tlp",
  paket: "tlp",
  konfig: "services.tlp",
  doku: "tlp(8) · tlp-stat(8)",
  art: "Energie & Laden (thinkpad)",
)[
  Energiesparen und Akkuschonung: geladen wird nur zwischen 75 und 80 %. Der konkurrierende
  power-profiles-daemon ist abgeschaltet.
]

=== Deklarativ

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

=== Optionen

#optionen(
  ("services.tlp.enable", "bool", "false",
    [Den TLP-Energieverwaltungsdienst einschalten.], "tlp-stat -s"),
  ("services.tlp.settings", "attrs", "{ }",
    [Optionen für TLP (Schlüssel wie in `tlp.conf`), siehe linrunner.de/tlp.],
    [`tlp-stat -b` · `tlp setcharge 75 80` · `tlp fullcharge`]),
  ("services.power-profiles-daemon.enable", "bool", "false",
    [D-Bus-Dienst für wählbare Energieprofile — mit TLP nicht gleichzeitig nutzbar.], "powerprofilesctl"),
)

=== Erweiterbar

#optionen(
  ("services.tlp.settings.CPU_SCALING_GOVERNOR_ON_BAT", "str", none,
    [CPU-Regler im Akkubetrieb, z. B. `powersave` (`…_ON_AC` analog). Schlüssel aus `tlp.conf`.], "tlp-stat -p"),
  ("services.tlp.settings.CPU_ENERGY_PERF_POLICY_ON_BAT", "str", none,
    [Energie-/Leistungsvorgabe der CPU im Akkubetrieb, z. B. `power`.], "tlp-stat -p"),
  ("services.tlp.settings.PLATFORM_PROFILE_ON_BAT", "str", none,
    [Plattformprofil des Laptops im Akkubetrieb, z. B. `low-power`.], "tlp-stat -p"),
  ("services.thermald.enable", "bool", "false",
    [Temperaturverwaltung für Intel-Prozessoren.], "thermald --help"),
  ("services.auto-cpufreq.enable", "bool", "false",
    [Automatische CPU-Taktsteuerung — Alternative zu TLP, nicht gleichzeitig.], "auto-cpufreq --stats"),
)

#programm("bluetooth",
  paket: "bluez",
  konfig: "hardware.bluetooth",
  doku: "bluetoothctl(1)",
  art: "Funk (thinkpad)",
)[
  BlueZ-Stack für Bluetooth-Geräte.
]

=== Deklarativ

#nixos(datei: "hosts/thinkpad/default.nix")[```nix
hardware.bluetooth.enable = true;
# services.fprintd.enable = true;
```]

=== Optionen

#optionen(
  ("hardware.bluetooth.enable", "bool", "false",
    [Bluetooth-Unterstützung einschalten.], "bluetoothctl"),
  ("services.fprintd.enable", "bool", "false",
    [fprintd und PAM-Modul für Fingerabdruckleser (auskommentiert).], "fprintd-enroll"),
)

=== Erweiterbar

#optionen(
  ("hardware.bluetooth.powerOnBoot", "bool", "true",
    [Controller beim Start einschalten; `false` spart Strom.], "bluetoothctl power on"),
  ("hardware.bluetooth.settings", "INI-Abschnitte", "{ }",
    [Inhalt von `/etc/bluetooth/main.conf`, z. B. `General.Experimental = true` für den Akkustand von Kopfhörern.], "bluetoothctl show"),
  ("services.blueman.enable", "bool", "false",
    [Grafischer Bluetooth-Manager mit Tray-Symbol.], "blueman-manager"),
)

#programm("battery-warn",
  paket: "libnotify",
  konfig: "systemd.user",
  doku: "systemd.timer(5)",
  art: "Akkuwarnung (thinkpad)",
)[
  Eigener Benutzerdienst: alle zwei Minuten prüfen; bei höchstens 10 % im Akkubetrieb eine
  kritische Benachrichtigung, die bis zum Schließen stehen bleibt.
]

=== Deklarativ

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

=== Optionen

#optionen(
  ("systemd.user.services", "attrs von Units", "{ }",
    [Benutzerdienste; Abschnitte und Schlüssel in systemd-Schreibweise (`Unit`, `Service`, `Install`).],
    [`systemctl --user status battery-warn` · `systemd.service(5)`]),
  ("systemd.user.timers", "attrs von Units", "{ }",
    [Benutzer-Timer; Abschnitt `Timer` wie in `systemd.timer(5)`.], "systemctl --user list-timers"),
)

#programm("kernel",
  paket: "linux",
  konfig: "boot.kernelParams",
  doku: "kernel-command-line(7)",
  art: "Bildschirmmodi (thinktop)",
)[
  Beide HDMI-Ausgänge des thinktop laufen von Beginn an mit 1920 × 1200 bei 60 Hz.
]

=== Deklarativ

#nixos(datei: "hosts/thinktop/default.nix")[```nix
boot.kernelParams = [
  "video=HDMI-A-1:1920x1200@60"
  "video=HDMI-A-2:1920x1200@60"
];
```]

=== Optionen

#optionen(
  ("boot.kernelParams", "Liste", "[ ]",
    [Zusätzliche Parameter für die Kernel-Befehlszeile.], "cat /proc/cmdline"),
)

=== Erweiterbar

#optionen(
  ("boot.kernelModules", "Liste oder attrs", "{ }",
    [Kernelmodule, die in der zweiten Bootphase geladen werden.], "lsmod"),
  ("boot.blacklistedKernelModules", "Liste oder attrs", "{ }",
    [Module, die die Hardwareerkennung nicht automatisch laden soll.], "modprobe -c"),
  ("boot.kernel.sysctl", "attrs", "{ }",
    [Laufzeitparameter des Kernels; Namen in Anführungszeichen, z. B. `"vm.swappiness" = 10`.], "sysctl -a"),
)
