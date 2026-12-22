#import "../template/bauhaus.typ": *

= Benutzer & Home Manager

`hosts/user.nix`: ein Benutzer, auf jedem Host gleich, mit zsh als Login-Shell. Home Manager
läuft als NixOS-Modul und bringt die Benutzerprogramme mit.

#programm("users",
  paket: "shadow",
  konfig: "users.users",
  doku: "useradd(8)",
  art: "Benutzerkonten",
)[
  Das Benutzerkonto wird vollständig deklariert; Gruppen geben sudo- und Netzwerkrechte.
]

=== Deklarativ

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

=== Optionen

#optionen(
  ("users.users.<name>.description", "str", "\"\"",
    [Kurze Beschreibung des Kontos, meist der volle Name (GECOS-Feld in `/etc/passwd`).], "usermod -c"),
  ("users.users.<name>.isNormalUser", "bool", "false",
    [Konto für einen echten Menschen: Gruppe `users`, Heimatverzeichnis `/home/<name>`, Standardshell.],
    "useradd -m"),
  ("users.users.<name>.shell", "Paket oder Pfad", "pkgs.shadow",
    [Login-Shell. Die Shell zusätzlich unter `programs` aktivieren, z. B. `programs.zsh.enable`.], "chsh -s"),
  ("users.users.<name>.extraGroups", "Liste", "[ ]",
    [Zusätzliche Gruppen: `wheel` für sudo, `networkmanager` für Netzwerkeinstellungen.],
    [`usermod -aG` · `id`]),
  ("users.users.<name>.openssh.authorizedKeys.keys", "Liste", "[ ]",
    [Öffentliche SSH-Schlüssel, die sich als dieser Benutzer anmelden dürfen.], "ssh-copy-id"),
  ("programs.zsh.enable", "bool", "false",
    [zsh systemweit als interaktive Shell einrichten (u. a. `/etc/shells`, Vervollständigung).],
    "cat /etc/shells"),
)

=== Erweiterbar

#optionen(
  ("users.mutableUsers", "bool", "true",
    [Bei `false` stammen Benutzer und Passwörter ausschließlich aus der Konfiguration; `passwd` wirkt nicht dauerhaft.], [`useradd` · `passwd`]),
  ("users.users.<name>.hashedPasswordFile", "str oder null", "null",
    [Datei mit dem Passwort-Hash, bei jeder Aktivierung gelesen — ideal aus agenix.], "mkpasswd -m yescrypt"),
  ("users.users.<name>.packages", "Liste von Paketen", "[ ]",
    [Pakete nur für diesen Benutzer, im Gegensatz zu `environment.systemPackages`.], "ls /etc/profiles/per-user"),
  ("users.users.<name>.linger", "bool oder null", "null",
    [Benutzerdienste ohne Anmeldung starten und nach dem Abmelden weiterlaufen lassen.], "loginctl enable-linger"),
  ("users.defaultUserShell", "Pfad oder Paket", "/bin/sh",
    [Standardshell für alle Konten ohne eigene `shell`.], "chsh"),
)

#programm("home-manager",
  paket: "home-manager",
  konfig: "home-manager",
  doku: "home-configuration.nix(5)",
  art: "Benutzerkonfiguration",
)[
  Home Manager verwaltet Programme und Dotfiles des Benutzers. Als NixOS-Modul wird es mit
  `nixos-rebuild switch` angewendet; `sharedModules` erlaubt Hosts und Modulen, eigene
  HM-Teile beizusteuern.
]

=== Deklarativ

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

=== Optionen

#optionen(
  ("home-manager.useGlobalPkgs", "bool", "false",
    [Das `pkgs` der Systemkonfiguration in Home Manager verwenden; schaltet die HM-Optionen `nixpkgs.*` ab.], "—"),
  ("home-manager.useUserPackages", "bool", "false",
    [Benutzerpakete über `users.users.<name>.packages` installieren statt in `~/.nix-profile`.], "ls /etc/profiles/per-user"),
  ("home-manager.backupFileExtension", "str oder null", "null",
    [Vorhandene Dateien beim Aktivieren mit dieser Endung sichern, statt mit Fehler abzubrechen.],
    "home-manager switch -b hm-bak"),
  ("home-manager.extraSpecialArgs", "attrs", "{ }",
    [Zusätzliche Argumente für alle Home-Manager-Module (hier `inputs`).], "—"),
  ("home-manager.users", "attrs von HM-Modulen", "{ }",
    [Home-Manager-Konfiguration je Benutzer.], [`systemctl status home-manager-andriberger`]),
  ("home-manager.sharedModules", "Liste", "[ ]",
    [Zusätzliche Module für alle Benutzer — so liefern `services.nix`, `mango.nix` und die Hosts HM-Einstellungen.], "—"),
  ("home.stateVersion", "str", none,
    [Bestimmt, welche Home-Manager-Standards gelten (z. B. `programs.zsh.dotDir`, `yazi`-Wrapper `y`). Nicht nachträglich erhöhen.], "—"),
)

=== Erweiterbar

#optionen(
  ("home-manager.backupCommand", "str, Pfad oder null", "null",
    [Befehl für kollidierende Dateien statt Umbenennen, z. B. `${pkgs.trash-cli}/bin/trash`.], "trash-put"),
  ("home-manager.verbose", "bool", "false",
    [Ausführliche Ausgabe beim Aktivieren.], "journalctl -u home-manager-andriberger"),
  ("home.sessionVariables", "attrs", "{ }",
    [Umgebungsvariablen beim Login — etwa `TYPST_ROOT`, das Neovim und tinymist bereits auswerten.], "env"),
  ("home.sessionPath", "Liste", "[ ]",
    [Verzeichnisse, die vor `PATH` gestellt werden, z. B. `$HOME/.local/bin`.], "echo $PATH"),
  ("xdg.mimeApps.enable", "bool", "false",
    [`mimeapps.list` verwalten (danach schreibgeschützt).], "xdg-mime query default application/pdf"),
  ("xdg.mimeApps.defaultApplications", "attrs von Listen", "{ }",
    [MIME-Typ → `.desktop`-Datei, z. B. PDF → `org.pwmt.zathura.desktop`; wirkt für `xdg-open` und udiskie.], "xdg-mime default"),
  ("xdg.userDirs.enable", "bool", "false",
    [Benutzerverzeichnisse (Dokumente, Downloads, …) festlegen; mit `createDirectories` auch anlegen.], "xdg-user-dir DOWNLOAD"),
  ("services.home-manager.autoExpire.enable", "bool", "false",
    [Alte Home-Manager-Generationen regelmäßig entfernen.], "home-manager expire-generations"),
)
