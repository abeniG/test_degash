import 'package:bcrypt/bcrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/database/local_database.dart';

class LocalUser {
  const LocalUser({required this.id, required this.fullName, required this.email, this.phone});
  final String id;
  final String fullName;
  final String email;
  final String? phone;

  factory LocalUser.fromMap(Map<String, Object?> map) => LocalUser(
    id: map['id']! as String,
    fullName: map['full_name']! as String,
    email: map['email']! as String,
    phone: map['phone'] as String?,
  );
}

class LocalAuthRepository {
  LocalAuthRepository({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _sessionKey = 'degash_local_user_id';

  Future<LocalUser?> restoreSession() async {
    final id = await _storage.read(key: _sessionKey);
    if (id == null) return null;
    final db = await LocalDatabase.instance.database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) {
      await _storage.delete(key: _sessionKey);
      return null;
    }
    return LocalUser.fromMap(rows.first);
  }

  Future<LocalUser> register({required String fullName, required String email, required String password, String? phone}) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (fullName.trim().length < 2) throw Exception('Enter your full name.');
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(normalizedEmail)) throw Exception('Enter a valid email address.');
    if (password.length < 8) throw Exception('Password must contain at least 8 characters.');
    final db = await LocalDatabase.instance.database;
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final hash = BCrypt.hashpw(password, BCrypt.gensalt());
    try {
      await db.insert('users', {
        'id': id,
        'full_name': fullName.trim(),
        'email': normalizedEmail,
        'phone': phone?.trim(),
        'password_hash': hash,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {
      throw Exception('An account with this email already exists on this device.');
    }
    await db.insert('preferences', {'user_id': id});
    await _storage.write(key: _sessionKey, value: id);
    return LocalUser(id: id, fullName: fullName.trim(), email: normalizedEmail, phone: phone?.trim());
  }

  Future<LocalUser> login({required String email, required String password}) async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query('users', where: 'email = ?', whereArgs: [email.trim().toLowerCase()], limit: 1);
    if (rows.isEmpty || !BCrypt.checkpw(password, rows.first['password_hash']! as String)) {
      throw Exception('Email or password is incorrect.');
    }
    final user = LocalUser.fromMap(rows.first);
    await _storage.write(key: _sessionKey, value: user.id);
    return user;
  }

  Future<void> logout() => _storage.delete(key: _sessionKey);

  Future<LocalUser> updateProfile({required LocalUser user, required String fullName, String? phone}) async {
    if (fullName.trim().length < 2) throw Exception('Enter your full name.');
    final db = await LocalDatabase.instance.database;
    await db.update('users', {'full_name': fullName.trim(), 'phone': phone?.trim()}, where: 'id = ?', whereArgs: [user.id]);
    return LocalUser(id: user.id, fullName: fullName.trim(), email: user.email, phone: phone?.trim());
  }

  Future<void> changePassword({required LocalUser user, required String currentPassword, required String newPassword}) async {
    if (newPassword.length < 8) throw Exception('New password must contain at least 8 characters.');
    final db = await LocalDatabase.instance.database;
    final rows = await db.query('users', columns: ['password_hash'], where: 'id = ?', whereArgs: [user.id], limit: 1);
    if (rows.isEmpty || !BCrypt.checkpw(currentPassword, rows.first['password_hash']! as String)) throw Exception('Current password is incorrect.');
    await db.update('users', {'password_hash': BCrypt.hashpw(newPassword, BCrypt.gensalt())}, where: 'id = ?', whereArgs: [user.id]);
  }

  Future<bool> notificationsEnabled(String userId) async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query('preferences', columns: ['notifications_enabled'], where: 'user_id = ?', whereArgs: [userId], limit: 1);
    return rows.isEmpty || rows.first['notifications_enabled'] == 1;
  }

  Future<void> setNotificationsEnabled(String userId, bool enabled) async {
    final db = await LocalDatabase.instance.database;
    await db.update('preferences', {'notifications_enabled': enabled ? 1 : 0}, where: 'user_id = ?', whereArgs: [userId]);
  }
}
