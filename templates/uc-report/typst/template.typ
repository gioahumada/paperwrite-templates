// Informe UC: a lab or course report of the Escuela de Ingeniería UC, after Open Source
// UC's informes-uc. A cover with the university's crest, the title over a rule, the
// group and its members; then Times-like text with blue numbered headings, under a
// running header with the crest.

#let blue = rgb(2, 112, 193)
#let grey = rgb(118, 113, 113)

#let words = (
  en: (
    university: "Pontificia Universidad Católica de Chile",
    members: "Members:",
    due: "Due date:",
    abstract: "Abstract",
    keywords: "Keywords",
    figure: "Figure",
    table: "Table",
    months: ("January", "February", "March", "April", "May", "June", "July", "August",
      "September", "October", "November", "December"),
  ),
  es: (
    university: "Pontificia Universidad Católica de Chile",
    members: "Integrantes:",
    due: "Fecha de entrega:",
    abstract: "Resumen",
    keywords: "Palabras clave",
    figure: "Figura",
    table: "Tabla",
    months: ("enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto",
      "septiembre", "octubre", "noviembre", "diciembre"),
  ),
)

// A date as people write it: "8 de diciembre de 2026", or "December 8, 2026".
#let long-date(date, lang, say) = {
  if type(date) == datetime {
    let month = say.months.at(date.month() - 1)
    if lang == "es" [#date.day() de #month de #date.year()] else [#month #date.day(), #date.year()]
  } else if date != none { date }
}

// The university, school, and department, next to the crest.
#let masthead(fields, say, size: 9pt, fill: black) = {
  let lines = (say.university, fields.school, fields.department).filter(line => line != "")
  grid(
    columns: (auto, 1fr),
    column-gutter: 0.5cm,
    align: horizon,
    image(if fields.logo != none { fields.logo } else { "logo.svg" }, height: if size < 9pt { 1cm } else { 2cm }),
    text(size: size, fill: fill, lines.map(upper).join(linebreak())),
  )
}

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
  body,
) = {
  let say = words.at(lang, default: words.es)
  set document(title: title, author: authors.map(author => author.name))
  set page(
    paper: "us-letter",
    margin: (x: 2.5cm, top: 3cm, bottom: 2.5cm),
    header: context {
      if counter(page).get().first() > 1 {
        masthead(fields, say, size: 6.5pt, fill: grey)
      }
    },
    footer: context {
      if counter(page).get().first() > 1 {
        align(center, text(size: 9pt, counter(page).display()))
      }
    },
  )
  set text(font: "TeX Gyre Termes", size: 11pt, lang: lang)
  set par(justify: true, leading: 0.75em, spacing: 1.1em)
  set heading(numbering: "1.1.")
  show heading: it => {
    let size = if it.level == 1 { 15pt } else if it.level == 2 { 12.5pt } else { 11pt }
    set text(size: size, weight: "bold", fill: if it.level == 1 { blue } else { rgb(83, 131, 155) })
    block(above: 1.6em, below: 0.9em, {
      if it.numbering != none {
        counter(heading).display(it.numbering)
        h(0.5em)
      }
      it.body
    })
  }
  show figure.where(kind: image): set figure(supplement: say.figure)
  show figure.where(kind: table): set figure(supplement: say.table)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9.5pt)
  show link: set text(fill: blue)
  show raw: set text(font: "DejaVu Sans Mono", size: 8.5pt)
  show raw.where(block: true): block.with(width: 100%, inset: 8pt, fill: rgb(242, 242, 235))
  show outline.entry.where(level: 1): set text(weight: "bold")

  // The cover.
  page(header: none, footer: none, {
    masthead(fields, say)
    v(3cm)
    align(center, {
      if title != none {
        text(size: 24pt, weight: "bold", smallcaps(title))
        v(0.2cm)
      }
      line(length: 8cm, stroke: 0.4pt)
      if subtitle != none {
        v(0.2cm)
        text(size: 17pt, style: "italic", subtitle)
      }
      v(1fr)
      if fields.group != "" {
        text(size: 14pt, weight: "bold", fields.group)
        v(0.4cm)
      }
      if authors.len() > 0 {
        text(size: 12pt, weight: "bold", say.members)
        linebreak()
        authors.map(author => author.name).join(", ")
        v(0.3cm)
      }
      if date != none [*#say.due* #long-date(date, lang, say)]
      v(3cm)
    })
  })
  counter(page).update(1)

  if abstract != none {
    heading(numbering: none, outlined: false, say.abstract)
    abstract
    if keywords.len() > 0 {
      par[_*#say.keywords:*_ #keywords.join(", ")]
    }
  }
  body
}
