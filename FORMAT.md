# Package format, version 1

Everything the store offers is a **package**: one folder, named after its `id`, with a
`package.toml` manifest at its root. The `kind` says what the package is; today the only
kind is `template`. Kinds added later keep `[package]` as it is and add their own table.

```
<id>/
  package.toml      the manifest (required)
  LICENSE           the license of this package (required)
  preview.svg       its first page, as the store shows it (optional; generated when absent)
  preview.es.svg    the same in another language (optional)
  preview.png       a picture that replaces the generated preview (optional)
  starter/<lang>/   example text for the starter sheets, English required
  typst/            the template's Typst files; `template.entry` points into it
  packages/         Typst packages it imports, as `preview/<name>-<version>/`
  fonts/            fonts it needs beyond the app's (optional)
```

Files starting with `.` are ignored. Paths never leave the folder.

## `package.toml`

```toml
format = 1                      # this document's version

[package]
id = "ieee"                     # lowercase letters, digits, and hyphens; unique
kind = "template"
version = "1.0.0"               # semantic version; a higher one is an update
license = "MIT"                 # SPDX identifier of this package
authors = ["Name"]              # who made the package
order = 10                      # where it sits in lists; lower first (optional)
tags = ["article", "journal"]   # for search and filters (see below)
homepage = "https://…"          # optional

[package.name]                  # English is required; other languages optional
en = "IEEE"
es = "IEEE"

[package.description]
en = "…"
es = "…"

[[package.credits]]             # the original work it adapts, one entry each
name = "charged-ieee"
authors = ["Typst GmbH"]
url = "https://github.com/typst/templates"
license = "MIT-0"
```

### `kind = "template"`

```toml
[template]
entry = "typst/template.typ"    # exports `template`, see below
citations = "ieee"              # Typst citation style of the bibliography
lists = false                   # whether contents/figures/tables sheets become outlines

[template.details]              # title, authors, affiliations, abstract, keywords
required = ["title"]            # export is blocked without them
recommended = ["authors"]       # export warns without them

roles = ["dedication"]          # sheets it lays out apart from the body (optional)

[[template.fields]]             # its own cover details, beyond the standard ones (optional)
key = "advisor"                 # lowercase letters, digits, and hyphens
name = "Profesor guía"          # as the cover shows it, in the template's language
kind = "text"                   # text, list, date, or choice

[[template.fields]]
key = "report-kind"
name = "Tipo de informe"
kind = "choice"
options = ["Informe de avance", "Informe final"]   # what a choice offers, as people read it

[[template.starter]]            # the sheets of a project made from the template, in order
sheet = "cover"                 # cover, abstract, contents, figures, tables, references
text = "cover.md"               # its example text, in starter/<lang>/ (optional)

[[template.starter]]
title = { en = "Methods", es = "Métodos" }   # a blank sheet with this title
text = "methods.md"

[[template.starter]]
title = { en = "Participants", es = "Participantes" }
level = 2                       # a subsection of the sheet before (up to 3)
text = "participants.md"

[[template.starter]]
title = { en = "Dedication", es = "Dedicatoria" }
role = "dedication"             # one of the template's roles (optional)
text = "dedication.md"
```

### Fields

A template's `fields` are details its cover needs that not every article has: the
advisor, the committee, the course. They're written in the cover's front matter under
their `key` (`advisor: Ana Pérez`), next to the standard details, and the app shows them on
the cover with the `name` the template gives, in the template's own language, all with the
same icon. Templates that use the same key share the value, so reuse a key another template
already has when it means the same thing. People can remove these fields from a cover; when
a project lacks some, the export offers to add them, and exporting anyway leaves them blank.

### Roles

A starter sheet with a `role` (one the template lists in `roles`, such as `dedication`,
`acknowledgments`, `other-abstract`, `glossary`, or `appendix`) is kept out of the body and
handed to the template, which lays it out where and how it wants. Its subsections share its
role. Sheets whose role the chosen template doesn't list stay in the body.

Example texts are the sheets' files as the app writes them: the cover's and the
References' are YAML front matter (title, authors, keywords; `references` in CSL), the
others Markdown without their title. Every work they cite must be in the References.
Give each template an outline and examples that suit what it's for.

The entry exports `template(title, subtitle, authors, affiliations, keywords, date,
abstract, lang, body)`:

- `title`, `subtitle`, `abstract`: content or `none`.
- `authors`: each with `name`, `email`, `orcid`, `corresponding`, and `affiliations`
  (the `id`s of its affiliations).
- `affiliations`: each with `id`, `institution`, `department`, `city`, `country`.
- `keywords`: strings. `date`: a `datetime`, or a string as written. `lang`: a code.
- `fields`, only for a template that declares fields: a dictionary with every one of them
  by key: a string (`""` when empty), an array of strings for a list, a `datetime` or
  `none` for a date, and the chosen option (else the first) for a choice.
- `roles`, only for a template that declares roles: a dictionary with each role's sheets as
  an array of `(title, depth, body)`, empty when the project has none.

Typst packages resolve from the package's own `packages/` first, then from the app's.
The app ships Typst's fonts, Inter, and TeX Gyre (Termes, Pagella, Cursor).

## Tags

Use these when they fit, so filters group packages; others are shown as written:
`article`, `journal`, `conference`, `preprint`, `two-columns`, `minimal`, `general`,
`science`, `engineering`, `computer-science`, `mathematics`, `physics`,
`multidisciplinary`, `open-access`, `education`, `thesis`, `report`, `internship`,
`resume`, `career`, `ats`.

## `index.json`

`scripts/build-index.py` lists every package for the store: its manifest fields, its
folder, its preview, and a SHA-256 over its files (sorted by path, each as
`path\0bytes\0`), so a download can be checked against it.
