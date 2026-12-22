#import "../template/bauhaus.typ": *

= Erscheinungsbild

`modules/theme.nix`: Farben, Cursor und Standardschriften kommen von Stylix; eigene
Schriften und der Alias „Terminal“ von fontconfig.

#programm("stylix",
  paket: "github:nix-community/stylix",
  konfig: "stylix",
  doku: "nix-community.github.io/stylix",
  art: "Systemweites Theming",
)[
  Stylix färbt aus einem Base16-Schema (Tokyo Night Dark) Ghostty, bat, fzf, zathura, mpv,
  GTK, mako, swaylock und mehr. Farben werden hier gesetzt, nie im einzelnen Programm.
]

=== Deklarativ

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

=== Optionen

#optionen(
  ("stylix.enable", "bool", "false",
    [Stylix einschalten. Bei `false` ist alles Theming aus und alle anderen Optionen werden ignoriert.], "—"),
  ("stylix.polarity", "either | light | dark", "either",
    [Helles oder dunkles Theme erzwingen; sonst wählt Stylix nach Kontrast.], "—"),
  ("stylix.base16Scheme", "Pfad, YAML oder attrs", "aus `image` abgeleitet",
    [Farbschema nach dem Base16-Standard.], [`ls ${pkgs.base16-schemes}/share/themes`]),
  ("stylix.cursor.package", "Paket oder null", "null",
    [Paket mit dem Cursor-Theme.], "XCURSOR_THEME"),
  ("stylix.cursor.name", "str oder null", "null",
    [Name des Cursors im Paket.], "XCURSOR_THEME"),
  ("stylix.cursor.size", "int oder null", "null",
    [Cursorgröße.], "XCURSOR_SIZE"),
  ("stylix.fonts.<rolle>.package", "Paket", none,
    [Paket der Schrift für `monospace`, `sansSerif`, `serif` (und `emoji`).], "fc-list"),
  ("stylix.fonts.<rolle>.name", "str", none,
    [Familienname der Schrift dieser Rolle.], "fc-match monospace"),
  ("stylix.homeManagerIntegration.autoImport", "bool", "true",
    [Stylix automatisch für jeden Home-Manager-Benutzer importieren (gilt bei `home-manager.users`).], "—"),
  ("stylix.targets.ghostty.fonts.enable", "bool", "true",
    [Ob Ghostty die Stylix-Schriften erhält; hier aus, damit „Terminal“ greift.],
    "ghostty +show-config"),
)

=== Erweiterbar

#optionen(
  ("stylix.image", "Pfad oder null", "null",
    [Hintergrundbild; erzeugt ohne `base16Scheme` auch das Farbschema.], "—"),
  ("stylix.opacity.terminal", "Zahl", none,
    [Deckkraft des Terminals (auch `applications`, `desktop`, `popups`).], "—"),
  ("stylix.fonts.sizes.terminal", "int", none,
    [Schriftgröße je Bereich (auch `applications`, `desktop`, `popups`).], "—"),
  ("stylix.fonts.emoji.package · name", "Paket · str", none,
    [Emoji-Schrift.], "fc-match emoji"),
  ("stylix.icons.enable · package · dark", "bool · Paket · str", none,
    [Symbolthema für GTK-Programme.], "—"),
  ("stylix.autoEnable", "bool", "true",
    [Bei `false` sind alle Ziele aus, bis sie einzeln eingeschaltet werden.], "—"),
  ("stylix.targets.<name>.enable", "bool", "autoEnable",
    [Einzelnes Programm vom Theming ausnehmen, z. B. `firefox` oder `neovim`.], "—"),
)

#programm("fontconfig",
  paket: "fontconfig",
  konfig: "fonts",
  doku: "fonts-conf(5)",
  art: "Schriften",
)[
  Zusätzliche Schriften systemweit, URW base35 (Nimbus) als eigenes Paket und der Alias
  „Terminal“, der auf JetBrains Mono zeigt — ändern, Programm neu starten, fertig.
]

=== Deklarativ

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

=== Optionen

#optionen(
  ("fonts.packages", "Liste von Pfaden", "[ ]",
    [Liste der primären Schriftpakete.], [`fc-list : family` · `fc-cache -fv`]),
  ("fonts.fontconfig.localConf", "Zeilen", "\"\"",
    [Systemweite fontconfig-Anpassung; hat Vorrang vor `defaultFonts`.], [`fc-match Terminal` · `fonts-conf(5)`]),
)

#tabelle(("Schrift", "nixpkgs", "Rolle"),
  [JetBrains Mono], `jetbrains-mono`, [Terminal (Alias „Terminal“)],
  [Nimbus Mono PS · Sans · Roman], [eigenes Paket (URW base35)], [Stylix: monospace, sansSerif, serif],
  [Fira Code · Fira Mono], [`fira-code` · `fira-mono`], [Code],
  [Roboto Mono · Geist Mono], [`roboto-mono` · `geist-font`], [Code],
  [Montserrat], `montserrat`, [Serifenlos],
  [EB Garamond · Crimson · Cormorant], [`eb-garamond` · `crimson` · `cormorant`], [Buchschriften],
  [Spectral · Libre Baskerville], [`spectral` · `libre-baskerville`], [Buchschriften],
)

=== Erweiterbar

#optionen(
  ("fonts.fontconfig.defaultFonts.emoji", "Liste", "[ \"Noto Color Emoji\" ]",
    [Systemweite Emoji-Schrift (Stylix setzt die übrigen Rollen).], "fc-match emoji"),
  ("fonts.enableDefaultPackages", "bool", "false",
    [Grundausstattung an Schriften mit breiter Unicode-Abdeckung.], "fc-list"),
  ("fonts.fontDir.enable", "bool", "false",
    [Alle Schriften unter `/run/current-system/sw/share/X11/fonts` verlinken — praktisch für Typst (`TYPST_FONT_PATHS`).], "typst fonts"),
  ("fonts.fontconfig.subpixel.rgba", "rgb | bgr | vrgb | vbgr | none", "none",
    [Subpixel-Anordnung des Bildschirms.], "fc-match -v | grep rgba"),
  ("fonts.fontconfig.hinting.style", "none | slight | medium | full", "slight",
    [Stärke der Anpassung ans Pixelraster.], "fc-match -v | grep hint"),
  ("fonts.fontconfig.antialias", "bool", "true",
    [Kantenglättung; bei sehr hoher Auflösung verzichtbar.], "—"),
)
