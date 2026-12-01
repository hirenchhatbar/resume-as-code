import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

// Static output: full HTML at build time (best for SEO, works on GitHub Pages).
// SITE_URL and BASE_PATH are set by .github/workflows/deploy.yml; local dev uses the defaults.
export default defineConfig({
  // Always set, so canonical, Open Graph and sitemap URLs are absolute.
  site: process.env.SITE_URL || 'http://localhost:4321',
  base: process.env.BASE_PATH || '/',
  // Lists every page automatically; 404 is left out by the integration.
  integrations: [sitemap()],
});
