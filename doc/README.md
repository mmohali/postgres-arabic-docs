# PostgreSQL 19 Arabic documentation source

This branch contains the PostgreSQL 19 DocBook source imported from
`postgres/postgres` branch `REL_19_STABLE`. The source remains under the
upstream path `doc/src/sgml` so that the Arabic project can use PostgreSQL's
normal documentation build and validation tools.

The exact imported revision is recorded in [`upstream.json`](upstream.json).
Translation progress is recorded in
[`translation-status.yml`](translation-status.yml).

## Branch model

- `main` contains the project information, glossary, and shared tooling.
- `docs-19` contains the PostgreSQL 19 Arabic translation.
- A future PostgreSQL major version receives its own branch, such as
  `docs-20`.

This follows the version-branch model used by the French and Japanese
PostgreSQL documentation projects.

## What to translate

Translate human-readable prose in the SGML files while preserving:

- element names, attributes, IDs, entities, and cross-references;
- SQL syntax and examples;
- commands, function names, configuration parameters, filenames, and code;
- URLs and other technical identifiers.

Use Arabic-Indic digits (`٠١٢٣٤٥٦٧٨٩`) for numbers in ordinary Arabic prose,
including calendar years, counts, percentages, and generated section labels
such as `١.٢` for subsection ١ of section ٢. Hierarchical label components are
shown in right-to-left reading order. Preserve Western digits in SQL, code,
version identifiers such as `1.0.x` and `4.2`, filenames, URLs, and product
names such as `Postgres95` and `Sequoia 2000`.

Transliterate a person's name into Arabic and include the original English
name in parentheses at its first occurrence, for example:
`مايكل ستونبركر (Michael Stonebraker)`. Mark the English name with
`<foreignphrase lang="en">` so it remains left-to-right inside Arabic prose.

Introduce the project names bilingually in Arabic prose and standalone
headings: `بوستجريس (Postgres)` and
`بوستجري إس كيو إل (PostgreSQL)`. Preserve the exact English spelling in
code, links, identifiers, and other technical contexts.

Use `lang="ar"` on an individual translated element while a file contains both
English and Arabic. Set the book language in `postgres.sgml` only when the
manual is ready to use Arabic as its default language.

Do not edit generated HTML. The SGML files are the canonical translation
source.

## Translation workflow

1. Create a focused branch from `docs-19`.
2. Select a file and mark it `translating` in `translation-status.yml`.
3. Translate a manageable section, using approved entries from the glossary.
4. Build the documentation and correct all DocBook validation errors.
5. Request technical and Arabic-language review.
6. Move the status through `technical_review`, `language_review`, and
   `complete` only after the corresponding review.

Build locally from the repository root with a PostgreSQL source checkout:

```shell
scripts/build_docs.sh ../postgresql-19 _site
```

The output is written to `_site/`. The script never modifies the PostgreSQL
checkout.

## Updating from English

English documentation changes must come from the matching
`REL_19_STABLE` branch. Update `upstream.json` whenever a new source revision
is imported. Review every merge conflict as a translation task; never resolve
documentation conflicts by blindly choosing the new English version or the
existing Arabic version.

