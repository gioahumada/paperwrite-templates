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

[[template.fields]]             # its own details, beyond the standard ones (optional)
key = "advisor"                 # lowercase letters, digits, and hyphens
name = "Profesor guía"          # as the sheet shows it, in the template's language
kind = "text"                   # text, list, date, choice, or image
sheet = "cover"                 # where it's written: cover, abstract, or one of the roles
required = true                 # exporting waits until it's filled in (optional)
hint = "Nombre y grado"         # shown while it's empty (optional)
default = "Dra. Ana Pérez"      # its value when it's added (optional)

[[template.fields]]
key = "semester"
name = "Semestre"
kind = "choice"
options = ["Primero", "Segundo"]   # what a choice offers, as people read it

[[template.options]]            # choices about the layout, made when exporting (optional)
key = "report-kind"
name = "Tipo de informe"
kind = "choice"                 # choice or toggle
options = ["Informe de avance", "Informe final"]
default = "Informe final"       # an option's value, or true/false for a toggle

[[template.sheets]]             # sheets it offers for its roles, from the outline (optional)
role = "dedication"
title = { en = "Dedication", es = "Dedicatoria" }
text = "dedication.md"          # its example text, in starter/<lang>/ (optional)
required = false                # exporting waits until the project has it
repeatable = false              # whether a project can have several, as with appendices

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

A template's `fields` are details it needs that not every article has: the advisor, the
committee, the course, a logo. Each is written in the front matter of its `sheet` under its
`key` (`advisor: Ana Pérez`): the cover's (the default), the abstract's, or that of the
first sheet with a role the template lists. The app shows them in their own group, with the
`name` the template gives, in the template's own language, all with the same icon. Templates
that use the same key share the value, so reuse a key another template already has when it
means the same thing. People can remove them; when a project lacks some, the export offers
to add them (on their sheets, adding those sheets if needed), and exporting anyway leaves
them blank. A `required` field blocks the export until it's filled in.

An `image` field holds a picture people choose, copied into the project's `images/`; the
template gets its path from the project's root (`"/images/logo.png"`), or `none` to use its
own.

### Options

`options` are choices about the layout rather than the text (the kind of report, two-sided
pages): the export dialog shows them under the template's description, and the project
keeps what was chosen in `project.toml`. A choice is one of its `options`; a toggle is on or
off.

### Sheets

`sheets` are the sheets a template offers for its roles: the outline's add menu lists them
under "From the Template", with their example text. A `required` sheet blocks the export
until the project has it; the export offers to add it. Give each role the template lays out
one, so people can add what a project made elsewhere lacks.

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
  `none` for a date, the chosen option (else the first) for a choice, and a path or `none`
  for an image.
- `roles`, only for a template that declares roles: a dictionary with each role's sheets as
  an array of `(title, depth, body)`, empty when the project has none.
- `options`, only for a template that declares options: each by key, a choice as its value
  and a toggle as a boolean.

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
folder, its preview, a SHA-256 over its files (sorted by path, each as
`path\0bytes\0`), and each file with its own SHA-256 and size. The app reads it from
`https://raw.githubusercontent.com/gioahumada/paperwrite-templates/main/index.json`,
downloads a package file by file from the same place, and checks every file and the whole
package before installing it.
