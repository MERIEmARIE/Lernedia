import 'package:http/http.dart' as http;

import '../../../../core/network/api_client.dart';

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

      return AuthResult.success(
        AuthUser(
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

      return AuthResult.success(
        profile ??
            AuthUser(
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

      return AuthResult.success(_userFromJson(data));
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
        await _api.post('/api/accounts/logout/').timeout(_timeout);
      }
    } catch (_) {
      // Clear the local session even if the server is unavailable.
    } finally {
      await _api.clearToken();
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

      return _userFromJson(_api.decodeResponse(response));
    } catch (_) {
      return null;
    }
  }

  AuthUser _userFromJson(Map<String, dynamic> data) {
    return AuthUser(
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
}

class AuthUser {
  final String email;
  final String fullName;
  final String phoneNumber;
  final String occupation;
  final int? age;
  final String learningGoal;
  final DateTime createdAt;

  const AuthUser({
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
