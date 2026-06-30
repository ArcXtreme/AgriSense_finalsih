import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart' as launcher;

import '../../providers/app_state.dart';
import '../../services/news_service.dart';
import '../../theme/agricultural_colors.dart';
import '../../utils/translations.dart';

class AgriNewsScreen extends StatefulWidget {
  const AgriNewsScreen({super.key});

  @override
  State<AgriNewsScreen> createState() => _AgriNewsScreenState();
}

class _AgriNewsScreenState extends State<AgriNewsScreen> {
  final NewsService _newsService = NewsService();
  late Future<List<NewsArticle>> _newsFuture;

  @override
  void initState() {
    super.initState();
    _newsFuture = _newsService.fetchArticles();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<AppState>(context).languageCode;

    return Scaffold(
      backgroundColor: AgriculturalColors.warmOffWhite,
      appBar: AppBar(
        backgroundColor: AgriculturalColors.deepForestGreen,
        foregroundColor: Colors.white,
        title: Text(
          AppTranslations.get(lang, 'news_screen_title'),
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: FutureBuilder<List<NewsArticle>>(
        future: _newsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Text(
                AppTranslations.get(lang, 'news_screen_loading'),
                style: GoogleFonts.openSans(color: AgriculturalColors.mediumGrey),
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                AppTranslations.get(lang, 'news_screen_error'),
                style: const TextStyle(color: AgriculturalColors.criticalRed),
                textAlign: TextAlign.center,
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                AppTranslations.get(lang, 'news_screen_empty'),
                style: GoogleFonts.openSans(color: AgriculturalColors.mediumGrey),
              ),
            );
          }

          final articles = snapshot.data!;
          final formatter = DateFormat('MMM d, yyyy');

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: articles.length,
            itemBuilder: (context, index) {
              final article = articles[index];
              final dateLabel = article.publishedAt != null
                  ? formatter.format(article.publishedAt!)
                  : AppTranslations.get(lang, 'news_screen_recent');

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  onTap: () async {
                    if (article.link.isNotEmpty) {
                      final uri = Uri.parse(article.link);
                      if (await launcher.canLaunchUrl(uri)) {
                        await launcher.launchUrl(uri);
                      }
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 8,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: AgriculturalColors.leafGreen,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              article.title,
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AgriculturalColors.soilGrey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "${article.source} • $dateLabel",
                              style: GoogleFonts.openSans(
                                color: AgriculturalColors.mediumGrey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (article.description != null)
                              Text(
                                article.description!,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.openSans(
                                  color: AgriculturalColors.soilGrey,
                                ),
                              ),
                            const SizedBox(height: 8),
                            Text(
                              AppTranslations.get(lang, 'news_screen_tap_to_read'),
                              style: GoogleFonts.openSans(
                                color: AgriculturalColors.deepForestGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

