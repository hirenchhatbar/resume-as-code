# resume-as-code

Write your career facts once, in YAML. Build many tailored PDF resumes (Typst) and a
simple personal website (Astro) from the same data.

- **One source of truth**: job titles and dates never drift between resume versions.
- **Many variants**: each variant only selects and orders data blocks (for example
  `senior-golang-engineer`, `senior-fullstack-developer`).
- **ATS-safe PDFs**: one column, real text, standard headings.
- **Static website**: RFC-style page with light and dark theme. No server needed.
- **Private by design**: your phone number stays in a git-ignored `.env` and appears in
  PDFs only, never on the website.

## Requirements

Docker and `make`. Node, Astro and Typst run in containers.

## Use it for yourself

1. Fork this repository.
2. Replace everything in `data/` with your own facts. `data/brief.md` holds your goals and
   notes for AI assistants such as Claude Code.
3. Set your private values:
   ```sh
   cp .env.example .env   # then fill in PHONE=... (no quotes)
   ```
4. Check your data against the schemas:
   ```sh
   make validate
   ```
5. Add a resume variant in `resume/variants/`, for example `senior-backend-engineer.yaml`:
   ```yaml
   headline: Senior Backend Engineer
   ```
6. Build:
   ```sh
   make resume      # PDFs into resume/out/
   make install     # once, for the website
   make dev         # website on http://localhost:4321
   make build       # static website into site/dist/
   ```

Run `make help` to see all targets.

## Layout

```
data/      Your facts (YAML) and brief.md. Personal: replace all of it.
schema/    JSON Schemas that validate data/.
resume/    Typst template, variants/, and out/ (generated PDFs).
site/      Astro website.
raw/       Optional, git-ignored: your old resumes and source documents.
```

## Privacy

- `.env` and `raw/` are git-ignored. Never commit them.
- The website schema (`site/src/content.config.ts`) lists only the fields the website may
  show. Every other field is dropped at build time.
- Your email and links are public on the website. Remove them from `data/profile.yaml` if
  you do not want that.

## License

The code is under the [MIT License](LICENSE). The contents of `data/` are personal data and
are not covered by the license.
