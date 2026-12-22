#import "../template/bauhaus.typ": *

= Users & Home Manager

`hosts/user.nix`: one user, the same on every host, with zsh as login shell. Home Manager
runs as a NixOS module and brings along the user's programs.

#programm("users",
  paket: "shadow",
  konfig: "users.users",
  doku: "useradd(8)",
  art: "User accounts",
)[
  The user account is fully declared; groups grant sudo and network privileges.
]

=== Declarative

#nixos(datei: "hosts/user.nix")[```nix
let username = "andriberger"; in
programs.zsh.enable = true;

users.users.${username} = {
  description = "Andri Berger";
  isNormalUser = true;
  shell = pkgs.zsh;
  extraGroups = [ "wheel" "networkmanager" ];
  # openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAA..." ];
};
```]

=== Options

#optionen(
  ("users.users.<name>.description", "str", "\"\"",
    [Short description of the account, usually the full name (GECOS field in `/etc/passwd`).], "usermod -c"),
  ("users.users.<name>.isNormalUser", "bool", "false",
    [Account for a real person: group `users`, home directory `/home/<name>`, default shell.],
    "useradd -m"),
  ("users.users.<name>.shell", "package or path", "pkgs.shadow",
    [Login shell. Also enable the shell under `programs`, e.g. `programs.zsh.enable`.], "chsh -s"),
  ("users.users.<name>.extraGroups", "list", "[ ]",
    [Supplementary groups: `wheel` for sudo, `networkmanager` for network settings.],
    [`usermod -aG` · `id`]),
  ("users.users.<name>.openssh.authorizedKeys.keys", "list", "[ ]",
    [Public SSH keys allowed to log in as this user.], "ssh-copy-id"),
  ("programs.zsh.enable", "bool", "false",
    [Set up zsh system-wide as an interactive shell (incl. `/etc/shells`, completion).],
    "cat /etc/shells"),
)

=== Extensible

#optionen(
  ("users.mutableUsers", "bool", "true",
    [With `false`, users and passwords come only from the configuration; `passwd` has no lasting effect.], [`useradd` · `passwd`]),
  ("users.users.<name>.hashedPasswordFile", "str or null", "null",
    [File containing the password hash, read on every activation — ideal from agenix.], "mkpasswd -m yescrypt"),
  ("users.users.<name>.packages", "list of packages", "[ ]",
    [Packages only for this user, as opposed to `environment.systemPackages`.], "ls /etc/profiles/per-user"),
  ("users.users.<name>.linger", "bool or null", "null",
    [Start user services without login and keep them running after logout.], "loginctl enable-linger"),
  ("users.defaultUserShell", "path or package", "/bin/sh",
    [Default shell for every account without its own `shell`.], "chsh"),
)

#programm("home-manager",
  paket: "home-manager",
  konfig: "home-manager",
  doku: "home-configuration.nix(5)",
  art: "User configuration",
)[
  Home Manager manages the user's programs and dotfiles. As a NixOS module it is applied with
  `nixos-rebuild switch`; `sharedModules` lets hosts and modules contribute their own HM parts.
]

=== Declarative

#nixos(datei: "hosts/user.nix")[```nix
imports = [ inputs.home-manager.nixosModules.home-manager ];

home-manager = {
  useGlobalPkgs = true;
  useUserPackages = true;
  backupFileExtension = "hm-bak";
  extraSpecialArgs = { inherit inputs; };
  users.${username} = {
    imports = [
      ../modules/cli.nix
      ../modules/viewers.nix
      ../modules/yazi.nix
      ../modules/neovim.nix
    ];
    home.stateVersion = "26.11";
  };
};
```]

=== Options

#optionen(
  ("home-manager.useGlobalPkgs", "bool", "false",
    [Use the system configuration's `pkgs` in Home Manager; disables the HM options `nixpkgs.*`.], "—"),
  ("home-manager.useUserPackages", "bool", "false",
    [Install user packages through `users.users.<name>.packages` instead of `~/.nix-profile`.], "ls /etc/profiles/per-user"),
  ("home-manager.backupFileExtension", "str or null", "null",
    [On activation, back up existing files with this extension instead of failing.],
    "home-manager switch -b hm-bak"),
  ("home-manager.extraSpecialArgs", "attrs", "{ }",
    [Extra arguments for all Home Manager modules (here `inputs`).], "—"),
  ("home-manager.users", "attrs of HM modules", "{ }",
    [Home Manager configuration per user.], [`systemctl status home-manager-andriberger`]),
  ("home-manager.sharedModules", "list", "[ ]",
    [Extra modules for all users — this is how `services.nix`, `mango.nix` and the hosts add HM settings.], "—"),
  ("home.stateVersion", "str", none,
    [Determines which Home Manager defaults apply (e.g. `programs.zsh.dotDir`, the `yazi` wrapper `y`). Never raise it later.], "—"),
)

=== Extensible

#optionen(
  ("home-manager.backupCommand", "str, path or null", "null",
    [Command run on colliding files instead of renaming, e.g. `${pkgs.trash-cli}/bin/trash`.], "trash-put"),
  ("home-manager.verbose", "bool", "false",
    [Verbose output on activation.], "journalctl -u home-manager-andriberger"),
  ("home.sessionVariables", "attrs", "{ }",
    [Environment variables set at login — e.g. `TYPST_ROOT`, which Neovim and tinymist already read.], "env"),
  ("home.sessionPath", "list", "[ ]",
    [Directories prepended to `PATH`, e.g. `$HOME/.local/bin`.], "echo $PATH"),
  ("xdg.mimeApps.enable", "bool", "false",
    [Manage `mimeapps.list` (read-only afterwards).], "xdg-mime query default application/pdf"),
  ("xdg.mimeApps.defaultApplications", "attrs of lists", "{ }",
    [MIME type → `.desktop` file, e.g. PDF → `org.pwmt.zathura.desktop`; applies to `xdg-open` and udiskie.], "xdg-mime default"),
  ("xdg.userDirs.enable", "bool", "false",
    [Define the user directories (Documents, Downloads, …); with `createDirectories` also create them.], "xdg-user-dir DOWNLOAD"),
  ("services.home-manager.autoExpire.enable", "bool", "false",
    [Remove old Home Manager generations regularly.], "home-manager expire-generations"),
)
