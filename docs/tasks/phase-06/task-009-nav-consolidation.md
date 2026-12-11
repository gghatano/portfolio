# Phase 6 / Task 009: ナビの整理（実績・所属/連絡先の統合）

## ステータス
- 完了 (2026-12-10)

## 背景
受賞・プライバシー日報・ブログが加わり、ヘッダナビが 10 項目になってスマホで 3 段に折り返していた。読み手（P1・P3）が知りたいのは「何をやってきたか」と「どう連絡するか」で、発表と論文と受賞の区別は入口では要らない。

## 受け入れ基準
- [x] ナビを 6 項目にする：ホーム / 作成物 / 経歴 / 実績 / ブログ / 所属・連絡先
- [x] `/achievements/`：発表・論文/寄稿・受賞を 1 本の年表にし、種類で絞り込める（件数つき）。`#talks` `#publications` `#awards` で初期状態を選べ、絞り込み操作で hash も更新する
- [x] `/contact/`：所属一覧（`#affiliations`）と連絡先を 1 ページにする
- [x] 旧一覧 `/talks/` `/publications/` `/awards/` `/affiliations/` は統合先の該当 hash へリダイレクト。`SITE_BASE=/portfolio/` でも正しい先へ飛ぶ
- [x] 詳細ページ（`/talks/<slug>/` `/publications/<slug>/`）の URL は変えず、パンくずを「ホーム / 実績 / …」にする。ナビは配下で「実績」を現在地にする
- [x] ホームの「詳細はこちら」を統合先へ向け直す
- [x] lint / check / build が 0 errors。390px 幅で横スクロールなし

## 成果物
- `src/pages/achievements/index.astro`（新規）、`src/pages/contact/index.astro`
- 削除：`src/pages/{talks,publications,awards,affiliations}/index.astro`
- `astro.config.mjs`（redirects）、`src/components/nav/SiteHeader.astro`、詳細ページ 2 種のパンくず、`src/pages/index.astro`

## 設計判断
- **名前は「実績」**: 発表・論文・寄稿・受賞をまとめて呼べ、P3（主催者・編集者）が探す語に近い。「研究」だと寄稿・LT が収まらず、「アウトプット」は語感が軽い。
- **コレクションは分けたまま、一覧だけ統合**: スキーマ（talkType / publicationType / awards の項目）は性質が違い、入力経路（Issue Form、`/add-*`、bulk-import）も種類ごとに分かれている。統合は表示層だけで行う。
- **詳細ページの URL は残す**: 登壇資料や論文の告知から直接リンクされているため。
- **リダイレクト先に base を前置**: Astro の `redirects` は destination に base を付けないので、`astro.config.mjs` で `SITE_BASE` を前置している。また `url()` は末尾に `/` を足すため、hash 付きリンクは `${url('/achievements/')}#talks` の形で組む。
- **所属を連絡先より先に置く**: ページ名「所属・連絡先」の順に合わせた。連絡先を先に見せたい場合は 2 つの section を入れ替えるだけでよい。
