#import "../template/bauhaus.typ": *

= Backup & Secrets

`secrets/backup.nix`: data that leaves the machine, and the secrets it needs. The backup and
the Syncthing identity only switch on once the encrypted files exist.

#programm("agenix",
  paket: "github:ryantm/agenix",
  konfig: "age",
  doku: "ryantm.github.io/agenix",
  art: "Secrets",
)[
  Decrypts `secrets/*.age` at boot with the SSH host key into `/run/agenix/<name>`. The public
  repository only holds encrypted files and the public keys in `secrets/secrets.nix`.
]

=== Declarative

#nixos(datei: "secrets/backup.nix")[```nix
imports = [ inputs.agenix.nixosModules.default ];

environment.systemPackages = [
  inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
];
age.identityPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

# only once the files exist (lib.mkIf):
age.secrets.restic-password.file = ./restic-password.age;
age.secrets.restic-aws.file = ./restic-aws.age;
age.secrets.syncthing-cert.file = stCert;   # ./syncthing-<host>-cert.age
age.secrets.syncthing-key.file = stKey;
```]

=== Options

#optionen(
  ("age.identityPaths", "list of paths", "SSH host keys",
    [Private keys agenix tries to decrypt the secrets with.], [`agenix -i` · `age -i`]),
  ("age.secrets.<name>.file", "path", none,
    [Encrypted `.age` file of this secret.], [`agenix -e <name>.age` · `agenix -r`]),
  ("age.secrets.<name>.path", "str", "/run/agenix/<name>",
    [Path of the decrypted file — always pass this to services, never the content.], "ls -l /run/agenix"),
)

=== Extensible

#optionen(
  ("age.secrets.<name>.owner · group", "str", "0 (root)",
    [Owner and group of the decrypted file — needed when a user service has to read it.], "ls -l /run/agenix"),
  ("age.secrets.<name>.mode", "str (chmod)", "0400",
    [Permissions of the decrypted file.], "chmod"),
  ("users.users.<name>.hashedPasswordFile", "str or null", "null",
    [Password hash from agenix: `config.age.secrets.password.path` — the password survives reinstalls.], "mkpasswd -m yescrypt"),
)

#programm("restic",
  paket: "restic",
  konfig: "services.restic.backups.default",
  doku: "restic help",
  art: "Backup to S3",
)[
  Every evening at 22:00 as root to S3; afterwards `forget --prune` only for its own snapshots
  (tag `scripted`). Exit code 3 (some files unreadable) counts as success.
]

=== Declarative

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

=== Options

#optionen(
  ("services.restic.backups.<name>.repository", "str or null", "null",
    [Target repository of the backup.], [`restic -r` · `RESTIC_REPOSITORY`]),
  ("services.restic.backups.<name>.passwordFile", "str or null", "null",
    [File containing the repository password.], [`restic --password-file` · `RESTIC_PASSWORD_FILE`]),
  ("services.restic.backups.<name>.environmentFile", "str or null", "null",
    [File with credentials in the `EnvironmentFile` format of `systemd.exec(5)` (here the AWS keys).],
    "AWS_ACCESS_KEY_ID · AWS_SECRET_ACCESS_KEY"),
  ("services.restic.backups.<name>.initialize", "bool", "false",
    [Create the repository if it is missing — off here, it already exists.], "restic init"),
  ("services.restic.backups.<name>.paths", "list or null", "[ ]",
    [Paths to back up. Empty and without `dynamicFilesFrom`: prune only.], "restic backup <paths>"),
  ("services.restic.backups.<name>.exclude", "list", "[ ]",
    [Exclude patterns in restic syntax.], "restic backup --exclude"),
  ("services.restic.backups.<name>.extraBackupArgs", "list", "[ ]",
    [Further arguments for `restic backup`.], "restic backup --skip-if-unchanged --exclude-caches --tag"),
  ("services.restic.backups.<name>.pruneOpts", "list", "[ ]",
    [Options for `restic forget --prune`, which runs #emph[after] the backup.],
    "restic forget --prune --keep-daily 7"),
  ("services.restic.backups.<name>.timerConfig", "attrs or null", "daily, persistent",
    [When to back up (`systemd.timer(5)`). With `null` there is no timer.], "systemctl list-timers 'restic-*'"),
  ("services.restic.backups.<name>.progressFps", "number or null", "null",
    [Frequency of progress reports.], "RESTIC_PROGRESS_FPS"),
  ("services.restic.backups.<name>.createWrapper", "bool", "true",
    [Script `restic-<name>` with the same environment variables as the service.],
    [`sudo restic-default snapshots`]),
  ("systemd.services.<name>.environment", "attrs", "{ }",
    [Environment variables for the service's processes.], "systemctl show -p Environment"),
  ("systemd.services.<name>.serviceConfig", "attrs", "{ }",
    [Keys of the `[Service]` section, e.g. `SuccessExitStatus`; see `systemd.service(5)`.],
    [`systemctl status restic-backups-default`]),
)

=== Extensible

#optionen(
  ("services.restic.backups.<name>.checkOpts · runCheck", "list · bool", "[ ] · if checkOpts",
    [Run `restic check` after the backup, e.g. with `--read-data-subset=5%`.], "restic check"),
  ("services.restic.backups.<name>.inhibitsSleep", "bool", "false",
    [Prevent sleep during the backup — important on a laptop.], "systemd-inhibit --list"),
  ("services.restic.backups.<name>.backupPrepareCommand · backupCleanupCommand", "str or null", "null",
    [Script before or after the backup, e.g. a database dump.], "—"),
  ("services.restic.backups.<name>.dynamicFilesFrom", "str or null", "null",
    [Script that prints additional paths (`--files-from`).], "restic backup --files-from"),
  ("services.restic.backups.<name>.user", "str", "root",
    [User the backup runs as.], "—"),
  ("systemd.services.restic-backups-default.onFailure", "list of units", "[ ]",
    [Start a notification unit on failure — otherwise a failed backup goes unnoticed.], "systemctl --failed"),
)

#programm("syncthing",
  paket: "syncthing",
  konfig: "services.syncthing",
  doku: "syncthing(1)",
  art: "Synchronisation",
)[
  Runs as the user; devices and folders come only from the configuration and override changes
  made in the web UI (`127.0.0.1:8384`) on every rebuild. Certificate and key from agenix keep
  the device ID across reinstalls.
]

=== Declarative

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
  # only once the .age files exist:
  cert = config.age.secrets.syncthing-cert.path;
  key = config.age.secrets.syncthing-key.path;
};
```]

=== Options

#optionen(
  ("services.syncthing.enable", "bool", "false",
    [Enable Syncthing.], [`systemctl status syncthing`]),
  ("services.syncthing.user", "str", "syncthing",
    [User Syncthing runs as.], "—"),
  ("services.syncthing.dataDir", "path", "/var/lib/syncthing",
    [Location of the synchronised directories.], "syncthing --data"),
  ("services.syncthing.configDir", "path", "dataDir/.config/syncthing",
    [Location of settings and keys.], "syncthing --config"),
  ("services.syncthing.openDefaultPorts", "bool", "false",
    [Open the firewall: TCP/UDP 22000 for transfers, UDP 21027 for discovery.], "ss -tulpn"),
  ("services.syncthing.overrideDevices", "bool", "true",
    [Delete devices that are not in `settings.devices`.], "syncthing cli config devices list"),
  ("services.syncthing.overrideFolders", "bool", "true",
    [Delete folders that are not in `settings.folders`.], "syncthing cli config folders list"),
  ("services.syncthing.settings", "JSON (REST API format)", "{ }",
    [Further settings in the format of the REST API, not the XML.], "syncthing cli config"),
  ("services.syncthing.settings.options.urAccepted", "int or null", "null",
    [Anonymous usage reporting: `-1` = no, `0` = not decided yet.], "syncthing cli config options"),
  ("services.syncthing.cert · key", "str or null", "null",
    [Path to `cert.pem` or `key.pem`, copied into `configDir` — determines the device ID.],
    "syncthing device-id"),
)

#hinweis[Both devices carry the same ID. Every Syncthing installation has its own ID; one of the
two lines is probably a copy error. `syncthing device-id` shows the local ID.]

=== Extensible

#optionen(
  ("services.syncthing.settings.folders.<name>.versioning", "JSON or null", "null",
    [Keep old versions: `simple`, `trashcan`, `staggered` or `external`.], "syncthing cli config folders"),
  ("services.syncthing.settings.folders.<name>.ignorePatterns", "list or null", "null",
    [Ignore patterns as in `.stignore`, e.g. `"*.part"`.], "syncthing cli show …"),
  ("services.syncthing.settings.devices.<name>.autoAcceptFolders", "bool", "false",
    [Accept folders offered by this device automatically.], "—"),
  ("services.syncthing.settings.options.relaysEnabled · localAnnounceEnabled", "bool or null", "null",
    [Relays over the internet or discovery on the local network.], "syncthing cli config options"),
  ("services.syncthing.guiAddress", "str", "127.0.0.1:8384",
    [Address of the web UI.], "syncthing --gui-address"),
  ("services.syncthing.guiPasswordFile", "str or null", "null",
    [Password file for the web UI — with agenix, in case it ever becomes reachable.], "—"),
)
