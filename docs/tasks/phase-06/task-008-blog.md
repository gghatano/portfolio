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
- [x] プライバシー日報（task-007）と入口を統合：ナビは「ブログ」1 項目にし、`/privacy-daily/` 配下でも「ブログ」を現在地にする。`/blog/` に「記事」と「プライバシー日報（最新 5 号 + アーカイブ・RSS へのリンク）」を並べ、日報詳細のパンくずを ホーム / ブログ / プライバシー日報 にする
- [x] lint / check / build が 0 errors

## 成果物
- `src/content/config.ts`（blog）、`src/lib/blog.ts`
- `src/pages/blog/index.astro`、`src/pages/blog/[...slug].astro`
- `src/components/nav/SiteHeader.astro`、`astro.config.mjs`（shikiConfig）、`src/styles/typography.css`
- `src/content/blog/2026-appi2017-lean.md`
- `experiments/appi2017-lean/`（記事が参照する Lean プロジェクト）

## 設計判断
- **コードブロックの背景はサイトのトークン**: Shiki の背景色（白 / #24292e）は warm な neutrals と合わないので使わず、`--c-bg-elev` に揃えた。Shiki からは文字色だけを取る。
- **日報は入口だけ統合し、データと URL は動かさない**（→ URL と RSS は [task-010](task-010-daily-into-blog.md) で統合に変更）: 公開ワークフロー（`privacy-daily-publish.yml`）が `src/content/privacy-daily/` 以外への変更を拒む設計で、RSS も `/privacy-daily/rss.xml` で配信済み。コレクションや URL を `blog` 側へ寄せると、自動公開と購読者の両方が壊れる。性質（人が書く長文と、自動生成・無確認公開の日報）も違うので、スキーマは分けたまま一覧の入口だけを共有する。
- **記事の年グループは外した**: 見出しを「記事」「プライバシー日報」の 2 区分にしたため、年見出しを足すと h2→h3→h4 と深くなる。記事が増えて年で区切る必要が出たら別タスクで戻す。
- **記事側の RSS は見送り**: 記事が 1 本の段階では需要が読めない。本数が増えたら別タスクで検討する。
