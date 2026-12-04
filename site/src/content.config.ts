import { defineCollection, reference } from 'astro:content';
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
    // `hidden: true` jobs are dropped here, so no page shows them.
    parser: (text) => (load(text) as { jobs: { hidden?: boolean }[] }).jobs.filter((j) => !j.hidden).map((j, order) => ({ ...j, order })),
  }),
  schema: z.object({
    order: z.number(),
    company: z.string(),
    location: z.string(),
    roles: z.array(z.object({ title: z.string(), start: month, end: month.optional(), bullets: z.array(z.object({ text: z.string() })).default([]) })),
    bullets: z.array(z.object({ text: z.string() })).default([]),
    expanded: z.boolean().default(false),
  }),
});

// projects.yaml: each project becomes one entry; `job` must be a job id in experience.yaml.
const projects = defineCollection({
  loader: file('../data/projects.yaml', {
    parser: (text) => (load(text) as { projects: object[] }).projects.map((x, order) => ({ ...x, order })),
  }),
  schema: z.object({
    order: z.number(),
    name: z.string(),
    job: reference('experience'),
    description: z.string(),
    stack: z.array(z.string()),
    bullets: z.array(z.object({ text: z.string() })).default([]),
    featured: z.boolean().default(false),
    expanded: z.boolean().default(false),
  }),
});

// open-source.yaml: the owner's own public repositories.
const openSource = defineCollection({
  loader: file('../data/open-source.yaml', {
    parser: (text) => (load(text) as { repos: object[] }).repos.map((r, order) => ({ ...r, order })),
  }),
  schema: z.object({ order: z.number(), name: z.string(), url: z.url(), description: z.string(), stack: z.array(z.string()), bullets: z.array(z.object({ text: z.string() })).default([]), expanded: z.boolean().default(false) }),
});

// education.yaml: one object with two lists, wrapped as a single entry with id "education".
const education = defineCollection({
  loader: file('../data/education.yaml', {
    parser: (text) => [{ id: 'education', ...(load(text) as object) }],
  }),
  schema: z.object({
    degrees: z.array(z.object({ degree: z.string(), school: z.string(), location: z.string(), start: month, end: month, subjects: z.array(z.string()).optional() })),
    certifications: z.array(z.object({ name: z.string(), date: month.optional(), subjects: z.array(z.string()).optional() })),
  }),
});

export const collections = { profile, skills, experience, projects, openSource, education };
