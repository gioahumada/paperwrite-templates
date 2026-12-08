// A memoria de titulación of the Universidad Técnica Federico Santa María, after
// Christopher Arenas's utfsm_memoria: a centered cover with the department, the crest, the
// title in quotes, the degree, and the advisors; then report-style chapters ("Capítulo 1")
// in Computer Modern.

#let words = (
  en: (
    university: "Universidad Técnica Federico Santa María",
    country: "Chile",
    degree: "Degree thesis to qualify for the professional degree of",
    advisor: "Advisor",
    coadvisor: "Co-advisor",
    chapter: "Chapter",
    abstract: "Resumen",
    keywords: "Palabras clave",
    otherkeywords: "Keywords",
    dedication: "Dedication",
    appendix: "Appendices",
    annex: "Appendix",
    figure: "Figure",
    table: "Table",
    months: ("January", "February", "March", "April", "May", "June", "July", "August",
      "September", "October", "November", "December"),
  ),
  es: (
    university: "Universidad Técnica Federico Santa María",
    country: "Chile",
    degree: "Memoria de titulación para optar al título de",
    advisor: "Profesor guía",
    coadvisor: "Profesor correferente",
    chapter: "Capítulo",
    abstract: "Resumen",
    keywords: "Palabras clave",
    otherkeywords: "Keywords",
    dedication: "Dedicatoria",
    appendix: "Anexos",
    annex: "Anexo",
    figure: "Figura",
    table: "Tabla",
    months: ("enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto",
      "septiembre", "octubre", "noviembre", "diciembre"),
  ),
)

#let month-year(date, say) = if type(date) == datetime {
  say.months.at(date.month() - 1) + " " + str(date.year())
} else if date != none { date } else { "" }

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
  set text(font: "New Computer Modern", size: 12pt, lang: lang)
  set par(justify: true, leading: 0.8em, spacing: 1.2em, first-line-indent: (amount: 1.5em, all: false))
  set page(
    paper: "us-letter",
    margin: (left: 3cm, right: 2.5cm, y: 2.5cm),
    footer: context align(center, counter(page).display()),
  )

  // The cover.
  page(footer: none, align(center, {
    set par(leading: 0.6em, justify: false, first-line-indent: 0pt)
    text(size: 15pt, upper(say.university))
    v(0.3cm)
    text(size: 13pt, upper(fields.department))
    linebreak()
    text(size: 11pt, upper((fields.campus, say.country).filter(part => part != "").join(" – ")))
    v(1.2cm)
    image("logo.svg", width: 4cm)
    v(1.4cm)
    text(size: 16pt, hyphenate: false, [“#upper(title)”])
    v(1fr)
    text(size: 12pt, upper(names.join(linebreak())))
    v(1fr)
    text(size: 11pt, upper(say.degree))
    linebreak()
    text(size: 11pt, upper(fields.degree))
    v(1cm)
    set text(size: 11pt)
    if fields.advisor != "" [#say.advisor: #fields.advisor \ ]
    if fields.at("co-advisor") != "" [#say.coadvisor: #fields.at("co-advisor")]
    v(1fr)
    upper(month-year(date, say))
  }))

  set heading(numbering: "1.1.")
  show heading: it => {
    set par(first-line-indent: 0pt, justify: false)
    set text(hyphenate: false)
    if it.level == 1 {
      pagebreak(weak: true)
      v(2.5cm)
      block(below: 1.8cm, {
        set text(weight: "bold")
        if it.numbering != none {
          text(size: 20pt, say.chapter + " " + counter(heading).display("1"))
          v(0.8cm)
        }
        text(size: 22pt, it.body)
      })
    } else {
      let size = if it.level == 2 { 14pt } else { 12pt }
      block(above: 1.5em, below: 1em, text(size: size, weight: "bold", {
        if it.numbering != none { counter(heading).display(it.numbering) + h(0.8em) }
        it.body
      }))
    }
  }
  show figure.where(kind: image): set figure(supplement: say.figure, numbering: n => numbering("1.1", counter(heading).get().first(), n))
  show figure.where(kind: table): set figure(supplement: say.table, numbering: n => numbering("1.1", counter(heading).get().first(), n))
  show figure.where(kind: table): set figure.caption(position: top)
  show raw: set text(font: "DejaVu Sans Mono", size: 10pt)
  set outline(indent: auto)
  show outline.entry.where(level: 1): it => if it.element.func() == heading { v(0.8em, weak: true) + strong(it) } else { it }
  show outline: it => it + pagebreak(weak: true)

  for sheet in roles.at("dedication", default: ()) {
    page(footer: none, {
      v(1fr)
      align(right, emph(sheet.body))
      v(1fr)
    })
  }
  for sheet in roles.at("acknowledgments", default: ()) {
    heading(numbering: none, if sheet.title != none { sheet.title } else { "Agradecimientos" })
    sheet.body
  }
  if abstract != none {
    heading(numbering: none, say.abstract)
    abstract
    if keywords.len() > 0 { par[*#say.keywords:* #keywords.join(", ")] }
  }
  for sheet in roles.at("other-abstract", default: ()) {
    heading(numbering: none, if sheet.title != none { sheet.title } else { "Abstract" })
    text(lang: "en", sheet.body)
    let other = fields.at("english-keywords", default: ())
    if other.len() > 0 { par[*#say.otherkeywords:* #other.join(", ")] }
  }
  for sheet in roles.at("glossary", default: ()) {
    heading(numbering: none, if sheet.title != none { sheet.title } else { "Glosario" })
    sheet.body
  }

  body

  let annexes = roles.at("appendix", default: ())
  if annexes.len() > 0 {
    counter(heading).update(0)
    set heading(numbering: "A.1.")
    show heading.where(level: 1): it => {
      pagebreak(weak: true)
      v(2.5cm)
      block(below: 1.8cm, text(weight: "bold", {
        text(size: 20pt, say.annex + " " + counter(heading).display("A"))
        v(0.8cm)
        text(size: 22pt, it.body)
      }))
    }
    for annex in annexes {
      if annex.title != none { heading(level: annex.depth, annex.title) }
      annex.body
    }
  }
}
