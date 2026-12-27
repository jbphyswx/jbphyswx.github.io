import type { APIRoute } from 'astro';
import { siteMap } from '../lib/content';

export const GET: APIRoute = ({ site }) => {
  const urls = siteMap.flatMap((g) => g.pages).map((p) => `<url><loc>${new URL(p.url, site)}</loc></url>`);
  return new Response(
    `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls.join('\n')}\n</urlset>\n`,
  );
};
