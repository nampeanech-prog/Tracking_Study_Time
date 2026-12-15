import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_tracking_app/models/task.dart';

class UserProfile {
  final String name;
  final String username;
  final String email;

  const UserProfile({
    required this.name,
    required this.username,
    required this.email,
  });

  UserProfile copyWith({String? name}) =>
      UserProfile(name: name ?? this.name, username: username, email: email);
}

class AppState extends ChangeNotifier {
  AppState._(this._prefs);

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final state = AppState._(prefs);
    state._read();
    return state;
  }

  final SharedPreferences _prefs;

  Map<String, dynamic> _accounts = {};
  String? _sessionKey;
  UserProfile? _user;
  List<Task> _tasks = [];
  List<FocusSession> _sessions = [];
  ThemeMode _themeMode = ThemeMode.system;
  int _dailyGoal = 3;

  // reading
  void _read() {
    switch (_prefs.getString('theme_mode')) {
      case 'light':
        _themeMode = ThemeMode.light;
      case 'dark':
        _themeMode = ThemeMode.dark;
      default:
        _themeMode = ThemeMode.system;
    }
    _dailyGoal = (_prefs.getInt('daily_goal') ?? 3).clamp(1, 10).toInt();

    try {
      final raw = _prefs.getString('account');
      if (raw != null) _accounts = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      _accounts = {};
    }

    final key = _prefs.getString('session');
    if (key != null && _accounts.containsKey(key)) {
      _sessionKey = key;
      _loadUser(key);
    }
  }

  void _loadUser(String key) {
    final account = _accounts[key] as Map<String, dynamic>;
    _user = UserProfile(
      name: (account['name'] as String?) ?? key,
      username: (account['username'] as String?) ?? key,
      email: (account['email'] as String?) ?? '',
    );
    _tasks = _decodeList(_prefs.getString('task_$key'), Task.fromJson);
    _sessions = _decodeList(
      _prefs.getString('focus_$key'),
      FocusSession.fromJson,
    );
  }

  // Decode List
  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final out = <T>[];
      for (final item in list) {
        try {
          out.add(fromJson(item as Map<String, dynamic>));
        } catch (_) {
          // Skip a damaged entry instead of losing everything.
        }
      }
      return out;
    } catch (_) {
      return [];
    }
  }

  // ------- Session --------
  bool get isSignedIn => _sessionKey != null;

  /// The signed-in user. Falls back to a placeholder while signing out so
  /// screens that are still animating away never crash.
  UserProfile get user =>
      _user ?? const UserProfile(name: 'Guest', username: 'guest', email: '');

  // Convert password to SHA
  String _hash(String key, String password) {
    return sha256
        .convert(utf8.encode('best_idea_app:$key:$password'))
        .toString();
  }

  /// Creates an account and signs in. Returns an error message, or null.
  Future<String?> signUp({
    required String email,
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(microseconds: 600));
    final name = username.trim();
    final key = name.toLowerCase();
    final mail = email.trim().toLowerCase();

    if (_accounts.containsKey(key)) return 'That username is already taken';
    final emailTaken = _accounts.values.any(
      (a) => (a as Map<String, dynamic>)['email'] == mail,
    );
    if (emailTaken) return 'An account with this email already exists';

    _accounts[key] = {
      'name': name,
      'username': name,
      'email': mail,
      'hash': _hash(key, password),
    };
    await _prefs.setString('account', jsonEncode(_accounts));
    _startSession(key, isNew: true);
    return null;
  }

  /// Signs in with a username or email. Returns an error message, or null.
  Future<String?> signIn({
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(microseconds: 600));
    final id = identifier.trim().toLowerCase();

    String? key;
    if (_accounts.containsKey(id)) {
      key = id;
    } else {
      for (final entry in _accounts.entries) {
        if ((entry.value as Map<String, dynamic>)['email'] == id) {
          key = entry.key;
        }
      }
    }

    const wrong = 'Incorrect username or password.';
    if (key == null) return wrong;
    final account = _accounts[key] as Map<String, dynamic>;
    if (account['hash'] != _hash(key, password)) return wrong;

    _startSession(key, isNew: false);
    return null;
  }

  // Start Session
  void _startSession(String key, {required bool isNew}) {
    _sessionKey = key;
    unawaited(_prefs.setString('session', key));
    _loadUser(key);
    if (isNew) {
      _seedSample();
      //unawaited(_persist());
    }
    notifyListeners();
  }

  // Signout
  Future<void> signOut() async {
    _sessionKey = null;
    _user = null;
    _tasks = [];
    _sessions = [];
    await _prefs.remove('session');
    notifyListeners();
  }

  void updateName(String name) {
    final key = _sessionKey;
    final trimmed = name.trim();
    if (key == null || trimmed.isEmpty) return;
    final account = Map<String, dynamic>.from(_accounts[key] as Map);
    account['name'] = trimmed;
    _accounts[key] = account;
    _user = user.copyWith(name: trimmed);
    unawaited(_prefs.setString('accounts', jsonEncode(_accounts)));
    notifyListeners();
  }

  void _seedSample() {}
}
