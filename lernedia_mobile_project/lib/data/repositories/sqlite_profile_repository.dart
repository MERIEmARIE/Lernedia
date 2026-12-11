import 'package:sqflite/sqflite.dart';

import '../databases/app_database.dart';

class CachedProfileRecord {
  final int djangoUserId;
  final String name;
  final String avatarUrl;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String occupation;
  final int? age;
  final String learningGoal;
  final String updatedAt;

  const CachedProfileRecord({
    required this.djangoUserId,
    required this.name,
    required this.avatarUrl,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.occupation,
    required this.age,
    required this.learningGoal,
    required this.updatedAt,
  });
}

class SqliteProfileRepository {
  Future<Database> get _db => AppDatabase.instance.db;

  Future<void> cacheProfile({
    required int djangoUserId,
    required String email,
    required String fullName,
    required String phoneNumber,
    required String occupation,
    int? age,
    required String learningGoal,
  }) async {
    if (djangoUserId == 0) return;

    final db = await _db;
    await db.insert(
      'profiles',
      {
        'django_user_id': djangoUserId,
        'email': email,
        'full_name': fullName,
        'phone_number': phoneNumber,
        'occupation': occupation,
        'age': age,
        'learning_goal': learningGoal,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<CachedProfileRecord?> getProfile(int djangoUserId) async {
    final db = await _db;
    final rows = await db.query(
      'profiles',
      where: 'django_user_id = ?',
      whereArgs: [djangoUserId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final row = rows.first;
    final fullName = row['full_name'] as String? ?? '';
    return CachedProfileRecord(
      djangoUserId: djangoUserId,
      name: row['name'] as String? ?? fullName,
      avatarUrl: row['avatar_url'] as String? ?? '',
      email: row['email'] as String? ?? '',
      fullName: fullName,
      phoneNumber: row['phone_number'] as String? ?? '',
      occupation: row['occupation'] as String? ?? '',
      age: row['age'] as int?,
      learningGoal: row['learning_goal'] as String? ?? '',
      updatedAt: row['updated_at'] as String? ?? '',
    );
  }

  Future<void> setProfile(
    int djangoUserId,
    String name,
    String avatarUrl,
  ) async {
    final db = await _db;
    await db.insert(
      'profiles',
      {
        'django_user_id': djangoUserId,
        'email': '',
        'full_name': name,
        'name': name,
        'avatar_url': avatarUrl,
        'phone_number': '',
        'occupation': '',
        'age': null,
        'learning_goal': '',
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateProfile(
    int djangoUserId, {
    String? name,
    String? avatarUrl,
  }) async {
    final db = await _db;
    final values = <String, Object?>{};
    if (name != null) {
      values['name'] = name;
      values['full_name'] = name;
    }
    if (avatarUrl != null) values['avatar_url'] = avatarUrl;
    values['updated_at'] = DateTime.now().toUtc().toIso8601String();

    await db.update(
      'profiles',
      values,
      where: 'django_user_id = ?',
      whereArgs: [djangoUserId],
    );
  }

  Future<void> deleteProfile(int djangoUserId) async {
    final db = await _db;
    await db.delete(
      'profiles',
      where: 'django_user_id = ?',
      whereArgs: [djangoUserId],
    );
  }
}
