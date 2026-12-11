import { type CollectionEntry, getCollection } from 'astro:content';

export type BlogPost = CollectionEntry<'blog'>;

/** 記事の URL 用 slug（ファイル名から拡張子を除いたもの） */
export function blogSlug(post: BlogPost): string {
  return post.id.replace(/\.md$/u, '');
}

/** 公開する記事を新しい順に返す。`draft: true` は本番ビルドから外し、dev では表示する。 */
export async function getPublishedPosts(): Promise<BlogPost[]> {
  const posts = await getCollection('blog', (p) => import.meta.env.DEV || !p.data.draft);
  return posts.sort((a, b) => b.data.date.localeCompare(a.data.date));
}
