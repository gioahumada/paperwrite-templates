// An internship report of the Escuela de Ingeniería UC (Práctica I or II), after Open
// Source UC's templates: the crest and the school in italic capitals over a rule, the
// report's name in the middle, and a ruled form with the student's details; then Times at
// one and a half spacing, with a table of contents.

#let words = (
  en: (
    university: "Pontificia Universidad Católica de Chile",
    school: "Escuela de Ingeniería",
    report: "Internship\nReport",
    student: "Student",
    email: "Email",
    company: "Company",
    minor: "Minor",
    date: "Date",
    appendix: "Appendices",
    annex: "Appendix",
    figure: "Figure",
    table: "Table",
    months: ("January", "February", "March", "April", "May", "June", "July", "August",
      "September", "October", "November", "December"),
  ),
  es: (
    university: "Pontificia Universidad Católica de Chile",
    school: "Escuela de Ingeniería",
    report: "Informe\nde\nPráctica",
    student: "Alumno",
    email: "Email",
    company: "Empresa",
    minor: "Diploma",
    date: "Fecha",
    appendix: "Anexos",
    annex: "Anexo",
    figure: "Figura",
    table: "Tabla",
    months: ("enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto",
      "septiembre", "octubre", "noviembre", "diciembre"),
  ),
)

#let long-date(date, lang, say) = {
  if type(date) == datetime {
    let month = say.months.at(date.month() - 1)
    if lang == "es" [#date.day() de #month de #date.year()] else [#month #date.day(), #date.year()]
  } else if date != none { date }
}

// `number` is the internship's, "I" or "II"; the second also names the student's minor
// and puts the page number at the top.
#let internship(
  number: "I",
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
  let student = authors.at(0, default: (name: "", email: ""))
  set document(title: if title != none { title } else { say.report.replace("\n", " ") + " " + number })
  let number-at-top = number == "II"
  set page(
    paper: "us-letter",
    margin: (left: 3cm, right: 2.5cm, top: 3cm, bottom: 2.5cm),
    header: if number-at-top { context align(right, counter(page).display()) },
    footer: if not number-at-top { context align(center, counter(page).display()) },
  )
  set text(font: "TeX Gyre Termes", size: 12pt, lang: lang)
  set par(justify: true, leading: 1.1em, spacing: 1.4em, first-line-indent: 0pt)
  set heading(numbering: "1.1")
  show heading: it => {
    let size = if it.level == 1 { 14pt } else if it.level == 2 { 12.5pt } else { 12pt }
    set text(size: size, weight: "bold")
    block(above: 1.5em, below: 1em, {
      if it.numbering != none {
        counter(heading).display(it.numbering)
        h(0.8em)
      }
      it.body
    })
  }
  show figure.where(kind: image): set figure(supplement: say.figure)
  show figure.where(kind: table): set figure(supplement: say.table)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show raw: set text(font: "DejaVu Sans Mono", size: 9pt)
  set outline(indent: 1.5em)
  show outline: it => { it; pagebreak(weak: true) }

  // The cover.
  page(header: none, footer: none, {
    grid(
      columns: (2.6cm, 1fr),
      column-gutter: 0.4cm,
      image("logo.svg", width: 2.4cm),
      {
        v(0.2cm)
        set text(style: "italic", size: 12pt)
        align(center, upper(say.university))
        v(0.25cm)
        align(center, upper(say.school))
        v(-0.1cm)
        line(length: 100%, stroke: 0.6pt)
      },
    )
    v(1fr)
    align(center, text(size: 24pt, say.report + " " + number))
    if title != none {
      v(0.6cm)
      align(center, text(size: 14pt, style: "italic", title))
    }
    v(1fr)
    let rows = (
      (say.student, student.name),
      (say.email, student.email),
      (say.company, fields.company),
    )
    if number == "II" { rows.push((say.minor, fields.minor)) }
    rows.push((say.date, long-date(date, lang, say)))
    set text(size: 10pt)
    for (label, value) in rows {
      box(width: 100%, stroke: 0.6pt, inset: (x: 6pt, y: 4pt),
        grid(columns: (3cm, 0.6cm, 1fr), label, ":", value))
      v(0.35cm, weak: true)
    }
    v(1.5cm)
  })
  counter(page).update(1)

  if abstract != none {
    heading(numbering: none, outlined: false, "Abstract")
    text(lang: "en", abstract)
    pagebreak(weak: true)
  }
  body
  let annexes = roles.at("appendix", default: ())
  if annexes.len() > 0 {
    pagebreak(weak: true)
    heading(numbering: none, say.appendix)
    counter(heading).update(0)
    set heading(numbering: (..n) => {
      let parts = n.pos()
      if parts.len() == 1 { say.annex + " " + numbering("A.", parts.first()) } else { numbering("A.1", ..parts) }
    })
    for annex in annexes {
      if annex.title != none { heading(level: annex.depth, annex.title) }
      annex.body
    }
  }
}
