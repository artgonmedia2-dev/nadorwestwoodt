import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:nador_mobile/presentation/blocs/news/news_bloc.dart';
import 'package:nador_mobile/presentation/blocs/news/news_event.dart';
import 'package:nador_mobile/presentation/blocs/news/news_state.dart';
import 'package:nador_mobile/core/utils/image_utils.dart';
import 'package:nador_mobile/core/constants/api_constants.dart';

class NewsDetailScreen extends StatefulWidget {
  final int newsId;
  const NewsDetailScreen({super.key, required this.newsId});

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NewsBloc>().add(NewsDetailRequested(widget.newsId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Article'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (GoRouter.of(context).canPop()) {
              context.pop();
            } else {
              context.go('/blogs');
            }
          },
        ),
      ),
      body: BlocBuilder<NewsBloc, NewsState>(
        builder: (context, state) {
          if (state is NewsDetailLoadInProgress || state is NewsInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is NewsDetailLoadFailure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Erreur: ${state.message}'),
                  TextButton(
                    onPressed: () => context.read<NewsBloc>().add(NewsDetailRequested(widget.newsId)),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (state is NewsDetailLoadSuccess) {
            final article = state.news;
            final dateFormat = DateFormat('dd MMMM yyyy', 'fr_FR');
            final String dateStr = article.publishedAt != null ? dateFormat.format(article.publishedAt!) : '';

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (article.imageUrl != null)
                    Image.network(
                      ImageUtils.getFullUrl(article.imageUrl),
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(height: 250, color: Colors.grey[200], child: const Icon(Icons.image, size: 50, color: Colors.grey)),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (article.categoryName != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              article.categoryName!.toUpperCase(),
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Text(
                          article.title,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1.3),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 16,
                              backgroundColor: Color(0xFF4B3621),
                              child: Icon(Icons.person, size: 16, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                article.authorName ?? 'Admin',
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ),
                            if (dateStr.isNotEmpty) ...[
                              const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(dateStr, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text('Temps de lecture: ${article.readingTime} min', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                        const Divider(height: 40),
                        if (article.content != null)
                          HtmlWidget(
                            article.content!,
                            textStyle: const TextStyle(fontSize: 16, height: 1.6),
                          )
                        else
                          const Text('Aucun contenu disponible.'),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
