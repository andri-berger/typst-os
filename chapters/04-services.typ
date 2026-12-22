#import "../template/bauhaus.typ": *

= Services

`hosts/services.nix`: network, sound, keyboard and removable drives — identical on both
hosts.

#programm("NetworkManager",
  paket: "networkmanager",
  konfig: "networking.networkmanager",
  doku: "NetworkManager(8)",
  art: "Network",
)[
  Manages wired and wireless connections; members of the group `networkmanager` may change
  them (see Users).
]

=== Declarative

#nixos(datei: "hosts/services.nix")[```nix
networking.networkmanager.enable = true;
networking.hostName = hostname;        # in hosts/<name>/default.nix
```]

=== Options

#optionen(
  ("networking.networkmanager.enable", "bool", "false",
    [NetworkManager obtains address and configuration for every interface not configured manually; creates the group `networkmanager`.],
    [`nmcli device status` · `nmtui`]),
  ("networking.hostName", "str (DNS label)", "nixos",
    [Name of the machine, without the domain part. Leave it empty to obtain it via DHCP.], "hostnamectl hostname"),
)

=== Extensible

#optionen(
  ("networking.networkmanager.wifi.backend", "wpa_supplicant | iwd", "wpa_supplicant",
    [Wi-Fi backend; `iwd` often connects faster (experimental).], "iwctl"),
  ("networking.networkmanager.wifi.powersave", "bool or null", "null",
    [Wi-Fi power saving.], "iw dev wlan0 get power_save"),
  ("networking.networkmanager.wifi.macAddress", "MAC | permanent | preserve | random | stable | stable-ssid", "preserve",
    [MAC address when connecting; `random` or `stable` for more privacy on foreign networks.], "nmcli device show"),
  ("networking.networkmanager.dns", "default | dnsmasq | systemd-resolved | none", "default",
    [How `resolv.conf` is generated.], "resolvectl status"),
  ("services.resolved.enable", "bool", "false",
    [systemd-resolved as local DNS resolver (DNS over TLS, caching).], "resolvectl"),
  ("networking.networkmanager.ensureProfiles.profiles", "attrs (INI sections)", "{ }",
    [Wi-Fi and VPN profiles declared; passwords via `ensureProfiles.environmentFiles` from agenix.], "nmcli connection show"),
  ("networking.firewall.allowedTCPPorts · allowedUDPPorts", "list", "[ ]",
    [Ports on which incoming connections are accepted. The firewall is on by default.], "nft list ruleset"),
  ("programs.nm-applet.enable", "bool", "false",
    [Tray applet for NetworkManager — useful once a bar is running.], "nm-applet"),
)

#programm("PipeWire",
  paket: "pipewire",
  konfig: "services.pipewire",
  doku: "pipewire(1) · wpctl(1)",
  art: "Audio",
)[
  PipeWire replaces PulseAudio and serves ALSA and Pulse programs; rtkit grants realtime
  priority.
]

=== Declarative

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

=== Options

#optionen(
  ("services.pipewire.enable", "bool", "false",
    [Enable the PipeWire service.], [`wpctl status` · `pw-top`]),
  ("services.pipewire.alsa.enable", "bool", "false",
    [ALSA support.], "aplay -l"),
  ("services.pipewire.alsa.support32Bit", "bool", "false",
    [32-bit ALSA on 64-bit systems (e.g. for games, Wine).], "—"),
  ("services.pipewire.pulse.enable", "bool", "false",
    [Emulate the PulseAudio server.], "pactl info"),
  ("services.pulseaudio.enable", "bool", "false",
    [The PulseAudio server itself — explicitly off here.], "—"),
  ("security.rtkit.enable", "bool", "false",
    [RealtimeKit grants realtime priority to user processes on request; PipeWire uses it.], "rtkitctl"),
)

=== Extensible

#optionen(
  ("services.pipewire.jack.enable", "bool", "false",
    [JACK emulation for audio production.], "pw-jack"),
  ("services.pipewire.extraConfig.pipewire", "attrs (JSON)", "{ }",
    [Each entry becomes a drop-in file in `/etc/pipewire/pipewire.conf.d/`, e.g. clock rate and latency.], "pw-metadata -n settings"),
  ("services.pipewire.extraConfig.pipewire-pulse", "attrs (JSON)", "{ }",
    [Drop-ins for PipeWire's PulseAudio server.], "pactl info"),
  ("services.pipewire.wireplumber.extraConfig", "attrs (JSON)", "{ }",
    [Rules for WirePlumber, e.g. Bluetooth codecs, renaming or disabling devices.], "wpctl inspect"),
  ("services.pipewire.raopOpenFirewall", "bool", "false",
    [Open UDP 6001–6002, required for AirPlay speakers (RAOP).], "—"),
)

#programm("keyd",
  paket: "keyd",
  konfig: "services.keyd",
  doku: "keyd(1)",
  art: "Key remapping",
)[
  Remapping at kernel level, effective everywhere: Caps Lock becomes Ctrl/Esc, left Ctrl opens
  the arrow layer (h j k l) or acts as Enter, Super and AltGr are swapped.
]

=== Declarative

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

=== Options

#optionen(
  ("services.keyd.enable", "bool", "false",
    [Enable keyd, a key remapping daemon.], [`systemctl status keyd`]),
  ("services.keyd.keyboards", "attrs", "{ }",
    [Configuration for one or more device IDs; each name yields `/etc/keyd/<name>.conf`.], "keyd check"),
  ("services.keyd.keyboards.<name>.ids", "list", "[ \"*\" ]",
    [Device identifiers as shown by `keyd`; `*` = all keyboards.], "keyd monitor"),
  ("services.keyd.keyboards.<name>.settings", "INI sections", "{ }",
    [Configuration except `[ids]`. Write special characters by name, e.g. `equal` instead of `=`.],
    [`keyd bind` · `keyd list-keys`]),
)

=== Extensible

#optionen(
  ("services.keyd.keyboards.<name>.extraConfig", "lines", "\"\"",
    [Raw text appended to the file, e.g. composite layers like `[control+shift]`. No `[ids]` section here.], "keyd check"),
  ("services.keyd.keyboards.<name>.ids", "list", "[ \"*\" ]",
    [A second entry with its own device ID for an external keyboard with a different layout.], "keyd monitor"),
)

#programm("udiskie",
  paket: "udiskie",
  konfig: "services.udiskie",
  doku: "udiskie(8)",
  art: "Automount",
)[
  Mounts USB drives under `/run/media/<user>/<label>` and reports it through mako. Opening
  uses `xdg-open`; a terminal starts Ghostty in the directory.
]

=== Declarative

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

=== Options

#optionen(
  ("services.udisks2.enable", "bool", "false",
    [udisks2, a D-Bus service for querying and mounting storage devices. Required for udiskie.], "udisksctl status"),
  ("services.udiskie.enable", "bool", "false",
    [Start the udiskie daemon.], [`systemctl --user status udiskie`]),
  ("services.udiskie.automount", "bool", "true",
    [Mount new devices automatically.], [`udiskie -a` / `-A`]),
  ("services.udiskie.notify", "bool", "true",
    [Show notifications.], [`udiskie -n` / `-N`]),
  ("services.udiskie.tray", "always | auto | never", "auto",
    [Tray icon always, only when a device is present, or never.], [`udiskie -t` / `-s` / `-T`]),
  ("services.udiskie.settings", "YAML", "{ }",
    [Contents of `udiskie/config.yml`, e.g. `program_options` and `device_config`.],
    [`udiskie --file-manager` · `--terminal`]),
)

=== Extensible

#optionen(
  ("services.udisks2.mountOnMedia", "bool", "false",
    [Mount under `/media/` instead of `/run/media/<user>/`.], "findmnt"),
  ("services.gvfs.enable", "bool", "false",
    [GVfs: trash, phones via MTP and network shares in file managers and browsers.], "gio mount -l"),
  ("services.udiskie.settings.device_config", "list (YAML)", none,
    [Rules per device, e.g. ignore it or don't unlock LUKS automatically (commented out in the repository).], "udiskie-info -a"),
)
