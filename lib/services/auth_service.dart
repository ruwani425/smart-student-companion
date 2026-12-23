import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/auth_config.dart';
import '../models/student_profile.dart';
import 'local_storage_service.dart';

class AuthResult {
  final bool success;
  final String message;

  const AuthResult({required this.success, required this.message});
}

class _StoredAccount {
  final String email;
  final String passwordHash;
  final StudentProfile profile;

  const _StoredAccount({
    required this.email,
    required this.passwordHash,
    required this.profile,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'passwordHash': passwordHash,
        'profile': profile.toJson(),
      };

  factory _StoredAccount.fromJson(Map<String, dynamic> json) => _StoredAccount(
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String,
        profile: StudentProfile.fromJson(
          json['profile'] as Map<String, dynamic>,
        ),
      );
}

/// Manages local manual account registration/sign-in (hashed with SHA-256)
/// and Google Sign-In profile import.
class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const String _prefIsLoggedIn = 'auth_is_logged_in_v1';
  static const String _prefAuthMethod = 'auth_method_v1';
  static const String _prefActiveEmail = 'auth_active_email_v1';
  static const String _prefAccounts = 'auth_accounts_v1';

  static const String demoEmail = 'alex.rivera@pacifictech.edu';
  static const String demoPassword = 'student123';

  final Map<String, _StoredAccount> _accounts = {
    demoEmail: _StoredAccount(
      email: demoEmail,
      passwordHash: _hashPassword(demoEmail, demoPassword),
      profile: const StudentProfile(),
    ),
  };

  bool isLoggedIn = false;
  String authMethod = 'offline';
  String? activeEmail;
  bool _initialized = false;
  bool _googleInitialized = false;

  static String _hashPassword(String email, String password) {
    final normalized = '${email.trim().toLowerCase()}::$password';
    return sha256.convert(utf8.encode(normalized)).toString();
  }

  /// Loads persisted login session and local account registry on startup.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } on MissingPluginException {
      return;
    } catch (_) {
      return;
    }

    final rawAccounts = prefs.getString(_prefAccounts);
    if (rawAccounts != null && rawAccounts.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawAccounts) as List<dynamic>;
        for (final entry in decoded.cast<Map<String, dynamic>>()) {
          final acc = _StoredAccount.fromJson(entry);
          _accounts[acc.email.toLowerCase()] = acc;
        }
      } catch (_) {}
    } else {
      await _persistAccounts(prefs);
    }

    isLoggedIn = prefs.getBool(_prefIsLoggedIn) ?? false;
    authMethod = prefs.getString(_prefAuthMethod) ?? 'offline';
    activeEmail = prefs.getString(_prefActiveEmail);
    notifyListeners();
  }

  Future<void> _persistAccounts([SharedPreferences? existingPrefs]) async {
    try {
      final prefs = existingPrefs ?? await SharedPreferences.getInstance();
      final payload = _accounts.values.map((a) => a.toJson()).toList();
      await prefs.setString(_prefAccounts, jsonEncode(payload));
    } catch (_) {}
  }

  Future<void> _persistSession({
    required bool loggedIn,
    required String method,
    String? email,
  }) async {
    isLoggedIn = loggedIn;
    authMethod = method;
    activeEmail = email;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefIsLoggedIn, loggedIn);
      await prefs.setString(_prefAuthMethod, method);
      if (email != null) {
        await prefs.setString(_prefActiveEmail, email);
      } else {
        await prefs.remove(_prefActiveEmail);
      }
    } catch (_) {}
  }

  /// Signs in manually using locally registered credentials.
  Future<AuthResult> signInManual({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return const AuthResult(
        success: false,
        message: 'Please enter a valid email address.',
      );
    }
    if (password.isEmpty) {
      return const AuthResult(
        success: false,
        message: 'Please enter your password.',
      );
    }

    final existing = _accounts[normalizedEmail];
    if (existing == null ||
        existing.passwordHash != _hashPassword(normalizedEmail, password)) {
      return const AuthResult(
        success: false,
        message: 'Invalid email or password.',
      );
    }

    await LocalStorageService.instance.updateProfile(existing.profile);
    await _persistSession(
      loggedIn: true,
      method: 'manual',
      email: normalizedEmail,
    );
    return AuthResult(
      success: true,
      message: 'Welcome back, ${existing.profile.name}!',
    );
  }

  /// Creates a new local student account and signs the user in immediately.
  Future<AuthResult> registerManual({
    required String name,
    required String email,
    required String password,
    required String institution,
    required String major,
  }) async {
    final cleanName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    if (cleanName.isEmpty) {
      return const AuthResult(
        success: false,
        message: 'Please enter your full name.',
      );
    }
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return const AuthResult(
        success: false,
        message: 'Please enter a valid email address.',
      );
    }
    if (password.length < 6) {
      return const AuthResult(
        success: false,
        message: 'Password must be at least 6 characters.',
      );
    }
    if (_accounts.containsKey(normalizedEmail)) {
      return const AuthResult(
        success: false,
        message: 'An account with this email already exists. Please sign in.',
      );
    }

    final nextProfile = StudentProfile(
      name: cleanName,
      email: normalizedEmail,
      institution: institution.trim().isEmpty
          ? 'Pacific Institute of Technology'
          : institution.trim(),
      major: major.trim().isEmpty ? 'B.S. Computer Science' : major.trim(),
    );

    final created = _StoredAccount(
      email: normalizedEmail,
      passwordHash: _hashPassword(normalizedEmail, password),
      profile: nextProfile,
    );
    _accounts[normalizedEmail] = created;
    await _persistAccounts();
    await LocalStorageService.instance.updateProfile(nextProfile);
    await _persistSession(
      loggedIn: true,
      method: 'manual',
      email: normalizedEmail,
    );
    return AuthResult(
      success: true,
      message: 'Account created locally for $cleanName!',
    );
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    final serverId = AuthConfig.googleServerClientId.trim();
    await GoogleSignIn.instance.initialize(
      serverClientId: serverId.isEmpty ? null : serverId,
    );
    _googleInitialized = true;
  }

  /// Authenticates with Google Sign-In and imports name, email, and photo URL.
  Future<AuthResult> signInWithGoogle() async {
    try {
      await _ensureGoogleInitialized();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        return const AuthResult(
          success: false,
          message:
              'Google Sign-In interactive prompt is unavailable on this platform. Use Manual Sign In or Demo Mode.',
        );
      }

      final GoogleSignInAccount account =
          await GoogleSignIn.instance.authenticate();

      final storage = LocalStorageService.instance;
      final existing = storage.profile;
      final importedName =
          (account.displayName != null && account.displayName!.trim().isNotEmpty)
              ? account.displayName!.trim()
              : account.email.split('@').first;

      final updated = existing.copyWith(
        name: importedName,
        email: account.email,
        avatarUrl: account.photoUrl,
      );
      await storage.updateProfile(updated);
      await _persistSession(
        loggedIn: true,
        method: 'google',
        email: account.email,
      );
      return AuthResult(
        success: true,
        message: 'Signed in with Google as $importedName',
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const AuthResult(
          success: false,
          message: 'Google Sign-In was cancelled.',
        );
      }
      return AuthResult(
        success: false,
        message:
            'Google Sign-In needs OAuth setup (Google Cloud Web Client ID + SHA-1). You can use Manual Sign In or Demo Mode right now. (${e.code.name})',
      );
    } catch (_) {
      return const AuthResult(
        success: false,
        message:
            'Google Sign-In is unavailable offline or without OAuth config. Use Manual Sign In or Demo Mode.',
      );
    }
  }

  /// Applies a Google profile directly (also helpful for verification & tests).
  Future<void> applyGoogleAccountProfile({
    required String displayName,
    required String email,
    String? photoUrl,
  }) async {
    final storage = LocalStorageService.instance;
    final updated = storage.profile.copyWith(
      name: displayName,
      email: email,
      avatarUrl: photoUrl,
    );
    await storage.updateProfile(updated);
    await _persistSession(
      loggedIn: true,
      method: 'google',
      email: email,
    );
  }

  /// Continues directly into the offline demo student profile.
  Future<void> continueAsOfflineGuest() async {
    await _persistSession(
      loggedIn: true,
      method: 'offline',
      email: LocalStorageService.instance.profile.email,
    );
  }

  /// Signs out the current session while keeping local academic data intact.
  Future<void> signOut() async {
    if (authMethod == 'google' && _googleInitialized && !kIsWeb) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    await _persistSession(
      loggedIn: false,
      method: 'offline',
      email: null,
    );
  }

  /// Resets auth session and accounts in memory for isolated tests.
  void resetForTest() {
    _accounts
      ..clear()
      ..[demoEmail] = _StoredAccount(
        email: demoEmail,
        passwordHash: _hashPassword(demoEmail, demoPassword),
        profile: const StudentProfile(),
      );
    isLoggedIn = false;
    authMethod = 'offline';
    activeEmail = null;
    _initialized = false;
    notifyListeners();
  }
}
