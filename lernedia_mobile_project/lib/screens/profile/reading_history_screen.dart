import 'package:material_ui/material_ui.dart';

import '../../data/services/reading_history_service.dart';
import '../../models/artilce.dart';
import '../../models/reading_history_entry.dart';
import '../articles/article_reader_screen.dart';

class ReadingHistoryScreen extends StatefulWidget {
  const ReadingHistoryScreen({super.key});

  @override
  State<ReadingHistoryScreen> createState() => _ReadingHistoryScreenState();
}

class _ReadingHistoryScreenState extends State<ReadingHistoryScreen> {
  final ReadingHistoryService _service = ReadingHistoryService();

  late Future<List<ReadingHistoryEntry>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    _historyFuture = _service.getHistory();
  }

  Future<void> _deleteEntry(ReadingHistoryEntry entry) async {
    try {
      await _service.deleteEntry(entry.id);

      if (!mounted) return;

      setState(_loadHistory);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('History entry deleted.')));
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete this entry.')),
      );
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final local = date.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year}';
  }

  String _formatDuration(int seconds) {
    if (seconds < 60) return '$seconds sec';

    final minutes = seconds ~/ 60;

    if (minutes < 60) return '$minutes min';

    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    return '${hours}h ${remainingMinutes}min';
  }

  void _openArticle(ReadingHistoryEntry entry) {
    final article = Article(
      title: entry.title,
      summary: '',
      articleUrl: entry.articleUrl,
      category: entry.category,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ArticleReaderScreen(article: article, category: entry.category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reading History')),
      body: FutureBuilder<List<ReadingHistoryEntry>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 42),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load your reading history.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(_loadHistory);
                      },
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final entries = snapshot.data ?? [];

          if (entries.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.menu_book_outlined, size: 52),
                    SizedBox(height: 16),
                    Text(
                      'No reading history yet.',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Articles you open will appear here.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(_loadHistory);
              await _historyFuture;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: const CircleAvatar(
                      child: Icon(Icons.menu_book_outlined),
                    ),
                    title: Text(
                      entry.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.category),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatDate(entry.readAt)} · '
                            '${_formatDuration(entry.durationSeconds)}',
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: entry.progress / 100),
                          const SizedBox(height: 4),
                          Text('${entry.progress}% completed'),
                        ],
                      ),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'delete') {
                          _deleteEntry(entry);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                    onTap: () => _openArticle(entry),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
