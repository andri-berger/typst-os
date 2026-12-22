#import "../template/bauhaus.typ": *

= Flake & Layout

One repository, two machines. The flake pins the inputs and produces a NixOS configuration
for each host; the modules are split by responsibility.

#programm("flake",
  paket: "nix (flakes)",
  konfig: "flake.nix",
  doku: "nix3-flake(1)",
  art: "Entry point",
)[
  `flake.nix` describes inputs (dependencies with a fixed version in `flake.lock`) and
  outputs. It outputs two `nixosConfigurations` and a formatter.
]

=== Declarative

#konfig("flake.nix", marke: "Flake")[```nix
inputs = {
  nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  home-manager = {
    url = "github:nix-community/home-manager/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  agenix = { url = "github:ryantm/agenix"; inputs.nixpkgs.follows = "nixpkgs"; };
  stylix = {
    url = "github:nix-community/stylix/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  # Only for its Home Manager module; the compositor itself comes from nixpkgs.
  mango = { url = "github:mangowm/mango"; inputs.nixpkgs.follows = "nixpkgs"; };
};

outputs = { self, nixpkgs, ... }@inputs:
  let
    mkHost = hostname: nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs hostname; };
      modules = [ ./hosts/${hostname} ];
    };
  in {
    nixosConfigurations = {
      thinkpad = mkHost "thinkpad";
      thinktop = mkHost "thinktop";
    };
    formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
  };
```]

=== Options

#optionen(
  ("inputs.<name>.url", "flake reference", none,
    [Source of the input, e.g. `github:owner/repo/branch`. The exact revision is recorded in `flake.lock`.],
    [`nix flake metadata` · `nix flake update`]),
  ("inputs.<name>.inputs.nixpkgs.follows", "input path", none,
    [Replaces the input's own nixpkgs with ours — a single nixpkgs version across the whole system.],
    "nix flake metadata"),
  ("nixosConfigurations.<host>", "NixOS system", none,
    [Result of `lib.nixosSystem`; the target of `--flake .#<host>`.],
    "nixos-rebuild switch --flake .#thinkpad"),
  ("specialArgs", "attrs", none,
    [Extra module arguments; here `inputs` and `hostname` for every module.],
    "nixos-rebuild --flake"),
  ("formatter.<system>", "package", none,
    [Formatter for `nix fmt`; here nixfmt.],
    "nix fmt"),
)

#programm("Repository",
  paket: "git",
  konfig: "hosts/ · modules/ · secrets/",
  doku: "README.md",
  art: "Module layout",
)[
  Each host imports the shared parts (`hosts/default.nix`, `user.nix`, `services.nix`)
  and the modules it needs. Home Manager modules are loaded through `home-manager.users`.
]

=== Declarative

#tabelle(("File", "Layer", "Content", "Chapter"),
  `hosts/default.nix`, [NixOS], [boot, Nix, garbage collection, auto-upgrade, systemd, locale], [Nix & System],
  `hosts/user.nix`, [NixOS], [user, Home Manager, zsh as login shell], [Users],
  `hosts/services.nix`, [NixOS + HM], [NetworkManager, PipeWire, keyd, udiskie], [Services],
  `hosts/thinkpad/`, [NixOS + HM], [laptop: power, lid, battery, Bluetooth, monitors], [Hardware],
  `hosts/thinktop/`, [NixOS + HM], [desktop: kernel parameters, monitors, tags], [Hardware],
  `modules/theme.nix`, [NixOS], [Stylix, fonts, "Terminal" alias], [Appearance],
  `modules/mango.nix`, [NixOS + HM], [Mango, greetd, swaylock, mako, keybinds], [Mango],
  `modules/cli.nix`, [HM], [zsh, starship, git, ripgrep, bat, eza, zoxide, fzf], [Shell],
  `modules/viewers.nix`, [HM], [ghostty, mpv, zathura, swayimg, wpaperd], [Terminal & Media],
  `modules/yazi.nix`, [HM], [yazi with plugins and openers], [Terminal & Media],
  `modules/neovim.nix`, [HM], [Neovim, plugins from Nix, tinymist], [Neovim],
  `modules/browsers.nix`, [NixOS], [Firefox, Chromium, Tor Browser, Claude Code], [Browsers],
  `secrets/backup.nix`, [NixOS], [agenix, restic, syncthing], [Backup],
)

#programm("Nix building blocks",
  paket: "nixpkgs.lib · pkgs",
  konfig: "lib.* · pkgs.*",
  doku: "nixpkgs manual",
  art: "Functions",
)[
  Not options but functions from nixpkgs that create custom packages, files and conditions
  inside the configuration.
]

=== Options

#optionen(
  ("lib.mkIf", "bool → module", none,
    [Applies only if the condition holds — e.g. the backup only once both `.age` files exist.], "—"),
  ("lib.mkMerge", "list → module", none,
    [Merges several configuration parts into one (in `secrets/backup.nix`).], "—"),
  ("lib.mkOption", "option declaration", none,
    [Declares a custom option; here `mango.workspaces` with type, default and description.],
    "nixos-option mango.workspaces"),
  ("builtins.pathExists", "path → bool", none,
    [Checks at evaluation time whether a file exists in the repository.], "test -e"),
  ("pkgs.writeShellScript", "name, text → path", none,
    [Small shell script in the Nix store (udiskie terminal, battery warning).], "—"),
  ("pkgs.writeShellApplication", "attrs → package", none,
    [Script with its own runtime dependencies and a shellcheck pass (`pdf-preview`).], "—"),
  ("pkgs.runCommand", "name, attrs, script → package", none,
    [Builds a package with a shell command (URW base35 fonts).], "—"),
  ("pkgs.fetchFromGitHub", "attrs → source", none,
    [Fetches a revision from GitHub with a fixed checksum (`hash`).], "nix-prefetch-github"),
  ("pkgs.vimUtils.buildVimPlugin", "attrs → package", none,
    [Packages a Vim plugin that is not in nixpkgs (scrollfix.nvim).], "—"),
  ("pkgs.linkFarm", "name, attrs → path", none,
    [Directory of symlinks; here the plugin folder for lazy.nvim.], "—"),
)
