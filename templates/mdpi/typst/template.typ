// MDPI, through splendid-mdpi: without a journal's logo, which belongs to that journal.
#import "@preview/splendid-mdpi:0.1.0"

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
  let people = authors.map(author => {
    let first = affiliations.find(it => it.id in author.affiliations)
    let place = if first == none { "" } else {
      (first.department, first.institution, first.city, first.country).filter(part => part != "").join(", ")
    }
    (name: author.name, institution: place, mail: author.email)
  })
  let day = if type(date) == datetime {
    (year: str(date.year()), month: date.display("[month repr:long]"), day: str(date.day()))
  } else {
    (year: "", month: "", day: "")
  }
  set text(lang: lang)
  // There's no DOI before publication: its empty link would show as a bare address.
  show link.where(dest: "https://doi.org/"): none
  show: splendid-mdpi.template.with(
    title: if subtitle != none [#title: #subtitle] else { title },
    authors: people,
    date: day,
    keywords: keywords,
    abstract: if abstract == none [] else { abstract },
    venue: none,
    venue-abbrv: [],
    venue-link: "https://www.mdpi.com",
    publisher: none,
    details: none,
  )
  body
}
