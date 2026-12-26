---
title: "These docs"
---

These pages are Markdown in skinkmax-os's `docs/` folder, built into a
site by [Starlight](https://starlight.astro.build), Astro's
documentation framework.

| Path                        | What it is |
| --------------------------- | ---------- |
| `docs/src/content/docs/`    | the pages, a folder per section; `index.mdx` is the front page |
| `docs/astro.config.mjs`     | the site's settings, and the sidebar: every page but the games must be listed there |
| `docs/src/styles/skinkmax.css` | the colours: Ayu's dark ones |
| `docs/src/components/ThemeProvider.astro` | makes dark the default theme |
| `docs/src/assets/skink.png` | the skink, in the header and on the front page |
| `docs/src/assets/games/` | the games' screenshots |
| `docs/src/content.config.ts` | the facts a game's page can give in its frontmatter, under `game:` |
| `docs/src/components/MarkdownContent.astro` | puts a game page's infobox (`GameInfo.astro`) at its top |
| `docs/src/components/GameGrid.astro` | the games' cards, on the games page and the front page |
| `docs/src/games.mjs` | the games for the sidebar and the games page, from their pages, sorted by title |

Each page starts with its title in frontmatter, not as a `#` heading.
Links between pages are site paths: `/skinkmax-os/using/basics/`, with
`#heading` for a section.

A game's page is in `using/games/`, with its facts under `game:` in its
frontmatter: its packages, commands, port and screenshot (see
`content.config.ts` for the rest). The sidebar and the games page pick it
up, in order of its title; ScummVM's games (port `ScummVM`) and demos
(`demo: true`) get their own sections.

To see them as you write, with Node.js 22.23.4 or later (Astro's
minimum):

```
cd docs
npm install
npm run dev
```

and open the address it prints. `npm run build` writes the site to
`docs/dist/`.

A push to `main` that changes `docs/` builds the site and publishes it
on GitHub Pages (`.github/workflows/docs.yml`).

## Who each part is for

- **Getting started** and **Using Skink Max:** someone with a MiSTer who
  wants to use Skink Max. Steps they can follow, in the order they need
  them, and nothing about how Skink Max works inside.
- **Programming reference:** someone writing code for the hardware
  itself. Each device in the same shape: what it is, its base, interrupt
  and Linux driver, then its registers, bit by bit.
- **Building it:** someone changing Skink Max. What to install, what to
  run, what comes out.

Write what's true of the newest release, not how it came to be: design
history and measurements belong in commit messages.
