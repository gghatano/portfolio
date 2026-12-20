import type { DatePrecision, Topic } from '~/content/config';

/** 横断トピックの表示名と、トピックページ冒頭に出す 1〜2 文の説明。 */
export const topicInfo: Record<Topic, { label: string; lead: string }> = {
  anonymization: {
    label: '匿名加工・仮名加工',
    lead: '個人情報保護法の匿名加工情報・仮名加工情報を、加工手法と安全性評価の両面から扱ってきた。',
  },
  synthetic: {
    label: '合成データ',
    lead: '元データの統計的性質を保ったまま個人を含まないデータを作る技術。現在の主な研究テーマ。',
  },
  dp: {
    label: '差分プライバシー',
    lead: '数理的にプライバシー保証を与える枠組み。合成データ生成や集計公開での実装・監査を扱う。',
  },
  reidentification: {
    label: '再識別・攻撃評価',
    lead: '加工したデータから個人を特定できてしまうか。攻撃側から安全性を測る取り組み。',
  },
  pwscup: {
    label: 'PWS Cup',
    lead: '匿名化と再識別を競うコンテスト。運営委員として設計に関わり、参加者としても入賞している。',
  },
  healthcare: {
    label: 'ヘルスケア',
    lead: '医療・健康データの利活用。プライバシー保護技術の適用先として最も多く関わってきた領域。',
  },
  policy: {
    label: '制度・社会実装',
    lead: '法制度、コンソーシアム、事例紹介など、技術を社会で使える形にするための活動。',
  },
  sports: {
    label: 'スポーツ分析',
    lead: '野球・バスケットボールのデータを使った個人的な分析とツール。',
  },
};

/** 研究テーマとして前に出すトピック（ホームの「取り組み」に並ぶ順） */
export const researchTopics: readonly Topic[] = [
  'synthetic',
  'anonymization',
  'reidentification',
  'dp',
  'healthcare',
  'policy',
];

/** 精度に応じて日付を表示する。year なら `2021`、month なら `2021.04` */
export function formatDateWithPrecision(value: string, precision: DatePrecision = 'day'): string {
  if (precision === 'year') return value.slice(0, 4);
  if (precision === 'month') return value.slice(0, 7).replace('-', '.');
  return value.replaceAll('-', '.');
}
