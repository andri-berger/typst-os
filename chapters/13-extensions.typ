#import "../template/bauhaus.typ": *

= Extensions

Modules missing from the repository that are often needed in everyday use. Every entry shows
a suggestion and the options from the reference.

#programm("nix-ld",
  paket: "nix-ld",
  konfig: "programs.nix-ld",
  doku: "github.com/nix-community/nix-ld",
  art: "Foreign binaries",
)[
  Runs precompiled Linux programs that expect a classic dynamic linker — e.g. from language
  servers, npm packages or downloaded tools.
]

=== Extensible

#vorschlag(datei: "hosts/default.nix")[```nix
programs.nix-ld.enable = true;
```]

#optionen(
  ("programs.nix-ld.enable", "bool", "false",
    [Enable nix-ld.], "ldd program"),
  ("programs.nix-ld.libraries", "list of packages", "base libraries",
    [Libraries available to every foreign program.], "—"),
)

#programm("direnv",
  paket: "direnv · nix-direnv",
  konfig: "programs.direnv",
  doku: "direnv(1)",
  art: "Project environments",
)[
  Loads a project's Nix environment (`use flake`) automatically when entering its folder —
  tools per project instead of globally.
]

=== Extensible

#vorschlag(datei: "modules/cli.nix")[```nix
programs.direnv = {
  enable = true;
  nix-direnv.enable = true;
};
```]

#optionen(
  ("programs.direnv.enable (HM)", "bool", "false",
    [Install direnv and hook it into the shell.], "direnv allow"),
  ("programs.direnv.nix-direnv.enable (HM)", "bool", "true",
    [Fast, persistent `use_nix` and `use_flake` (the environment is cached).], "echo 'use flake' > .envrc"),
  ("programs.direnv.enable (NixOS)", "bool", "false",
    [System-wide variant; enables nix-direnv as well.], "direnv status"),
)

#programm("nix-index",
  paket: "nix-index",
  konfig: "programs.nix-index",
  doku: "nix-locate(1)",
  art: "Package search by file",
)[
  Finds which package contains a file or command — also as a replacement for
  `command-not-found`, which has no database with flakes.
]

=== Extensible

#optionen(
  ("programs.nix-index.enable", "bool", "false",
    [nix-index with a shell hook for unknown commands.], "nix-locate bin/rg"),
  ("programs.command-not-found.enable", "bool", "if a database exists",
    [Name the matching package for an unknown command (channel-based).], "—"),
)

#programm("Printing & scanning",
  paket: "cups · avahi · sane",
  konfig: "services.printing · services.avahi · hardware.sane",
  doku: "localhost:631",
  art: "Peripherals",
)[
  CUPS with automatic printer discovery on the network (mDNS) and scanner support.
]

=== Extensible

#vorschlag(datei: "hosts/services.nix")[```nix
services.printing.enable = true;
services.avahi = {
  enable = true;
  nssmdns4 = true;
};
hardware.sane.enable = true;   # add the user to the group "scanner"
```]

#optionen(
  ("services.printing.enable", "bool", "false",
    [Printing support through the CUPS daemon.], [`lpstat -p` · `localhost:631`]),
  ("services.printing.drivers", "list of paths", "[ ]",
    [Additional drivers, e.g. `gutenprint`, `hplip`, `splix`.], "lpinfo -m"),
  ("services.avahi.enable", "bool", "false",
    [Avahi daemon for service discovery on the local network.], "avahi-browse -a"),
  ("services.avahi.nssmdns4", "bool", "false",
    [Resolve names under `.local` via mDNS (IPv4).], "getent hosts printer.local"),
  ("hardware.sane.enable", "bool", "false",
    [Scanners via SANE; access for the group `scanner` (or `lp`).], "scanimage -L"),
)

#programm("tailscale",
  paket: "tailscale",
  konfig: "services.tailscale",
  doku: "tailscale(1)",
  art: "Private network",
)[
  WireGuard-based network between your own devices — thinkpad and thinktop can reach each
  other anywhere, also for Syncthing and SSH.
]

=== Extensible

#vorschlag(datei: "hosts/services.nix")[```nix
services.tailscale.enable = true;
```]

#optionen(
  ("services.tailscale.enable", "bool", "false",
    [Tailscale client daemon.], [`tailscale up` · `tailscale status`]),
  ("services.tailscale.useRoutingFeatures", "none | client | server | both", "none",
    [Settings for subnet routers and exit nodes; afterwards `tailscale up` with matching flags.], "tailscale up --advertise-exit-node"),
)

#programm("podman",
  paket: "podman",
  konfig: "virtualisation.podman",
  doku: "podman(1)",
  art: "Containers",
)[
  Containers without a daemon and without root, compatible with the `docker` command line.
]

=== Extensible

#vorschlag(datei: "hosts/default.nix")[```nix
virtualisation.podman = {
  enable = true;
  dockerCompat = true;
};
```]

#optionen(
  ("virtualisation.podman.enable", "bool", "false",
    [Podman, a daemonless container engine; a replacement for `docker`.], "podman run --rm -it alpine"),
  ("virtualisation.podman.dockerCompat", "bool", "false",
    [Alias `docker` → `podman`.], "docker ps"),
  ("virtualisation.docker.enable", "bool", "false",
    [Alternative: the Docker daemon; members of the group `docker` control it.], "docker info"),
)

#programm("flatpak",
  paket: "flatpak",
  konfig: "services.flatpak",
  doku: "flatpak(1)",
  art: "Foreign programs",
)[
  For programs that are missing from nixpkgs or only available in an old version. Needs a
  portal (`xdg.portal`).
]

=== Extensible

#optionen(
  ("services.flatpak.enable", "bool", "false",
    [Enable Flatpak.], [`flatpak remote-add --if-not-exists flathub …` · `flatpak install`]),
)

#programm("Key agents",
  paket: "gnupg · openssh",
  konfig: "programs.gnupg.agent · programs.ssh",
  doku: "gpg-agent(1) · ssh-agent(1)",
  art: "Remembering passphrases",
)[
  An agent keeps unlocked keys in memory, so `git push` over SSH or signed commits don't ask
  for the passphrase every time.
]

=== Extensible

#optionen(
  ("programs.ssh.startAgent", "bool", "false",
    [Start the OpenSSH agent at login; add keys with `ssh-add`.], "ssh-add -l"),
  ("programs.gnupg.agent.enable", "bool", "false",
    [GnuPG agent with socket activation per session.], "gpg-connect-agent /bye"),
  ("programs.gnupg.agent.enableSSHSupport", "bool", "false",
    [gpg-agent also handles SSH (sets `SSH_AUTH_SOCK`) — not together with `startAgent`.], "echo $SSH_AUTH_SOCK"),
  ("programs.ssh.extraConfig", "lines", "\"\"",
    [Text at the top of the system-wide `ssh_config`.], "ssh -G host"),
)

#programm("Everyday helpers",
  paket: "localsend · plocate",
  konfig: "programs.localsend · services.locate",
  doku: "locate(1)",
  art: "Small things",
)[
  Send files between devices on the local network, and search the whole file system by name in
  an instant.
]

=== Extensible

#optionen(
  ("programs.localsend.enable", "bool", "false",
    [LocalSend, a free AirDrop alternative (opens the required ports).], "localsend"),
  ("services.locate.enable", "bool", "false",
    [Update the database for `locate` regularly.], "locate file"),
  ("services.locate.package", "package", "pkgs.plocate",
    [Implementation of locate.], "updatedb"),
)
