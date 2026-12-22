#import "../template/bauhaus.typ": *

= Dienste

`hosts/services.nix`: Netzwerk, Ton, Tastatur und Wechseldatenträger — auf beiden Hosts
identisch.

#programm("NetworkManager",
  paket: "networkmanager",
  konfig: "networking.networkmanager",
  doku: "NetworkManager(8)",
  art: "Netzwerk",
)[
  Verwaltet LAN- und WLAN-Verbindungen; Mitglieder der Gruppe `networkmanager` dürfen sie
  ändern (siehe Benutzer).
]

=== Deklarativ

#nixos(datei: "hosts/services.nix")[```nix
networking.networkmanager.enable = true;
networking.hostName = hostname;        # in hosts/<name>/default.nix
```]

=== Optionen

#optionen(
  ("networking.networkmanager.enable", "bool", "false",
    [NetworkManager bezieht Adresse und Konfiguration für alle nicht manuell konfigurierten Schnittstellen; legt die Gruppe `networkmanager` an.],
    [`nmcli device status` · `nmtui`]),
  ("networking.hostName", "str (DNS-Label)", "nixos",
    [Name des Rechners, ohne Domainteil. Leer lassen, um ihn per DHCP zu beziehen.], "hostnamectl hostname"),
)

=== Erweiterbar

#optionen(
  ("networking.networkmanager.wifi.backend", "wpa_supplicant | iwd", "wpa_supplicant",
    [WLAN-Unterbau; `iwd` verbindet oft schneller (experimentell).], "iwctl"),
  ("networking.networkmanager.wifi.powersave", "bool oder null", "null",
    [WLAN-Energiesparen.], "iw dev wlan0 get power_save"),
  ("networking.networkmanager.wifi.macAddress", "MAC | permanent | preserve | random | stable | stable-ssid", "preserve",
    [MAC-Adresse beim Verbinden; `random` oder `stable` für mehr Privatsphäre in fremden Netzen.], "nmcli device show"),
  ("networking.networkmanager.dns", "default | dnsmasq | systemd-resolved | none", "default",
    [Wie `resolv.conf` erzeugt wird.], "resolvectl status"),
  ("services.resolved.enable", "bool", "false",
    [systemd-resolved als lokaler DNS-Resolver (DNS über TLS, Caching).], "resolvectl"),
  ("networking.networkmanager.ensureProfiles.profiles", "attrs (INI-Abschnitte)", "{ }",
    [WLAN- und VPN-Profile deklarativ; Passwörter über `ensureProfiles.environmentFiles` aus agenix.], "nmcli connection show"),
  ("networking.firewall.allowedTCPPorts · allowedUDPPorts", "Liste", "[ ]",
    [Ports, auf denen eingehende Verbindungen erlaubt sind. Die Firewall ist standardmäßig an.], "nft list ruleset"),
  ("programs.nm-applet.enable", "bool", "false",
    [Tray-Applet für NetworkManager — sinnvoll, sobald eine Leiste läuft.], "nm-applet"),
)

#programm("PipeWire",
  paket: "pipewire",
  konfig: "services.pipewire",
  doku: "pipewire(1) · wpctl(1)",
  art: "Audio",
)[
  PipeWire ersetzt PulseAudio und bedient ALSA- und Pulse-Programme; rtkit vergibt
  Echtzeitpriorität.
]

=== Deklarativ

#nixos(datei: "hosts/services.nix")[```nix
services.pulseaudio.enable = false;
security.rtkit.enable = true;
services.pipewire = {
  enable = true;
  alsa.enable = true;
  alsa.support32Bit = true;
  pulse.enable = true;
};
```]

=== Optionen

#optionen(
  ("services.pipewire.enable", "bool", "false",
    [Den PipeWire-Dienst einschalten.], [`wpctl status` · `pw-top`]),
  ("services.pipewire.alsa.enable", "bool", "false",
    [ALSA-Unterstützung.], "aplay -l"),
  ("services.pipewire.alsa.support32Bit", "bool", "false",
    [32-Bit-ALSA auf 64-Bit-Systemen (z. B. für Spiele, Wine).], "—"),
  ("services.pipewire.pulse.enable", "bool", "false",
    [PulseAudio-Server emulieren.], "pactl info"),
  ("services.pulseaudio.enable", "bool", "false",
    [Den PulseAudio-Server selbst — hier ausdrücklich aus.], "—"),
  ("security.rtkit.enable", "bool", "false",
    [RealtimeKit vergibt auf Anfrage Echtzeitpriorität an Benutzerprozesse; PipeWire nutzt das.], "rtkitctl"),
)

=== Erweiterbar

#optionen(
  ("services.pipewire.jack.enable", "bool", "false",
    [JACK-Emulation für Audioproduktion.], "pw-jack"),
  ("services.pipewire.extraConfig.pipewire", "attrs (JSON)", "{ }",
    [Jeder Eintrag wird eine Drop-in-Datei in `/etc/pipewire/pipewire.conf.d/`, z. B. Taktrate und Latenz.], "pw-metadata -n settings"),
  ("services.pipewire.extraConfig.pipewire-pulse", "attrs (JSON)", "{ }",
    [Drop-ins für den PulseAudio-Server von PipeWire.], "pactl info"),
  ("services.pipewire.wireplumber.extraConfig", "attrs (JSON)", "{ }",
    [Regeln für WirePlumber, z. B. Bluetooth-Codecs, Geräte umbenennen oder abschalten.], "wpctl inspect"),
  ("services.pipewire.raopOpenFirewall", "bool", "false",
    [UDP 6001–6002 öffnen, nötig für AirPlay-Lautsprecher (RAOP).], "—"),
)

#programm("keyd",
  paket: "keyd",
  konfig: "services.keyd",
  doku: "keyd(1)",
  art: "Tastenbelegung",
)[
  Umbelegung auf Kernel-Ebene, wirkt überall: Caps Lock wird zu Ctrl/Esc, Ctrl links öffnet
  die Pfeilebene (h j k l) bzw. wirkt als Enter, Super und AltGr sind vertauscht.
]

=== Deklarativ

#nixos(datei: "hosts/services.nix")[```nix
services.keyd = {
  enable = true;
  keyboards.default = {
    ids = [ "*" ];
    settings = {
      main = {
        leftcontrol = "overload(nav, enter)";
        capslock = "overload(control, esc)";
        leftmeta = "rightalt";
        rightalt = "leftmeta";
      };
      nav = { h = "left"; j = "down"; k = "up"; l = "right"; };
    };
  };
};
```]

=== Optionen

#optionen(
  ("services.keyd.enable", "bool", "false",
    [keyd, einen Daemon zur Tastenumbelegung, einschalten.], [`systemctl status keyd`]),
  ("services.keyd.keyboards", "attrs", "{ }",
    [Konfiguration für eine oder mehrere Geräte-IDs; je Name entsteht `/etc/keyd/<name>.conf`.], "keyd check"),
  ("services.keyd.keyboards.<name>.ids", "Liste", "[ \"*\" ]",
    [Geräte-Kennungen, wie `keyd` sie anzeigt; `*` = alle Tastaturen.], "keyd monitor"),
  ("services.keyd.keyboards.<name>.settings", "INI-Abschnitte", "{ }",
    [Inhalt der Konfiguration außer `[ids]`. Sonderzeichen mit Namen schreiben, z. B. `equal` statt `=`.],
    [`keyd bind` · `keyd list-keys`]),
)

=== Erweiterbar

#optionen(
  ("services.keyd.keyboards.<name>.extraConfig", "Zeilen", "\"\"",
    [Rohtext am Ende der Datei, z. B. zusammengesetzte Ebenen wie `[control+shift]`. Keinen `[ids]`-Abschnitt hier.], "keyd check"),
  ("services.keyd.keyboards.<name>.ids", "Liste", "[ \"*\" ]",
    [Zweiter Eintrag mit eigener Geräte-ID für eine externe Tastatur mit anderer Belegung.], "keyd monitor"),
)

#programm("udiskie",
  paket: "udiskie",
  konfig: "services.udiskie",
  doku: "udiskie(8)",
  art: "Automount",
)[
  Hängt USB-Datenträger unter `/run/media/<benutzer>/<label>` ein und meldet es über mako.
  Öffnen geschieht per `xdg-open`, ein Terminal startet Ghostty im Verzeichnis.
]

=== Deklarativ

#nixos(datei: "hosts/services.nix")[```nix
services.udisks2.enable = true;
```]

#hm(datei: "hosts/services.nix · sharedModules")[```nix
services.udiskie = {
  enable = true;
  automount = true;
  notify = true;
  tray = "never";
  settings.program_options = {
    file_manager = "xdg-open";
    terminal = "${pkgs.writeShellScript "ghostty-in-dir"
      ''exec ghostty --working-directory="$1"''}";
  };
};
```]

=== Optionen

#optionen(
  ("services.udisks2.enable", "bool", "false",
    [udisks2, einen D-Bus-Dienst zum Abfragen und Einhängen von Datenträgern. Für udiskie Pflicht.], "udisksctl status"),
  ("services.udiskie.enable", "bool", "false",
    [Den udiskie-Daemon starten.], [`systemctl --user status udiskie`]),
  ("services.udiskie.automount", "bool", "true",
    [Neue Geräte automatisch einhängen.], [`udiskie -a` / `-A`]),
  ("services.udiskie.notify", "bool", "true",
    [Benachrichtigungen anzeigen.], [`udiskie -n` / `-N`]),
  ("services.udiskie.tray", "always | auto | never", "auto",
    [Tray-Symbol immer, nur bei vorhandenem Gerät oder nie.], [`udiskie -t` / `-s` / `-T`]),
  ("services.udiskie.settings", "YAML", "{ }",
    [Inhalt von `udiskie/config.yml`, z. B. `program_options` und `device_config`.],
    [`udiskie --file-manager` · `--terminal`]),
)

=== Erweiterbar

#optionen(
  ("services.udisks2.mountOnMedia", "bool", "false",
    [Unter `/media/` statt `/run/media/<benutzer>/` einhängen.], "findmnt"),
  ("services.gvfs.enable", "bool", "false",
    [GVfs: Papierkorb, Handys per MTP und Netzlaufwerke in Dateimanagern und Browsern.], "gio mount -l"),
  ("services.udiskie.settings.device_config", "Liste (YAML)", none,
    [Regeln je Gerät, z. B. ignorieren oder LUKS nicht automatisch öffnen (im Repository auskommentiert).], "udiskie-info -a"),
)
