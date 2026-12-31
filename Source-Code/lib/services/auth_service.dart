import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/user_profile.dart';

class AuthResult {
  const AuthResult._({
    required this.success,
    this.profile,
    this.errorMessage,
  });

  const AuthResult.success(UserProfile profile)
      : this._(success: true, profile: profile);

  const AuthResult.failure(String message)
      : this._(success: false, errorMessage: message);

  final bool success;
  final UserProfile? profile;
  final String? errorMessage;
}

class _StoredAccount {
  const _StoredAccount({
    required this.name,
    required this.email,
    required this.salt,
    required this.passwordHash,
    required this.createdAt,
  });

  final String name;
  final String email;
  final String salt;
  final String passwordHash;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'salt': salt,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
      };

  factory _StoredAccount.fromJson(Map<String, dynamic> json) {
    return _StoredAccount(
      name: json['name'] as String? ?? 'Learner',
      email: json['email'] as String? ?? '',
      salt: json['salt'] as String? ?? '',
      passwordHash: json['passwordHash'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

/// Offline-first email & password authentication service backed by SharedPreferences.
/// Stores accounts with per-user random salt and multi-round salted password hashes.
class AuthService {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanedName = name.trim();
    final cleanedEmail = email.trim().toLowerCase();

    if (cleanedName.length < 2) {
      return const AuthResult.failure('Please enter your full name.');
    }
    if (!_emailRegex.hasMatch(cleanedEmail)) {
      return const AuthResult.failure('Enter a valid email address.');
    }
    if (password.length < 6) {
      return const AuthResult.failure('Password must be at least 6 characters.');
    }

    final accounts = await _loadAccounts();
    if (accounts.containsKey(cleanedEmail)) {
      return const AuthResult.failure(
        'An account with this email already exists. Please log in.',
      );
    }

    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    final account = _StoredAccount(
      name: cleanedName,
      email: cleanedEmail,
      salt: salt,
      passwordHash: hash,
      createdAt: DateTime.now(),
    );
    accounts[cleanedEmail] = account;
    await _saveAccounts(accounts);

    return AuthResult.success(
      UserProfile(
        name: account.name,
        email: account.email,
        isGuest: false,
        signedInAt: DateTime.now(),
      ),
    );
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final cleanedEmail = email.trim().toLowerCase();
    if (!_emailRegex.hasMatch(cleanedEmail)) {
      return const AuthResult.failure('Enter a valid email address.');
    }
    if (password.isEmpty) {
      return const AuthResult.failure('Please enter your password.');
    }

    final accounts = await _loadAccounts();
    final account = accounts[cleanedEmail];
    if (account == null) {
      return const AuthResult.failure(
        'No account found for this email. Please register first.',
      );
    }

    final candidateHash = _hashPassword(password, account.salt);
    if (candidateHash != account.passwordHash) {
      return const AuthResult.failure(
        'Incorrect password. Please try again.',
      );
    }

    return AuthResult.success(
      UserProfile(
        name: account.name,
        email: account.email,
        isGuest: false,
        signedInAt: DateTime.now(),
      ),
    );
  }

  Future<Map<String, _StoredAccount>> _loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.keyRegisteredAccounts);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(
          key,
          _StoredAccount.fromJson(value as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveAccounts(Map<String, _StoredAccount> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = accounts.map((key, value) => MapEntry(key, value.toJson()));
    await prefs.setString(AppConstants.keyRegisteredAccounts, jsonEncode(encoded));
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  /// Pure-Dart multi-round salted digest (FNV-1a 64-bit stretched) so passwords
  /// are never stored in plaintext and no extra pub packages are required.
  String _hashPassword(String password, String salt) {
    final input = utf8.encode('$salt::$password::$salt');
    var h1 = 0xCBF29CE484222325;
    var h2 = 0x84222325CBF29CE4;
    const prime = 0x100000001B3;

    for (var round = 0; round < 64; round++) {
      for (final byte in input) {
        h1 ^= (byte + round) & 0xFF;
        h1 = (h1 * prime) & 0x7FFFFFFFFFFFFFFF;
        h2 ^= ((byte ^ round) + 0x9E) & 0xFF;
        h2 = (h2 * prime) & 0x7FFFFFFFFFFFFFFF;
      }
      final mix = h1;
      h1 ^= (h2 >> 13);
      h2 ^= (mix >> 7);
    }

    return '${h1.toRadixString(16).padLeft(16, '0')}${h2.toRadixString(16).padLeft(16, '0')}';
  }
}
