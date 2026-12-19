import { getCollection } from 'astro:content';
import type { DatePrecision, Topic } from '~/content/config';
import { blogSlug, getPublishedPosts } from '~/lib/blog';
import { publicationTypeLabel, talkTypeLabel, workCategoryLabel } from '~/lib/labels';
import { url } from '~/lib/url';

// 発表・論文・受賞・作成物・記事を 1 つの型にそろえる。
// トピックページや「最近の活動」のように、コレクションをまたいで並べる画面はここだけを見る。
export type ActivityKind = 'talks' | 'publications' | 'awards' | 'works' | 'blog';

export const activityKindLabel: Record<ActivityKind, string> = {
  talks: '発表',
  publications: '論文・寄稿',
  awards: '受賞',
  works: '作成物',
  blog: '記事',
};

export interface Activity {
  kind: ActivityKind;
  id: string;
  date: string;
  precision: DatePrecision;
  title: string;
  badge: string;
  /** 内部の詳細ページ。なければ external を使う */
  href?: string;
  external?: string;
  meta?: string;
  topics: Topic[];
}

export async function getActivities(): Promise<Activity[]> {
  const talks = (await getCollection('talks')).map<Activity>((t) => ({
    kind: 'talks',
    id: t.id,
    date: t.data.date,
    precision: t.data.date_precision,
    title: t.data.title,
    badge: talkTypeLabel[t.data.type],
    href: url(`/talks/${t.id.replace(/\.md$/u, '')}/`),
    meta: t.data.event,
    topics: t.data.topics,
  }));
  const pubs = (await getCollection('publications')).map<Activity>((p) => ({
    kind: 'publications',
    id: p.id,
    date: p.data.date,
    precision: p.data.date_precision,
    title: p.data.title,
    badge: publicationTypeLabel[p.data.type],
    href: url(`/publications/${p.id.replace(/\.md$/u, '')}/`),
    meta: p.data.venue,
    topics: p.data.topics,
  }));
  const awards = (await getCollection('awards')).map<Activity>((a) => ({
    kind: 'awards',
    id: a.id,
    date: a.data.date,
    precision: 'day',
    title: `${a.data.event} ${a.data.title}`,
    badge: '受賞',
    external: a.data.links[0]?.url,
    meta: a.data.organizer,
    topics: a.data.topics,
  }));
  const works = (await getCollection('works')).map<Activity>((w) => ({
    kind: 'works',
    id: w.id,
    date: w.data.updated,
    precision: 'day',
    title: w.data.title,
    badge: workCategoryLabel[w.data.category],
    external: w.data.site_url,
    meta: w.data.summary,
    topics: w.data.topics,
  }));
  const posts = (await getPublishedPosts()).map<Activity>((p) => ({
    kind: 'blog',
    id: p.id,
    date: p.data.date,
    precision: 'day',
    title: p.data.title,
    badge: '記事',
    href: url(`/blog/${blogSlug(p)}/`),
    meta: p.data.description,
    topics: p.data.topics,
  }));
  return [...talks, ...pubs, ...awards, ...works, ...posts].sort((a, b) =>
    b.date.localeCompare(a.date),
  );
}
