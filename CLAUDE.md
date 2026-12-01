# resume-as-code

Resumes (Typst PDF) and a personal website (Astro) built from one source of YAML data.
"The owner" is the person named in `data/profile.yaml`.

Owner brief (objective, target roles, evidence notes): @data/brief.md

Website rules (structure, SEO, privacy): @site/CLAUDE.md

## Objective

Build the owner's resumes from one source of data. Each resume must be:

- **Honest**: every fact is true and can be checked.
- **Transparent**: location, work mode, dates and titles are stated plainly.
- **Simple**: one column, plain words, two pages at most.
- **Impressive**: strong, specific evidence, never inflated claims.

## Directory layout

```
data/      Single source of truth (YAML) plus brief.md. Personal: a fork replaces all of it.
schema/    JSON Schema per data file: schema/<name>.schema.json validates data/<name>.yaml.
resume/    Consumer 1: Typst PDF resumes.
  template.typ   One-column, ATS-safe layout.
  variants/      One YAML per resume type (for example senior-golang-engineer.yaml).
  out/           Generated PDFs. Never edit by hand. Git-ignored.
site/      Consumer 2: Astro website (static, RFC-style, light and dark theme). Reads ../data.
raw/       Optional, git-ignored. Original resumes and other source documents. Read-only.
           Never publish.
```

## Commands

Only Docker and `make` are needed on the host. Node 26.13.1, Astro 7.4.13 and
Typst 0.15.1 (`ghcr.io/typst/typst:0.15.1`) run in containers.

```sh
make help                       # list targets
make resume                     # build every variant into resume/out/
make resume V=<variant>         # build one variant (file name in resume/variants/, no .yaml)
make resume-watch V=<variant>   # rebuild one PDF on save
make install                    # install site dependencies
make dev                        # dev server on http://localhost:4321
make og                         # Open Graph image site/public/og.png (build and dev run it)
make build                      # static site into site/dist
make preview                    # serve the built site
make validate                   # check data/*.yaml against schema/*.schema.json
```

The site schema in `site/src/content.config.ts` lists only the fields the website may show.
Zod drops every other field, so private values never reach the website. Keep it that way.

## Resume sections (in this order)

1. Header: name, location, work mode, timezone, contact, links (`data/profile.yaml`)
2. Summary: headline + 3 lines, chosen per variant
3. Technical Skills: grouped (`data/skills.yaml`)
4. Professional Experience: employer work, including employer projects (`data/experience.yaml`)
5. Open Source: the owner's own public repos only (`data/open-source.yaml`)
6. Education / Certifications
7. Languages (`data/profile.yaml`)

Not included: hobbies, "about me", tools lists, chat IDs (Skype etc.), raw IP links.

## Rules

### Honesty
- **Fixed facts** never change between variants: company, location, job title, dates,
  contact, education, project names. A variant only *selects and orders* data blocks.
  It never rewrites a fact.
- Do not invent numbers. Use a metric only when the owner supplied it. If a bullet needs a
  number that is missing, ask the owner.
- Do not list a skill as a main skill without evidence (job work or a public repo).
- Do not list forks or empty repos as the owner's work.
- When a fact is unknown, ask the owner. Do not guess. Mark a pending value with `# TODO`.

### Writing
- Each bullet uses the form: action verb + technology + result. One idea per bullet.
- Use plain, specific words. Do not use filler such as "seamlessly", "robust",
  "captivating", "leverage", "empower", or "vibe coding".
- Describe specialist work in the terms that target employers use (see the brief).
- Use present tense for the current role and past tense for earlier roles.

### Format (ATS-safe)
- One column. No tables or text boxes for layout. Real text, no images of text.
- Standard section headings, as listed above.
- Dates as `Mon YYYY – Mon YYYY` or `Mon YYYY – Present`. Title on its own line, then
  `Company, City, Country | dates`.
- Phone in international format. File name: `<First>-<Last>-<Role>.pdf` (the Makefile
  builds it from `name` in `data/profile.yaml` and the variant file name).
- Two pages at most for every variant.

### Data and privacy
- Every data file has a schema, and every edit must pass `make validate`.
- Each bullet has a stable `id` and `tags` (for example `backend`, `go`, `ai`, `lead`).
  Variants reference bullets by `id`.
- Private values (the phone number) live only in the git-ignored `.env` (see `.env.example`).
  The Makefile passes them to Typst as `--input`. They appear in PDFs only, never on the
  website. Never put them in `data/`, and never commit `.env`. The profile schema rejects a
  `phone` field in `data/profile.yaml`.
- The resume and the website are separate products. They share data only.
- Code is MIT-licensed. `data/` is personal data and is not covered by the license.
