// A graduate thesis of the Pontificia Universidad Católica de Chile, after Mauricio
// Vargas Sepúlveda's template-tesis-puc: two ruled covers (the thesis with its supervisor,
// then the committee) with the copyright line, then chapters in capitals, in Times at one
// and a half spacing.

#let words = (
  en: (
    university: "Pontificia Universidad Católica de Chile",
    degree: "Thesis submitted to the Office of Research and Graduate Studies in partial fulfillment of the requirements for the degree of",
    advisor: "Supervisor:",
    committee: "Members of the committee:",
    city: "Santiago, Chile",
    months: ("January", "February", "March", "April", "May", "June", "July", "August",
      "September", "October", "November", "December"),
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
    degree: "Tesis presentada a la Dirección de Investigación y Postgrado como parte de los requisitos para optar al grado de",
    advisor: "Profesor Supervisor:",
    committee: "Miembros de la comisión:",
    city: "Santiago de Chile",
    months: ("enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto",
      "septiembre", "octubre", "noviembre", "diciembre"),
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

#let month-year(date, say) = if type(date) == datetime {
  let month = say.months.at(date.month() - 1)
  upper(month.first()) + month.slice(1) + " " + str(date.year())
} else if date != none { date } else { "" }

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
  set par(justify: true, leading: 1.1em, spacing: 1.2em, first-line-indent: (amount: 1.25cm, all: false))
  set page(
    paper: "us-letter",
    margin: 2.5cm,
    footer: context align(right, counter(page).display()),
  )

  let upper-names = names.map(upper).join(linebreak())
  let when = month-year(date, say)
  let copyright = if type(date) == datetime {
    [© #numbering("I", date.year()), #upper(names.join(", "))]
  }
  let cover(details) = ruled-cover((upper(say.university), upper(fields.school)), {
    v(1fr)
    align(center, {
      text(size: 15pt, weight: "bold", upper(title))
      v(2cm)
      text(size: 13pt, weight: "bold", upper-names)
    })
    v(1fr)
    details
    v(1fr)
    [#say.city, #when]
    v(0.4cm)
    text(size: 10pt, copyright)
  })
  cover({
    set par(leading: 0.65em)
    [#say.degree #fields.degree]
    v(1cm)
    say.advisor
    linebreak()
    upper(fields.advisor)
  })
  cover({
    set par(leading: 0.65em)
    say.committee
    linebreak()
    ((fields.advisor,) + fields.committee).filter(name => name != "").map(upper).join(linebreak())
  })

  // Chapters in capitals, sections under their number.
  set heading(numbering: "1.1.")
  show heading: it => {
    set text(size: 12pt, weight: "bold", hyphenate: false)
    set par(first-line-indent: 0pt, justify: false)
    if it.level == 1 {
      pagebreak(weak: true)
      if it.numbering == none {
        block(width: 100%, below: 1.5em, align(center, upper(it.body)))
      } else {
        block(below: 1.2em, {
          box(width: 1cm, counter(heading).display(it.numbering))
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
