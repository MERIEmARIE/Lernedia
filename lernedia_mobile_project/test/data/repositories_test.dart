import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:lernedia_mobile_project/data/databases/app_database.dart';
import 'package:lernedia_mobile_project/data/repositories/sqlite_topic_repository.dart';
import 'package:lernedia_mobile_project/data/repositories/sqlite_saved_article_repository.dart';
import 'package:lernedia_mobile_project/data/repositories/sqlite_reading_history_repository.dart';
import 'package:lernedia_mobile_project/data/repositories/sqlite_quiz_attempt_repository.dart';
import 'package:lernedia_mobile_project/data/repositories/sqlite_sync_queue_repository.dart';
import 'package:lernedia_mobile_project/data/repositories/quiz_attempt_repository.dart';
import 'package:lernedia_mobile_project/models/artilce.dart';
import 'package:lernedia_mobile_project/data/repositories/sqlite_profile_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const testDatabaseName = 'lernedia_repository_test.db';

  setUpAll(() {
    if (Platform.isLinux || Platform.isWindows) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  });

  setUp(() async {
    await AppDatabase.instance.close();
    final path = p.join(await getDatabasesPath(), testDatabaseName);
    await databaseFactory.deleteDatabase(path);
    await AppDatabase.instance.openNamed(testDatabaseName);
  });

  tearDown(() async {
    await AppDatabase.instance.close();
    final path = p.join(await getDatabasesPath(), testDatabaseName);
    await databaseFactory.deleteDatabase(path);
  });

  test('database seeds the seven default topics', () async {
    final repository = SqliteTopicRepository();

    final topics = await repository.getTopics();

    expect(topics.map((topic) => topic.name), containsAll([
      'AI',
      'Science',
      'Psychology',
      'Health',
      'History',
      'Business',
      'Philosophy',
    ]));
  });

  test('selected topics are replaced and isolated by Django user', () async {
    final repository = SqliteTopicRepository();

    await repository.replaceTopics([
      {'id': 1, 'name': 'AI', 'description': 'Test'},
      {'id': 2, 'name': 'Science', 'description': 'Test'},
    ]);

    await repository.replaceSelectedTopics(10, [1, 2]);
    await repository.replaceSelectedTopics(11, [2]);

    expect(await repository.getSelectedTopics(10), ['AI', 'Science']);
    expect(await repository.getSelectedTopics(11), ['Science']);

    await repository.replaceSelectedTopics(10, [2]);
    expect(await repository.getSelectedTopics(10), ['Science']);
  });

  test('saved article remains local, becomes dirty, and marks synchronized', () async {
    final repository = SqliteSavedArticleRepository();
    const article = Article(
      title: 'SQLite Test Article',
      summary: 'A local summary',
      articleUrl: 'https://example.com/sqlite-test',
      category: 'Science',
    );

    final localId = await repository.insertOrUpdate(
      10,
      article,
      category: 'Science',
    );

    var saved = await repository.getSavedArticles(10);
    expect(saved, hasLength(1));
    expect(saved.first.title, 'SQLite Test Article');

    await repository.setServerId(localId, 501);
    await repository.markSynced(localId);

    saved = await repository.getSavedArticles(10);
    expect(saved.first.savedId, 501);

    final db = await AppDatabase.instance.db;
    final row = await db.query(
      'saved_articles',
      columns: ['dirty'],
      where: 'id = ?',
      whereArgs: [localId],
    );
    expect(row.first['dirty'], 0);
  });

  test('saved article delete is represented as a local tombstone', () async {
    final repository = SqliteSavedArticleRepository();
    const article = Article(
      title: 'Deleted Article',
      summary: 'Summary',
      articleUrl: 'https://example.com/deleted',
    );

    await repository.insertOrUpdate(10, article);
    await repository.markDeleted(10, article.articleUrl);

    expect(await repository.getSavedArticles(10), isEmpty);

    final db = await AppDatabase.instance.db;
    final row = await db.query(
      'saved_articles',
      columns: ['is_deleted', 'dirty'],
      where: 'django_user_id = ? AND article_url = ?',
      whereArgs: [10, article.articleUrl],
    );
    expect(row.first['is_deleted'], 1);
    expect(row.first['dirty'], 1);
  });

  test('reading history stores progress and duration locally', () async {
    final repository = SqliteReadingHistoryRepository();

    final localId = await repository.startReading(
      djangoUserId: 10,
      title: 'Local Reading',
      articleUrl: 'https://example.com/reading',
      category: 'History',
    );

    await repository.updateReading(
      localId: localId,
      progress: 75,
      durationSeconds: 120,
    );

    final history = await repository.getHistory(10);
    expect(history, hasLength(1));
    expect(history.first.progress, 75);
    expect(history.first.durationSeconds, 120);
  });

  test('quiz attempt and answers are stored together', () async {
    final repository = SqliteQuizAttemptRepository();

    final localId = await repository.insertAttempt(
      djangoUserId: 10,
      quizId: 42,
      serverId: null,
      articleTitle: 'Quiz Article',
      category: 'Science',
      score: 2,
      totalQuestions: 3,
      answers: const [
        QuizAnswerRecord(
          questionIndex: 0,
          selectedAnswer: 1,
          isCorrect: true,
        ),
        QuizAnswerRecord(
          questionIndex: 1,
          selectedAnswer: 2,
          isCorrect: false,
        ),
      ],
    );

    final attempts = await repository.getAttempts(10);
    expect(attempts, hasLength(1));
    expect(attempts.first.localId, localId);
    expect(attempts.first.score, 2);
    expect(attempts.first.answers, hasLength(2));
  });

  test('server quiz history caches attempt answers', () async {
    final repository = SqliteQuizAttemptRepository();

    await repository.cacheServerAttempt(10, {
      'attempt_id': 100,
      'quiz_id': 42,
      'article_title': 'Server Quiz',
      'category': 'AI',
      'score': 1,
      'total_questions': 2,
      'attempted_at': '2026-12-11T10:00:00Z',
      'answers': [
        {
          'question_index': 0,
          'selected_answer': 1,
          'is_correct': true,
        },
        {
          'question_index': 1,
          'selected_answer': 3,
          'is_correct': false,
        },
      ],
    });

    final attempts = await repository.getAttempts(10);
    expect(attempts.first.serverId, 100);
    expect(attempts.first.answers, hasLength(2));
  });

  test('sync queue is stored and associated with a Django user', () async {
    final repository = SqliteSyncQueueRepository();

    await repository.setState('django_user_id', '10');

    final queueId = await repository.enqueue(
      entityType: 'saved_article',
      entityId: 7,
      operation: 'POST',
      payload: '{"article_url":"https://example.com/test"}',
    );

    final pending = await repository.getPending();

    expect(queueId, greaterThan(0));
    expect(pending, hasLength(1));
    expect(pending.first.djangoUserId, 10);
    expect(pending.first.entityType, 'saved_article');
  });

  test('account cache can be cleared without deleting the database', () async {
    final repository = SqliteSyncQueueRepository();

    await repository.setState('django_user_id', '10');
    await repository.enqueue(
      entityType: 'quiz_attempt',
      operation: 'POST',
      payload: '{"quiz_id":42}',
    );

    await repository.clearAccountData(10);

    expect(await repository.getPending(), isEmpty);
    expect(await repository.getState('django_user_id'), isNull);

    final db = await AppDatabase.instance.db;
    expect(await db.query('sqlite_master'), isNotEmpty);
  });

  test('profile data is cached and can be updated', () async {
    final repository = SqliteProfileRepository();

    await repository.setProfile(10, 'John Doe', 'https://example.com/avatar.jpg');

    var profile = await repository.getProfile(10);
    expect(profile, isNotNull);
    expect(profile!.name, 'John Doe');
    expect(profile.avatarUrl, 'https://example.com/avatar.jpg');

    await repository.updateProfile(10, name: 'Jane Doe');

    profile = await repository.getProfile(10);
    expect(profile, isNotNull);
    expect(profile!.name, 'Jane Doe');
  });

  test('isolated profile data for different users', () async {
    final repository = SqliteProfileRepository();

    await repository.setProfile(10, 'John Doe', 'https://example.com/avatar.jpg');
    await repository.setProfile(11, 'Jane Doe', 'https://example.com/avatar2.jpg');

    final profile10 = await repository.getProfile(10);
    final profile11 = await repository.getProfile(11);

    expect(profile10, isNotNull);
    expect(profile10!.name, 'John Doe');
    expect(profile11, isNotNull);
    expect(profile11!.name, 'Jane Doe');
  });

  test('profile data can be deleted', () async {
    final repository = SqliteProfileRepository();

    await repository.setProfile(10, 'John Doe', 'https://example.com/avatar.jpg');

    var profile = await repository.getProfile(10);
    expect(profile, isNotNull);

    await repository.deleteProfile(10);

    profile = await repository.getProfile(10);
    expect(profile, isNull);
  });

  test('profile is cached and isolated by Django user', () async {
    final repository = SqliteProfileRepository();

    await repository.cacheProfile(
      djangoUserId: 10,
      email: 'first@example.com',
      fullName: 'First User',
      phoneNumber: '+213000000001',
      occupation: 'Student',
      age: 20,
      learningGoal: 'Learn Flutter',
    );

    await repository.cacheProfile(
      djangoUserId: 11,
      email: 'second@example.com',
      fullName: 'Second User',
      phoneNumber: '+213000000002',
      occupation: 'Developer',
      age: 30,
      learningGoal: 'Improve skills',
    );

    final first = await repository.getProfile(10);
    final second = await repository.getProfile(11);

    expect(first?.fullName, 'First User');
    expect(first?.learningGoal, 'Learn Flutter');
    expect(second?.fullName, 'Second User');

    await repository.cacheProfile(
      djangoUserId: 10,
      email: 'first@example.com',
      fullName: 'Updated Name',
      phoneNumber: '+213000000001',
      occupation: 'Engineer',
      age: 21,
      learningGoal: 'Build apps',
    );

    final updated = await repository.getProfile(10);
    expect(updated?.fullName, 'Updated Name');
    expect(updated?.learningGoal, 'Build apps');
  });
}
