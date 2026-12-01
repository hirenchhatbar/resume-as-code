import { defineConfig } from 'astro/config';

// Static output: full HTML at build time (best for SEO, works on GitHub Pages).
// SITE_URL and BASE_PATH are set by .github/workflows/deploy.yml; local dev uses the defaults.
export default defineConfig({
  // Always set, so canonical, Open Graph and sitemap URLs are absolute.
  site: process.env.SITE_URL || 'http://localhost:4321',
  base: process.env.BASE_PATH || '/',
});
