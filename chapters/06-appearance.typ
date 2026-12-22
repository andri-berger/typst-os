#import "../template/bauhaus.typ": *

= Appearance

`modules/theme.nix`: colours, cursor and default fonts come from Stylix; extra fonts and the
"Terminal" alias from fontconfig.

#programm("stylix",
  paket: "github:nix-community/stylix",
  konfig: "stylix",
  doku: "nix-community.github.io/stylix",
  art: "System-wide theming",
)[
  From a Base16 scheme (Tokyo Night Dark) Stylix colours Ghostty, bat, fzf, zathura, mpv, GTK,
  mako, swaylock and more. Colours are set here, never in the individual program.
]

=== Declarative

#nixos(datei: "modules/theme.nix")[```nix
imports = [ inputs.stylix.nixosModules.stylix ];

stylix = {
  enable = true;
  polarity = "dark";
  base16Scheme = "${pkgs.base16-schemes}/share/themes/tokyo-night-dark.yaml";
  cursor = { package = pkgs.bibata-cursors; name = "Bibata-Modern-Ice"; size = 24; };
  fonts = {
    monospace = { package = urw-base35-fonts; name = "Nimbus Mono PS"; };
    sansSerif = { package = urw-base35-fonts; name = "Nimbus Sans"; };
    serif     = { package = urw-base35-fonts; name = "Nimbus Roman"; };
  };
};
# Ghostty keeps its own "Terminal" font, but still gets the Stylix colours.
home-manager.sharedModules = [ { stylix.targets.ghostty.fonts.enable = false; } ];
```]

=== Options

#optionen(
  ("stylix.enable", "bool", "false",
    [Enable Stylix. With `false`, all theming is off and every other option is ignored.], "—"),
  ("stylix.polarity", "either | light | dark", "either",
    [Force a light or dark theme; otherwise Stylix chooses by contrast.], "—"),
  ("stylix.base16Scheme", "path, YAML or attrs", "derived from `image`",
    [Colour scheme following the Base16 standard.], [`ls ${pkgs.base16-schemes}/share/themes`]),
  ("stylix.cursor.package", "package or null", "null",
    [Package providing the cursor theme.], "XCURSOR_THEME"),
  ("stylix.cursor.name", "str or null", "null",
    [Name of the cursor within the package.], "XCURSOR_THEME"),
  ("stylix.cursor.size", "int or null", "null",
    [Cursor size.], "XCURSOR_SIZE"),
  ("stylix.fonts.<role>.package", "package", none,
    [Font package for `monospace`, `sansSerif`, `serif` (and `emoji`).], "fc-list"),
  ("stylix.fonts.<role>.name", "str", none,
    [Family name of the font for this role.], "fc-match monospace"),
  ("stylix.homeManagerIntegration.autoImport", "bool", "true",
    [Import Stylix automatically for every Home Manager user (with `home-manager.users`).], "—"),
  ("stylix.targets.ghostty.fonts.enable", "bool", "true",
    [Whether Ghostty receives the Stylix fonts; off here so "Terminal" applies.],
    "ghostty +show-config"),
)

=== Extensible

#optionen(
  ("stylix.image", "path or null", "null",
    [Wallpaper image; without `base16Scheme` it also generates the colour scheme.], "—"),
  ("stylix.opacity.terminal", "number", none,
    [Opacity of the terminal (also `applications`, `desktop`, `popups`).], "—"),
  ("stylix.fonts.sizes.terminal", "int", none,
    [Font size per area (also `applications`, `desktop`, `popups`).], "—"),
  ("stylix.fonts.emoji.package · name", "package · str", none,
    [Emoji font.], "fc-match emoji"),
  ("stylix.icons.enable · package · dark", "bool · package · str", none,
    [Icon theme for GTK programs.], "—"),
  ("stylix.autoEnable", "bool", "true",
    [With `false`, all targets are off until enabled individually.], "—"),
  ("stylix.targets.<name>.enable", "bool", "autoEnable",
    [Exclude a single program from theming, e.g. `firefox` or `neovim`.], "—"),
)

#programm("fontconfig",
  paket: "fontconfig",
  konfig: "fonts",
  doku: "fonts-conf(5)",
  art: "Fonts",
)[
  Additional fonts system-wide, URW base35 (Nimbus) as a custom package, and the alias
  "Terminal" pointing to JetBrains Mono — change it, restart the program, done.
]

=== Declarative

#nixos(datei: "modules/theme.nix")[```nix
let
  urw-base35-fonts = pkgs.runCommand "urw-base35-fonts" { } ''
    mkdir -p $out/share/fonts/opentype
    cp ${pkgs.fetchFromGitHub {
      owner = "ArtifexSoftware"; repo = "urw-base35-fonts"; tag = "20200910";
      hash = "sha256-YQl5IDtodcbTV3D6vtJi7CwxVtHHl58fG6qCAoSaP4U=";
    }}/fonts/*.otf $out/share/fonts/opentype/
  '';
in {
  fonts.packages = with pkgs; [
    jetbrains-mono fira-code fira-mono roboto-mono geist-font
    montserrat eb-garamond crimson cormorant spectral libre-baskerville
  ];
  fonts.fontconfig.localConf = ''
    <fontconfig>
      <alias binding="strong">
        <family>Terminal</family>
        <prefer><family>JetBrains Mono</family></prefer>
      </alias>
    </fontconfig>
  '';
}
```]

=== Options

#optionen(
  ("fonts.packages", "list of paths", "[ ]",
    [List of primary font packages.], [`fc-list : family` · `fc-cache -fv`]),
  ("fonts.fontconfig.localConf", "lines", "\"\"",
    [System-wide fontconfig customisation; takes precedence over `defaultFonts`.], [`fc-match Terminal` · `fonts-conf(5)`]),
)

#tabelle(("Font", "nixpkgs", "Role"),
  [JetBrains Mono], `jetbrains-mono`, [terminal ("Terminal" alias)],
  [Nimbus Mono PS · Sans · Roman], [custom package (URW base35)], [Stylix: monospace, sansSerif, serif],
  [Fira Code · Fira Mono], [`fira-code` · `fira-mono`], [code],
  [Roboto Mono · Geist Mono], [`roboto-mono` · `geist-font`], [code],
  [Montserrat], `montserrat`, [sans serif],
  [EB Garamond · Crimson · Cormorant], [`eb-garamond` · `crimson` · `cormorant`], [book faces],
  [Spectral · Libre Baskerville], [`spectral` · `libre-baskerville`], [book faces],
)

=== Extensible

#optionen(
  ("fonts.fontconfig.defaultFonts.emoji", "list", "[ \"Noto Color Emoji\" ]",
    [System-wide emoji font (Stylix sets the other roles).], "fc-match emoji"),
  ("fonts.enableDefaultPackages", "bool", "false",
    [A basic set of fonts with broad Unicode coverage.], "fc-list"),
  ("fonts.fontDir.enable", "bool", "false",
    [Link all fonts under `/run/current-system/sw/share/X11/fonts` — handy for Typst (`TYPST_FONT_PATHS`).], "typst fonts"),
  ("fonts.fontconfig.subpixel.rgba", "rgb | bgr | vrgb | vbgr | none", "none",
    [Subpixel order of the display.], "fc-match -v | grep rgba"),
  ("fonts.fontconfig.hinting.style", "none | slight | medium | full", "slight",
    [How strongly glyphs are fitted to the pixel grid.], "fc-match -v | grep hint"),
  ("fonts.fontconfig.antialias", "bool", "true",
    [Antialiasing; dispensable at very high resolution.], "—"),
)
