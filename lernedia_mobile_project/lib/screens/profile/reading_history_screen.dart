import 'package:material_ui/material_ui.dart';

import '../../core/utils/topic_localizer.dart';
import '../../data/services/reading_history_service.dart';
import '../../l10n/generated/app_localizations.dart';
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
      final l10n = AppLocalizations.of(context)!;

      setState(_loadHistory);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.historyEntryDeleted)));
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.historyDeleteError)),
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

  String _formatDuration(int seconds, AppLocalizations l10n) {
    if (seconds < 60) return l10n.durationSeconds(seconds);

    final minutes = seconds ~/ 60;

    if (minutes < 60) return l10n.durationMinutes(minutes);

    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    return l10n.durationHoursMinutes(hours, remainingMinutes);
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
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.readingHistory)),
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
                    Text(
                      l10n.readingHistoryLoadError,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(_loadHistory);
                      },
                      child: Text(l10n.tryAgain),
                    ),
                  ],
                ),
              ),
            );
          }

          final entries = snapshot.data ?? [];

          if (entries.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.menu_book_outlined, size: 52),
                    const SizedBox(height: 16),
                    Text(
                      l10n.noReadingHistory,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.articlesOpenedAppearHere,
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
                          Text(localizeTopic(entry.category, l10n)),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatDate(entry.readAt)} · '
                            '${_formatDuration(entry.durationSeconds, l10n)}',
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: entry.progress / 100),
                          const SizedBox(height: 4),
                          Text(l10n.percentCompleted(entry.progress)),
                        ],
                      ),
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'delete') {
                          _deleteEntry(entry);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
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