import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/utils/topic_localizer.dart';
import '../../data/services/article_service.dart';
import '../../data/services/saved_articles_service.dart';
import '../../data/services/reading_history_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/artilce.dart';
import 'widgets/reader_loading_animation.dart';
import '../quiz/quiz_screen.dart';

class ArticleReaderScreen extends StatefulWidget {
  final Article article;
  final String category;

  const ArticleReaderScreen({
    super.key,
    required this.article,
    required this.category,
  });

  @override
  State<ArticleReaderScreen> createState() => _ArticleReaderScreenState();
}

class _ArticleReaderScreenState extends State<ArticleReaderScreen> {
  bool _isBookmarked = false;

  final ArticleService _articleService = ArticleService();
  final SavedArticlesService _savedArticlesService = SavedArticlesService();
  final ReadingHistoryService _readingHistoryService = ReadingHistoryService();

  final ScrollController _scrollController = ScrollController();
  final Stopwatch _readingStopwatch = Stopwatch();

  Future<int?>? _historyEntryFuture;

  List<ArticleSection> _sections = [];
  bool _isLoadingContent = true;
  bool _hasContentError = false;

  int _readingProgress = 0;

  @override
  void initState() {
    super.initState();

    _readingStopwatch.start();

    _loadSections();
    _loadBookmarkStatus();
    _startHistoryRecording();

    _scrollController.addListener(_updateReadingProgress);
  }

  void _startHistoryRecording() {
    _historyEntryFuture = _createHistoryEntry();
  }

  Future<int?> _createHistoryEntry() async {
    try {
      return await _readingHistoryService.startReading(
        title: widget.article.title,
        articleUrl: widget.article.articleUrl,
        category: widget.category,
      );
    } catch (error) {
      debugPrint('Reading history creation failed: $error');
      return null;
    }
  }

  void _updateReadingProgress() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    final maxExtent = position.maxScrollExtent;

    final int progress;

    if (maxExtent <= 0) {
      progress = 0;
    } else {
      progress = ((position.pixels / maxExtent) * 100).round().clamp(0, 100);
    }

    if (progress != _readingProgress) {
      _readingProgress = progress;
    }
  }

  Future<void> _finishReading() async {
    _readingStopwatch.stop();

    try {
      final historyId = await _historyEntryFuture;

      if (historyId == null) return;

      await _readingHistoryService.updateReading(
        historyId: historyId,
        progress: _readingProgress,
        durationSeconds: _readingStopwatch.elapsed.inSeconds,
      );
    } catch (error) {
      debugPrint('Reading history update failed: $error');
    }
  }

  Future<void> _loadSections() async {
    try {
      final sections = await _articleService.fetchArticleSections(
        widget.article.title,
        articleUrl: widget.article.articleUrl,
      );

      if (!mounted) return;

      setState(() {
        _sections = sections;
        _isLoadingContent = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _hasContentError = true;
        _isLoadingContent = false;
      });
    }
  }

  Future<void> _loadBookmarkStatus() async {
    try {
      final isSaved = await _savedArticlesService.isArticleSaved(
        widget.article.title,
      );

      if (!mounted) return;

      setState(() {
        _isBookmarked = isSaved;
      });
    } catch (error) {
      debugPrint('Could not load bookmark status: $error');
    }
  }

  Future<void> _toggleBookmark() async {
    try {
      if (_isBookmarked) {
        await _savedArticlesService.removeArticle(widget.article.title);
      } else {
        await _savedArticlesService.saveArticle(
          widget.article,
          category: widget.category,
        );
      }

      if (!mounted) return;

      setState(() {
        _isBookmarked = !_isBookmarked;
      });
    } catch (error) {
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.couldNotUpdateBookmark)),
      );
    }
  }

  void _openQuiz() {
    final l10n = AppLocalizations.of(context)!;
    final articleContent = _sections
        .map((section) => '${section.heading}\n${section.content}')
        .join('\n\n');

    if (articleContent.trim().length < 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.notEnoughContentForQuiz),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          topic: widget.category,
          articleTitle: widget.article.title,
          articleContent: articleContent,
          screenTitle: l10n.topicQuizTitle(
            localizeTopic(widget.category, l10n),
          ),
          lessonSubtitle: widget.article.title,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateReadingProgress);
    _scrollController.dispose();

    unawaited(_finishReading());

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back),
                        ),
                        Expanded(
                          child: Text(
                            l10n.momentOfDiscovery,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        IconButton(
                          onPressed: _toggleBookmark,
                          icon: Icon(
                            _isBookmarked
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: widget.article.imageUrl != null
                          ? Image.network(
                              widget.article.imageUrl!,
                              height: 190,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _imagePlaceholder(colors);
                              },
                            )
                          : _imagePlaceholder(colors),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      localizeTopic(widget.category, l10n).toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.article.title,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    if (_isLoadingContent)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: ReaderLoadingAnimation(),
                        ),
                      )
                    else if (_hasContentError)
                      Center(
                        child: Column(
                          children: [
                            Text(l10n.couldNotLoadFullArticle),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _isLoadingContent = true;
                                  _hasContentError = false;
                                });
                                _loadSections();
                              },
                              child: Text(l10n.tryAgain),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._sections.map(
                        (section) => Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                section.heading,
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                section.content,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.7,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoadingContent || _hasContentError
                      ? null
                      : _openQuiz,
                  child: Text(l10n.takeAQuiz),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder(ColorScheme colors) {
    return Container(
      height: 190,
      width: double.infinity,
      color: colors.surfaceContainerHighest,
      child: Icon(Icons.image_outlined, size: 42, color: colors.secondary),
    );
  }
}