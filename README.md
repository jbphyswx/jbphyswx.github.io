# jbphyswx.github.io

My personal site, built with [Astro](https://astro.build). No theme: the layout and styles are all in this repo.

## Preview it on your computer

Needs [Node](https://nodejs.org) (`brew install node`).

```bash
npm install
npm run dev
```

Then open http://localhost:4321. It updates as you save.

## Where things are

| To change | Edit |
|---|---|
| Name, links, menus | `src/data/site.yml` |
| Home page text and updates | `src/data/home.yml` |
| CV | `src/data/cv.yml`, `public/files/` for the PDF |
| Blog posts | `src/content/posts/` |
| Software pages | `src/content/software/` |
| Small "More packages" cards | `src/data/software_more.yml` |
| Research topics and projects | `src/content/research-topics/`, `src/content/research-projects/` |
| Publications, talks, teaching | `src/content/publications/`, `talks/`, `teaching/` |
| Resources | `src/content/resources/` |
| Images | `public/images/` (use as `/images/…`) |
| Colours, spacing, fonts | `src/styles/` |
| Page layouts | `src/pages/`, `src/layouts/`, `src/components/` |

To add something, copy a file in the same folder; the file name becomes the address. Files starting with `_` are ignored, so `_example.md` shows the format without being published. The fields each kind of page can have are listed in `src/content.config.ts`.

Math works in any page: `$x$` or `$$x$$` in a sentence, and `$$…$$` on a line of its own for a numbered equation.

## Publishing

Push to `main` and the workflow in `.github/workflows/site.yml` builds and publishes the site. Other branches are built but not published.

Everything installs at its newest version, on purpose: no lockfile, no pinned versions. If an update breaks something, the build fails and the last good version stays online.
