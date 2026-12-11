# Phase 6 / Task 010: プライバシー日報をブログに統合

## ステータス
- 完了 (2026-12-10)

## 背景
task-008 では、RSS 購読者と自動公開の仕組みを壊さないために、日報は入口（ナビと `/blog/` の一区分）だけをブログと共有していた。オーナーから「RSS の購読者はいないので統合してよい」と判断があり、URL・一覧・RSS もブログに寄せる。

## 受け入れ基準
- [x] `/blog/` を記事と日報の 1 本の年表にし、種類（すべて / 記事 / プライバシー日報）で絞り込める。`#posts` `#daily` で初期状態を選べる
- [x] 日報の各号を `/blog/daily/<date>/` で配信し、パンくずを ホーム / ブログ / プライバシー日報 / 日付 にする
- [x] RSS を `/blog/rss.xml` に一本化（記事は下書きを除く）。`/privacy-daily/rss.xml` は廃止
- [x] 旧 URL：`/privacy-daily/` は `/blog/#daily` へ、`/privacy-daily/<date>/` は `/blog/daily/<date>/` へ転送。`SITE_BASE=/portfolio/` でも正しい先へ飛ぶ
- [x] 編集方針の公開先 URL の記述を更新
- [x] lint / check / build が 0 errors

## 成果物
- `src/pages/blog/index.astro`、`src/pages/blog/daily/[slug].astro`（旧 `privacy-daily/[slug].astro` を移動）、`src/pages/blog/rss.xml.ts`（旧 `privacy-daily/rss.xml.ts` を移動）
- `src/pages/privacy-daily/[slug].astro`（転送ページ）、`astro.config.mjs`（`/privacy-daily/` の転送）
- `src/lib/privacy-daily.ts`（`privacyDailyPath`）、`docs/privacy-daily/editorial-policy.md`

## 設計判断
- **データの置き場所とコレクション名は変えない**: 毎朝の定期実行（Claude のスケジュールタスク）のプロンプトが `src/content/privacy-daily/` を直接指定しており、`privacy-daily-publish.yml` も同ディレクトリ以外の変更を取り込まない安全装置になっている。ここを動かすとスケジュールタスクの書き換えとワークフローのガードの変更が要り、得るものは見た目に現れない。統合は URL と表示の層だけで行う。
- **各号の転送はページで出す**: `astro.config.mjs` の `redirects` で動的ルートを転送すると、転送先に `SITE_BASE` を前置できない。`src/pages/privacy-daily/[slug].astro` で `url()` を通した meta refresh を出す。
- **既定の表示は「すべて」**: 日報が毎日増えるので、記事は埋もれやすい。記事を主役にするなら既定を `posts` にするか、記事を上部に固定する（未決）。
