// The closing report of an undergraduate research project (IPre) of the Escuela de
// Ingeniería UC, after Open Source UC's plantilla-iPres: a paper-like title block with
// authors and lettered affiliations, the abstract between rules, numbered sections, and
// the information and authorization form the mentor signs, on the last page.

#let words = (
  en: (
    abstract: "Abstract",
    keywords: "Keywords",
    acknowledgments: "Acknowledgments",
    form: "Information and authorization form",
    instructions: "Fill in the information requested below. Reports with incomplete tables won't be considered.",
    student: "Student name",
    studentemail: "Student email",
    mentor: "Responsible mentor",
    mentoremail: "Mentor email",
    course: "Course data",
    code: "Course code",
    section: "Section",
    period: "Enrollment period",
    year: "Year",
    semester: "Semester",
    research: "Research title (as in Gestión IPre)",
    project: "Project title (if different from Gestión IPre)",
    start: "Research start date",
    due: "Report due date",
    others: "Did more than one IPre student take part in this research?",
    publish: "Do the authors allow the eventual publication of this report's material in Revista I3 of the Escuela de Ingeniería UC?",
    signature: "Signature of the principal mentor",
    figure: "Figure",
    table: "Table",
  ),
  es: (
    abstract: "Resumen",
    keywords: "Palabras clave",
    acknowledgments: "Agradecimientos",
    form: "Ficha de información y autorización de informe",
    instructions: "Detallar la información solicitada a continuación. Informes con tablas incompletas no serán considerados.",
    student: "Nombre alumno",
    studentemail: "Mail alumno",
    mentor: "Nombre mentor responsable",
    mentoremail: "Mail mentor responsable",
    course: "Datos del curso",
    code: "Sigla",
    section: "Sección",
    period: "Período inscripción",
    year: "Año",
    semester: "Semestre",
    research: "Título investigación (como aparece en Gestión IPre)",
    project: "Título del proyecto (si es diferente a Gestión IPre)",
    start: "Fecha inicio investigación",
    due: "Fecha entrega informe",
    others: "¿Participó más de un alumno IPre en el desarrollo de esta investigación?",
    publish: "¿Los autores permiten la eventual publicación del material contenido en este informe en la Revista I3 de la Escuela de Ingeniería UC?",
    signature: "Firma mentor principal",
    figure: "Figura",
    table: "Tabla",
  ),
)

#let short-date(date) = if type(date) == datetime { date.display("[day]/[month]/[year]") } else if date != none { date } else { "" }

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
  set document(title: title, author: authors.map(author => author.name))
  set page(paper: "us-letter", margin: (x: 3cm, y: 2.5cm), footer: context align(center, counter(page).display()))
  set text(font: "New Computer Modern", size: 11pt, lang: lang)
  set par(justify: true, leading: 0.75em, spacing: 1.2em)
  set heading(numbering: "1.1")
  show heading: it => block(above: 1.5em, below: 0.9em, text(size: if it.level == 1 { 14pt } else { 12pt }, weight: "bold", {
    if it.numbering != none { counter(heading).display(it.numbering) + h(0.8em) }
    it.body
  }))
  show figure.where(kind: image): set figure(supplement: say.figure)
  show figure.where(kind: table): set figure(supplement: say.table)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show raw: set text(font: "DejaVu Sans Mono", size: 9pt)

  // The title block: authors marked with their affiliations' letters.
  let letter(id) = numbering("a", id)
  align(center, {
    set par(justify: false)
    text(size: 17pt, weight: "bold", hyphenate: false, title)
    v(0.5cm)
    text(size: 12pt, authors.map(author => {
      author.name
      if author.affiliations.len() > 0 { super(author.affiliations.map(letter).join(",")) }
    }).join(", "))
  })
  v(0.3cm)
  set text(size: 10pt)
  for affiliation in affiliations {
    let emails = authors.filter(author => affiliation.id in author.affiliations and author.email != "").map(author => author.email)
    let parts = (affiliation.department, affiliation.institution, affiliation.city, affiliation.country) + emails
    par(first-line-indent: 0pt, [#super(letter(affiliation.id)) #parts.filter(part => part != "").join(", ")])
  }
  set text(size: 11pt)
  line(length: 100%, stroke: 0.5pt)
  if abstract != none {
    heading(numbering: none, outlined: false, say.abstract)
    abstract
    if keywords.len() > 0 { par[_*#say.keywords:*_ #keywords.join(", ")] }
    line(length: 100%, stroke: 0.5pt)
  }

  body

  for sheet in roles.at("acknowledgments", default: ()) {
    heading(numbering: none, if sheet.title != none { sheet.title } else { say.acknowledgments })
    sheet.body
  }

  // The form the mentor signs.
  pagebreak(weak: true)
  set text(font: "TeX Gyre Pagella", size: 10pt)
  align(center, text(size: 13pt, say.form))
  v(0.6cm)
  text(size: 9pt, weight: "bold", say.instructions)
  v(0.2cm)
  let student = authors.at(0, default: (name: "", email: ""))
  let cell(label, value) = [*#label* \ #value]
  let choice(value) = (
    table.cell(align: center, [*Sí* #if value == "Sí" [☒] else [☐]]),
    table.cell(align: center, [*No* #if value == "No" [☒] else [☐]]),
  )
  table(
    columns: (1fr, 1fr),
    inset: 5pt,
    stroke: 0.5pt,
    cell(say.student, student.name), cell(say.mentor, fields.advisor),
    cell(say.studentemail, student.email), cell(say.mentoremail, fields.at("advisor-email")),
    table.cell(colspan: 2, fill: luma(240), strong(say.course)),
    cell(say.code, fields.course), cell(say.section, fields.section),
    table.cell(colspan: 2, fill: luma(240), strong(say.period)),
    cell(say.year, fields.year), cell(say.semester, fields.semester),
    table.cell(colspan: 2, cell(say.research, title)),
    table.cell(colspan: 2, cell(say.project, fields.at("project-title"))),
    cell(say.start, short-date(fields.at("start-date"))), cell(say.due, short-date(date)),
    table.cell(colspan: 2, strong(say.others)),
    ..choice(fields.at("other-students")),
    table.cell(colspan: 2, strong(say.publish)),
    ..choice(fields.publication),
  )
  v(1fr)
  align(center, box(width: 6cm, {
    line(length: 100%, stroke: 0.5pt)
    v(0.1cm)
    strong(say.signature)
  }))
  v(1cm)
}
