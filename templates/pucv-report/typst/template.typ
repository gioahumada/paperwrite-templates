// A report of the Escuela de Ingeniería Informática PUCV (2024 format): the school's
// banner over a blue title and small-capital details, aligned right (left for a graduate
// thesis), with a cover for each kind of report; then Times with numbered chapters in
// capitals, Roman page numbers before the first chapter and Arabic after.

#let blue = rgb("#4472c4")

#let kinds = (
  course: "Informe de asignatura",
  progress: "Informe de avance de TFT",
  final: "Informe final de proyecto de título",
  thesis: "Tesis de posgrado",
)

#let words = (
  en: (
    advisor: "Advisor",
    coadvisor: "Co-advisor",
    supervisor: "Thesis supervisor",
    cosupervisor: "Co-supervisor",
    progress: "Progress report, degree seminar or project",
    final: "Final report of the degree project",
    qualify: "To qualify for the professional degree of",
    thesis: "Graduate thesis",
    abstract: "Abstract",
    keywords: "Keywords",
    dedication: "Dedication",
    appendix: "Appendices",
    annex: "Appendix",
    figure: "Figure",
    table: "Table",
    months: ("January", "February", "March", "April", "May", "June", "July", "August",
      "September", "October", "November", "December"),
  ),
  es: (
    advisor: "Profesor guía",
    coadvisor: "Profesor correferente",
    supervisor: "Supervisor de tesis",
    cosupervisor: "Co-supervisor",
    progress: "Informe de avance seminario/proyecto de título",
    final: "Informe final de proyecto de título",
    qualify: "Para optar al título profesional de",
    thesis: "Tesis de grado",
    abstract: "Resumen",
    keywords: "Palabras clave",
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
  let month = say.months.at(date.month() - 1)
  upper(month.first()) + month.slice(1) + " " + str(date.year())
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
  options: (:),
  body,
) = {
  let say = words.at(lang, default: words.es)
  let names = authors.map(author => author.name)
  let kind = options.at("report-kind")
  set document(title: title, author: names)
  set text(font: "TeX Gyre Termes", size: 12pt, lang: lang)
  set par(justify: true, leading: 0.65em, spacing: 10pt + 0.65em, first-line-indent: (amount: 1cm, all: false))

  // Roman numbers until the first chapter, then Arabic from 1.
  let started(location) = query(heading.where(level: 1).before(location)).any(it => it.numbering != none)
  set page(
    paper: "us-letter",
    margin: 2.5cm,
    footer: context align(right, {
      let n = counter(page).get().first()
      numbering(if started(here()) { "1" } else { "i" }, n)
    }),
  )

  // The cover.
  page(footer: none, margin: (x: 2.5cm, top: 0cm, bottom: 2.5cm), {
    place(top + center, dy: 0cm, image(if fields.header != none { fields.header } else { "header.png" }, width: 100% + 5cm))
    let side = if kind == kinds.thesis { left } else { right }
    let line(body, size: 12pt, below: 0.2cm) = {
      if body != none and body != "" {
        text(size: size, weight: "bold", fill: blue, smallcaps(body))
        v(below, weak: true)
      }
    }
    set par(justify: false, first-line-indent: 0pt, leading: 0.5em)
    align(side, {
      v(1fr)
      text(size: 17pt, weight: "bold", fill: blue, upper(title))
      if subtitle != none {
        linebreak()
        text(size: 17pt, weight: "bold", fill: blue, upper(subtitle))
      }
      v(if kind == kinds.course { 1fr } else { 0.6cm })
      for name in names { line(name, size: 14pt) }
      v(if kind == kinds.course { 1cm } else if kind == kinds.thesis { 4cm } else { 3cm })
      if kind == kinds.course {
        line(fields.course)
      } else {
        let (first, second) = if kind == kinds.thesis { (say.supervisor, say.cosupervisor) } else { (say.advisor, say.coadvisor) }
        if fields.advisor != "" { line(first + ": " + fields.advisor) }
        if fields.at("co-advisor") != "" { line(second + ": " + fields.at("co-advisor")) }
        v(1.6cm)
        if kind == kinds.progress {
          line(say.progress)
          line(fields.program)
        } else if kind == kinds.final {
          line(say.final)
          line(say.qualify)
          line(fields.degree)
        } else {
          line(say.thesis)
          line(fields.program)
        }
      }
      line(month-year(date, say))
      v(2cm)
    })
  })
  counter(page).update(1)

  set heading(numbering: "1.1.")
  show heading: it => {
    set par(first-line-indent: 0pt, justify: false)
    set text(hyphenate: false)
    if it.level == 1 {
      pagebreak(weak: true)
      if it.numbering != none and query(heading.where(level: 1).before(it.location())).filter(h => h.numbering != none).len() == 1 {
        counter(page).update(1)
      }
      block(below: 1.2em, text(size: 16pt, weight: "bold", {
        if it.numbering != none { counter(heading).display(it.numbering) + h(0.5em) }
        upper(it.body)
      }))
    } else {
      let size = if it.level == 2 { 14pt } else { 12pt }
      block(above: 1.2em, below: 0.8em, text(size: size, weight: "bold", {
        if it.numbering != none { counter(heading).display(it.numbering) + h(0.5em) }
        it.body
      }))
    }
  }
  show figure.where(kind: image): set figure(supplement: say.figure, numbering: n => numbering("1.1", counter(heading).get().first(), n))
  show figure.where(kind: table): set figure(supplement: say.table, numbering: n => numbering("1.1", counter(heading).get().first(), n))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show raw: set text(font: "DejaVu Sans Mono", size: 10pt)
  set outline(indent: auto)
  show outline: it => it + pagebreak(weak: true)

  for sheet in roles.at("dedication", default: ()) {
    page({
      v(1fr)
      align(right, box(width: 9cm, align(center, text(size: 11pt, style: "italic", sheet.body))))
    })
  }
  if abstract != none {
    heading(numbering: none, say.abstract)
    abstract
    if keywords.len() > 0 { par[*#say.keywords:* #keywords.join(", ")] }
  }
  for sheet in roles.at("other-abstract", default: ()) {
    heading(numbering: none, if sheet.title != none { sheet.title } else { "Abstract" })
    text(lang: "en", sheet.body)
  }

  body

  for sheet in roles.at("glossary", default: ()) {
    heading(numbering: none, if sheet.title != none { sheet.title } else { "Glosario" })
    sheet.body
  }
  let annexes = roles.at("appendix", default: ())
  if annexes.len() > 0 {
    counter(heading).update(0)
    set heading(numbering: (..n) => {
      let parts = n.pos()
      if parts.len() == 1 { say.annex + " " + numbering("A.", parts.first()) } else { numbering("A.1.", ..parts) }
    })
    for annex in annexes {
      if annex.title != none { heading(level: annex.depth, annex.title) }
      annex.body
    }
  }
}
