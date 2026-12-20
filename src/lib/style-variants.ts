/** 見た目の改善案（試作）。CSS は src/styles/variants.css、一覧ページは /lab/styles/ */
export const styleVariants = [
  {
    key: 'journal',
    name: '学術誌',
    summary: '明朝の見出しと節番号（§）、左に見出し・右に本文の非対称組み。藍のアクセント。',
    why: '論文・寄稿が実績の中心なので、学術誌の紙面に寄せて「研究者のサイト」であることを最初の一瞥で伝える。',
  },
  {
    key: 'chronicle',
    name: '年表',
    summary: '大きな年号を欄外に出し、一覧の行間を詰める。ヘッダを上に固定。緑のアクセント。',
    why: '12 年分・60 件超の蓄積そのものを見せる。スクロールしても年とナビを見失わない。',
  },
  {
    key: 'quiet',
    name: '余白',
    summary:
      'バッジやカードの枠を外し、本文 18px と広い余白だけで組む。アクセントは現在地と hover だけ。',
    why: '装飾を減らして文章を主役にする。ブログや日報を読ませる方向に振った案。',
  },
] as const;

export type StyleVariantKey = (typeof styleVariants)[number]['key'];
