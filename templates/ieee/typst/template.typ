// IEEE, through Typst's charged-ieee: each author shows their first affiliation.
#import "@preview/charged-ieee:0.1.4": ieee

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
    let entry = (name: author.name)
    let first = affiliations.find(it => it.id in author.affiliations)
    if first != none {
      if first.department != "" { entry.insert("department", first.department) }
      if first.institution != "" { entry.insert("organization", first.institution) }
      let place = (first.city, first.country).filter(part => part != "")
      if place.len() > 0 { entry.insert("location", place.join(", ")) }
    }
    if author.email != "" { entry.insert("email", author.email) }
    entry
  })
  set text(lang: lang)
  show: ieee.with(
    title: if subtitle != none [#title: #subtitle] else { title },
    authors: people,
    abstract: abstract,
    index-terms: keywords,
  )
  // charged-ieee numbers every figure; one left out of the lists has no numbering, so it's
  // laid out here before that rule sees it.
  show figure.where(numbering: none): it => align(center, block({
    it.body
    if it.caption != none {
      v(0.5em)
      text(size: 8pt, it.caption.body)
    }
  }))
  body
}
