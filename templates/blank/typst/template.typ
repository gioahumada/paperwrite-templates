// A modern A4 document in Inter: a left-aligned title block, the abstract in a panel,
// then the body, ragged right. Called with the standard arguments every template receives.

#let accent = rgb("#3b5bdb")
#let ink = rgb("#1c1e21")
#let muted = rgb("#6b7079")
#let faint = rgb("#e6e8eb")
#let panel = rgb("#f5f6f8")

#let words = (
  en: (abstract: "Abstract", keywords: "Keywords", correspondence: "Correspondence", figure: "Figure", table: "Table"),
  es: (abstract: "Resumen", keywords: "Palabras clave", correspondence: "Correspondencia", figure: "Figura", table: "Tabla"),
)

#let label(body) = text(size: 7.5pt, weight: "semibold", tracking: 0.08em, fill: muted, upper(body))

#let template(
  title: none,
  subtitle: none,
  authors: (),
  affiliations: (),
  keywords: (),
  date: none,
  abstract: none,
  lang: "en",
  body,
) = {
  let say = words.at(lang, default: words.en)
  set document(
    title: title,
    author: authors.map(author => author.name),
    keywords: keywords,
  )
  set page(
    paper: "a4",
    margin: (x: 2.3cm, top: 2.4cm, bottom: 2.6cm),
    header: context {
      if counter(page).get().first() > 1 and title != none {
        set text(size: 7.5pt, fill: muted)
        align(right, title)
      }
    },
    footer: context {
      set text(size: 7.5pt, fill: muted)
      align(right)[#counter(page).display() / #counter(page).final().first()]
    },
  )
  set text(font: "Inter", size: 9.5pt, fill: ink, lang: lang, hyphenate: false)
  set par(leading: 0.78em, spacing: 1.25em, justify: false)
  set heading(numbering: "1.1")
  show heading: it => {
    let size = if it.level == 1 { 13pt } else if it.level == 2 { 11pt } else { 9.5pt }
    set text(size: size, weight: "semibold")
    block(above: if it.level == 1 { 2em } else { 1.5em }, below: 0.9em, {
      if it.numbering != none {
        text(fill: accent, counter(heading).display(it.numbering))
        h(0.6em)
      }
      it.body
    })
  }
  show link: set text(fill: accent)
  show raw: set text(font: "DejaVu Sans Mono", size: 8pt)
  show raw.where(block: true): block.with(width: 100%, inset: 10pt, radius: 4pt, fill: panel)
  show quote.where(block: true): it => block(
    inset: (left: 12pt, y: 4pt),
    stroke: (left: 2pt + faint),
    text(fill: muted, it.body),
  )
  set list(marker: text(fill: muted, sym.bullet))

  show figure.where(kind: image): set figure(supplement: say.figure)
  show figure.where(kind: table): set figure(supplement: say.table)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => {
    set text(size: 8.5pt)
    // A figure left out of the lists has no number, so its caption is just the text.
    if it.numbering == none {
      block(it.body)
    } else {
      block(text(weight: "semibold", fill: accent)[#it.supplement #context it.counter.display(it.numbering)]
        + h(0.5em) + it.body)
    }
  }
  show figure: set block(above: 1.6em, below: 1.6em)
  set table(
    inset: (x: 7pt, y: 5pt),
    fill: (_, y) => if y == 0 { panel },
  )
  show table: set text(size: 8.5pt)
  show table.cell.where(y: 0): set text(weight: "semibold")
  show outline.entry.where(level: 1): set text(weight: "medium")

  // The title block.
  block(width: 100%, below: 2em, {
    if title != none {
      block(below: 0.7em, {
        set par(leading: 0.3em)
        text(size: 22pt, weight: "bold", tracking: -0.01em, title)
      })
    }
    if subtitle != none {
      block(below: 0.4em, text(size: 12pt, fill: muted, subtitle))
    }
    if authors.len() > 0 {
      v(1em)
      let shown = authors.map(author => {
        let marks = author.affiliations.map(str)
        if author.corresponding { marks.push("*") }
        [#text(weight: "medium", author.name)#if marks.len() > 0 { super(marks.join(",")) }]
      })
      block(below: 0.6em, text(size: 10pt, shown.join(h(1.2em))))
    }
    if affiliations.len() > 0 {
      set text(size: 8pt, fill: muted)
      for affiliation in affiliations {
        let parts = (affiliation.department, affiliation.institution, affiliation.city, affiliation.country)
          .filter(part => part != "")
        block(below: 0.35em)[#super(str(affiliation.id)) #parts.join(", ")]
      }
    }
    let writers = authors.filter(author => author.corresponding and author.email != "")
    if writers.len() > 0 {
      set text(size: 8pt, fill: muted)
      block(below: 0.35em)[\* #say.correspondence: #writers.map(author => link("mailto:" + author.email, author.email)).join(", ")]
    }
    if date != none {
      v(0.6em)
      text(size: 8pt, fill: muted, if type(date) == datetime { date.display("[day] [month repr:long] [year]") } else { date })
    }
    v(1.2em)
    line(length: 100%, stroke: 0.5pt + faint)
  })

  if abstract != none or keywords.len() > 0 {
    block(width: 100%, inset: (x: 14pt, y: 12pt), radius: 4pt, fill: panel, stroke: (left: 2pt + accent), below: 2em, {
      if abstract != none {
        label(say.abstract)
        v(0.2em)
        abstract
      }
      if keywords.len() > 0 {
        if abstract != none { v(0.3em) }
        label(say.keywords)
        h(0.6em)
        text(fill: muted, keywords.join(" · "))
      }
    })
  }

  body
}
