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

## Terminology glossary

The `glossary/` directory contains the shared English–Arabic terminology used throughout the translation. Each entry records the selected Arabic term, its English definition, Arabic explanation, usage guidance, review status, and links to the matching PostgreSQL 19 sources.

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
- [`terms.schema.json`](glossary/terms.schema.json) describes required fields, valid review statuses, and data types. It validates structure, not translation quality.
- [`glossary.md`](glossary/glossary.md) presents the glossary in a format that is easy to read and review on GitHub.
- [`glossary.html`](glossary/glossary.html) is a standalone searchable page for human reference.
- [`glossary.json`](glossary/glossary.json) provides the same terminology as structured data for AI tools, scripts, and translation checks.

The Markdown, HTML, and JSON files are generated. Do not edit them directly because the next build will replace those edits.

### Review statuses

| Status | Meaning |
| --- | --- |
| `draft` | Proposed terminology that has not been reviewed. |
| `in_review` | A technical or Arabic-language review is in progress. |
| `approved` | Review is complete and the preferred Arabic term can be used consistently in translations. |
| `deprecated` | The entry should no longer be used; its guidance should identify the replacement. |

AI tools and automated translation checks should apply only `approved` terms automatically. Draft and in-review entries may be shown as suggestions, but they must not be treated as final terminology.

### Glossary workflow

1. Search the glossary before translating a technical term. Use the preferred Arabic wording when an approved entry exists.
2. Add or update the entry in [`terms.yaml`](glossary/terms.yaml). Include a stable ID, definitions, usage guidance, review status, and a link to the matching PostgreSQL 19 source.
3. Start new proposals as `draft`. Change the status to `in_review` when technical and Arabic-language review begins.
4. Once reviewers agree on the wording, set the status to `approved` and record the reviewer names and review date.
5. Run the glossary builder from the repository root:

```shell
ruby scripts/build_glossary.rb
```

6. The builder validates the YAML and regenerates the JSON, Markdown, and HTML files. Commit the YAML and all regenerated files together in the same pull request.
7. During documentation translation, use the glossary as a concept guide rather than a blind word-replacement list. Check the surrounding PostgreSQL context when a term has more than one meaning.

The `preserve_in_code` field controls whether an entry represents an exact name that must stay unchanged inside code. SQL syntax, command names, function names, configuration parameters, and identifiers always remain unchanged in code examples even when the surrounding prose is translated.

<div lang="ar" dir="rtl">

### آلية العمل على المسرد

ملف `terms.yaml` هو المصدر الأساسي للمصطلحات، وهو الملف الوحيد الذي يُعدَّل يدويًا. بعد إضافة المصطلح أو مراجعته، يُشغَّل الأمر `ruby scripts/build_glossary.rb` للتحقّق من البنية وإنشاء نسخ JSON وMarkdown وHTML من المصدر نفسه.

يبدأ المصطلح بالحالة `draft`، ثم ينتقل إلى `in_review` أثناء المراجعة التقنية واللغوية، وبعد اتفاق المراجعين يُعتمد بالحالة `approved` مع تسجيل أسماء المراجعين وتاريخ المراجعة. يجب على أدوات الذكاء الاصطناعي تطبيق المصطلحات المعتمدة فقط تطبيقًا تلقائيًا، أما المصطلحات الأخرى فتُعرض بوصفها مقترحات تحتاج إلى مراجعة.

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
