import { defineConfig } from 'astro/config'
import icon from 'astro-icon'
import tailwindcss from '@tailwindcss/vite'
import vercel from '@astrojs/vercel'
import svelte from '@astrojs/svelte'

// https://astro.build/config
export default defineConfig({
  output: `server`,
  adapter: vercel({ webAnalytics: { enabled: true } }),
  vite: {
    plugins: [tailwindcss()],
  },
  integrations: [
    icon({ iconDir: `src/svgs` }),
    svelte(),
  ],
  i18n: {
    defaultLocale: `en`,
    locales: [`en`, `pt-br`],
    routing: `manual`,
  },
})
