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
    summary: z.array(z.string()),
    // Only email: z.object strips unknown keys, so the phone number never reaches the website.
    contact: z.object({ email: z.email() }),
    links: z.array(z.object({ label: z.string(), url: z.url() })),
    languages: z.array(z.object({ name: z.string(), level: z.string() })),
  }),
});

// skills.yaml: each group becomes one entry, keyed by its `id`. getCollection sorts by id,
// so `order` keeps the file order.
const skills = defineCollection({
  loader: file('../data/skills.yaml', {
    parser: (text) => (load(text) as { groups: object[] }).groups.map((g, order) => ({ ...g, order })),
  }),
  schema: z.object({ order: z.number(), name: z.string(), items: z.array(z.string()) }),
});

// experience.yaml: each job becomes one entry, keyed by its `id`; `order` keeps the file order.
// Bullet ids and tags are for resume variants only: zod drops them here.
const month = z.string().regex(/^\d{4}-\d{2}$/);
const experience = defineCollection({
  loader: file('../data/experience.yaml', {
    parser: (text) => (load(text) as { jobs: object[] }).jobs.map((j, order) => ({ ...j, order })),
  }),
  schema: z.object({
    order: z.number(),
    company: z.string(),
    location: z.string(),
    roles: z.array(z.object({ title: z.string(), start: month, end: month.optional() })),
    bullets: z.array(z.object({ text: z.string() })),
  }),
});

export const collections = { profile, skills, experience };
