abstract class AuthRepository {
  /// Each value is `{ fullName, phoneNumber, salt, hash, createdAt }`.
  Future<Map<String, dynamic>> getAllUsers();

  Future<Map<String, dynamic>?> findUser(String email);

  /// Writes (or overwrites) the user record for [email].
  Future<void> saveUser(String email, Map<String, dynamic> data);

  // Session
  Future<SessionData?> getSession();
  Future<void> saveSession(SessionData session);
  Future<void> clearSession();
}

class SessionData {
  final String email;
  final DateTime loginAt;

  const SessionData({required this.email, required this.loginAt});
}
