// Trabajo de Título of the Escuela de Ingeniería UC, after Open Source UC's
// plantilla-trabajo-de-titulo: two ruled covers (the work, then the committee), the
// dedication and acknowledgments, the indexes, the abstracts, and chapters numbered in
// Roman numerals, in Times at single spacing.

#let words = (
  en: (
    university: "Pontificia Universidad Católica de Chile",
    school: "Escuela de Ingeniería",
    degree: "Degree work to qualify for the professional degree of",
    advisor: "Advisor:",
    committee: "Degree work presented to the committee formed by:",
    requirement: "To fulfill the requirements of the degree of",
    city: "Santiago, Chile",
    abstract: "Resumen",
    keywords: "Keywords",
    dedication: "Dedication",
    appendix: "Appendices",
    annex: "Appendix",
    page: "Page",
    figure: "Figure",
    table: "Table",
  ),
  es: (
    university: "Pontificia Universidad Católica de Chile",
    school: "Escuela de Ingeniería",
    degree: "Trabajo de Título para optar al título de",
    advisor: "Profesor Guía:",
    committee: "Trabajo de Título presentado a la Comisión integrada por los profesores:",
    requirement: "Para completar las exigencias del título de",
    city: "Santiago de Chile",
    abstract: "Resumen",
    keywords: "Palabras clave",
    dedication: "Dedicatoria",
    appendix: "Anexos",
    annex: "Anexo",
    page: "Pág.",
    figure: "Figura",
    table: "Tabla",
  ),
)

#let year-of(date) = if type(date) == datetime { str(date.year()) } else if date != none { date } else { "" }

// A cover: the crest left of a rule down the page, the university over a rule across it.
#let ruled-cover(heading-lines, body) = page(header: none, footer: none, margin: (x: 2cm, y: 2cm), grid(
  columns: (2.9cm, 1fr),
  rows: (auto, 1fr),
  align(center, image("logo.svg", width: 2.3cm)),
  block(width: 100%, stroke: (left: 0.6pt, bottom: 0.6pt), inset: (left: 0.6cm, top: 0.4cm, bottom: 0.6cm),
    text(size: 11pt, heading-lines.filter(line => line != "").join(linebreak()))),
  [],
  block(width: 100%, height: 100%, stroke: (left: 0.6pt), inset: (left: 0.6cm, top: 0.6cm), body),
))

#let template(
  title: none,
  subtitle: none,
  authors: (),
  affiliations: (),
  keywords: (),
  date: none,
  abstract: none,
  lang: "es",
  fields: (:),
  roles: (:),
  body,
) = {
  let say = words.at(lang, default: words.es)
  let names = authors.map(author => author.name)
  set document(title: title, author: names)
  set text(font: "TeX Gyre Termes", size: 12pt, lang: lang)
  set par(justify: true, leading: 0.65em, spacing: 1.2em, first-line-indent: (amount: 1.25cm, all: false))
  set page(
    paper: "us-letter",
    margin: 2.5cm,
    header: context align(right, text(style: "italic", counter(page).display())),
  )

  let upper-names = names.map(upper).join(linebreak())
  let year = year-of(date)

  // The first cover: the work and its advisor.
  ruled-cover((upper(say.university), upper(say.school)), {
    v(1fr)
    align(center, {
      text(size: 17pt, weight: "bold", upper(title))
      v(2cm)
      text(size: 13pt, weight: "bold", upper-names)
    })
    v(1fr)
    [#say.degree #fields.degree]
    v(1cm)
    say.advisor
    linebreak()
    strong(upper(fields.advisor))
    v(1fr)
    [#say.city, #year]
  })
  // The second: the committee.
  ruled-cover((upper(say.university), upper(say.school), fields.department), {
    v(1fr)
    align(center, {
      text(size: 17pt, weight: "bold", upper(title))
      v(2cm)
      text(size: 13pt, weight: "bold", upper-names)
    })
    v(1fr)
    say.committee
    linebreak()
    strong(((fields.advisor,) + fields.committee).filter(name => name != "").map(upper).join(linebreak()))
    v(1cm)
    [#say.requirement #fields.degree]
    v(1fr)
    [#say.city, #year]
  })

  // Chapters in Roman numerals and capitals, sections under their number.
  set heading(numbering: (..parts) => {
    let n = parts.pos()
    if n.len() == 1 { numbering("I.", n.first()) } else { numbering("1.1", ..n) }
  })
  show heading: it => {
    set text(size: 12pt, weight: "bold", hyphenate: false)
    set par(first-line-indent: 0pt, justify: false)
    if it.level == 1 {
      pagebreak(weak: true)
      if it.numbering == none {
        block(width: 100%, below: 1.5em, align(center, upper(it.body)))
      } else {
        block(below: 1.2em, {
          box(width: 1.2cm, counter(heading).display(it.numbering))
          upper(it.body)
        })
      }
    } else {
      block(above: 1.4em, below: 1em, {
        if it.numbering != none { counter(heading).display(it.numbering) + h(0.8em) }
        it.body
      })
    }
  }
  show figure.where(kind: image): set figure(supplement: say.figure, numbering: n => {
    let chapter = counter(heading).get().first()
    numbering("1.1", chapter, n)
  })
  show figure.where(kind: table): set figure(supplement: say.table, numbering: n => {
    let chapter = counter(heading).get().first()
    numbering("1.1", chapter, n)
  })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt)
  show raw: set text(font: "DejaVu Sans Mono", size: 10pt)
  set outline(indent: 1.2cm)
  show outline.entry.where(level: 1): it => if it.element.func() == heading { upper(it) } else { it }

  // Dedication alone at the foot of its page, on the right; acknowledgments after it.
  for sheet in roles.at("dedication", default: ()) {
    heading(numbering: none, upper(say.dedication))
    v(1fr)
    align(right, emph(sheet.body))
    pagebreak(weak: true)
  }
  for sheet in roles.at("acknowledgments", default: ()) {
    if sheet.title != none { heading(numbering: none, sheet.title) }
    sheet.body
  }

  // The abstracts, then the indexes and chapters.
  let abstracts = {
    if abstract != none {
      heading(numbering: none, say.abstract)
      abstract
      if keywords.len() > 0 { par[*#say.keywords:* #keywords.join(", ")] }
    }
    for sheet in roles.at("other-abstract", default: ()) {
      heading(numbering: none, if sheet.title != none { sheet.title } else { "Abstract" })
      text(lang: "en", sheet.body)
    }
  }
  abstracts
  show outline: it => it + pagebreak(weak: true)
  body

  for sheet in roles.at("glossary", default: ()) {
    heading(numbering: none, if sheet.title != none { sheet.title } else { "Glosario" })
    sheet.body
  }
  let annexes = roles.at("appendix", default: ())
  if annexes.len() > 0 {
    heading(numbering: none, say.appendix)
    counter(heading).update(0)
    set heading(numbering: (..n) => {
      let parts = n.pos()
      if parts.len() == 1 { say.annex + " " + numbering("A.", parts.first()) } else { numbering("A.1", ..parts) }
    })
    show heading.where(level: 1): it => block(above: 1.5em, below: 1em, text(weight: "bold",
      counter(heading).display(it.numbering) + h(0.5em) + it.body))
    for annex in annexes {
      if annex.title != none { heading(level: annex.depth, annex.title) }
      annex.body
    }
  }
}
