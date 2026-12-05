# site/: Astro website

Static Astro site (no SSR). RFC-style: monospace, 72-character column, numbered sections,
light and dark theme. It reads `../data` through `src/content.config.ts`.

## Structure

```
src/content.config.ts   Collections + zod schemas. Lists only the fields the site may show.
src/layouts/Base.astro  Shared <head> (all SEO tags), theme toggle, global styles.
src/pages/index.astro   Home page. Builds title, description and JSON-LD from data.
src/pages/projects.astro All projects page: every project, grouped by employer. The first 3 open.
src/pages/experience.astro All experience page: every job, the first 3 open. The home page shows the first 3.
                        PDF resumes link to /experience/ and /projects/. Keep both paths stable.
src/components/Header.astro Shared page header (name, location, tagline, work mode, date).
                        Every page uses it. Sub-pages pass `page` for a breadcrumb to home.
src/components/Entry.astro One project or repo. A <details> toggle (arrow) opens description and stack.
src/components/Job.astro One job (roles, dates, bullets) in the same toggle. Home and All experience use it.
src/lib/date.ts         `fmt`: `YYYY-MM` to `Mon YYYY`.
src/pages/404.astro     Not-found page (noindex). GitHub Pages serves it for unknown paths.
src/pages/robots.txt.ts Allows all crawlers, points to sitemap-index.xml.
public/favicon.svg      Section sign (§) icon, follows light and dark theme.
og.typ                  Open Graph image (1200x630) from data. `make og` writes
                        public/og.png (git-ignored; CI builds it before `npm run build`).
astro.config.mjs        @astrojs/sitemap builds sitemap-index.xml from all pages.
```

## Header and navigation (every page)

- Every page, 404 included, starts with `<Header />` from `src/components/Header.astro`.
  Do not write a page header by hand. A header change goes in `Header.astro` only.
- The home page uses `<Header />`. Every other page passes its name:
  `<Header page="All projects" />`. This shows the breadcrumb `Home / <page>`.

## SEO rules (every page)

- Use `Base.astro`. Pass a unique `title` (50–60 characters at most) and `description`
  (70–160 characters). Build both from data, not hard-coded personal text.
- Each indexable page has one `<h1>` and headings in order (h1, h2, h3). No skipped levels.
- Canonical URL, Open Graph and Twitter tags come from `Base.astro`. Do not repeat them in pages.
- Pages that must not be indexed (404, drafts) pass `noindex`. They get no canonical and no
  `og:url`, and they are not in the sitemap.
- The sitemap lists every page automatically (404 excluded). A new noindex page must also be
  excluded with the `filter` option of `sitemap()` in `astro.config.mjs`.
- Every page shares the Open Graph image `og.png` (1200x630, `summary_large_image`). Keep its
  text built from `data/`; rebuild with `make og` after changing name, tagline or location.
- Structured data: the home page has a `ProfilePage` with a `Person` (schema.org) built from
  `data/profile.yaml`. Keep it true to the data. Never add facts that are not in `data/`.
- `sameAs` lists only the owner's other profiles, never this website itself.
- Internal links and asset paths start from `import.meta.env.BASE_URL`, never from a bare `/`.
  A fork may serve the site under `/<repo>/`.
- Absolute URLs use `Astro.site` (from `SITE_URL`; `http://localhost:4321` locally).
- Use real text and semantic HTML (`header`, `nav`, `section`, `dl`). No text in images.
  Every link has descriptive text. Every image (when added) has `alt` text.
- Every link to another site opens in a new tab: `target="_blank"` with `rel="noopener"`
  (keep other `rel` values, for example `rel="me noopener"`). In-page anchors (`#...`),
  links inside this site and `mailto:` links open in the same tab.
- Performance: no web fonts, no client frameworks, no external scripts or trackers. CSS stays
  inline. Only the small theme scripts run on the client.

## Sync with the resume

The website shows the same sections and facts as the PDF resumes. See "Resume and website sync"
in the root `CLAUDE.md`. A new resume section needs a new numbered section here, and the reverse.

## Privacy

- `content.config.ts` lists only public fields. Zod drops every other field, so private values
  (the phone number) never reach the site. Do not add `phone` or `.env` values here.
- The website and the PDF resumes are separate products. They share data only.

## Check before you commit

```sh
SITE_URL=https://<owner>.github.io make build   # or: make build (localhost URLs)
```

Then check `site/dist/`: `index.html` has a canonical link and JSON-LD, `404.html` has
`noindex`, `robots.txt` points to `sitemap-index.xml`, `og.png` is 1200x630, and no file
contains the phone number.
