import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;

import '../../models/artilce.dart';

class ArticleService {
  static const String _baseUrl =
      'https://en.wikipedia.org/api/rest_v1/page/summary';

  Future<Article> fetchArticle(String title) async {
    final encodedTitle = Uri.encodeComponent(title);
    final url = Uri.parse('$_baseUrl/$encodedTitle');

    final response = await http.get(
      url,
      headers: {'User-Agent': 'Lernedia/1.0 (educational app)'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return Article.fromJson(data);
    }

    throw Exception('Failed to load article: ${response.statusCode}');
  }

  Future<Article> fetchRandomArticle() async {
    final url = Uri.parse(
      'https://en.wikipedia.org/api/rest_v1/page/random/summary',
    );

    final response = await http.get(
      url,
      headers: {'User-Agent': 'Lernedia/1.0 (educational app)'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return Article.fromJson(data);
    }

    throw Exception('Failed to load random article: ${response.statusCode}');
  }

  Future<Article> fetchRandomArticleForTopic(String topic) async {
    final topicSearchTerms = {
      'ai': [
        'artificial intelligence',
        'machine learning',
        'neural network',
        'natural language processing',
        'robotics',
      ],
      'science': [
        'physics',
        'biology',
        'chemistry',
        'astronomy',
        'scientific discoveries',
      ],
      'psychology': [
        'human memory',
        'cognitive psychology',
        'learning',
        'human behavior',
        'neuroscience',
      ],
      'health': [
        'human nutrition',
        'public health',
        'human anatomy',
        'sleep',
        'physical exercise',
      ],
      'history': [
        'ancient civilizations',
        'world history',
        'historical discoveries',
        'ancient Egypt',
        'industrial revolution',
      ],
      'business': [
        'entrepreneurship',
        'business management',
        'marketing',
        'economics',
        'business strategy',
      ],
      'philosophy': [
        'ethics',
        'logic',
        'epistemology',
        'ancient philosophy',
        'philosophy of mind',
      ],
    };

    final normalizedTopic = topic.trim().toLowerCase();
    final searchTerms = topicSearchTerms[normalizedTopic] ?? [topic];

    final random = Random();
    final searchTerm = searchTerms[random.nextInt(searchTerms.length)];

    final url = Uri.https('en.wikipedia.org', '/w/rest.php/v1/search/page', {
      'q': searchTerm,
      'limit': '10',
    });

    final response = await http.get(
      url,
      headers: {'User-Agent': 'Lernedia/1.0 (educational app)'},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final pages = data['pages'] as List<dynamic>? ?? [];

      final suitablePages = pages.where((page) {
        final title = (page['title'] as String? ?? '').toLowerCase();
        final description = page['description'] as String?;

        return description != null &&
            title.isNotEmpty &&
            !title.contains('disambiguation');
      }).toList();

      if (suitablePages.isEmpty) {
        throw Exception('No educational articles found.');
      }

      final randomPage =
          suitablePages[random.nextInt(suitablePages.length)]
              as Map<String, dynamic>;

      return fetchArticle(randomPage['title'] as String);
    }

    throw Exception('Failed to search articles: ${response.statusCode}');
  }

  Future<List<ArticleSection>> fetchArticleSections(String title) async {
    final encodedTitle = Uri.encodeComponent(title.replaceAll(' ', '_'));

    final url = Uri.parse(
      'https://en.wikipedia.org/w/rest.php/v1/page/$encodedTitle/html',
    );

    final response = await http.get(
      url,
      headers: {'User-Agent': 'Lernedia/1.0 (educational app)'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load article content: ${response.statusCode}');
    }

    final document = html_parser.parse(response.body);
    final elements = document.querySelectorAll('h2, h3, p');

    final excludedSections = {
      'references',
      'external links',
      'further reading',
      'see also',
      'notes',
      'bibliography',
      'sources',
      'citations',
    };

    final List<ArticleSection> sections = [];
    String currentHeading = 'Introduction';
    final List<String> paragraphs = [];

    bool skipTopLevelSection = false;
    bool skipCurrentSubsection = false;

    void saveSection() {
      if (paragraphs.isNotEmpty) {
        sections.add(
          ArticleSection(
            heading: currentHeading,
            content: paragraphs.join('\n\n'),
          ),
        );
        paragraphs.clear();
      }
    }

    for (final element in elements) {
      final tag = element.localName;
      final text = element.text
          .replaceAll(RegExp(r'\[edit\]', caseSensitive: false), '')
          .trim();

      if (text.isEmpty) continue;

      if (tag == 'h2') {
        saveSection();
        currentHeading = text;
        skipTopLevelSection = excludedSections.contains(text.toLowerCase());
        skipCurrentSubsection = false;
      } else if (tag == 'h3') {
        saveSection();
        currentHeading = text;
        skipCurrentSubsection =
            skipTopLevelSection ||
            excludedSections.contains(text.toLowerCase());
      } else if (tag == 'p') {
        if (!skipTopLevelSection && !skipCurrentSubsection) {
          paragraphs.add(text);
        }
      }
    }

    saveSection();

    if (sections.isEmpty) {
      throw Exception('No readable article content found.');
    }

    return sections;
  }
}
