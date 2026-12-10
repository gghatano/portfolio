# Phase 6 / Task 008: blog コレクションと最初の記事

## ステータス
- 完了 (2026-12-10)

## 背景
要件定義 1.3 ではブログをノンゴールとし、必要になったら別サブドメインか別リポジトリで拡張する方針だった。2017年個人情報保護法を Lean で形式化した実験（`experiments/appi2017-lean/`）について、発表や論文の形にならない長文を書く場所が必要になった。別リポジトリに切り出すより、作成物・発表と同じ導線に置くほうが読み手（P1）に届くと判断し、本リポジトリ内に追加した。

## 受け入れ基準
- [x] `blog` コレクション（`date` / `updated?` / `title` / `description` / `tags` / `draft`）を `config.ts` に追加
- [x] `/blog/` 一覧（年ごと）と `/blog/<slug>/` 詳細を実装。詳細は `BlogPosting` の JSON-LD を出す
- [x] `draft: true` は本番ビルドから除外し、dev では「下書き」バッジ付きで表示
- [x] ヘッダナビに「ブログ」を追加
- [x] コードブロックを Shiki のデュアルテーマにし、ライト/ダーク/`data-theme` 上書きの 3 経路で色が切り替わる
- [x] 長文用の本文スタイル（見出し・リスト・表・コード）を詳細ページに用意。390px 幅で横スクロールが出ない
- [x] 最初の記事 `2026-appi2017-lean.md` を `draft: true` で追加
- [x] lint / check / build が 0 errors

## 成果物
- `src/content/config.ts`（blog）、`src/lib/blog.ts`
- `src/pages/blog/index.astro`、`src/pages/blog/[...slug].astro`
- `src/components/nav/SiteHeader.astro`、`astro.config.mjs`（shikiConfig）、`src/styles/typography.css`
- `src/content/blog/2026-appi2017-lean.md`
- `experiments/appi2017-lean/`（記事が参照する Lean プロジェクト）

## 設計判断
- **コードブロックの背景はサイトのトークン**: Shiki の背景色（白 / #24292e）は warm な neutrals と合わないので使わず、`--c-bg-elev` に揃えた。Shiki からは文字色だけを取る。
- **RSS は見送り**: 記事が 1 本の段階では需要が読めない。本数が増えたら別タスクで検討する。
