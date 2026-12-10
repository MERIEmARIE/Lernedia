import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'auth_repository.dart';

/// SharedPreferences-backed implementation.

class LocalAuthRepository implements AuthRepository {
  static const _kUsers = 'auth.users';
  static const _kSessionEmail = 'auth.session_email';
  static const _kSessionAt = 'auth.session_at';

  @override
  Future<Map<String, dynamic>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kUsers);
    if (raw == null || raw.isEmpty) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  @override
  Future<Map<String, dynamic>?> findUser(String email) async {
    final users = await getAllUsers();
    final raw = users[email];
    if (raw is! Map) return null;
    return Map<String, dynamic>.from(raw);
  }

  @override
  Future<void> saveUser(String email, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await getAllUsers();
    users[email] = data;
    await prefs.setString(_kUsers, jsonEncode(users));
  }

  @override
  Future<SessionData?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_kSessionEmail);
    if (email == null) return null;

    final atRaw = prefs.getString(_kSessionAt);
    final loginAt = atRaw == null
        ? DateTime.fromMillisecondsSinceEpoch(0)
        : DateTime.tryParse(atRaw) ?? DateTime.fromMillisecondsSinceEpoch(0);

    return SessionData(email: email, loginAt: loginAt);
  }

  @override
  Future<void> saveSession(SessionData session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSessionEmail, session.email);
    await prefs.setString(_kSessionAt, session.loginAt.toIso8601String());
  }

  @override
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSessionEmail);
    await prefs.remove(_kSessionAt);
  }
}
