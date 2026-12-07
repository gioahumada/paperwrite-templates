// Elsevier, through elsearticle: affiliations are lettered a, b, c…
#import "@preview/elsearticle:3.1.0": elsearticle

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
  let letter(id) = "abcdefghijklmnopqrstuvwxyz".at(calc.rem(id - 1, 26))
  let places = (:)
  for affiliation in affiliations {
    let parts = (affiliation.department, affiliation.institution, affiliation.city, affiliation.country)
      .filter(part => part != "")
    places.insert(letter(affiliation.id), parts.join(", "))
  }
  let people = authors.map(author => {
    let entry = (name: author.name, affiliations: author.affiliations.map(letter), corresponding: author.corresponding)
    if author.email != "" { entry.insert("email", author.email) }
    entry
  })
  set text(lang: lang)
  show: elsearticle.with(
    title: if subtitle != none [#title: #subtitle] else { title },
    authors: people,
    affiliations: places,
    abstract: abstract,
    keywords: keywords,
    date: if type(date) == datetime { date } else { none },
    format: "preprint",
  )
  body
}
