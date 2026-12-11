import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_client.dart';
import '../../../data/repositories/sqlite_profile_repository.dart';
import '../../../data/repositories/sqlite_sync_queue_repository.dart';
import '../../../data/services/sync_service.dart';

class AuthService {
  AuthService();

  static final AuthService instance = AuthService();

  final ApiClient _api = ApiClient();

  static const Duration _timeout = Duration(seconds: 20);
  static const String _countryCode = '213';

  Future<AuthResult> register({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedName = fullName.trim();
    final normalizedPhone = _normalizePhone(phoneNumber);

    if (normalizedName.isEmpty) {
      return AuthResult.failure('Full name is required.');
    }

    if (normalizedPhone.isEmpty) {
      return AuthResult.failure('Phone number is required.');
    }

    try {
      final response = await _api
          .post(
            '/api/accounts/register/',
            authenticated: false,
            body: {
              'email': normalizedEmail,
              'full_name': normalizedName,
              'phone_number': normalizedPhone,
              'password': password,
            },
          )
          .timeout(_timeout);

      final data = _api.decodeResponse(response);

      if (response.statusCode != 201) {
        return AuthResult.failure(_api.errorMessage(response));
      }

      final token = data['token'];

      if (token is! String || token.isEmpty) {
        return AuthResult.failure(
          'The server did not return an authentication token.',
        );
      }

      await _api.saveToken(token);

      final userData = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : <String, dynamic>{};

      final djangoUserId = (userData['id'] as num?)?.toInt() ?? 0;
      if (djangoUserId != 0) {
        await SqliteSyncQueueRepository().prepareAccount(djangoUserId);
        await SqliteProfileRepository().cacheProfile(
          djangoUserId: djangoUserId,
          email: userData['email'] as String? ?? normalizedEmail,
          fullName: userData['full_name'] as String? ?? normalizedName,
          phoneNumber: normalizedPhone,
          occupation: userData['occupation'] as String? ?? '',
          age: (userData['age'] as num?)?.toInt(),
          learningGoal: userData['learning_goal'] as String? ?? '',
        );
        unawaited(SyncService.instance.syncAll());
      }

      return AuthResult.success(
        AuthUser(
          id: djangoUserId,
          email: userData['email'] as String? ?? normalizedEmail,
          fullName: userData['full_name'] as String? ?? normalizedName,
          phoneNumber: normalizedPhone,
          createdAt: DateTime.now(),
        ),
      );
    } on http.ClientException {
      return AuthResult.failure('Cannot connect to the server.');
    } catch (error) {
      return AuthResult.failure(_networkError(error));
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    try {
      final response = await _api
          .post(
            '/api/accounts/login/',
            authenticated: false,
            body: {'email': normalizedEmail, 'password': password},
          )
          .timeout(_timeout);

      final data = _api.decodeResponse(response);

      if (response.statusCode != 200) {
        return AuthResult.failure(_api.errorMessage(response));
      }

      final token = data['token'];

      if (token is! String || token.isEmpty) {
        return AuthResult.failure(
          'The server did not return an authentication token.',
        );
      }

      await _api.saveToken(token);

      final userData = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : <String, dynamic>{};

      final profile = await _fetchProfile();

      if (profile != null && profile.id != 0) {
        await SqliteSyncQueueRepository().prepareAccount(profile.id);
        unawaited(SyncService.instance.syncAll());
      } else {
        final loginUserId = (userData['id'] as num?)?.toInt() ?? 0;
        if (loginUserId != 0) {
          await SqliteSyncQueueRepository().prepareAccount(loginUserId);
          await SqliteProfileRepository().cacheProfile(
            djangoUserId: loginUserId,
            email: userData['email'] as String? ?? normalizedEmail,
            fullName: userData['full_name'] as String? ?? '',
            phoneNumber: userData['phone_number'] as String? ?? '',
            occupation: userData['occupation'] as String? ?? '',
            age: (userData['age'] as num?)?.toInt(),
            learningGoal: userData['learning_goal'] as String? ?? '',
          );
          unawaited(SyncService.instance.syncAll());
        }
      }

      return AuthResult.success(
        profile ??
            AuthUser(
              id: (userData['id'] as num?)?.toInt() ?? 0,
              email: userData['email'] as String? ?? normalizedEmail,
              fullName: userData['full_name'] as String? ?? '',
              phoneNumber: '',
              createdAt: DateTime.now(),
            ),
      );
    } on http.ClientException {
      return AuthResult.failure('Cannot connect to the server.');
    } catch (error) {
      return AuthResult.failure(_networkError(error));
    }
  }

  Future<AuthUser?> currentUser() async {
    final token = await _api.getToken();

    if (token == null || token.isEmpty) return null;

    final cachedId = await SqliteSyncQueueRepository().getState('django_user_id');
    final djangoUserId = int.tryParse(cachedId ?? '');

    if (djangoUserId != null && djangoUserId != 0) {
      final cachedProfile =
          await SqliteProfileRepository().getProfile(djangoUserId);

      if (cachedProfile != null) {
        unawaited(_fetchProfile());
        return _userFromCachedProfile(cachedProfile);
      }
    }

    return _fetchProfile();
  }

  Future<String?> currentUserEmail() async {
    return (await currentUser())?.email;
  }

  Future<bool> isLoggedIn() async {
    return (await currentUser()) != null;
  }

  Future<AuthResult> updateProfile({
    String? fullName,
    String? phoneNumber,
    String? occupation,
    int? age,
    bool clearAge = false,
    String? learningGoal,
  }) async {
    final body = <String, dynamic>{};

    if (fullName != null) {
      body['full_name'] = fullName.trim();
    }

    if (phoneNumber != null) {
      body['phone_number'] = phoneNumber.trim();
    }

    if (occupation != null) {
      body['occupation'] = occupation.trim();
    }

    if (age != null || clearAge) {
      body['age'] = age;
    }

    if (learningGoal != null) {
      body['learning_goal'] = learningGoal.trim();
    }

    if (body.isEmpty) {
      return AuthResult.failure('There are no changes to save.');
    }

    try {
      final response = await _api
          .patch('/api/accounts/profile/', body: body)
          .timeout(_timeout);

      if (response.statusCode != 200) {
        return AuthResult.failure(_api.errorMessage(response));
      }

      final data = _api.decodeResponse(response);
      final profile = _userFromJson(data);
      await _cacheProfile(profile);

      return AuthResult.success(profile);
    } on http.ClientException {
      return AuthResult.failure('Cannot connect to the server.');
    } catch (error) {
      return AuthResult.failure(_networkError(error));
    }
  }

  Future<AuthResult> deleteAccount() async {
    try {
      final response = await _api
          .delete('/api/accounts/profile/')
          .timeout(_timeout);

      if (response.statusCode != 200) {
        return AuthResult.failure(_api.errorMessage(response));
      }

      await _api.clearToken();

      final djangoUserId = await SqliteSyncQueueRepository().getState('django_user_id');
      final parsedId = int.tryParse(djangoUserId ?? '');

      if (parsedId != null && parsedId != 0) {
        await SqliteProfileRepository().deleteProfile(parsedId);
        await SqliteSyncQueueRepository().clearAccountData(parsedId);
      }

      final preferences = await SharedPreferences.getInstance();
      await preferences.remove('selected_topics');

      return AuthResult.success();
    } on http.ClientException {
      return AuthResult.failure('Cannot connect to the server.');
    } catch (error) {
      return AuthResult.failure(_networkError(error));
    }
  }

  Future<void> logout() async {
    try {
      final token = await _api.getToken();

      if (token != null && token.isNotEmpty) {
        await SyncService.instance.syncAll();
        await _api.post('/api/accounts/logout/').timeout(_timeout);
      }
    } catch (_) {
      // Preserve offline data and queue it for synchronization later.
    } finally {
      await _api.clearToken();

      final djangoUserId =
          await SqliteSyncQueueRepository().getState('django_user_id');
      final parsedId = int.tryParse(djangoUserId ?? '');
      if (parsedId != null && parsedId != 0) {
        await SqliteProfileRepository().deleteProfile(parsedId);
      }
      await SqliteSyncQueueRepository().clearAccountState();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('selected_topics');
      await prefs.remove('subscribed_topics');
    }
  }

  Future<bool> checkEmailExists(String email) async {
    // Email uniqueness is enforced by Django during registration.
    return false;
  }

  Future<AuthUser?> _fetchProfile() async {
    try {
      final response = await _api
          .get('/api/accounts/profile/')
          .timeout(_timeout);

      if (response.statusCode == 401 || response.statusCode == 403) {
        await _api.clearToken();
        return null;
      }

      if (response.statusCode != 200) return null;

      final profile = _userFromJson(_api.decodeResponse(response));
      if (profile.id != 0) {
        await _cacheProfile(profile);
        await SqliteSyncQueueRepository().setState(
          'django_user_id',
          profile.id.toString(),
        );
      }

      return profile;
    } catch (_) {
      return null;
    }
  }

  AuthUser _userFromCachedProfile(CachedProfileRecord row) {
    return AuthUser(
      id: row.djangoUserId,
      email: row.email,
      fullName: row.fullName,
      phoneNumber: row.phoneNumber,
      occupation: row.occupation,
      age: row.age,
      learningGoal: row.learningGoal,
      createdAt: DateTime.tryParse(row.updatedAt) ?? DateTime.now(),
    );
  }

  AuthUser _userFromJson(Map<String, dynamic> data) {
    return AuthUser(
      id: (data['id'] as num?)?.toInt() ?? 0,
      email: data['email'] as String? ?? '',
      fullName: data['full_name'] as String? ?? '',
      phoneNumber: data['phone_number'] as String? ?? '',
      occupation: data['occupation'] as String? ?? '',
      age: data['age'] == null ? null : (data['age'] as num).toInt(),
      learningGoal: data['learning_goal'] as String? ?? '',
      createdAt: DateTime.now(),
    );
  }

  String _normalizePhone(String input) {
    var cleaned = input.replaceAll(RegExp(r'[\s\-().]'), '');

    if (cleaned.startsWith('0') && !cleaned.startsWith('+')) {
      cleaned = '+$_countryCode${cleaned.substring(1)}';
    }

    if (!cleaned.startsWith('+')) {
      cleaned = '+$_countryCode$cleaned';
    }

    return cleaned;
  }

  String _networkError(Object error) {
    final message = error.toString();

    if (message.contains('TimeoutException')) {
      return 'The server took too long to respond. Please try again.';
    }

    if (message.contains('SocketException')) {
      return 'Cannot reach the server. Check that your phone and computer are on the same Wi-Fi network.';
    }

    return 'Something went wrong. Please try again.';
  }

  Future<void> _cacheProfile(AuthUser profile) async {
    await SqliteProfileRepository().cacheProfile(
      djangoUserId: profile.id,
      email: profile.email,
      fullName: profile.fullName,
      phoneNumber: profile.phoneNumber,
      occupation: profile.occupation,
      age: profile.age,
      learningGoal: profile.learningGoal,
    );
  }
}

class AuthUser {
  final int id;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String occupation;
  final int? age;
  final String learningGoal;
  final DateTime createdAt;

  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    this.occupation = '',
    this.age,
    this.learningGoal = '',
    required this.createdAt,
  });
}

class AuthResult {
  final bool success;
  final String? error;
  final AuthUser? user;

  const AuthResult._({required this.success, this.error, this.user});

  factory AuthResult.success([AuthUser? user]) {
    return AuthResult._(success: true, user: user);
  }

  factory AuthResult.failure(String message) {
    return AuthResult._(success: false, error: message);
  }
}
