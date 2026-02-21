import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Новости',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const NewsFeedPage(),
    );
  }
}

// Модель новости
class NewsItem {
  final int id;
  final String title;
  final String content;
  final String author;
  final DateTime date;

  NewsItem({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.date,
  });
}


class NewsData {
  static List<NewsItem> _allNews = List.generate(
    100,
    (index) => NewsItem(
      id: index + 1,
      title: 'Новость ${index + 1}',
      content: 'Это содержимое новости номер ${index + 1}. Здесь может быть любой текст, который описывает новость или пост.',
      author: 'Автор ${(index % 5) + 1}',
      date: DateTime.now().subtract(Duration(days: index % 30)),
    ),
  );

  static List<NewsItem> getAllNews() => _allNews;
}

class NewsFeedPage extends StatefulWidget {
  const NewsFeedPage({super.key});

  @override
  State<NewsFeedPage> createState() => _NewsFeedPageState();
}

class _NewsFeedPageState extends State<NewsFeedPage> {
  final ScrollController _scrollController = ScrollController();
  List<NewsItem> _displayedNews = [];
  bool _isLoading = false;
  int _currentIndex = 0;
  final int _itemsPerPage = 10;

  @override
  void initState() {
    super.initState();
    _loadMoreNews();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreNews();
    }
  }

  void _loadMoreNews() {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      final allNews = NewsData.getAllNews();
      final nextItems = allNews.skip(_currentIndex).take(_itemsPerPage).toList();

      setState(() {
        _displayedNews.addAll(nextItems);
        _currentIndex += nextItems.length;
        _isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Лента новостей'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _displayedNews.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              controller: _scrollController,
              itemCount: _displayedNews.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _displayedNews.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final news = _displayedNews[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          news.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          news.content,
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              news.author,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              '${news.date.day}.${news.date.month}.${news.date.year}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
