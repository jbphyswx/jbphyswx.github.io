import { getCollection } from 'astro:content';
import { plain } from './text';

const byTitle = (a: any, b: any) => a.data.title.localeCompare(b.data.title);
const newestFirst = (a: any, b: any) => b.data.date - a.data.date || a.id.localeCompare(b.id);

export const software = (await getCollection('software')).sort(byTitle);
export const topics = (await getCollection('research-topics')).sort(byTitle);
export const projects = (await getCollection('research-projects')).sort(byTitle);
export const resources = (await getCollection('resources')).sort(byTitle);
export const resourceCategories = (await getCollection('resource-categories')).sort(byTitle);
export const posts = (await getCollection('posts')).sort(newestFirst);
export const publications = (await getCollection('publications')).sort(newestFirst);
export const talks = (await getCollection('talks')).sort(newestFirst);
export const teaching = (await getCollection('teaching')).sort(newestFirst);

/** Publications, talks and teaching share the same list and entry pages. */
export const sections = {
  publications: { title: 'Publications', items: publications },
  talks: { title: 'Talks and presentations', items: talks },
  teaching: { title: 'Teaching', items: teaching },
};

/** Every page of the site, grouped. The sitemap, sitemap.xml and search all read this. */
const group = (title: string, base: string, items: any[]) => ({
  title,
  pages: items.map((e) => ({
    title: e.data.title as string,
    url: `${base}${e.id}/`,
    excerpt: plain(e.data.excerpt),
    text: plain([e.data.tagline, e.data.summary, e.body].filter(Boolean).join('\n\n')),
  })),
});
const page = (title: string, url: string) => ({ title, url, excerpt: '', text: '' });

export const siteMap = [
  {
    title: 'Pages',
    pages: [
      page('Home', '/'), page('Research', '/research/'), page('Software', '/software/'), page('Resources', '/resources/'),
      page('Blog', '/year-archive/'), page('Tags', '/tags/'), page('CV', '/cv/'), page('Publications', '/publications/'),
      page('Talks', '/talks/'), page('Teaching', '/teaching/'), page('Climate snapshot', '/climate-metrics/'),
    ],
  },
  group('Blog posts', '/', posts),
  group('Software', '/software/', software),
  group('Research topics', '/research/topics/', topics),
  group('Research projects', '/research/projects/', projects),
  group('Publications', '/publications/', publications),
  group('Talks', '/talks/', talks),
  group('Teaching', '/teaching/', teaching),
  group('Resources', '/resources/', [...resourceCategories, ...resources]),
].filter((g) => g.pages.length > 0);
