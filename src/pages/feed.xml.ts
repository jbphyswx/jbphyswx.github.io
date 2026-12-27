import type { APIRoute } from 'astro';
import { posts } from '../lib/content';
import { site as info } from '../lib/data';
import { plain } from '../lib/text';

const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');

export const GET: APIRoute = ({ site }) => {
  const items = posts.map(({ id, data }) => {
    const url = new URL(`/${id}/`, site);
    return `<item><title>${esc(data.title)}</title><link>${url}</link><guid>${url}</guid><pubDate>${data.date.toUTCString()}</pubDate><description>${esc(plain(data.excerpt))}</description></item>`;
  });
  return new Response(
    `<?xml version="1.0" encoding="UTF-8"?>\n<rss version="2.0"><channel><title>${esc(info.title)}</title><link>${site}</link><description>${esc(info.description)}</description>\n${items.join('\n')}\n</channel></rss>\n`,
  );
};
