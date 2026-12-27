import { markdownToHtml } from 'satteri';

/** Front-matter Markdown (captions, taglines…) as HTML, without the wrapping <p>. */
export const inline = (md = '') =>
  markdownToHtml(md, { features: { smartPunctuation: true } }).html.trim().replace(/^<p>([\s\S]*)<\/p>$/, '$1');

const entities: Record<string, string> = { '&lt;': '<', '&gt;': '>', '&quot;': '"', '&#39;': "'", '&amp;': '&' };

/** Markdown as plain text, for meta tags, short previews and search. */
export const plain = (md = '') =>
  markdownToHtml(md.replace(/<(style|script)[\s\S]*?<\/\1>/g, ''))
    .html.replace(/<[^>]*>/g, '')
    .replace(/&(lt|gt|quot|#39|amp);/g, (e) => entities[e])
    .replace(/\s+/g, ' ')
    .trim();

export const truncate = (text: string, n: number) => (text.length > n ? text.slice(0, n).trimEnd() + '…' : text);

const format = (options: Intl.DateTimeFormatOptions) => {
  const f = new Intl.DateTimeFormat('en-US', { ...options, timeZone: 'UTC' });
  return (d: Date) => f.format(d);
};
export const longDate = format({ year: 'numeric', month: 'long', day: 'numeric' });
export const shortDate = format({ year: 'numeric', month: 'short', day: 'numeric' });
export const monthYear = format({ year: 'numeric', month: 'short' });
export const isoDate = (d: Date) => d.toISOString().slice(0, 10);
