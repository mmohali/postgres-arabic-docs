# PostgreSQL Arabic Documentation

<div lang="ar" dir="rtl">

**توثيق PostgreSQL باللغة العربية**

يهدف هذا المشروع إلى إتاحة توثيق PostgreSQL باللغة العربية، بدءًا من الإصدار 19، لمساعدة الناطقين بالعربية على تعلّم PostgreSQL واستخدامه وإدارته. نسعى إلى تقديم ترجمة واضحة ودقيقة تحافظ على المعنى التقني للنص الأصلي، وتستخدم مصطلحات عربية متّسقة في جميع الفصول.

</div>

A community project to translate PostgreSQL documentation into Arabic, starting with **PostgreSQL 19**. The goal is to help Arabic-speaking developers, database administrators, and learners understand and use PostgreSQL through clear, technically accurate documentation in their own language.

## Project goals

- **Make PostgreSQL knowledge accessible in Arabic.** Translate explanations, tutorials, and reference material so readers can learn, develop applications, and administer databases in Arabic.
- **Build consistent Arabic terminology.** Establish a shared glossary of database terms, with English terms and acronyms included where they help readers connect the translation to the original documentation.
- **Preserve technical accuracy.** Review translations against the matching English version and check both the technical meaning and the quality of the Arabic wording.
- **Provide readable Arabic formatting.** Support right-to-left prose while keeping SQL, commands, and code readable from left to right.
- **Maintain the translation over time.** Track changes in the English documentation and update the Arabic version as the project develops.

## Current focus

The repository is in its initial setup phase. The immediate focus is agreeing on Arabic terminology and establishing a translation and review process before adding translated chapters.

The initial target is PostgreSQL 19. Translations will be added progressively; a complete Arabic manual is not available yet.

## Documentation source and version branches

The documentation is translated from PostgreSQL's original DocBook SGML
source, rather than from generated HTML. Each PostgreSQL major version has a
dedicated translation branch:

- [`docs-19`](https://github.com/mmohali/postgres-arabic-docs/tree/docs-19) tracks PostgreSQL `REL_19_STABLE`.
- Future major versions will use branches such as `docs-20`.

The source keeps PostgreSQL's original `doc/src/sgml` layout so changes from
the matching English branch can be reviewed and merged. Generated HTML is
published as a normal right-to-left website through GitHub Pages at
<https://mmohali.github.io/postgres-arabic-docs/>.

## Terminology glossary

The `glossary/` directory contains the shared English–Arabic terminology used throughout the translation. Each entry records the selected Arabic term, its English definition, Arabic explanation, usage guidance, and links to the matching PostgreSQL 19 sources.

### Directory and formats

```text
glossary/
├── terms.yaml          # Canonical source edited by contributors
├── terms.schema.json   # Structural rules for glossary entries
├── glossary.md         # Generated GitHub and human-readable reference
├── glossary.html       # Generated standalone searchable reference
└── glossary.json       # Generated data for AI and software tools
```

The formats have different purposes:

- [`terms.yaml`](glossary/terms.yaml) is the only glossary data file contributors edit directly. It is the canonical source for every generated format.
- [`terms.schema.json`](glossary/terms.schema.json) describes required fields and data types. It validates structure, not translation quality.
- [`glossary.md`](glossary/glossary.md) presents the glossary in a format that is easy to read and review on GitHub.
- [`glossary.html`](glossary/glossary.html) is a standalone searchable page for human reference.
- [`glossary.json`](glossary/glossary.json) provides the same terminology as structured data for AI tools, scripts, and translation checks.

The Markdown, HTML, and JSON files are generated. Do not edit them directly because the next build will replace those edits.

### Approval policy

Every glossary entry published in the repository is approved through a merged
pull request. Draft proposals remain in their pull requests until reviewers
agree on the technical meaning and Arabic wording. The pull-request history
records the proposal and review, so individual glossary entries do not repeat
status or reviewer metadata.

### Glossary workflow

1. Search the glossary before translating a technical term. Use the preferred Arabic wording when an approved entry exists.
2. Add or update the entry in [`terms.yaml`](glossary/terms.yaml). Include a stable ID, definitions, usage guidance, and a link to the matching PostgreSQL 19 source.
3. Run the glossary builder from the repository root:

```shell
ruby scripts/build_glossary.rb
```

4. The builder validates the YAML and regenerates the JSON, Markdown, and HTML files. Commit the YAML and all regenerated files together in the same pull request.
5. Request technical and Arabic-language review. Merging the pull request approves its glossary entries for use in translation.
6. During documentation translation, use the glossary as a concept guide rather than a blind word-replacement list. Check the surrounding PostgreSQL context when a term has more than one meaning.

#### Stable glossary IDs

The `id` is the permanent, machine-readable identifier for a glossary concept.
Use lowercase English letters and numbers, with hyphens between words. Choose
the ID when the entry is created and do not change it later, even if reviewers
change the English term or Arabic translation. This lets links, AI tools, and
validation scripts continue to identify the same concept over time.

Examples of valid IDs are `database`, `postgresql`, and
`write-ahead-log`. Do not use spaces, underscores, Arabic text, version
numbers, or review states in an ID. For example:

```yaml
- id: write-ahead-log
  english:
    term: Write-ahead log
    aliases:
      - WAL
  arabic:
    preferred: سجلّ الكتابة المسبقة
    alternatives: []
  definition:
    en: A method of recording changes before they are written to data files.
    ar: أسلوب يسجّل التغييرات قبل كتابتها في ملفات البيانات.
  guidance:
    use: استخدم المصطلح العربي مع الاختصار WAL عند أول ظهور.
    avoid: لا تترجم الاختصار WAL داخل الشيفرة أو أسماء الملفات.
  text_usage: bilingual
  sources:
    - kind: PostgreSQL documentation
      version: "19"
      section: Write-Ahead Logging
      url: https://www.postgresql.org/docs/19/wal-intro.html
```

If the preferred Arabic wording changes later, keep the ID
`write-ahead-log` unchanged.

### Understanding `text_usage`

The `text_usage` field controls how a glossary term appears in normal explanatory text, including sentences, paragraphs, headings, and notes. It has three possible values:

| Value | Use |
| --- | --- |
| `translated` | Use the approved Arabic term in normal text. |
| `preserve` | Keep the exact English technical name in normal Arabic text. |
| `bilingual` | Introduce the Arabic term together with the English term or acronym. |

#### `translated`

Use `translated` for a concept such as Database that should appear in Arabic in normal text:

```yaml
english:
  term: Database
arabic:
  preferred: قاعدة بيانات
text_usage: translated
```

English:

```text
A database contains schemas and tables.
```

Arabic:

```text
تحتوي قاعدة البيانات على مخططات وجداول.
```

#### `preserve`

Use `preserve` for an exact technical name such as the SQL command `SELECT`:

```yaml
english:
  term: SELECT
arabic:
  preferred: SELECT
text_usage: preserve
```

English:

```text
Use `SELECT` to retrieve rows from a table.
```

Arabic:

```text
استخدم الأمر `SELECT` لاسترجاع الصفوف من الجدول.
```

The surrounding sentence is translated, while the exact command name remains unchanged.

#### `bilingual`

Use `bilingual` for a term or acronym that readers should learn alongside its Arabic translation:

```yaml
english:
  term: Write-ahead log
  aliases:
    - WAL
arabic:
  preferred: سجلّ الكتابة المسبقة
text_usage: bilingual
```

First occurrence:

```text
يستخدم PostgreSQL سجلّ الكتابة المسبقة (`WAL`) لضمان سلامة البيانات.
```

Later occurrences can use the familiar acronym:

```text
تُرسل سجلات `WAL` إلى الخادم الاحتياطي.
```

`text_usage` applies only to normal explanatory text. SQL syntax, shell commands, function names, parameter names, literal values, filenames, and identifiers always remain unchanged inside code and command examples.

<div lang="ar" dir="rtl">

### آلية العمل على معجم المصطلحات

ملف `terms.yaml` هو المصدر الأساسي للمصطلحات، وهو الملف الوحيد الذي يُعدَّل يدويًا. بعد إضافة المصطلح أو مراجعته، يُشغَّل الأمر `ruby scripts/build_glossary.rb` للتحقّق من البنية وإنشاء نسخ JSON وMarkdown وHTML من المصدر نفسه.

يُعدّ كل مصطلح منشور في المستودع معتمدًا بعد دمج طلب السحب الخاص به. تبقى المقترحات غير المعتمدة داخل طلبات السحب حتى يتفق المراجعون على المعنى التقني والصياغة العربية، ويحتفظ سجل طلب السحب بمعلومات الاقتراح والمراجعة دون تكرارها في كل مدخل من مداخل المعجم.

يحدد الحقل `text_usage` كيفية كتابة المصطلح في النصوص التوضيحية العادية. تعني القيمة `translated` استخدام المصطلح العربي المعتمد، وتعني `preserve` إبقاء الاسم التقني الإنجليزي كما هو، وتعني `bilingual` تقديم المصطلح العربي مع المصطلح الإنجليزي أو الاختصار عند أول ظهور. تبقى صياغة SQL والأوامر والدوال والمعلمات والمعرّفات كما هي دائمًا داخل أمثلة الشيفرة والأوامر.

</div>

## Translation approach

- Use the English documentation for the same PostgreSQL version as the technical reference.
- Translate meaning in context, with clear explanations for PostgreSQL-specific concepts.
- Keep SQL syntax, command and function names, configuration parameter names, and code identifiers unchanged.
- Review technical correctness and Arabic readability before marking a translation as finished.

This is an independent community translation project. Its translations and terminology proposals are not official PostgreSQL-approved material.

## Contributing

Contributions are welcome in terminology, chapter translation, technical review, Arabic language review, and right-to-left formatting. You can open an issue to suggest an improvement or submit a pull request with a focused change. Include a link to the matching English section when proposing or reviewing a translation.

<div lang="ar" dir="rtl">

## المساهمة في المشروع

نرحّب بالمساهمة في اقتراح المصطلحات، وترجمة الفصول، والمراجعة التقنية واللغوية، وتحسين عرض النصوص العربية من اليمين إلى اليسار. ينصبّ التركيز حاليًا على توحيد المصطلحات ووضع آلية للترجمة والمراجعة، ثم إضافة الفصول المترجمة تدريجيًا.

تبقى صياغة SQL وأسماء الأوامر والدوال ومعلمات الإعداد والمعرّفات البرمجية كما هي. وعند اقتراح ترجمة أو مراجعتها، يُرجى إرفاق رابط إلى القسم المقابل في التوثيق الإنجليزي للإصدار نفسه.

هذا مشروع ترجمة مجتمعي مستقل، والترجمات والمصطلحات المقترحة فيه ليست مواد معتمدة رسميًا من مشروع PostgreSQL.

</div>

## English reference

- [PostgreSQL 19 documentation](https://www.postgresql.org/docs/19/)
- [PostgreSQL 19 documentation source](https://github.com/postgres/postgres/tree/REL_19_STABLE/doc/src/sgml)
