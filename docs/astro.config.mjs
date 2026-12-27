// The docs site: Starlight, published on GitHub Pages under /skinkmax-os
// (.github/workflows/docs.yml). The sidebar lists every page, in order;
// the games come from their pages (src/games.mjs).
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import { games, scummvmGames, demos } from './src/games.mjs';

const pages = (dir, names) => names.map((n) => `${dir}/${n}`);

export default defineConfig({
	site: 'https://bleach86.github.io',
	base: '/skinkmax-os',
	integrations: [
		starlight({
			title: 'Skink Max',
			description: 'A RISC-V computer for the MiSTer FPGA, running Linux',
			logo: { src: './src/assets/skink.png' },
			favicon: '/favicon.png',
			social: [
				{ icon: 'github', label: 'GitHub', href: 'https://github.com/bleach86/skinkmax-os' },
			],
			customCss: ['./src/styles/skinkmax.css'],
			components: {
				ThemeProvider: './src/components/ThemeProvider.astro',
				MarkdownContent: './src/components/MarkdownContent.astro',
			},
			expressiveCode: { themes: ['ayu-dark', 'github-light'] },
			lastUpdated: false,
			pagination: true,
			sidebar: [
				{
					label: 'Getting started',
					items: pages('getting-started', ['what-you-need', 'setting-up', 'first-boot', 'network', 'first-hour', 'ethernet']),
				},
				{
					label: 'Using Skink Max',
					items: [
						...pages('using', ['basics', 'software', 'settings', 'core-menu', 'files', 'ssh', 'backup', 'desktop']),
						{
							label: 'Games',
							collapsed: true,
							items: [
								{ label: 'All the games', slug: 'using/games' },
								...pages('using/games', [...games, ...demos]),
								{
									label: 'ScummVM',
									collapsed: true,
									items: pages('using/games', ['scummvm', ...scummvmGames]),
								},
							],
						},
						...pages('using', ['sound', 'music', 'controllers', 'programming', 'troubleshooting']),
					],
				},
				{
					label: 'Programming reference',
					collapsed: true,
					items: pages('reference', [
						'machine', 'address-map', 'booting', 'video', 'card', 'input', 'sound',
						'sound-blaster', 'opl3', 'gus',
						'clock', 'random', 'serial', 'mailbox', 'counters', 'libskinkmax',
					]),
				},
				{
					label: 'Building it',
					collapsed: true,
					items: pages('building', ['core', 'boot-loader', 'packages', 'card-image', 'docs']),
				},
			],
		}),
	],
});
