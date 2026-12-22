#import "../template/bauhaus.typ": *

= Backup & Geheimnisse

`secrets/backup.nix`: Daten, die den Rechner verlassen, und die Geheimnisse dafür. Backup
und Syncthing-Identität schalten sich erst ein, wenn die verschlüsselten Dateien existieren.

#programm("agenix",
  paket: "github:ryantm/agenix",
  konfig: "age",
  doku: "ryantm.github.io/agenix",
  art: "Geheimnisse",
)[
  Entschlüsselt `secrets/*.age` beim Booten mit dem SSH-Host-Schlüssel nach
  `/run/agenix/<name>`. Im öffentlichen Repository liegen nur verschlüsselte Dateien und die
  öffentlichen Schlüssel in `secrets/secrets.nix`.
]

=== Deklarativ

#nixos(datei: "secrets/backup.nix")[```nix
imports = [ inputs.agenix.nixosModules.default ];

environment.systemPackages = [
  inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
];
age.identityPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

# nur wenn die Dateien existieren (lib.mkIf):
age.secrets.restic-password.file = ./restic-password.age;
age.secrets.restic-aws.file = ./restic-aws.age;
age.secrets.syncthing-cert.file = stCert;   # ./syncthing-<host>-cert.age
age.secrets.syncthing-key.file = stKey;
```]

=== Optionen

#optionen(
  ("age.identityPaths", "Liste von Pfaden", "SSH-Host-Schlüssel",
    [Private Schlüssel, mit denen agenix die Geheimnisse zu entschlüsseln versucht.], [`agenix -i` · `age -i`]),
  ("age.secrets.<name>.file", "Pfad", none,
    [Verschlüsselte `.age`-Datei dieses Geheimnisses.], [`agenix -e <name>.age` · `agenix -r`]),
  ("age.secrets.<name>.path", "str", "/run/agenix/<name>",
    [Pfad der entschlüsselten Datei — an Dienste immer diesen übergeben, nie den Inhalt.], "ls -l /run/agenix"),
)

=== Erweiterbar

#optionen(
  ("age.secrets.<name>.owner · group", "str", "0 (root)",
    [Besitzer und Gruppe der entschlüsselten Datei — nötig, wenn ein Benutzerdienst sie lesen soll.], "ls -l /run/agenix"),
  ("age.secrets.<name>.mode", "str (chmod)", "0400",
    [Zugriffsrechte der entschlüsselten Datei.], "chmod"),
  ("users.users.<name>.hashedPasswordFile", "str oder null", "null",
    [Passwort-Hash aus agenix: `config.age.secrets.passwort.path` — Passwort übersteht Neuinstallationen.], "mkpasswd -m yescrypt"),
)

#programm("restic",
  paket: "restic",
  konfig: "services.restic.backups.default",
  doku: "restic help",
  art: "Backup nach S3",
)[
  Jeden Abend um 22:00 als root nach S3; anschließend `forget --prune` nur für die eigenen
  Snapshots (Tag `scripted`). Exitcode 3 (einzelne Dateien unlesbar) gilt als Erfolg.
]

=== Deklarativ

#nixos(datei: "secrets/backup.nix")[```nix
services.restic.backups.default = {
  repository = "s3:s3.amazonaws.com/andriberger.de";
  passwordFile = config.age.secrets.restic-password.path;
  environmentFile = config.age.secrets.restic-aws.path;
  initialize = false;
  paths = [ "/home/andriberger" ];
  exclude = [
    "/home/andriberger/_java-00" "/home/andriberger/_java-01"
    "**/google-chrome" "**/node_modules" "**/__pycache__"
    "**/.ruff_cache" "**/.cache" "**/.venv"
  ];
  extraBackupArgs = [ "--verbose" "--skip-if-unchanged" "--exclude-caches" "--tag scripted" ];
  pruneOpts = [
    "--tag scripted"
    "--keep-daily 7" "--keep-weekly 4" "--keep-monthly 6" "--keep-yearly 1"
  ];
  timerConfig = { OnCalendar = "22:00"; Persistent = true; };
  progressFps = 1;
};

systemd.services.restic-backups-default = {
  environment.AWS_DEFAULT_REGION = "eu-central-1";
  serviceConfig.SuccessExitStatus = 3;
};
```]

=== Optionen

#optionen(
  ("services.restic.backups.<name>.repository", "str oder null", "null",
    [Ziel-Repository der Sicherung.], [`restic -r` · `RESTIC_REPOSITORY`]),
  ("services.restic.backups.<name>.passwordFile", "str oder null", "null",
    [Datei mit dem Repository-Passwort.], [`restic --password-file` · `RESTIC_PASSWORD_FILE`]),
  ("services.restic.backups.<name>.environmentFile", "str oder null", "null",
    [Datei mit Zugangsdaten im Format `EnvironmentFile` aus `systemd.exec(5)` (hier AWS-Schlüssel).],
    "AWS_ACCESS_KEY_ID · AWS_SECRET_ACCESS_KEY"),
  ("services.restic.backups.<name>.initialize", "bool", "false",
    [Repository anlegen, falls es fehlt — hier aus, es existiert bereits.], "restic init"),
  ("services.restic.backups.<name>.paths", "Liste oder null", "[ ]",
    [Zu sichernde Pfade. Leer und ohne `dynamicFilesFrom`: nur Aufräumen.], "restic backup <pfade>"),
  ("services.restic.backups.<name>.exclude", "Liste", "[ ]",
    [Ausschlussmuster in restic-Syntax.], "restic backup --exclude"),
  ("services.restic.backups.<name>.extraBackupArgs", "Liste", "[ ]",
    [Weitere Argumente für `restic backup`.], "restic backup --skip-if-unchanged --exclude-caches --tag"),
  ("services.restic.backups.<name>.pruneOpts", "Liste", "[ ]",
    [Optionen für `restic forget --prune`, das #emph[nach] dem Backup läuft.],
    "restic forget --prune --keep-daily 7"),
  ("services.restic.backups.<name>.timerConfig", "attrs oder null", "täglich, persistent",
    [Wann gesichert wird (`systemd.timer(5)`). Bei `null` kein Timer.], "systemctl list-timers 'restic-*'"),
  ("services.restic.backups.<name>.progressFps", "Zahl oder null", "null",
    [Häufigkeit der Fortschrittsanzeige.], "RESTIC_PROGRESS_FPS"),
  ("services.restic.backups.<name>.createWrapper", "bool", "true",
    [Skript `restic-<name>` mit denselben Umgebungsvariablen wie der Dienst.],
    [`sudo restic-default snapshots`]),
  ("systemd.services.<name>.environment", "attrs", "{ }",
    [Umgebungsvariablen für die Prozesse des Dienstes.], "systemctl show -p Environment"),
  ("systemd.services.<name>.serviceConfig", "attrs", "{ }",
    [Schlüssel des Abschnitts `[Service]`, z. B. `SuccessExitStatus`; siehe `systemd.service(5)`.],
    [`systemctl status restic-backups-default`]),
)

=== Erweiterbar

#optionen(
  ("services.restic.backups.<name>.checkOpts · runCheck", "Liste · bool", "[ ] · bei checkOpts",
    [Nach dem Lauf `restic check` ausführen, z. B. mit `--read-data-subset=5%`.], "restic check"),
  ("services.restic.backups.<name>.inhibitsSleep", "bool", "false",
    [Ruhezustand während des Backups verhindern — wichtig am Laptop.], "systemd-inhibit --list"),
  ("services.restic.backups.<name>.backupPrepareCommand · backupCleanupCommand", "str oder null", "null",
    [Skript vor bzw. nach dem Backup, z. B. Datenbank-Dump.], "—"),
  ("services.restic.backups.<name>.dynamicFilesFrom", "str oder null", "null",
    [Skript, das zusätzliche Pfade ausgibt (`--files-from`).], "restic backup --files-from"),
  ("services.restic.backups.<name>.user", "str", "root",
    [Benutzer, unter dem das Backup läuft.], "—"),
  ("systemd.services.restic-backups-default.onFailure", "Liste von Units", "[ ]",
    [Bei Fehlschlag eine Benachrichtigungs-Unit starten — sonst bleibt ein gescheitertes Backup unbemerkt.], "systemctl --failed"),
)

#programm("syncthing",
  paket: "syncthing",
  konfig: "services.syncthing",
  doku: "syncthing(1)",
  art: "Synchronisation",
)[
  Läuft als Benutzer; Geräte und Ordner kommen nur aus der Konfiguration und überschreiben
  bei jedem Rebuild Änderungen der Weboberfläche (`127.0.0.1:8384`). Zertifikat und
  Schlüssel aus agenix halten die Geräte-ID über Neuinstallationen hinweg.
]

=== Deklarativ

#nixos(datei: "secrets/backup.nix")[```nix
services.syncthing = {
  enable = true;
  user = "andriberger";
  dataDir = "/home/andriberger";
  configDir = "/home/andriberger/.config/syncthing";
  openDefaultPorts = true;
  overrideDevices = true;
  overrideFolders = true;
  settings = {
    options.urAccepted = -1;
    devices = {
      thinkpad.id = "XVHE5V4E-WG7SHVF-…-SWDGFAC";
      thinktop.id = "XVHE5V4E-WG7SHVF-…-SWDGFAC";
    };
    folders = { };   # documents = { path = …; devices = [ "thinkpad" "thinktop" ]; };
  };
  # nur wenn die .age-Dateien existieren:
  cert = config.age.secrets.syncthing-cert.path;
  key = config.age.secrets.syncthing-key.path;
};
```]

=== Optionen

#optionen(
  ("services.syncthing.enable", "bool", "false",
    [Syncthing einschalten.], [`systemctl status syncthing`]),
  ("services.syncthing.user", "str", "syncthing",
    [Benutzer, unter dem Syncthing läuft.], "—"),
  ("services.syncthing.dataDir", "Pfad", "/var/lib/syncthing",
    [Ort der synchronisierten Verzeichnisse.], "syncthing --data"),
  ("services.syncthing.configDir", "Pfad", "dataDir/.config/syncthing",
    [Ort von Einstellungen und Schlüsseln.], "syncthing --config"),
  ("services.syncthing.openDefaultPorts", "bool", "false",
    [Firewall öffnen: TCP/UDP 22000 für Übertragungen, UDP 21027 für die Erkennung.], "ss -tulpn"),
  ("services.syncthing.overrideDevices", "bool", "true",
    [Geräte löschen, die nicht in `settings.devices` stehen.], "syncthing cli config devices list"),
  ("services.syncthing.overrideFolders", "bool", "true",
    [Ordner löschen, die nicht in `settings.folders` stehen.], "syncthing cli config folders list"),
  ("services.syncthing.settings", "JSON (REST-API-Format)", "{ }",
    [Weitere Einstellungen im Format der REST-API, nicht des XML.], "syncthing cli config"),
  ("services.syncthing.settings.options.urAccepted", "int oder null", "null",
    [Anonyme Nutzungsstatistik: `-1` = nein, `0` = noch nicht entschieden.], "syncthing cli config options"),
  ("services.syncthing.cert · key", "str oder null", "null",
    [Pfad zu `cert.pem` bzw. `key.pem`, die in `configDir` kopiert werden — bestimmt die Geräte-ID.],
    "syncthing device-id"),
)

#hinweis[Beide Geräte tragen dieselbe ID. Jede Syncthing-Installation hat eine eigene ID; vermutlich
ist eine der beiden Zeilen ein Kopierfehler. Die eigene ID zeigt `syncthing device-id`.]

=== Erweiterbar

#optionen(
  ("services.syncthing.settings.folders.<name>.versioning", "JSON oder null", "null",
    [Alte Versionen behalten: `simple`, `trashcan`, `staggered` oder `external`.], "syncthing cli config folders"),
  ("services.syncthing.settings.folders.<name>.ignorePatterns", "Liste oder null", "null",
    [Ignoriermuster wie in `.stignore`, z. B. `"*.part"`.], "syncthing cli show …"),
  ("services.syncthing.settings.devices.<name>.autoAcceptFolders", "bool", "false",
    [Von diesem Gerät angebotene Ordner automatisch annehmen.], "—"),
  ("services.syncthing.settings.options.relaysEnabled · localAnnounceEnabled", "bool oder null", "null",
    [Relays über das Internet bzw. Erkennung im lokalen Netz.], "syncthing cli config options"),
  ("services.syncthing.guiAddress", "str", "127.0.0.1:8384",
    [Adresse der Weboberfläche.], "syncthing --gui-address"),
  ("services.syncthing.guiPasswordFile", "str oder null", "null",
    [Passwortdatei für die Weboberfläche — mit agenix, falls sie je erreichbar wird.], "—"),
)
