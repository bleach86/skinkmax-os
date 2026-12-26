import { defineCollection } from 'astro:content';
import { z } from 'astro/zod';
import { docsLoader } from '@astrojs/starlight/loaders';
import { docsSchema } from '@astrojs/starlight/schema';

// A game's page has its facts in its frontmatter (game:), for its
// infobox (GameInfo.astro) and its card on the games page (GameGrid.astro)
const game = ({ image }) =>
	z.object({
		demo: z.boolean().optional(),
		developer: z.string().optional(),
		publisher: z.string().optional(),
		released: z.string().optional(),
		packages: z.array(z.string()),
		commands: z.array(z.string()).optional(),
		port: z.object({ name: z.string(), url: z.string(), licence: z.string().optional() }),
		comesWith: z.string().optional(),
		screenshot: image().optional(),
		screenshotAlt: z.string().optional(),
	});

export const collections = {
	docs: defineCollection({
		loader: docsLoader(),
		schema: docsSchema({
			extend: (context) => z.object({ game: game(context).optional() }),
		}),
	}),
};
