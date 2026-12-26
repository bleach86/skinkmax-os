// The games, for the sidebar (astro.config.mjs) and the games page
// (src/content/docs/using/games/index.mdx), read from the pages in
// src/content/docs/using/games: every page with game: in its frontmatter,
// sorted by title, "The" ignored. ScummVM's games (port.name "ScummVM")
// and demos (game.demo) are listed apart. A new game needs only its page.
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { parse } from 'yaml';

// from the docs folder, where Astro runs (the page's copy of this file is
// bundled elsewhere)
const dir = join(process.cwd(), 'src/content/docs/using/games');

const pages = readdirSync(dir)
	.filter((f) => /\.mdx?$/.test(f))
	.map((f) => {
		const front = readFileSync(join(dir, f), 'utf8').match(/^---\n([\s\S]*?)\n---/);
		const data = front ? parse(front[1]) : {};
		return { slug: f.replace(/\.mdx?$/, ''), title: data.title, game: data.game };
	})
	.filter((p) => p.game && p.slug !== 'scummvm')
	.sort((a, b) =>
		a.title.replace(/^The /, '').localeCompare(b.title.replace(/^The /, ''), 'en', { numeric: true }),
	);

const scummvm = (p) => p.game.port.name === 'ScummVM';

export const games = pages.filter((p) => !scummvm(p) && !p.game.demo).map((p) => p.slug);
export const scummvmGames = pages.filter(scummvm).map((p) => p.slug);
export const demos = pages.filter((p) => p.game.demo).map((p) => p.slug);
