import { defineConfig } from 'astro/config';
import { satteri } from '@astrojs/markdown-satteri';
import { math } from './src/lib/math.mjs';

export default defineConfig({
  site: 'https://jbphyswx.github.io',
  compressHTML: true,
  devToolbar: { enabled: false },
  redirects: { '/about': '/', '/resume': '/cv/' },
  markdown: {
    processor: satteri({ features: { math: true }, mdastPlugins: [math] }),
    shikiConfig: { theme: 'material-theme' },
  },
});
