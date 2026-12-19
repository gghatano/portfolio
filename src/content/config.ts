import { defineCollection, reference, z } from 'astro:content';

const yearMonth = z.string().regex(/^\d{4}-(0[1-9]|1[0-2])$/u, 'period は YYYY-MM 形式');
const yearMonthOrPresent = z.union([yearMonth, z.literal('present')]);

// YAML frontmatter は YYYY-MM-DD を Date に自動変換するため、文字列に正規化してから検証する。
const isoDate = z
  .union([z.string(), z.date()])
  .transform((v) => (v instanceof Date ? v.toISOString().slice(0, 10) : v))
  .pipe(z.string().regex(/^\d{4}-\d{2}-\d{2}$/u, 'date は YYYY-MM-DD 形式'));

// 横断トピック。コレクション（発表・論文・作成物・記事・受賞）をまたいで同じテーマを束ねる統制語彙。
// AI がコンテンツを生成するとき、自由タグではなくこの enum から選ばせることで表記揺れを型で防ぐ。
// 語を増やすときは src/lib/topics.ts の説明文も同時に足す（Record 型で漏れに気付ける）。
const topic = z.enum([
  'anonymization',
  'synthetic',
  'dp',
  'reidentification',
  'pwscup',
  'healthcare',
  'policy',
  'sports',
]);
const topics = z.array(topic).default([]);

/** 日付の精度。年しか分からない論文を `2021.01.01` と表示しないために持つ */
const datePrecision = z.enum(['day', 'month', 'year']).default('day');

const linkSchema = z.object({
  label: z.string().min(1),
  url: z.string().url(),
  rel: z.string().optional(),
});

const profile = defineCollection({
  type: 'data',
  schema: z.object({
    name_ja: z.string().min(1),
    name_en: z.string().optional(),
    tagline: z.string().min(1),
    bio_md: z.string().min(1),
    avatar: z.string().optional(),
    links: z.array(linkSchema).default([]),
    /** トップの「作成物のピックアップ」に出す works のエントリ（ファイル名から .json を除いたもの） */
    pickup: reference('works').optional(),
  }),
});

const career = defineCollection({
  type: 'data',
  schema: z.object({
    period_start: yearMonth,
    period_end: yearMonthOrPresent.optional(),
    organization: z.string().min(1),
    role: z.string().min(1),
    location: z.string().optional(),
    summary: z.string().optional(),
    highlights: z.array(z.string()).optional(),
    /** 組織や案件の関連 URL（任意） */
    url: z.string().url().optional(),
  }),
});

const talkType = z.enum(['keynote', 'invited', 'oral', 'poster', 'lt', 'panel']);

const talks = defineCollection({
  type: 'content',
  schema: z.object({
    date: isoDate,
    title: z.string().min(1),
    event: z.string().min(1),
    location: z.string().optional(),
    type: talkType,
    language: z.enum(['ja', 'en']),
    slides_url: z.string().url().optional(),
    video_url: z.string().url().optional(),
    /** イベントページなどスライド/動画以外の関連 URL（任意） */
    url: z.string().url().optional(),
    topics,
    date_precision: datePrecision,
  }),
});

const publicationType = z.enum([
  'journal',
  'conference',
  'book',
  'chapter',
  'preprint',
  'magazine',
]);

const publications = defineCollection({
  type: 'content',
  schema: z.object({
    date: isoDate,
    title: z.string().min(1),
    authors: z.array(z.string().min(1)).min(1),
    venue: z.string().min(1),
    type: publicationType,
    doi: z.string().optional(),
    pdf_url: z.string().url().optional(),
    links: z.array(linkSchema).optional(),
    /** 論文・寄稿の掲載ページなどの関連 URL（任意） */
    url: z.string().url().optional(),
    topics,
    date_precision: datePrecision,
  }),
});

const affiliations = defineCollection({
  type: 'data',
  schema: z.object({
    period_start: yearMonth,
    period_end: yearMonthOrPresent.optional(),
    organization: z.string().min(1),
    role: z.string().optional(),
    summary: z.string().optional(),
    url: z.string().url().optional(),
  }),
});

// 受賞・表彰。コンテストの入賞なども含む。一次情報（プレスリリースや主催者発表）を links に置く。
const awards = defineCollection({
  type: 'data',
  schema: z.object({
    /** 表彰日（結果発表日）。YYYY-MM-DD */
    date: isoDate,
    /** 賞・順位（例: 総合第2位） */
    title: z.string().min(1),
    /** 大会・賞の名称（例: PWS Cup 2026） */
    event: z.string().min(1),
    organizer: z.string().optional(),
    summary: z.string().optional(),
    links: z.array(linkSchema).default([]),
    topics,
  }),
});

// 作成物（リポジトリ）。公開ページが生きているものだけを 1 件 1 ファイルで持ち、
// /works/ にカードとして並べる。API 由来のフィールド（language / updated / stars）は
// `pnpm sync:works` で洗い替えるので、手で書き換えても次回同期で上書きされる。
const workCategory = z.enum(['privacy', 'synthetic', 'analysis', 'app', 'site']);

const works = defineCollection({
  type: 'data',
  schema: z.object({
    /** GitHub のリポジトリ識別子。`owner/name` 形式 */
    repo: z.string().regex(/^[\w.-]+\/[\w.-]+$/u, 'repo は owner/name 形式'),
    title: z.string().min(1),
    summary: z.string().min(1),
    /** 公開ページの URL（GitHub Pages とは限らない） */
    site_url: z.string().url(),
    category: workCategory,
    /** GitHub の primary language（同期で更新） */
    language: z.string().optional(),
    /** リポジトリの最終更新日（同期で更新） */
    updated: isoDate,
    /** star 数（同期で更新） */
    stars: z.number().int().nonnegative().default(0),
    /**
     * ピックアップ。値を持つものが更新日より先に、昇順で並ぶ。
     * 省略したものは最終更新の新しい順。
     */
    priority: z.number().int().optional(),
    /** 公開ページが認証を要求するか。`auth` は Cloudflare Access などで保護されているもの */
    access: z.enum(['public', 'auth']).default('public'),
    /** リポジトリが private か（同期で更新）。true のとき GitHub リンクは出さない */
    repo_private: z.boolean().default(false),
    topics,
  }),
});

// ブログ。長文の記事を Markdown で書く。draft: true のものはビルドに含めない。
const blog = defineCollection({
  type: 'content',
  schema: z.object({
    date: isoDate,
    /** 内容を改めたときの日付（任意） */
    updated: isoDate.optional(),
    title: z.string().min(1),
    /** 一覧と meta description に使う 1〜2 文の要約 */
    description: z.string().min(1),
    tags: z.array(z.string().min(1)).default([]),
    draft: z.boolean().default(false),
    topics,
  }),
});

// プライバシー日報。1 日 1 ファイル（`YYYY-MM-DD.md`）。定期実行の Claude が生成し、
// 人の確認なしで公開される。誤りを公開させないための制約はできるだけここで型として強制する
// （出典 URL の必須化など）。スキーマ違反はビルドを落とし、公開ワークフローが止まる。
// 編集方針は docs/privacy-daily/editorial-policy.md。
const privacyDailyCategory = z.enum(['practice', 'rule', 'incident']);
const privacyDailyRegion = z.enum(['jp', 'eu', 'uk', 'us', 'global', 'other']);
/** 読者（プライバシーワークショップ）の 3 つの観点。技術・法・社会実装 */
const privacyDailyLens = z.enum(['tech', 'law', 'society']);

const privacyDailyItem = z.object({
  category: privacyDailyCategory,
  title: z.string().min(1),
  region: privacyDailyRegion,
  /** 事実の要約。引用ではなく自分の言葉で 2〜4 文 */
  summary: z.string().min(1),
  /** 研究との接点。どの技術・論点に当たるかを 1 文 */
  research_note: z.string().min(1),
  /** research_note がどの観点の話か。複数可 */
  lenses: z.array(privacyDailyLens).min(1),
  /** 一次情報を先頭に置く。最低 1 件 */
  sources: z.array(linkSchema).min(1),
  /** `official`: 当事者・当局の公式発表あり。`press`: 報道のみ（incident では企業名を伏せる） */
  basis: z.enum(['official', 'press']),
  /** 重大な誤りで取り下げた項目。本文は出さず、取り下げた旨だけ表示する */
  withdrawn: z.boolean().default(false),
});

const privacyDaily = defineCollection({
  type: 'content',
  schema: z.object({
    date: isoDate,
    title: z.string().min(1),
    /** その日のひとこと（一覧と OG description に使う） */
    lead: z.string().min(1),
    items: z.array(privacyDailyItem).default([]),
    /** 訂正履歴。記事を黙って書き換えず、ここに追記する */
    corrections: z.array(z.object({ date: isoDate, note: z.string().min(1) })).default([]),
  }),
});

export const collections = {
  profile,
  career,
  talks,
  publications,
  affiliations,
  awards,
  works,
  blog,
  'privacy-daily': privacyDaily,
};

export type PrivacyDailyCategory = z.infer<typeof privacyDailyCategory>;
export type PrivacyDailyRegion = z.infer<typeof privacyDailyRegion>;
export type PrivacyDailyLens = z.infer<typeof privacyDailyLens>;

export type Topic = z.infer<typeof topic>;
export type DatePrecision = z.infer<typeof datePrecision>;
export type TalkType = z.infer<typeof talkType>;
export type PublicationType = z.infer<typeof publicationType>;
export type WorkCategory = z.infer<typeof workCategory>;
