import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:healthfinder/models/app_user.dart';
import 'package:healthfinder/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StoredSession {
  const StoredSession({required this.token, required this.user});

  final String token;
  final AppUser user;
}

/// Where the login token survives app restarts.
abstract class SessionStore {
  Future<StoredSession?> read();

  Future<void> write(StoredSession session);

  Future<void> clear();
}

class PrefsSessionStore implements SessionStore {
  static const _key = 'healthfinder.session';

  @override
  Future<StoredSession?> read() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return StoredSession(
      token: json['token'] as String,
      user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  @override
  Future<void> write(StoredSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode({'token': session.token, 'user': session.user.toJson()}));
  }

  @override
  Future<void> clear() async => (await SharedPreferences.getInstance()).remove(_key);
}

/// Who is using the app right now. Screens listen to it, so logging in or
/// out rebuilds the UI without manual navigation.
class SessionController extends ChangeNotifier {
  SessionController(this._auth, this._store);

  final AuthRepository _auth;
  final SessionStore _store;

  String? _token;
  AppUser? _user;
  bool _guest = false;

  String? get token => _token;
  AppUser? get user => _user;
  bool get isLoggedIn => _token != null;
  bool get isGuest => _guest;

  Future<void> restore() async {
    final saved = await _store.read();
    if (saved != null) {
      _token = saved.token;
      _user = saved.user;
      notifyListeners();
    }
  }

  Future<void> login(String phone, String password) async =>
      _start(await _auth.login(phone, password));

  Future<void> register(String name, String phone, String password) async =>
      _start(await _auth.register(name, phone, password));

  void continueAsGuest() {
    _guest = true;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      if (isLoggedIn) await _auth.logout();
    } catch (_) {
      // The token is dropped locally anyway; the server expires it in 7 days.
    }
    _token = null;
    _user = null;
    _guest = false;
    await _store.clear();
    notifyListeners();
  }

  Future<void> _start(AuthSession session) async {
    _token = session.token;
    _user = session.user;
    _guest = false;
    await _store.write(StoredSession(token: session.token, user: session.user));
    notifyListeners();
  }
}
