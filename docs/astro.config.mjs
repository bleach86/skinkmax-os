// The docs site: Starlight, published on GitHub Pages under /skinkmax-os
// (.github/workflows/docs.yml). The sidebar lists every page, in order.
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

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
					items: pages('getting-started', ['what-you-need', 'setting-up', 'first-boot', 'network', 'ethernet']),
				},
				{
					label: 'Using Skink Max',
					items: [
						...pages('using', ['basics', 'software', 'settings', 'files', 'desktop']),
						{
							label: 'Games',
							collapsed: true,
							items: [
								{ label: 'All the games', slug: 'using/games' },
								...pages('using/games', [
									'keen-vorticons', 'keen-galaxy', 'keen-6', 'wolfenstein-3d', 'doom',
									'freedoom', 'duke-nukem-3d', 'rise-of-the-triad', 'shadow-warrior',
									'heretic', 'hexen', 'strife', 'tyrian', 'raptor', 'cosmo', 'xargon',
									'jazz-jackrabbit', 'abuse', 'cave-story', 'ur-quan-masters',
									'ultima-iv', 'nethack', 'zork', 'curse-of-war', 'solitaire', 'ace-of-penguins',
									'command-and-conquer', 'red-alert', 'second-reality',
								]),
								{
									label: 'ScummVM',
									collapsed: true,
									items: pages('using/games', [
										'scummvm', 'beneath-a-steel-sky', 'flight-of-the-amazon-queen',
										'lure-of-the-temptress', 'drascula', 'dreamweb', 'nippon-safes',
										'soltys', 'sfinx', 'god-of-thunder',
										'mystery-house',
									]),
								},
							],
						},
						...pages('using', ['sound', 'music', 'controllers', 'troubleshooting']),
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
