// ═══════════════════════════════════════════════════════════════════════
//  BAUHAUS · Typst-Template für das CLI-Lexikon
//  Form folgt Funktion: Grundformen, strenges Raster, ein Farbspektrum.
//
//  FARBE = WERKZEUG.  Alle Programme werden in Dokumentreihenfolge
//  gleichmäßig auf einen Regenbogen aus 10 Ankerfarben abgebildet:
//  Programm i von N erhält die Farbe an Position (i-1)/(N-1). Mehr
//  Programme bedeuten feinere Abstufung. Kapitel tragen die Volltonfarbe
//  ihres ersten Programms; Verläufe gibt es nicht.
//
//  FORM = MODUS (NixOS-Guide).
//    ● Kreis    Deklarativ   (Auszug aus dem eigenen Repository)
//    ▲ Dreieck  Optionen     (API-Referenz + CLI-Entsprechung)
//    ■ Quadrat  Erweiterbar  (relevante Optionen, noch nicht im Repository)
// ═══════════════════════════════════════════════════════════════════════

// ─── Farben & Schriften ────────────────────────────────────────────────
#let rot     = rgb("#D42A20")
#let blau    = rgb("#1F4BA5")
#let gelb    = rgb("#F4B90B")
#let schwarz = rgb("#151515")
#let papier  = rgb("#F7F4EC")
#let flaeche = rgb("#ECE7DB")  // Code-Hintergrund
#let linie   = rgb("#D3CCBC")  // Haarlinien
#let grau    = rgb("#7D786E")  // Sekundärtext

#let sans = ("Inter", "Fira Sans")
#let mono = ("JetBrains Mono", "Fira Code", "DejaVu Sans Mono")

// ─── Spektrum: 10 Ankerfarben, monoton von Rot nach Violett ────────────
#let regenbogen = (
  rgb("#D42A20"), rgb("#E8561C"), rgb("#F08C12"), rgb("#F4B90B"), rgb("#A2BE2A"),
  rgb("#3F9C50"), rgb("#14907F"), rgb("#1F7FB8"), rgb("#2149A3"), rgb("#5C3B99"),
)
#let _spektrum = gradient.linear(..regenbogen)

/// Farbe des i-ten von n Programmen (1-basiert); 0 = kein Programm.
#let spektrum(i, n) = if i < 1 { schwarz } else if n <= 1 { regenbogen.first() } else {
  _spektrum.sample((i - 1) / (n - 1) * 100%)
}

/// Lesbare Textfarbe auf einer Fläche.
#let auf(farbe) = if oklab(farbe).components().first() > 68% { schwarz } else { white }
#let zwei(n) = if n < 10 { "0" + str(n) } else { str(n) }

// Programme werden gezählt; der Zählerstand bestimmt die Farbe.
#let programm-zaehler = counter("lexikon-programm")
#let _gesamt() = programm-zaehler.final().first()

/// Farbe des Programms an einer Stelle (braucht context).
#let farbe-an(loc) = spektrum(programm-zaehler.at(loc).first(), _gesamt())

/// Farbe des aktuellen Programms (braucht context).
#let werkzeug-farbe(sonst: schwarz) = {
  let i = programm-zaehler.get().first()
  if i < 1 { sonst } else { spektrum(i, _gesamt()) }
}

/// Programmbereich (erstes, letztes) eines Kapitels ab Überschrift `h`.
#let kapitel-bereich(h) = {
  let erst = programm-zaehler.at(h.location()).first() + 1
  let folgende = query(heading.where(level: 1).after(h.location(), inclusive: false))
  let letzt = if folgende.len() > 0 { programm-zaehler.at(folgende.first().location()).first() } else { _gesamt() }
  (erst, calc.max(erst, letzt))
}

/// Volltonfarbe eines Kapitels: die Farbe seines ersten Programms.
#let kapitel-fuellung(h) = if h == none or h.numbering == none { schwarz } else {
  spektrum(kapitel-bereich(h).first(), _gesamt())
}
#let kapitel-farbe(h) = if h == none or h.numbering == none { schwarz } else {
  spektrum(kapitel-bereich(h).first(), _gesamt())
}
#let _kapitel-mitte(h) = kapitel-fuellung(h)

// ─── Grundformen ───────────────────────────────────────────────────────
#let form(art, farbe, s) = {
  if art == "kreis" { circle(radius: s / 2, fill: farbe) }
  else if art == "dreieck" { polygon(fill: farbe, (0pt, s), (s / 2, 0pt), (s, s)) }
  else { square(size: s, fill: farbe) }
}

// ─── Modi (Überschriften 3. Ebene) ─────────────────────────────────────
#let modi = (
  keys:     (form: "dreieck", zusatz: "Press"),
  commands: (form: "quadrat", zusatz: "Type"),
)

#let plain(c) = {
  if type(c) == str { c }
  else if c.has("text") { c.text }
  else if c.has("children") {
    let s = c.children.map(plain).join()
    if s == none { "" } else { s }
  }
  else if c.has("body") { plain(c.body) }
  else { " " }
}

#let modus(titel) = {
  let t = lower(titel)
  for (name, m) in modi {
    if t.starts-with(name) { return m }
  }
  (form: "quadrat", zusatz: none)
}

// ─── Hilfsfunktionen für Kopf/Hintergrund ──────────────────────────────
#let _aktuelles-kapitel() = {
  let hs = query(heading.where(level: 1)).filter(h => h.location().page() <= here().page())
  if hs.len() == 0 { none } else { hs.last() }
}

#let _kapitel-nr(h) = if h == none or h.numbering == none { 0 } else {
  counter(heading).at(h.location()).first()
}

#let _in-konfig = state("bauhaus-in-konfig", false)

/// Farbe des Programms, das oben auf der aktuellen Seite aktiv ist (braucht context):
/// beginnt die Seite mit einem Kapitel oder einem Programm, dessen Farbe,
/// sonst die des Programms, das von der Vorseite weiterläuft.
#let _seiten-farbe() = {
  let seite = here().page()
  let programme = query(heading.where(level: 2))
  let hier = programme.filter(p => p.location().page() == seite)
  let vorher = programme.filter(p => p.location().page() < seite)
  let kapitel-neu = query(heading.where(level: 1)).any(k => k.location().page() == seite)
  let farbe-von(p) = spektrum(programm-zaehler.at(p.location()).first(), _gesamt())
  if hier.len() > 0 and (kapitel-neu or vorher.len() == 0 or hier.first().location().position().y < 35mm) {
    farbe-von(hier.first())
  } else if vorher.len() > 0 { farbe-von(vorher.last()) } else { schwarz }
}

// ═══════════════════════════════════════════════════════════════════════
//  Bausteine
// ═══════════════════════════════════════════════════════════════════════

/// Eine einzelne Taste.  Sonderfälle: "Prefix" (Werkzeugfarbe), "Plus", Pfeile.
#let _tasten-namen = (Plus: "+", Up: "↑", Down: "↓", Left: "←", Right: "→")
#let taste(k) = context box(
  fill: if k == "Prefix" { color.mix((werkzeug-farbe(sonst: regenbogen.at(3)), 45%), (white, 55%), space: oklab) } else { white },
  stroke: (top: 0.6pt + schwarz, x: 0.6pt + schwarz, bottom: 1.6pt + schwarz),
  inset: (x: 3.5pt, y: 2pt),
  outset: (y: 0.5pt),
  text(font: mono, size: 7.6pt, weight: "medium", fill: schwarz, _tasten-namen.at(k, default: k)),
)

/// "Ctrl+b d" → [Ctrl]+[b] [d]   (Leerzeichen = nacheinander, + = gleichzeitig)
#let kombi(s) = {
  let plus = text(size: 7pt, fill: grau)[#h(1.5pt)+#h(1.5pt)]
  s.split(" ").filter(x => x != "").map(schritt => schritt.split("+").map(taste).join(plus)).join(h(5pt))
}

#let _tabelle(links, args, breite) = {
  set text(size: 8.8pt)
  block(above: 0.8em, below: 1.2em, table(
    columns: (breite, 1fr),
    inset: (x: 6pt, y: 5.5pt),
    align: left + horizon,
    stroke: (_, y) => (top: if y == 0 { 1.2pt + schwarz }, bottom: 0.4pt + linie),
    ..args.pos().chunks(2).map(((a, b)) => (links(a), b)).flatten(),
  ))
}

/// Befehlstabelle:  #befehle(`cmd`, [Beschreibung], `cmd2`, [Beschreibung], …)
#let befehle(breite: 42%, ..args) = {
  show raw.where(block: false): it => text(font: mono, size: 8pt, weight: "medium", it.text)
  _tabelle(c => if type(c) == str { raw(c) } else { c }, args, breite)
}

/// Tastenzelle: " | " trennt Alternativen (a / b), " || " trennt Gruppen (a, b).
#let _tastenzelle(s) = {
  let schraeg = text(fill: grau)[#h(2pt)/#h(2pt)]
  let komma = text(fill: grau)[,#h(4pt)]
  s.split(" || ").map(g => g.split(" | ").map(x => box(kombi(x))).join(schraeg)).join(komma)
}

/// Tastentabelle:  #tasten("Ctrl+r", [Verlauf durchsuchen], "a | b", […], …)
#let tasten(breite: 44%, ..args) = {
  show raw.where(block: false): it => text(font: mono, size: 8pt, weight: "medium", it.text)
  _tabelle(k => if type(k) == str { _tastenzelle(k) } else { k }, args, breite)
}

/// Marke für eigene (nicht standardmässige) Belegungen.
#let custom = context {
  let c = werkzeug-farbe(sonst: grau)
  h(4pt)
  box(fill: color.mix((c, 18%), (white, 82%), space: oklab), inset: (x: 3pt, y: 1.5pt), outset: (y: 0.5pt),
    text(size: 5.8pt, weight: "bold", tracking: 0.12em, fill: schwarz)[CUSTOM])
}

/// Konfiguration mit Reiter: optionale schwarze Marke + Pfad in Werkzeugfarbe.
#let konfig(pfad, code, marke: none) = block(width: 100%, above: 1em, below: 1.2em, breakable: true, {
  _in-konfig.update(true)
  stack(
    context {
      let c = werkzeug-farbe()
      if marke != none {
        box(fill: schwarz, inset: (x: 8pt, y: 4.5pt),
          text(size: 6.6pt, weight: "bold", tracking: 0.14em, fill: white, upper(marke)))
      }
      box(fill: c, inset: (x: 8pt, y: 4.5pt),
        text(font: mono, size: 7.4pt, weight: "bold", fill: auf(c), pfad))
    },
    code,
  )
  _in-konfig.update(false)
})

/// NixOS-Systemkonfiguration (Optionen aus der NixOS-Referenz).
#let nixos(code, datei: "configuration.nix") = konfig(datei, code, marke: "NixOS")

/// Vorschlag: Beispielcode, der (noch) nicht im Repository steht.
#let vorschlag(code, datei: "configuration.nix") = konfig(datei, code, marke: "Suggestion")

/// Home-Manager-Konfiguration (Optionen aus der Home-Manager-Referenz).
#let hm(code, datei: "home.nix") = konfig(datei, code, marke: "Home Manager")

/// Freie Tabelle im Stil der Befehlstabellen:  #tabelle(("A", "B"), [a1], [b1], …)
#let tabelle(kopf, ..zellen) = {
  set text(size: 8.6pt)
  show raw.where(block: false): it => text(font: mono, size: 7.8pt, weight: "medium", it.text)
  block(above: 0.8em, below: 1.2em, table(
    columns: kopf.len(),
    inset: (x: 6pt, y: 5pt),
    align: left + horizon,
    stroke: (_, y) => (top: if y == 0 { 1.2pt + schwarz } else if y == 1 { 0.8pt + schwarz }, bottom: 0.4pt + linie),
    table.header(..kopf.map(k => text(size: 6.4pt, weight: "bold", tracking: 0.14em, fill: grau, upper(k)))),
    ..zellen.pos(),
  ))
}

/// Optionstabelle:  #optionen(("option.pfad", "Typ", "Standard", [Beschreibung], "cli"), …)
/// Standard `none` blendet den Standardwert aus; CLI als String (Mono) oder Inhalt.
#let optionen(..zeilen) = {
  set text(size: 8.2pt)
  set par(justify: false)
  let brechbar(o) = o.replace(".", ".\u{200B}").replace("_", "_\u{200B}")
  let als-mono(c) = text(hyphenate: false, if type(c) == str { text(font: mono, size: 7.4pt, c) } else { c })
  show raw.where(block: false): it => text(font: mono, size: 7.4pt, it.text)
  block(above: 0.8em, below: 1.3em, table(
    columns: (33%, 1fr, 25%),
    inset: (x: 5pt, y: 5pt),
    align: left + top,
    stroke: (_, y) => (top: if y == 0 { 1.2pt + schwarz } else if y == 1 { 0.8pt + schwarz }, bottom: 0.4pt + linie),
    table.header(..("Option", "Description (reference)", "CLI · Manual").map(k =>
      text(size: 6.2pt, weight: "bold", tracking: 0.14em, fill: grau, upper(k)))),
    ..zeilen.pos().map(((o, typ, std, beschreibung, cli)) => (
      {
        text(font: mono, size: 7.4pt, weight: "bold", hyphenate: false, brechbar(o))
        linebreak()
        text(size: 6.4pt, fill: grau)[#typ#if std != none [ · default: #text(font: mono, std)]]
      },
      beschreibung,
      als-mono(cli),
    )).flatten(),
  ))
}

/// Hinweiskasten in der Farbe des aktuellen Programms.
#let hinweis(body) = context {
  let c = werkzeug-farbe(sonst: regenbogen.at(3))
  block(
    width: 100%, above: 1em, below: 1.2em,
    inset: (x: 10pt, y: 8pt),
    fill: color.mix((c, 16%), (papier, 84%), space: oklab),
    stroke: (left: 4pt + c),
    text(size: 8.8pt)[#text(size: 6.8pt, weight: "bold", tracking: 0.14em)[NOTE]#h(8pt)#body],
  )
}

/// Programmeintrag: Überschrift (2. Ebene) + Metadatenleiste + Kurzbeschreibung.
#let programm(name, paket: none, konfig: none, doku: none, art: none, beschreibung) = {
  programm-zaehler.step()
  [#heading(level: 2, name)#metadata((name: name, art: art))<lexikon-eintrag>]
  let felder = (
    ("Package", paket), ("Configuration", konfig), ("Docs", doku), ("Kind", art),
  ).filter(f => f.at(1) != none)
  if felder.len() > 0 {
    block(above: 0pt, below: 1.3em, sticky: true, breakable: false, grid(
      columns: felder.len(),
      ..felder.map(((k, v)) => block(
        inset: (left: 7pt, right: 14pt, y: 1pt),
        stroke: (left: 1.2pt + schwarz),
        stack(spacing: 3.5pt,
          text(size: 6pt, weight: "bold", tracking: 0.14em, fill: grau, upper(k)),
          text(font: mono, size: 7.8pt, v),
        ),
      )),
    ))
  }
  block(below: 1em, sticky: true, text(size: 10.2pt, beschreibung))
}

// ═══════════════════════════════════════════════════════════════════════
//  Verzeichnisse
// ═══════════════════════════════════════════════════════════════════════

#let inhalt() = {
  show outline.entry.where(level: 1): it => context {
    v(11pt, weak: true)
    link(it.element.location(), grid(
      columns: (18pt, 1fr, auto), align: horizon,
      square(size: 9pt, fill: kapitel-fuellung(it.element)),
      text(size: 10pt, weight: "bold", tracking: 0.06em, upper(it.body())),
      text(font: mono, size: 9pt, weight: "bold", it.page()),
    ))
    v(2pt)
  }
  show outline.entry.where(level: 2): it => link(it.element.location(), grid(
    columns: (18pt, 1fr), align: horizon,
    context box(width: 9pt, height: 4pt, fill: farbe-an(it.element.location())),
    [#text(font: mono, size: 8.6pt, it.body()) #box(width: 1fr, repeat(gap: 3pt, text(fill: linie)[.])) #text(font: mono, size: 8.6pt, it.page())],
  ))
  outline(title: [Contents], depth: 2, indent: 0pt)
}

#let lesehilfe() = {
  heading(level: 1, numbering: none)[Reading guide]
  block(below: 1.6em, text(size: 11pt)[
    The keys I actually use, read from my own configuration (`nix-os`) and the
    programs' defaults. The #strong[shape] shows whether you press or type, the
    #strong[colour] the tool: every program has a fixed place in the spectrum.
  ])
  let texte = (
    keys:     [Key bindings inside a program or the desktop. Defaults unless marked #box(fill: color.mix((grau, 18%), (white, 82%), space: oklab), inset: (x: 3pt, y: 1.5pt), text(size: 5.8pt, weight: "bold", tracking: 0.12em)[CUSTOM]) — those come from my configuration.],
    commands: [Commands typed at the shell prompt — short ones that replace a key binding.],
  )
  grid(columns: (1fr,) * 2, column-gutter: 10pt,
    ..modi.pairs().map(((name, m)) => block(
      width: 100%, inset: 12pt, fill: white, stroke: (top: 5pt + schwarz), {
        form(m.form, schwarz, 30pt)
        v(10pt)
        text(size: 11pt, weight: "bold", tracking: 0.08em, upper(name))
        linebreak()
        text(size: 6.8pt, weight: "bold", tracking: 0.12em, fill: grau, upper(m.zusatz))
        v(6pt)
        text(size: 8.6pt, texte.at(name))
      },
    )),
  )
  v(1.4em)
  heading(level: 4, outlined: false)[Colour spectrum of the programs]
  context {
    let eintraege = query(<lexikon-eintrag>)
    let n = eintraege.len()
    block(above: 0.6em, below: 1.2em, grid(
      columns: (1fr,) * calc.max(n, 1),
      ..eintraege.enumerate().map(((i, e)) => link(e.location(), stack(
        block(width: 100%, height: 16pt, fill: spektrum(i + 1, n)),
        v(4pt),
        align(center, rotate(-90deg, reflow: true,
          text(font: mono, size: 6pt, fill: schwarz, e.value.name))),
      ))),
    ))
  }
  heading(level: 4, outlined: false)[Key notation]
  tasten(
    "Ctrl+c", [Press the keys #emph[together].],
    "Space f f", [Press one #emph[after] the other (here: leader, then `f`, `f`).],
    "Super+a | Super+s", [Alternatives: the first does one thing, the second the other.],
    "gg || G", [Separate groups in one row.],
    "Super", [The Windows / logo key. In Neovim, #kombi("Space") is the leader key.],
  )
  heading(level: 4, outlined: false)[Sources]
  tabelle(("Label", "Reference"),
    [Custom], [My configuration: `nix-os/modules/*.nix` and `modules/nvim/lua/*.lua`],
    [Default], [The program's built-in bindings, as listed by its help or man page],
  )
  heading(level: 4, outlined: false)[Orientation]
  [A chapter carries the colour of its first program: in the chapter header, in the
  table of contents and in the thumb index on the right edge. In the table of contents,
  each program's colour mark shows its position in the spectrum.]
}

#let register() = {
  heading(level: 1, numbering: none)[Register]
  context {
    let eintraege = query(<lexikon-eintrag>).sorted(key: e => lower(e.value.name))
    let gruppen = (:)
    for e in eintraege {
      let b = upper(e.value.name.first())
      gruppen.insert(b, gruppen.at(b, default: ()) + (e,))
    }
    columns(3, gutter: 16pt, for (buchstabe, liste) in gruppen {
      block(breakable: false, below: 1.2em, {
        grid(columns: (16pt, 1fr), align: horizon, column-gutter: 6pt,
          box(width: 16pt, height: 16pt, fill: schwarz, align(center + horizon,
            text(size: 9pt, weight: 900, fill: white, buchstabe))),
          block(width: 100%, height: 2pt, fill: schwarz),
        )
        v(3pt)
        for e in liste {
          let seite = counter(page).at(e.location()).first()
          block(above: 4pt, below: 4pt, link(e.location())[
            #box(width: 6pt, height: 6pt, fill: farbe-an(e.location()))#h(4pt)#text(font: mono, size: 8.4pt, weight: "bold", e.value.name)
            #box(width: 1fr, repeat(gap: 2.5pt, text(fill: linie)[.]))
            #text(font: mono, size: 8.4pt, str(seite))
            #if e.value.art != none { linebreak(); text(size: 7pt, fill: grau, e.value.art) }
          ])
        }
      })
    })
  }
}

// ═══════════════════════════════════════════════════════════════════════
//  Titelseite
// ═══════════════════════════════════════════════════════════════════════

#let titelseite(titel, untertitel, autor, version, datum) = page(
  margin: 0pt, header: none, footer: none, background: none,
  {
    let x0 = 18mm
    let w = 174mm
    place(top + left, dx: x0, dy: 18mm, grid(columns: (w / regenbogen.len(),) * regenbogen.len(),
      ..regenbogen.map(c => rect(width: 100%, height: 4mm, fill: c))))
    place(top + left, dx: x0, dy: 26mm,
      text(size: 7.5pt, weight: "bold", tracking: 0.24em)[KEYBINDINGS · PRODUCTIVITY · DOSSIER])
    // Komposition: Quadrat – Kreis – Dreieck auf gemeinsamer Grundlinie, in
    // Grautönen, damit nur der Spektrumsbalken farbig ist
    place(top + left, dx: x0, dy: 84mm, square(size: 62mm, fill: schwarz))
    place(top + left, dx: 86mm, dy: 40mm, circle(radius: 53mm, fill: rgb("#D8D2C5")))
    place(top + left, dx: 58mm, dy: 100mm,
      polygon(fill: grau, (0mm, 46mm), (25mm, 0mm), (50mm, 46mm)))
    place(top + left, dx: x0, dy: 146mm, rect(width: w, height: 7mm, fill: schwarz))
    // Titel
    place(top + left, dx: x0 - 1mm, dy: 162mm, block(width: w, {
      set par(leading: 0.15em)
      text(size: 60pt, weight: 900, tracking: -0.02em, upper(titel))
      v(10pt)
      text(size: 13pt, weight: "medium", untertitel)
    }))
    // Metadaten-Raster
    let feld(k, v) = block(width: 100%, inset: (top: 7pt), stroke: (top: 2pt + schwarz), stack(spacing: 5pt,
      text(size: 6.5pt, weight: "bold", tracking: 0.16em, fill: grau, upper(k)),
      text(size: 9pt, weight: "medium", v),
    ))
    place(top + left, dx: x0, dy: 252mm, block(width: w, grid(
      columns: (1fr,) * 4, column-gutter: 10pt,
      feld("Author", if autor == none { "—" } else { autor }),
      feld("Version", version),
      feld("Date", datum.display("[day] [month repr:long] [year]")),
      feld("Typeset", "Typst"),
    )))
    place(bottom + right, dx: -x0, dy: -14mm, grid(columns: 3, column-gutter: 4pt,
      square(size: 6pt, fill: schwarz), circle(radius: 3pt, fill: rgb("#D8D2C5")),
      polygon(fill: grau, (0pt, 6pt), (3pt, 0pt), (6pt, 6pt))))
  },
)

// ═══════════════════════════════════════════════════════════════════════
//  Hauptfunktion
// ═══════════════════════════════════════════════════════════════════════

#let dossier(
  titel: "CLI-Lexikon",
  untertitel: [Deklarativ · Imperativ · Keybindings],
  autor: none,
  version: "0.1",
  datum: datetime.today(),
  body,
) = {
  set document(title: titel, author: if autor == none { () } else { autor })
  set text(font: sans, size: 9.5pt, lang: "en", region: "gb", fill: schwarz, hyphenate: true)
  set par(justify: false, leading: 0.68em, spacing: 1.1em)
  set heading(numbering: "1.1")
  set list(marker: text(size: 7pt)[■], indent: 2pt, body-indent: 7pt)
  set enum(numbering: n => text(font: mono, weight: "bold", zwei(n)))
  set raw(theme: "bauhaus.tmTheme", tab-size: 2)
  show link: set text(fill: blau)

  set page(
    paper: "a4",
    fill: papier,
    margin: (top: 26mm, bottom: 24mm, left: 20mm, right: 22mm),
    numbering: "1",
    header: context if here().page() > 1 {
      let h = _aktuelles-kapitel()
      set text(size: 7pt, weight: "bold", tracking: 0.16em)
      stack(spacing: 5pt,
        grid(columns: (auto, 1fr, auto), column-gutter: 8pt, align: horizon,
          square(size: 7pt, fill: _seiten-farbe()),
          upper(titel),
          if h != none { upper(h.body) },
        ),
        line(length: 100%, stroke: 0.6pt + schwarz),
      )
    },
    footer: context if here().page() > 1 {
      set text(size: 7pt, fill: grau, tracking: 0.1em)
      grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
        upper[#titel · Version #version],
        box(width: 20pt, height: 20pt, fill: schwarz, align(center + horizon,
          text(font: mono, size: 8pt, weight: "bold", fill: white, tracking: 0em,
            counter(page).display()))),
      )
    },
    // Daumenregister: farbiger Reiter am rechten Rand, versetzt je Kapitel
    background: context {
      let h = _aktuelles-kapitel()
      let n = _kapitel-nr(h)
      if n > 0 and here().page() > 1 {
        let anzahl = query(heading.where(level: 1)).filter(k => k.numbering != none).len()
        let schritt = calc.min(19mm, 232mm / calc.max(anzahl, 1))
        place(top + right, dy: 34mm + (n - 1) * schritt, block(width: 7mm, height: schritt - 1.5mm,
          fill: kapitel-fuellung(h),
          align(center + horizon, text(font: mono, size: 7pt, weight: "bold",
            fill: auf(_kapitel-mitte(h)), zwei(n)))))
      }
    },
  )

  // ─── Code ────────────────────────────────────────────────────────────
  show raw: set text(font: mono)
  show raw.where(block: false): it => box(
    fill: flaeche, inset: (x: 3pt), outset: (y: 2.5pt),
    text(size: 8.4pt, it),
  )
  show raw.where(block: true): it => context block(
    width: 100%, breakable: true,
    fill: flaeche,
    inset: (left: 12pt, right: 10pt, y: 10pt),
    stroke: (left: 3pt + werkzeug-farbe()),
    {
      set text(size: 7.9pt)
      set par(justify: false, leading: 0.62em)
      context if it.lang != none and not _in-konfig.get() {
        place(top + right, dx: 10pt, dy: -10pt, box(fill: schwarz, inset: (x: 5pt, y: 3pt),
          text(font: sans, size: 6pt, weight: "bold", tracking: 0.12em, fill: white, upper(it.lang))))
      }
      it
    },
  )

  // ─── Überschriften: horizontale Farbbalken ───────────────────────────
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    block(above: 0pt, below: 1.6em, sticky: true, context {
      let nummeriert = it.numbering != none
      let n = counter(heading).get().first()
      grid(columns: (64pt, 1fr),
        block(width: 64pt, height: 64pt, fill: if it.numbering == none { rgb("#D8D2C5") } else { kapitel-fuellung(it) }, align(center + horizon,
          if nummeriert { text(size: 30pt, weight: 900, tracking: -0.02em, fill: auf(_kapitel-mitte(it)), zwei(n)) }
          else { circle(radius: 11pt, fill: schwarz) })),
        block(width: 100%, height: 64pt, fill: schwarz, inset: (x: 16pt), align(horizon,
          text(size: 20pt, weight: 800, tracking: 0.05em, fill: white, upper(it.body)))),
      )
    })
  }

  show heading.where(level: 2): it => block(above: 2.4em, below: 0.9em, sticky: true, breakable: false, context {
    let n = counter(heading).get()
    let c = werkzeug-farbe()
    grid(columns: (36pt, 1fr),
      block(width: 36pt, height: 28pt, fill: schwarz, align(center + horizon,
        text(font: mono, size: 7.5pt, weight: "bold", fill: white,
          zwei(n.first()) + "." + zwei(n.at(1, default: 0))))),
      block(width: 100%, height: 28pt, fill: c, inset: (x: 11pt), align(horizon,
        text(font: mono, size: 15pt, weight: "bold", fill: auf(c), it.body))),
    )
  })

  show heading.where(level: 3): it => block(above: 1.6em, below: 0.8em, sticky: true, context {
    let m = modus(plain(it.body))
    let c = werkzeug-farbe()
    grid(columns: (auto, auto, 1fr), column-gutter: 7pt, align: horizon,
      form(m.form, c, 9pt),
      {
        text(size: 8.5pt, weight: "bold", tracking: 0.12em, upper(it.body))
        if m.zusatz != none {
          h(6pt)
          text(size: 6.8pt, weight: "medium", tracking: 0.1em, fill: grau, upper(m.zusatz))
        }
      },
      block(width: 100%, height: 3pt, fill: c),
    )
  })

  show heading.where(level: 4): it => block(above: 1.2em, below: 0.4em, sticky: true,
    text(size: 7.2pt, weight: "bold", tracking: 0.16em, fill: grau, upper(it.body)))

  titelseite(titel, untertitel, autor, version, datum)
  body
}
