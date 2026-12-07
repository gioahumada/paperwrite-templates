// Springer Nature, through stellar-springer-nature: affiliations by number, the city and
// country as their address.
#import "@preview/stellar-springer-nature:0.1.0": article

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
  let places = affiliations.map(affiliation => {
    let entry = (id: affiliation.id, institution: affiliation.institution)
    if affiliation.department != "" { entry.insert("department", affiliation.department) }
    let address = (affiliation.city, affiliation.country).filter(part => part != "")
    if address.len() > 0 { entry.insert("address", address.join(", ")) }
    entry
  })
  let people = authors.map(author => {
    let entry = (name: author.name, affiliations: author.affiliations, corresponding: author.corresponding)
    if author.email != "" { entry.insert("email", author.email) }
    if author.orcid != "" { entry.insert("orcid", author.orcid) }
    entry
  })
  set text(lang: lang)
  show: article.with(
    title: if subtitle != none [#title: #subtitle] else { title },
    short-title: title,
    authors: people,
    affiliations: places,
    abstract: abstract,
    keywords: keywords,
  )
  body
}
