import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';

// Each folder in src/content is a collection; a file's name is its address.
// Files starting with "_" are ignored. An unknown or missing field fails the build.
const collection = (name: string, fields: z.ZodRawShape) =>
  defineCollection({
    loader: glob({ base: `./src/content/${name}`, pattern: '**/[^_]*.md' }),
    schema: z.strictObject({ title: z.string(), excerpt: z.string().optional(), ...fields }),
  });

const text = z.string();
const maybe = text.optional();
const titled = z.strictObject({ title: text, text });
const topics = z.array(text).default([]);

export const collections = {
  posts: collection('posts', { date: z.date(), image: maybe, tags: z.array(text).default([]) }),
  software: collection('software', {
    category: text, tagline: maybe, repo: text, docs: maybe, doi: maybe, install: maybe,
    hero_image: maybe, hero_alt: maybe, hero_caption: maybe, hero_stacked: z.boolean().default(false),
    stats: z.array(z.strictObject({ value: text, label: text })).default([]),
    summary: maybe,
    highlights: z.array(titled.extend({ icon: maybe })).default([]),
    why_intro: maybe, why: z.array(titled).default([]),
    related: z.array(text).default([]),
    gallery: z.array(z.strictObject({ src: text, title: text, caption: text, wide: z.boolean().default(false) })).default([]),
  }),
  'research-topics': collection('research-topics', { color: text }),
  'research-projects': collection('research-projects', { topics, status: maybe }),
  'resource-categories': collection('resource-categories', {}),
  resources: collection('resources', { category: text, tagline: maybe, link: text, logo: maybe, logo_wide: z.boolean().default(false) }),
  publications: collection('publications', { date: z.date(), venue: maybe, paperurl: maybe, citation: maybe, research_topics: topics }),
  talks: collection('talks', { date: z.date(), type: maybe, venue: maybe, location: maybe, research_topics: topics }),
  teaching: collection('teaching', { date: z.date(), type: maybe, venue: maybe, location: maybe }),
};
