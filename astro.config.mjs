import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

// 既定値は本番（Cloudflare Workers）。テスト環境の GitHub Pages は deploy.yml で上書きする。
const SITE = process.env.SITE_URL ?? 'https://portfolio.gghatano.com';
const BASE = process.env.SITE_BASE ?? '/';

export default defineConfig({
  site: SITE,
  base: BASE,
  trailingSlash: 'always',
  build: {
    format: 'directory',
  },
  integrations: [sitemap()],
  markdown: {
    // ライト/ダーク両対応。色の切替は src/styles/typography.css で行う。
    shikiConfig: {
      themes: { light: 'github-light', dark: 'github-dark' },
      defaultColor: false,
    },
  },
  vite: {
    resolve: {
      alias: {
        '~': new URL('./src', import.meta.url).pathname,
      },
    },
  },
});
