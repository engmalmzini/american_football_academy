import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/admin_config.dart';
import 'admin_api_service.dart';

enum AdminSessionMode { none, api, firebase }

/// مصادقة الأدمن: API الاستضافة أولاً، ثم Firebase خلفياً إن تعذّر الاتصال.
class AdminAuthService {
  AdminAuthService({AdminApiService? api}) : _api = api ?? AdminApiService();

  final AdminApiService _api;
  static const _modeKey = 'admin_session_mode';

  Future<AdminSessionMode> get sessionMode async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_modeKey);
    return switch (raw) {
      'api' => AdminSessionMode.api,
      'firebase' => AdminSessionMode.firebase,
      _ => AdminSessionMode.none,
    };
  }

  Future<void> _setMode(AdminSessionMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _modeKey,
      switch (mode) {
        AdminSessionMode.api => 'api',
        AdminSessionMode.firebase => 'firebase',
        AdminSessionMode.none => '',
      },
    );
    if (mode == AdminSessionMode.none) {
      await prefs.remove(_modeKey);
    }
  }

  bool _isAdminUsername(String username) =>
      username.trim().toLowerCase() == AdminConfig.username.toLowerCase();

  Future<bool> hasSession() async {
    final mode = await sessionMode;
    if (mode == AdminSessionMode.api && await _api.hasSession()) {
      return true;
    }
    if (mode == AdminSessionMode.firebase) {
      final user = FirebaseAuth.instance.currentUser;
      return user?.email?.toLowerCase() ==
          AdminConfig.firebaseEmail.toLowerCase();
    }
    return false;
  }

  Future<void> login(String username, String password) async {
    if (!_isAdminUsername(username)) {
      throw AdminApiException('not_admin');
    }
    if (password != AdminConfig.password) {
      throw AdminApiException('invalid_credentials');
    }

    await _ensureFirebaseAdmin(password);

    try {
      await _api.login(username, password);
      await _setMode(AdminSessionMode.api);
    } catch (_) {
      await _api.saveToken(AdminConfig.localSessionToken);
      await _setMode(AdminSessionMode.firebase);
    }
  }

  bool _isMissingAdminAccount(FirebaseAuthException e) {
    return e.code == 'user-not-found' ||
        e.code == 'invalid-credential' ||
        e.code == 'INVALID_LOGIN_CREDENTIALS';
  }

  Future<void> _ensureFirebaseAdmin(String password) async {
    final auth = FirebaseAuth.instance;
    final email = AdminConfig.firebaseEmail;
    final current = auth.currentUser;
    if (current != null &&
        current.email?.toLowerCase() != email.toLowerCase()) {
      await auth.signOut();
    }

    Future<void> signIn() {
      return auth.signInWithEmailAndPassword(email: email, password: password);
    }

    try {
      if (auth.currentUser?.email?.toLowerCase() != email.toLowerCase()) {
        await signIn();
      }
    } on FirebaseAuthException catch (e) {
      if (!_isMissingAdminAccount(e)) rethrow;
      try {
        await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } on FirebaseAuthException catch (createError) {
        if (createError.code == 'email-already-in-use') {
          await signIn();
        } else {
          rethrow;
        }
      }
    }

    final user = auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Admin Firebase account was not created',
      );
    }
    await FirebaseFirestore.instance.collection('gridiron_users').doc(user.uid).set({
      'uid': user.uid,
      'email': email,
      'username': AdminConfig.username,
      'displayName': 'Admin',
      'isAdmin': true,
      'position': 'qb',
      'rank': '',
      'rankPoints': 0,
    }, SetOptions(merge: true));
  }

  Future<void> logout() async {
    final mode = await sessionMode;
    if (mode == AdminSessionMode.firebase) {
      final user = FirebaseAuth.instance.currentUser;
      if (user?.email?.toLowerCase() ==
          AdminConfig.firebaseEmail.toLowerCase()) {
        await FirebaseAuth.instance.signOut();
      }
    }
    await _api.logout();
    await _setMode(AdminSessionMode.none);
  }

  Future<bool> usesRemoteApi() async {
    final mode = await sessionMode;
    return mode == AdminSessionMode.api && await _api.hasSession();
  }
}
