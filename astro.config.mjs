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
  // 一覧ページの統合（実績・所属/連絡先）で廃止した旧 URL。詳細ページ（/talks/<slug>/ など）は残す。
  // リダイレクト先には base が自動で付かないので、ここで前置する（GitHub Pages のテスト環境は /portfolio/）。
  redirects: {
    '/talks/': `${BASE.replace(/\/$/u, '')}/achievements/#talks`,
    '/publications/': `${BASE.replace(/\/$/u, '')}/achievements/#publications`,
    '/awards/': `${BASE.replace(/\/$/u, '')}/achievements/#awards`,
    '/affiliations/': `${BASE.replace(/\/$/u, '')}/contact/#affiliations`,
    // 日報はブログに統合。各号（/privacy-daily/<date>/）の転送は src/pages/privacy-daily/[slug].astro
    '/privacy-daily/': `${BASE.replace(/\/$/u, '')}/blog/#daily`,
  },
  // /lab/ は改善案の試作置き場。sitemap に載せない（各ページも noindex）。
  integrations: [sitemap({ filter: (page) => !page.includes('/lab/') })],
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
