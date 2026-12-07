// A résumé, through Typst's basic-resume: the first author is the person, with their
// email, ORCID, and the place of their first affiliation; each section is a ruled heading.
#import "@preview/basic-resume:0.2.9": resume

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
  let person = authors.at(0, default: (name: "", email: "", orcid: "", affiliations: ()))
  let first = affiliations.find(it => it.id in person.affiliations)
  let place = if first == none { "" } else {
    (first.city, first.country).filter(part => part != "").join(", ", default: "")
  }
  show: resume.with(
    author: person.name,
    email: person.email,
    orcid: person.orcid,
    location: place,
    font: "TeX Gyre Pagella",
    paper: "a4",
    lang: lang,
  )
  // basic-resume styles second-level headings as sections; the manuscript's sections are
  // first-level, so they move down one.
  set heading(offset: 1)
  if subtitle != none or title != none {
    text(style: "italic", if subtitle != none { subtitle } else { title })
    parbreak()
  }
  if abstract != none { abstract }
  body
}
