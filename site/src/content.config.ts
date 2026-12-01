import { defineCollection } from 'astro:content';
import { file } from 'astro/loaders';
import { z } from 'astro/zod';
import { load } from 'js-yaml';

// profile.yaml is one object, not a list: wrap it as a single entry with id "profile".
const profile = defineCollection({
  loader: file('../data/profile.yaml', {
    parser: (text) => [{ id: 'profile', ...(load(text) as object) }],
  }),
  schema: z.object({
    name: z.string(),
    tagline: z.string(),
    location: z.string(),
    work_mode: z.enum(['Remote', 'Hybrid', 'On-site']),
    timezone: z.string(),
    // Only email: z.object strips unknown keys, so the phone number never reaches the website.
    contact: z.object({ email: z.email() }),
    links: z.array(z.object({ label: z.string(), url: z.url() })),
    languages: z.array(z.object({ name: z.string(), level: z.string() })),
  }),
});

export const collections = { profile };
