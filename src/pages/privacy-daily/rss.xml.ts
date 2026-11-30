import { getCollection } from 'astro:content';
import type { APIRoute } from 'astro';
import { privacyDailyCategoryLabel } from '~/lib/labels';
import { privacyDailySlug } from '~/lib/privacy-daily';
import { url } from '~/lib/url';

// 依存を増やさないため RSS 2.0 を手で組む。学会メンバーが RSS リーダーで追えるようにする。
const escapeXml = (s: string): string =>
  s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

export const GET: APIRoute = async ({ site }) => {
  const base = site ?? new URL('https://portfolio.gghatano.com');
  const posts = (await getCollection('privacy-daily'))
    .sort((a, b) => b.data.date.localeCompare(a.data.date))
    .slice(0, 30);
  const channelUrl = new URL(url('/privacy-daily/'), base).toString();

  const items = posts
    .map((p) => {
      const link = new URL(url(`/privacy-daily/${privacyDailySlug(p)}/`), base).toString();
      const titles = p.data.items
        .filter((i) => !i.withdrawn)
        .map((i) => `【${privacyDailyCategoryLabel[i.category]}】${i.title}`)
        .join(' / ');
      const description = titles ? `${p.data.lead} ${titles}` : p.data.lead;
      // 日報は JST 朝の公開。日付だけ持っているので JST 07:00 として扱う
      const pubDate = new Date(`${p.data.date}T07:00:00+09:00`).toUTCString();
      return `<item><title>${escapeXml(p.data.title)}</title><link>${link}</link><guid isPermaLink="true">${link}</guid><pubDate>${pubDate}</pubDate><description>${escapeXml(description)}</description></item>`;
    })
    .join('');

  const xml = `<?xml version="1.0" encoding="UTF-8"?><rss version="2.0"><channel><title>プライバシー日報</title><link>${channelUrl}</link><description>プライバシー保護の実装・事例、ルール・規則、インシデントを毎朝まとめる日報</description><language>ja</language>${items}</channel></rss>`;

  return new Response(xml, {
    headers: { 'Content-Type': 'application/rss+xml; charset=utf-8' },
  });
};
