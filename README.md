# typstOs configuration

![Cover, reading guide and the chapter "Nix & System" of the NixOS guide](assets/vorschau.png)

**The whole system as a description, not as a sequence of commands.**

A guide to my own NixOS configuration, typeset with [Typst](https://typst.app). It has
a single subject: the **declarative** way. No commands to memorise, no dotfiles to
maintain by hand. All that counts is what is written in the configuration, because
`nixos-rebuild switch` produces exactly that state, reproducibly on every machine.

The guide itself is written in German.

## The core: declarative

Every tool is described through its NixOS or Home Manager options:

- **What is set:** the actual excerpt from the configuration repository
- **What it means:** every option with type, default and description from the API reference
- **What is possible:** practically relevant options that can be added later

The command line only appears as a reference: one column names the matching CLI or man
page for each option, so details can be looked up with `--help` or `man`. Settings
themselves are made declaratively only.

Design follows Bauhaus principles: basic shapes, a strict grid, one colour spectrum.

## Structure of an entry

| Shape | Section | Content |
|---|---|---|
| ● Circle | **Deklarativ** (core) | Excerpt from the repository, with file and layer (NixOS / Home Manager) in the tab |
| ▲ Triangle | **Optionen** | Every option used: type, default, description from the reference and the matching CLI or man page |
| ■ Square | **Erweiterbar** | Practically relevant options that are not set yet |

Each program automatically gets its own colour from a rainbow of 10 anchor colours,
ascending in document order. As programs are added, the steps become finer.

## Building

Requirements: Typst ≥ 0.13 and the fonts **Inter** and **JetBrains Mono**.

```sh
typst compile --root . guide.typ     # produces guide.pdf
typst watch   --root . guide.typ     # recompile on every change
```

On NixOS, for example:

```nix
environment.systemPackages = [ pkgs.typst ];
fonts.packages = with pkgs; [ inter jetbrains-mono ];
```

Or without installing anything: `nix shell nixpkgs#typst -c typst compile --root . guide.typ`

## Layout

```
guide.typ                 main document: cover, contents, reading guide, chapters
kapitel/                  chapters
  01-flake.typ            flake, repository layout, Nix building blocks
  02-system.typ           nix, auto-upgrade, bootloader, systemd, SSH, sudo, locale
  03-benutzer.typ         user account, Home Manager
  04-dienste.typ          NetworkManager, PipeWire, keyd, udiskie
  05-hardware.typ         graphics, battery, lid, TLP, Bluetooth, kernel
  06-erscheinungsbild.typ Stylix, fonts
  07-mango.typ            Mango, greetd, swaylock, mako
  08-shell.typ            zsh, starship, git, ripgrep, bat, eza, zoxide, fzf
  09-terminal.typ         ghostty, yazi, mpv, zathura, swayimg, wpaperd
  10-neovim.typ           Neovim, lazy.nvim from Nix, plugins, tinymist
  11-browser.typ          Firefox, Chromium, Tor Browser, Claude Code
  12-backup.typ           agenix, restic, syncthing
  13-ausbau.typ           modules not used yet (nix-ld, direnv, podman, …)
template/
  bauhaus.typ             layout, colours, building blocks
  bauhaus.tmTheme         syntax colours for code blocks
```

## Adding an entry

The template's functions and parameters have German names (`programm`, `paket`,
`konfig`, `doku`, `art`, …).

```typst
#programm("tool",
  paket: "tool",                 // package
  konfig: "programs.tool",       // configuration root
  doku: "tool(1)",               // documentation
  art: "Category",               // kind
)[
  One sentence: what it is for.
]

=== Deklarativ

#hm(datei: "modules/cli.nix")[```nix
programs.tool.enable = true;
```]

=== Optionen

#optionen(
  ("programs.tool.enable", "bool", "false",
    [Description from the reference.], "tool --help"),
)

=== Erweiterbar

#optionen(
  ("programs.tool.settings", "attrs", "{ }",
    [Not set yet, but useful.], "tool(5)"),
)
```

More building blocks in the template: `#nixos[…]` (system level), `#vorschlag[…]` (example
code that is not in the repository yet), `#tabelle(…)` (table), `#hinweis[…]` (note).

A new chapter starts with `= Title` in its own file under `kapitel/` and is added to
`guide.typ` with `#include`. Table of contents, colour spectrum and thumb index update
automatically.

## Sources

- [NixOS options](https://search.nixos.org/options)
- [Home Manager options](https://nix-community.github.io/home-manager/options.xhtml)
- Project documentation of [Stylix](https://nix-community.github.io/stylix/),
  [agenix](https://ryantm.github.io/agenix/) and [mango](https://mangowm.github.io)
- READMEs and `:help` of the Neovim plugins

Option names were checked against the references. The descriptions are condensed German
versions of the reference texts.

## License

[MIT](LICENSE): template and content. The embedded fonts Inter and JetBrains Mono are
licensed under the SIL Open Font License.
