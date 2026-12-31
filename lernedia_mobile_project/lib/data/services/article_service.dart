import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/artilce.dart';

class ArticleService {
  static const String _languageKey = 'app_language';
  static const Set<String> _supportedLanguages = {'en', 'fr', 'ar'};

  Future<String> _resolveLanguageCode([String? languageCode]) async {
    if (languageCode != null && _supportedLanguages.contains(languageCode)) {
      return languageCode;
    }

    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = preferences.getString(_languageKey);
      if (saved != null && _supportedLanguages.contains(saved)) {
        return saved;
      }
    } catch (_) {
      // Fallback to English if preferences are unavailable.
    }

    return 'en';
  }

  String? _languageFromArticleUrl(String? articleUrl) {
    if (articleUrl == null || articleUrl.isEmpty) return null;
    final host = Uri.tryParse(articleUrl)?.host.toLowerCase();
    if (host == null) return null;

    for (final lang in _supportedLanguages) {
      if (host.startsWith('$lang.wikipedia.org')) {
        return lang;
      }
    }
    return null;
  }

  Future<Article> fetchArticle(String title, {String? languageCode}) async {
    final lang = await _resolveLanguageCode(languageCode);
    final encodedTitle = Uri.encodeComponent(title);
    final url = Uri.parse(
      'https://$lang.wikipedia.org/api/rest_v1/page/summary/$encodedTitle',
    );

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

  Future<Article> fetchRandomArticle({String? languageCode}) async {
    final lang = await _resolveLanguageCode(languageCode);
    final url = Uri.parse(
      'https://$lang.wikipedia.org/api/rest_v1/page/random/summary',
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

  Future<Article> fetchRandomArticleForTopic(
    String topic, {
    String? languageCode,
  }) async {
    final lang = await _resolveLanguageCode(languageCode);

    const topicSearchTermsByLang = {
      'en': {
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
      },
      'fr': {
        'ai': [
          'intelligence artificielle',
          'apprentissage automatique',
          'réseau de neurones artificiels',
          'traitement automatique du langage naturel',
          'robotique',
        ],
        'science': [
          'physique',
          'biologie',
          'chimie',
          'astronomie',
          'découverte scientifique',
        ],
        'psychology': [
          'mémoire humaine',
          'psychologie cognitive',
          'apprentissage',
          'comportement humain',
          'neurosciences',
        ],
        'health': [
          'nutrition humaine',
          'santé publique',
          'anatomie humaine',
          'sommeil',
          'activité physique',
        ],
        'history': [
          'civilisations antiques',
          'histoire mondiale',
          'Égypte antique',
          'révolution industrielle',
          'Renaissance',
        ],
        'business': [
          'entrepreneuriat',
          'gestion des entreprises',
          'marketing',
          'économie',
          'stratégie d\'entreprise',
        ],
        'philosophy': [
          'éthique',
          'logique',
          'épistémologie',
          'philosophie antique',
          'philosophie de l\'esprit',
        ],
      },
      'ar': {
        'ai': [
          'ذكاء اصطناعي',
          'تعلم الآلة',
          'شبكة عصبونية اصطناعية',
          'معالجة اللغة الطبيعية',
          'روبوتات',
        ],
        'science': [
          'فيزياء',
          'علم الأحياء',
          'كيمياء',
          'علم الفلك',
          'اكتشافات علمية',
        ],
        'psychology': [
          'ذاكرة الإنسان',
          'علم النفس المعرفي',
          'التعلم',
          'سلوك الإنسان',
          'علم الأعصاب',
        ],
        'health': [
          'تغذية الإنسان',
          'صحة عامة',
          'تشريح الإنسان',
          'النوم',
          'تمارين رياضية',
        ],
        'history': [
          'حضارات قديمة',
          'تاريخ العالم',
          'مصر القديمة',
          'الثورة الصناعية',
          'العصر الذهبي للإسلام',
        ],
        'business': [
          'ريادة الأعمال',
          'إدارة الأعمال',
          'تسويق',
          'علم الاقتصاد',
          'استراتيجية الأعمال',
        ],
        'philosophy': [
          'علم الأخلاق',
          'منطق',
          'نظرية المعرفة',
          'فلسفة قديمة',
          'فلسفة العقل',
        ],
      },
    };

    final normalizedTopic = topic.trim().toLowerCase();
    final topicSearchTerms =
        topicSearchTermsByLang[lang] ?? topicSearchTermsByLang['en']!;
    final searchTerms = topicSearchTerms[normalizedTopic] ?? [topic];

    final random = Random();
    final searchTerm = searchTerms[random.nextInt(searchTerms.length)];

    final url = Uri.https('$lang.wikipedia.org', '/w/rest.php/v1/search/page', {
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

      bool isDisambiguation(String title) =>
          title.contains('disambiguation') ||
          title.contains('homonymie') ||
          title.contains('توضيح');

      var suitablePages = pages.where((page) {
        final title = (page['title'] as String? ?? '').toLowerCase();
        final description = page['description'] as String?;

        return description != null &&
            title.isNotEmpty &&
            !isDisambiguation(title);
      }).toList();

      if (suitablePages.isEmpty) {
        suitablePages = pages.where((page) {
          final title = (page['title'] as String? ?? '').toLowerCase();
          return title.isNotEmpty && !isDisambiguation(title);
        }).toList();
      }

      if (suitablePages.isEmpty) {
        throw Exception('No educational articles found.');
      }

      final randomPage =
          suitablePages[random.nextInt(suitablePages.length)]
              as Map<String, dynamic>;

      return fetchArticle(
        randomPage['title'] as String,
        languageCode: lang,
      );
    }

    throw Exception('Failed to search articles: ${response.statusCode}');
  }

  Future<List<ArticleSection>> fetchArticleSections(
    String title, {
    String? articleUrl,
    String? languageCode,
  }) async {
    final lang =
        _languageFromArticleUrl(articleUrl) ??
        await _resolveLanguageCode(languageCode);
    final encodedTitle = Uri.encodeComponent(title.replaceAll(' ', '_'));

    final url = Uri.parse(
      'https://$lang.wikipedia.org/w/rest.php/v1/page/$encodedTitle/html',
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
      'références',
      'notes et références',
      'liens externes',
      'voir aussi',
      'bibliographie',
      'annexes',
      'articles connexes',
      'مراجع',
      'المراجع',
      'وصلات خارجية',
      'روابط خارجية',
      'انظر أيضًا',
      'انظر أيضا',
      'مصادر',
      'المصادر',
      'هوامش',
      'قراءة إضافية',
    };

    final List<ArticleSection> sections = [];
    String currentHeading = lang == 'ar' ? 'مقدمة' : 'Introduction';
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