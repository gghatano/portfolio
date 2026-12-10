import type { CollectionEntry } from 'astro:content';
import type { PrivacyDailyCategory } from '~/content/config';

/**
 * 休刊スイッチ。true にすると各ページに休刊中の告知を出し、定期実行の Claude も生成をやめる
 * （編集方針でこの値を確認するよう指示している）。重大な誤りが続いたときの非常停止に使う。
 */
export const PRIVACY_DAILY_SUSPENDED = false;

/** 表示順。空の区分も「特筆なし」として必ず出す */
export const privacyDailyCategories: readonly PrivacyDailyCategory[] = [
  'practice',
  'rule',
  'incident',
];

export const PRIVACY_DAILY_REPO = 'gghatano/portfolio';

export function privacyDailySlug(entry: CollectionEntry<'privacy-daily'>): string {
  return entry.id.replace(/\.md$/u, '');
}

/** 各号の URL パス。ブログに統合したので /blog/daily/ 配下（データの置き場所は src/content/privacy-daily/ のまま） */
export function privacyDailyPath(entry: CollectionEntry<'privacy-daily'>): string {
  return `/blog/daily/${privacyDailySlug(entry)}/`;
}

/** 誤りの報告用 Issue（テンプレートと記事 URL を事前入力） */
export function correctionIssueUrl(date: string, pageUrl: string): string {
  const params = new URLSearchParams({
    template: 'privacy-daily-correction.yml',
    title: `[privacy-daily] ${date} の訂正`,
    article: pageUrl,
  });
  return `https://github.com/${PRIVACY_DAILY_REPO}/issues/new?${params.toString()}`;
}
