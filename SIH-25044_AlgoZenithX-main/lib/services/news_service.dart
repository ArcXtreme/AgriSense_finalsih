import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:dart_rss/dart_rss.dart';

class NewsArticle {
  final String title;
  final String link;
  final String? description;
  final DateTime? publishedAt;
  final String source;

  NewsArticle({
    required this.title,
    required this.link,
    required this.source,
    this.description,
    this.publishedAt,
  });
}

class NewsService {
  static final List<_FeedSource> _feeds = [
    _FeedSource(
      name: "Krishi Jagran (English)",
      url: "https://krishijagran.com/feeds/rss/",
    ),
    _FeedSource(
      name: "Krishi Jagran (Hindi)",
      url: "https://hindi.krishijagran.com/feeds/rss",
    ),
    _FeedSource(
      name: "The Hindu (Agri)",
      url: "https://www.thehindu.com/sci-tech/agriculture/feeder/default.rss",
    ),
  ];

  final DateFormat _dateFormat = DateFormat('EEE, MMM d, yyyy');

  Future<List<NewsArticle>> fetchArticles({int maxPerFeed = 5}) async {
    final List<NewsArticle> articles = [];

    for (final feed in _feeds) {
      try {
        final response = await http.get(Uri.parse(feed.url));
        if (response.statusCode != 200) continue;

        final rssFeed = RssFeed.parse(response.body);
        final items = rssFeed.items.take(maxPerFeed);

        for (final item in items) {
          final published = item.pubDate != null
              ? DateTime.tryParse(item.pubDate!)
              : null;
          articles.add(
            NewsArticle(
              title: item.title ?? "No title",
              link: item.link ?? "",
              description: item.description,
              publishedAt: published,
              source: feed.name,
            ),
          );
        }
      } catch (_) {
        // Ignore individual feed errors to keep UI resilient
        continue;
      }
    }

    articles.sort((a, b) {
      final aDate = a.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.publishedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    return articles;
  }

  String formatDate(DateTime? date) {
    if (date == null) return "Recent";
    return _dateFormat.format(date.toLocal());
  }
}

class _FeedSource {
  final String name;
  final String url;

  const _FeedSource({
    required this.name,
    required this.url,
  });
}
