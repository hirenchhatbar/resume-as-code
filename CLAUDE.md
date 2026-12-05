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
make resume FONT="Source Sans 3" # font from resume/fonts/ (default Inter; also IBM Plex Sans)
make resume SIZE=10.5           # body font size in pt (default 10)
make resume NAME_SIZE=24 HEADING_SIZE=12 LEADING=0.65 MARGIN_X=1.0 MARGIN_Y=1.0  # the defaults: name, heading size in pt; line gap in em; margins in cm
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
4. Professional Experience: employer work (`data/experience.yaml`). A job with `hidden: true`
   stays in the data and on the website, but shows in no PDF.
   The website home page shows the first 3 jobs and links to an All experience page with every job.
5. Projects: employer projects, linked to a job by its `id` (`data/projects.yaml`). Three at most
   per variant (the variant schema enforces it). The website home page shows the projects with
   `featured: true` and links to an All projects page with every project.
   Project `bullets` list the actual work done. Experience bullets list responsibilities.
6. Open Source: the owner's own public repos only (`data/open-source.yaml`). Repo `bullets` list
   the actual work done. A variant selects them with `open_source` (bullet ids).
   `open_source: []` hides the section in that PDF. The website shows all.
7. Education: degrees (`data/education.yaml`)
8. Certifications (`data/education.yaml`)
9. Languages (`data/profile.yaml`)

Not included: hobbies, "about me", chat IDs (Skype etc.), raw IP links.

## Rules

### Honesty
- **Fixed facts** never change between variants: company, location, job title, dates,
  contact, education, project names. A variant only *selects and orders* data blocks.
  It never rewrites a fact.
- Do not invent numbers. Use a metric only when the owner supplied it. If a bullet needs a
  number that is missing, ask the owner.
- The owner's word is final for skills. Do not check skills against code, resumes or other
  sources, and do not add evidence notes for them.
- Do not list forks or empty repos as the owner's work.
- When a fact is unknown, ask the owner. Do not guess. Mark a pending value with `# TODO`.

### Role focus
- Each variant presents the owner as a specialist for its target role, not as a generalist.
- The headline names the role and its main stack. The first summary line gives the strongest
  evidence for that role.
- Technical Skills: groups are by type (Programming, Backend, Frontend, Data, ...). Use
  `{ id, only: [...] }` to show only the items that matter for the role, most relevant first.
- Show only the languages and frameworks of the stacks that the headline names. A single-stack
  role (for example Golang or PHP) shows no other stack (no PHP or Symfony on a Golang resume).
- The stack rule applies to bullets too. A bullet whose text names a language or framework
  outside the headline stacks shows in no variant for that role (no TypeScript `rcp-bff` on a
  Golang resume, no Go `rcp-email-2fa` on a PHP resume).
- To cut bullets (experience, projects, open source), select by relevance to the role, never
  by position. Keep the bullets that show the role's stack and work. Remove off-stack, generic
  and filler bullets first. Never keep "the first N".
- Shared groups appear in full in every variant, in this order: `ai`, `ai-apps`, then the
  role groups, then `data`, `caching`, `devops`, `practices`. Write each as a bare id
  (no `only`). The `environment` group shows on the website only, never in a PDF.
- Role groups (`programming`, `backend`, `frontend`, `testing`) change per role. Add only
  the ones that support the role, and filter their items with `only`.
- The AI groups come first in every variant and on the website, in this order: AI-Assisted
  Development (`ai`), then AI Application Development (`ai-apps`). AI is the owner's niche
  (see the brief).
- Focus selects and orders data. It never adds a skill, a fact or a claim to fit a role.
  If a role needs a fact that is missing, ask the owner.

### Writing
- Each bullet uses the form: action verb + technology + result. One idea per bullet.
- Use plain, specific words. Do not use filler such as "seamlessly", "robust",
  "captivating", "leverage", "empower", or "vibe coding".
- Describe specialist work in the terms that target employers use (see the brief).
- Use present tense for ongoing work in the current role. Use past tense for finished work
  (for example a POC) and for earlier roles.
- Tense follows the role dates. A role with an `end` date is finished: all its bullets, and
  every summary line about it, use past tense. When a role ends, change its tense in the same
  edit, everywhere (`data/experience.yaml`, `data/projects.yaml`, `data/profile.yaml`,
  `resume/variants/`).
- This also applies to text the owner supplies word for word: change only the verbs to past
  tense, and keep every other word.
- Skill items (`data/skills.yaml` and variant `only` lists) use sentence case: capital first
  letter, later words lowercase (`Docker compose`, `GitHub actions`, `Arch linux`, `Zsh`).
  Keep acronyms in capitals (`PHP`, `AWS`, `Argo CD`). Keep the casing of names that have
  capitals inside (`gRPC`, `jQuery`, `GitHub`, `MySQL`) and of names in parentheses.
  Exceptions: `n8n`, `php-cs-fixer`, `nvm` and `gvm` stay lowercase. A variant `only` list
  must match the data item exactly.

### Format (ATS-safe)
- One column. No tables or text boxes for layout. Real text, no images of text.
- Standard section headings, as listed above.
- Every date has a month and a year, never a year only: `YYYY-MM` in `data/`, shown as
  `Mon YYYY`. This applies to jobs, degrees and certifications. If a month is unknown,
  ask the owner.
- A named item with a link (a repo, a project, any new one) shows its name, then the link in
  parentheses, without `https://` or `www.`: `cade (github.com/hirenchhatbar/cade)`. The PDF
  and the website use the same form. Exception: contact links in the header (`links` in
  `data/profile.yaml`) show the bare link only, for example `github.com/hirenchhatbar`.
- The Professional Experience and Projects headings in the PDF link, on the same line at the
  right, to the website pages with the full lists: `All experience (<site>/experience)` and
  `All projects (<site>/projects)`. `<site>` is the `Website` entry in `links`. The heading
  text stays standard (ATS). The PDF is a selection; these links show where the rest is.
- Dates as `Mon YYYY – Mon YYYY` or `Mon YYYY – Present`. Title on its own line, then
  `Company, City, Country | dates`.
- Phone in international format. File name: `<First>-<Last>-<Role>.pdf` (the Makefile
  builds it from `name` in `data/profile.yaml` and the variant file name).
- Two pages at most for every variant. `resume/template.typ` fails the build on a third page.
  To fit, remove or shorten bullets, projects or skills in the variant. Never shrink the font,
  margins or spacing below the Makefile defaults to fit.

### Data and privacy
- Every data file has a schema, and every edit must pass `make validate`.
- Each bullet has a stable `id` and `tags` (for example `backend`, `go`, `ai`, `lead`).
  Variants reference bullets by `id`.
- Private values (the phone number) live only in the git-ignored `.env` (see `.env.example`).
  The Makefile passes them to Typst as `--input`. They appear in PDFs only, never on the
  website. Never put them in `data/`, and never commit `.env`. The profile schema rejects a
  `phone` field in `data/profile.yaml`.
- The resume and the website are separate products. They share data only.
- Code is MIT-licensed.

### Resume and website sync
- Keep the resume and the website in sync. A change to one is not done until the other matches.
- Put every shared fact in `data/`. Both consumers read it from there. Never copy a fact into
  `resume/template.typ`, `resume/variants/` or `site/src/`.
- When you add, remove, rename or reorder a resume section, make the same change on the website
  in the same commit (`schema/`, `site/src/content.config.ts`, `site/src/pages/index.astro`).
  The reverse also applies.
- Only these differ, on purpose:
  - Per-role headline and summary (`resume/variants/`). The website uses the general `tagline`
    and `summary` in `data/profile.yaml`.
  - Private values (the phone number). They reach PDFs only.
  - Jobs with `hidden: true` (`data/experience.yaml`). They show on the website only.
- When a variant summary changes a fact (a number, a technology, a claim), update the general
  `summary` in `data/profile.yaml` too. Facts must agree everywhere.
- After a change to `name`, `tagline` or `location`, run `make og`.
- Before you finish, run `make validate`, `make resume` and `make build`. Then compare the
  sections of one PDF with the sections in `site/dist/index.html`. `data/` is personal data and is not covered by the license.
