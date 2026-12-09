export interface NewsreaderStaticData {
  name: string;
  articles: Record<string, NewsreaderArticle>;
  publishers: Record<string, PublisherData>;
  reports: string;
}

export interface NewsreaderArticle {
  id: string;
  headline?: string;
  subtitle?: string;
  publisherID: string;
  author?: string;
  date: string;
  body: string;
  censored_by?: string;
}

export interface PublisherData {
  name: string;
  body?: string;
}
